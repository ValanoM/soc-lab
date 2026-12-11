# Lab setup

- **SIEM:** `soc4`, Ubuntu, Wazuh all-in-one at `192.168.56.10`
- **Endpoint:** `enduser1`, Windows 10, Wazuh agent at `192.168.56.20`
- **Hypervisor:** VirtualBox
- **Networking:** NAT for package updates, host-only for lab traffic

## Sequence

1. Snapshot the clean Windows VM.
2. Confirm Windows Security auditing is on so logon and account events reach the agent.
3. Install the Wazuh agent with [install-wazuh-agent.ps1](../install-wazuh-agent.ps1) and confirm it is Active.
4. On the manager, install Suricata with [install-suricata-wazuh.sh](../install-suricata-wazuh.sh) so `eve.json` is ingested.
5. Generate a benign action on the endpoint (a failed logon, a local account change, or a ping to `192.168.56.10`).
6. Confirm the event in Wazuh Threat hunting before writing the case.

Sysmon is optional extra telemetry. Install it only from a config you have read, then confirm `Microsoft-Windows-Sysmon/Operational` with [Test-EventSources.ps1](../scripts/Test-EventSources.ps1).

## If something is down

- Both VMs running, and the host-only addresses still `192.168.56.10` and `192.168.56.20`
- On Ubuntu: `systemctl is-active wazuh-manager wazuh-indexer wazuh-dashboard`
- On Windows: `Get-Service WazuhSvc`
- Dashboard at `https://192.168.56.10` (or `https://127.0.0.1` on `soc4`)
- Check the Windows event on the endpoint before treating a missing Wazuh alert as a detection gap
