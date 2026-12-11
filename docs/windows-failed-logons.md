# Failed Windows logons

- **Data source:** Windows Security log, ingested by the Wazuh agent on `enduser1`
- **Event ID:** 4625 (failed), then 4624 if a later attempt succeeds
- **Status:** exercised on this lab. A failed logon on `enduser1` was visible in Threat hunting.

## What to record

- Target account
- Logon type
- Workstation and source address, when the event has them
- Time of the failures and of any following success
- Whether the activity matches a lab test or an unexpected user

## False positives to expect

Mistyped passwords, a mapped drive using an old password, and a service or scheduled task whose password changed.

## How to practice

On `enduser1`, fail a local logon on purpose, then sign in correctly. In Threat hunting, search `agent.name: enduser1 AND 4625`, then `4624`. One failed logon is not a compromise. The case is the pattern: who, from where, how many, and whether it was followed by a success or a new admin account.
