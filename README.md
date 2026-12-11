# Home SOC lab

A two-machine lab for practicing the work of a security analyst: watch the SIEM, investigate one alert until the story is clear, write it down, and confirm the fix.

This is a defensive lab. The alerts were produced with ordinary Windows administration and a ping on an isolated virtual network.

## Layout

| System | Role | Address |
| --- | --- | --- |
| `soc4` | Ubuntu, Wazuh manager, indexer, and dashboard. Suricata watches the lab NIC. | `192.168.56.10` |
| `enduser1` | Windows 10 workstation with the Wazuh agent | `192.168.56.20` |
| Host-only network | VirtualBox lab network. It is not routed to the home LAN. | `192.168.56.0/24` |

Wazuh on `soc4` listens on:

- **443** — dashboard
- **1514 / 1515** — agent events and enrollment
- **55000** — API

## What this lab covers

- Daily alert review in Wazuh Threat hunting
- Windows identity events: failed logons, a new local account, and a change to the Administrators group
- Network detection: Suricata on the lab NIC, with `eve.json` ingested by the Wazuh manager
- Endpoint configuration assessment with a small Windows policy
- Closing an investigation with an access review, not only with an alert

## Case

[Rogue local admin on a classroom PC](cases/rogue-local-admin.md)

On 7 Dec 2026, user Joe on `enduser1` created `.svcbackup` and added it to local Administrators. Wazuh recorded that as rule **60154** (level 12). The account was removed, and a later review of the Administrators group showed it was gone.

## Files

| File | What it is |
| --- | --- |
| [install-wazuh-agent.ps1](install-wazuh-agent.ps1) | Installs the Windows agent and points it at the manager |
| [install-suricata-wazuh.sh](install-suricata-wazuh.sh) | Installs Suricata on the manager and sends `eve.json` to Wazuh |
| [lab_win_local.yml](lab_win_local.yml) | Two Windows configuration checks: Guest disabled, and a 14-character minimum password |

Lab addresses are the defaults in those scripts. Change them if your network is different.

## How an investigation was done

1. Confirm the agent is **Active**.
2. In Threat hunting, filter to `agent.name: enduser1`.
3. Open the alert and record the account, the person who made the change, the host, and the time.
4. Decide scope: one workstation or more.
5. Remove the account, then review `net localgroup Administrators` so the ticket has proof the admin is gone.

Suricata ICMP alerts on this lab show up as Wazuh rule **86601** (`LAB ICMP on host-only net`). Search `rule.id: 86601`.
