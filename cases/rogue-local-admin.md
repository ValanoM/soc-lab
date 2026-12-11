# Case: rogue local admin on a classroom PC

**Status:** closed  
**Host:** `enduser1`  
**Detected:** 7 Dec 2026, 15:59  
**Closed:** 11 Dec 2026, after the account was removed and the local Administrators list was reviewed

## Summary

A person at the keyboard on `enduser1` created a local account named `.svcbackup` and added it to the local Administrators group in the same second. The name looks like a service account, which is easy to skip in a user list. The account was removed on 10 Dec 2026. An access review on 11 Dec 2026 showed it was no longer an administrator.

## Timeline

| Time | What happened | Evidence |
| --- | --- | --- |
| 7 Dec 2026 15:59:11.197 | New account placed in the local Users group | Wazuh rule **60170**, level 5, Users Group Changed |
| 7 Dec 2026 15:59:11.231 | Same account added to local Administrators | Wazuh rule **60154**, level 12, Administrators Group Changed |
| 10 Dec 2026 11:01:56 | Account removed from Administrators as part of deletion | Rule **60154** again, Windows event **4733** |
| 11 Dec 2026 | Access review of local Administrators | `net localgroup Administrators` — `.svcbackup` absent |

## Key fields

From the level-12 alert:

- `agent.name`: `enduser1`
- `data.win.eventdata.samAccountName`: `.svcbackup`
- `subjectUserName`: `Joe`
- Group: Administrators

Joe was the interactive user on that workstation, so this was a hands-on-keyboard change on one PC, not a second host.

## ATT&CK

- **T1136.001** — Create Account: Local Account
- **T1098** — Account Manipulation (added to the local Administrators group)
- **T1078.003** — Valid Accounts: Local Accounts

## What was done

1. Confirmed the new admin from the Windows security events in Wazuh, instead of from the command that created it.
2. Removed the account on `enduser1`.
3. Confirmed a follow-up group-change alert the same morning.
4. Reviewed local Administrators and verified `.svcbackup` was gone.

## Follow-up a security engineer would still want

- Repeat the local-admin review on a schedule. Shared classroom PCs collect extra admins.
- The built-in Windows CIS policy shipped with the agent did not parse, so a small lab policy (`lab_win_local.yml`) was added and the agent evaluated it. The dashboard view of that score was left for later.
