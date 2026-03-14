# PROJECT CHARTER

## Goal
- Restore reliable restart behavior for the OpenClaw gateway after a dirty restart left child processes behind.

## Scope In
- Inspect gateway systemd state and journal.
- Apply a reversible unit-level fix.
- Verify restart behavior.
- Write an operator report.

## Scope Out
- Refactoring OpenClaw application code.
- Rotating credentials or changing model/channel policy.

## Constraints
- No secret disclosure.
- Minimal blast radius.

## Success Definition
- Gateway is active after restart.
- Restart cleanup covers the full service cgroup.
- Operator report is persisted in OpenClaw-accessible storage.

## Risks
- Restart briefly interrupts active gateway clients.
- Future OpenClaw installers may rewrite the base unit, so the fix must live in a drop-in.
