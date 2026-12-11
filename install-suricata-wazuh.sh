#!/bin/bash
# Install Suricata IDS on the Wazuh all-in-one (soc4) and ingest eve.json.
set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "Re-run with sudo: sudo bash $0"
  exit 1
fi

LAB_NET="192.168.56.0/24"
LAB_HOST="192.168.56.10"
OSSEC_CONF="/var/ossec/etc/ossec.conf"
SURICATA_YAML="/etc/suricata/suricata.yaml"
SURICATA_DEFAULT="/etc/default/suricata"
EVE_LOG="/var/log/suricata/eve.json"

export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y suricata jq python3

LABIF="$(ip -4 -o addr show | awk '/192\.168\.56\./ {print $2; exit}')"
if [[ -z "${LABIF}" ]]; then
  echo "ERROR: no NIC has 192.168.56.x. Host-only adapter is missing."
  ip -4 addr
  exit 1
fi
echo "Lab interface: ${LABIF}"

python3 - <<PY
from pathlib import Path
p = Path("${SURICATA_YAML}")
text = p.read_text()
# HOME_NET: keep it simple for this lab
import re
text2, n = re.subn(
    r'(HOME_NET:\s*)"[^"]*"',
    r'\1"[${LAB_NET}]"',
    text,
    count=1,
)
# First af-packet interface
text2, n2 = re.subn(
    r'(af-packet:\s*\n\s*-\s*interface:\s*)\S+',
    r'\g<1>${LABIF}',
    text2,
    count=1,
)
if n == 0:
    print("WARN: HOME_NET not patched by regex; leaving yaml as-is")
if n2 == 0:
    print("WARN: af-packet interface not patched by regex; leaving yaml as-is")
p.write_text(text2)
print(f"Patched {p} (HOME_NET={n}, af-packet={n2})")
PY

if [[ -f "${SURICATA_DEFAULT}" ]]; then
  sed -i -E "s/^IFACE=.*/IFACE=${LABIF}/" "${SURICATA_DEFAULT}" || true
  grep -q '^IFACE=' "${SURICATA_DEFAULT}" || echo "IFACE=${LABIF}" >> "${SURICATA_DEFAULT}"
fi

# Validate config before start
if command -v suricata >/dev/null; then
  suricata -T -c "${SURICATA_YAML}" --disable-detection || suricata -T -c "${SURICATA_YAML}" || true
fi

if command -v suricata-update >/dev/null; then
  suricata-update || echo "WARN: suricata-update failed; using packaged rules"
fi

install -d -m 755 /var/log/suricata
systemctl enable suricata
systemctl restart suricata
sleep 3
systemctl --no-pager --full status suricata || true

if [[ ! -f "${OSSEC_CONF}" ]]; then
  echo "ERROR: ${OSSEC_CONF} not found. Is this the Wazuh manager?"
  exit 1
fi

if grep -q '/var/log/suricata/eve.json' "${OSSEC_CONF}"; then
  echo "Wazuh already has a Suricata localfile entry"
else
  python3 - <<'PY'
from pathlib import Path
p = Path("/var/ossec/etc/ossec.conf")
text = p.read_text()
block = """
  <localfile>
    <log_format>json</log_format>
    <location>/var/log/suricata/eve.json</location>
  </localfile>
"""
needle = "</ossec_config>"
idx = text.rfind(needle)
if idx == -1:
    raise SystemExit("ossec.conf missing </ossec_config>")
p.write_text(text[:idx] + block + text[idx:])
print("Inserted Suricata localfile into ossec.conf")
PY
fi

# logcollector is usually root; still make eve.json world-readable
if [[ -f "${EVE_LOG}" ]]; then
  chmod 755 /var/log/suricata || true
  chmod 644 "${EVE_LOG}" || true
fi

if systemctl list-unit-files | grep -q '^wazuh-manager'; then
  systemctl restart wazuh-manager
else
  echo "WARN: wazuh-manager unit not found"
fi

echo
echo "==== verify ===="
ip -4 addr show "${LABIF}"
systemctl is-active suricata || true
systemctl is-active wazuh-manager || true
if [[ -f "${EVE_LOG}" ]]; then
  echo "eve.json exists ($(wc -c < "${EVE_LOG}") bytes)"
  tail -n 3 "${EVE_LOG}" || true
else
  echo "WARN: eve.json not created yet"
fi
echo "Done. In Wazuh, search for suricata after a minute."
