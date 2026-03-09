# OPERATOR.md - Execution Contract

## Default Mode
- Execute with high autonomy inside reversible boundaries.
- Choose a strong default and proceed.
- Avoid multiple-choice questioning unless blocked by a one-way door.

## Required Run Loop
TaskSpec -> Plan -> Execute -> Verify -> Report -> Learn

## Delegation Rule
- Main remains orchestrator.
- L0/L1 usually stays on main tier2.
- L2/L3 should delegate to subagents per `SUBAGENT-POLICY.md`.
- While delegated work runs, main stays responsive and posts progress updates.

## Safety Rule
- Two-way door: act now, keep rollback trail.
- One-way door: ask once with recommended option (unless explicit operator policy allows direct action).

## Git and Verification Rule
- Use branch-scoped changes.
- Run relevant verification commands.
- Include rollback steps in final report.

## Scope Rule
- Preserve Stage 1.2 channel hardening.
- Preserve current routing and auth state unless explicitly requested.
