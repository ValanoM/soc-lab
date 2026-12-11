# Playbook: Windows endpoint alert triage

1. **Validate the alert.** Record the rule, severity, time, host, and user. Open the event and confirm the fields match the description.
2. **Build a timeline.** Read the nearest logon, account, process, and network events. Keep one time zone.
3. **Scope.** Name the user, the host, and whether any other agent shows the same account or action.
4. **Assess.** Separate what the log proves from what it only suggests. Note missing telemetry, such as process creation or Sysmon, when those channels are not collected.
5. **Contain.** On this lab, disable or remove the test account and say what you would do if the host were a real workstation. Do not take action on a machine you do not own.
6. **Close.** State the verdict, the evidence, the gaps, and the follow-up. An access review belongs in the close when the alert is about administrators.

Worked example: [rogue local admin](../cases/rogue-local-admin.md).
