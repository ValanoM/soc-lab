# Lab inventory

Verified on this VirtualBox lab. Do not put passwords in this file.

| Component | Name | OS | Lab IP | Purpose | Status |
| --- | --- | --- | --- | --- | --- |
| SIEM | `soc4` | Ubuntu, Wazuh 4.14 all-in-one | `192.168.56.10` | Manager, indexer, dashboard, Suricata | Running |
| Endpoint | `enduser1` | Windows 10 (build 19045) | `192.168.56.20` | Wazuh agent, analyst workstation | Running |
| Domain controller | — | — | — | Optional later | Not deployed |

## Network

- Hypervisor: VirtualBox
- Lab network: host-only `192.168.56.0/24` (not routed to the home LAN)
- Each VM also has a NAT adapter for updates
- Date last verified: 11 Dec 2026

## Versions

- Wazuh manager and Windows agent: 4.14.1
- Suricata: installed on `soc4`, alerts ingested from `/var/log/suricata/eve.json`
- Sysmon: 15.3 on `enduser1`, service `Sysmon64`, config `sysmon/sysmon-lab.xml`. Installed 11 Dec 2026.
