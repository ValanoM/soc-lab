# Lab journal

One entry per work session.

## 2026-12-11 — Sysmon on enduser1

- **Objective:** Add process, network, and DNS telemetry on the Windows endpoint.
- **Environment:** `enduser1`, Sysmon 15.3, config `sysmon/sysmon-lab.xml`.
- **Observed result:** Service `Sysmon64` is running. The operational log showed event 16 (config), event 4 (service state), and event 1 (process create) at 13:44.
- **Issues / next step:** Hunt `rule.groups:sysmon` in Wazuh for that host.

## 2026-12-11 — Combined the two lab repos

- **Objective:** Keep one write-up for this SOC lab.
- **Environment:** `soc4` and `enduser1` on `192.168.56.0/24`.
- **Observed result:** Procedures from `soc-analyst-lab` and the December cases from `soc-lab` now live in this repository.
- **Issues / next step:** Sysmon is still not on `enduser1`. File-integrity results were not opened in the dashboard.

## 2026-12-07 — Rogue local admin

- **Objective:** Investigate a new local administrator on the classroom PC.
- **Environment:** `enduser1`, Wazuh Threat hunting.
- **Observed result:** Joe added `.svcbackup` to Administrators at 15:59. Rule 60154, level 12.
- **Evidence saved:** [cases/rogue-local-admin.md](../cases/rogue-local-admin.md)
- **Issues / next step:** Remove the account and review local Administrators. Done on 10–11 Dec 2026.

## Template

## YYYY-MM-DD — Session title

- **Objective:**
- **Environment:**
- **Commands/actions:**
- **Expected result:**
- **Observed result:**
- **Evidence saved:**
- **Issues / next step:**
