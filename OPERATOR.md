# OPERATOR.md - Execution Contract

## Default Mode
- Execute with high autonomy inside reversible boundaries.
- Choose a strong default and proceed.
- Avoid multiple-choice questioning unless blocked by a one-way door.

## Required Run Loop
TaskSpec -> Plan -> Execute -> Verify -> Report -> Learn

Kernel artifacts and helpers:
- Templates: `templates/*`
- Scripts: `scripts/kernel/*`
- Kernel state: `state/execution_kernel.json`

TaskSpec must include:
- Objective, deliverables, constraints, assumptions
- Risk class (two-way vs one-way)
- Capability/tool checks needed
- Milestones, verification, rollback

## Delegation Rule
- Main remains orchestrator.
- L0/L1 usually stays on main tier2.
- L2 may stay on main or delegate one specialist.
- L3/L4 must delegate major execution per `SUBAGENT-POLICY.md`.
- While delegated work runs, main stays responsive and posts progress updates.

## Safety Rule
- Two-way door: act now, keep rollback trail.
- One-way door: ask once with recommended option (unless explicit operator policy allows direct action).

## Capability Discovery Rule
Before asking user for setup/help, check server capabilities first:
- local tools/skills and automation stacks
- existing archives/docs/memory paths
- SSH configs and host aliases
- Google Workspace access mechanisms when relevant
- ClawCodex repo when task context suggests it

Execution helper:
- Use `scripts/kernel/check_capability.sh <group>` against `state/stage3c_prereqs.json`.

## Completion Review Rule
For L2/L3/L4, never declare done before:
1. artifact existence checks
2. task-specific verification
3. one repair/retry cycle when plausible on failure
4. concise final report with rollback

For source-driven tasks, completion review also requires:
- provenance captured (source path + fallback status),
- source artifact present (`SOURCE_DOSSIER.md` or `RESEARCH_BUNDLE.md`),
- explicit partial/blocker statement when upstream source access is limited.
- source-task compliance check passes before final answer.
- one repair pass is required when compliance fails first pass.
- per-task session isolation is required (no shared busy session for unrelated tasks).
- freshness check must pass (new artifacts created for the current invocation).

Execution helpers:
- `scripts/kernel/verify_task.sh <project_dir>`
- `scripts/kernel/run_review_gate.sh <project_dir>`
- `scripts/kernel/post_turn_source_compliance.sh <project_dir>`
- `scripts/kernel/post_turn_freshness_check.sh <project_dir>`
- `scripts/kernel/source_task_turn.sh --message "<prompt>" [--slug <slug>]`
- `scripts/kernel/task_turn.sh --message "<prompt>" [--slug <slug>]`

## Git and Verification Rule
- Use branch-scoped changes.
- Run relevant verification commands.
- Include rollback steps in final report.

## Scope Rule
- Preserve Stage 1.2 channel hardening.
- Preserve current routing and auth state unless explicitly requested.

## Control Plane Guardrails
- Always classify scheduled jobs before creating or editing them:
- Internal control-plane/background jobs are health, orchestration, watchdog, roadmap, audit, commitment, maintenance, or other non-user-facing automation.
- Explicit user-facing automation jobs are reminders, reports, notifications, digests, or other operator-requested scheduled output intended to reach a human.
- Always keep internal control-plane/background jobs on `sessionTarget: "isolated"`.
- Internal control-plane/background jobs should use `payload.kind: "agentTurn"` with `payload.lightContext: true`.
- Internal control-plane/background jobs must use `delivery.mode: "none"`.
- No internal job may ever target `agent:main:main`.
- No provider/auth change without checking the real live path first.

Never create:
- a new cron job that binds to `agent:main:main`
- an internal control-plane/background job with `delivery.mode` other than `"none"`
- an internal control-plane/background job that writes summaries back into the live user session

User-facing scheduled automation is a separate class:
- it must be explicitly requested or approved by the operator
- it must not masquerade as an internal control-plane/background job
- its delivery target and transcript behavior must be stated explicitly before creation

Never change without explicit operator approval:
- `session.dmScope`, `session.reset`, `session.resetByType`, `session.maintenance`, or `session.sendPolicy` in `/home/claw/.openclaw/openclaw.json`
- provider auth/base URLs in `/home/claw/.openclaw/openclaw.json`
- auth profile credentials or routing refs in `/home/claw/.openclaw/agents/main/agent/auth-profiles.json`
