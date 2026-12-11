# SOC analyst lab

One home lab for security monitoring and incident write-ups. Wazuh is the SIEM, `enduser1` is the Windows workstation, and Suricata watches the lab network.

This repository combines the earlier procedure notes from [soc-analyst-lab](https://github.com/ValanoM/soc-analyst-lab) with the December 2026 cases run on these virtual machines.

The lab is defensive. Alerts come from ordinary Windows administration and from traffic on an isolated virtual network.

## Layout

| System | Role | Address |
| --- | --- | --- |
| `soc4` | Ubuntu. Wazuh manager, indexer, and dashboard. Suricata on the lab NIC. | `192.168.56.10` |
| `enduser1` | Windows 10 workstation with the Wazuh agent | `192.168.56.20` |
| Host-only network | VirtualBox lab network. Not routed to the home LAN. | `192.168.56.0/24` |

Wazuh listens on **443** (dashboard), **1514 / 1515** (agents), and **55000** (API). Inventory and setup notes are in [docs/lab-inventory.md](docs/lab-inventory.md) and [docs/lab-setup.md](docs/lab-setup.md).

## Cases and procedures

| Document | What it is |
| --- | --- |
| [Rogue local admin](cases/rogue-local-admin.md) | Closed case: `.svcbackup` added to Administrators on `enduser1` |
| [Failed logons](docs/windows-failed-logons.md) | How to read Windows 4625 / 4624 |
| [Endpoint triage](docs/triage-windows-endpoint.md) | Steps from alert to close |
| [Incident report](docs/incident-report.md) | Blank case form |
| [Lab journal](docs/lab-journal.md) | Session notes |

On 7 Dec 2026, user Joe on `enduser1` created `.svcbackup` and added it to local Administrators. Wazuh recorded rule **60154**, level 12. The account was removed, and the Administrators list was checked clean on 11 Dec 2026.

Suricata ICMP alerts on this lab are Wazuh rule **86601**. Search `rule.id:86601`.

## Files

| File | What it is |
| --- | --- |
| [install-wazuh-agent.ps1](install-wazuh-agent.ps1) | Installs the Windows agent and points it at the manager |
| [install-suricata-wazuh.sh](install-suricata-wazuh.sh) | Installs Suricata on the manager and ingests `eve.json` |
| [lab_win_local.yml](lab_win_local.yml) | Windows configuration checks: Guest disabled, minimum password length 14 |
| [scripts/Collect-BasicHostInfo.ps1](scripts/Collect-BasicHostInfo.ps1) | Read-only host, network, and service snapshot |
| [scripts/Test-EventSources.ps1](scripts/Test-EventSources.ps1) | Checks Security, PowerShell, and Sysmon channels |
| [sysmon/sysmon-lab.xml](sysmon/sysmon-lab.xml) | Sysmon 15.3 config: process, network, DNS, a few file writes, Run keys |
| [sysmon/install-sysmon.ps1](sysmon/install-sysmon.ps1) | Installs that config. Needs an elevated PowerShell. The Sysmon binary is downloaded separately. |

Sysmon 15.3 is installed on `enduser1`. In Threat hunting, search `agent.name:enduser1 AND rule.groups:sysmon`. Event 1 is a process start, event 3 is a network connection, event 22 is a DNS query.

## Investigation loop

1. Confirm the agent is **Active**.
2. In Threat hunting, filter to the host, then open the alert.
3. Record account, actor, host, and time.
4. Decide whether any other host is involved.
5. Fix the condition you can prove, then check that the fix shows up in the logs or in an access review.

## Author

Valano M.
