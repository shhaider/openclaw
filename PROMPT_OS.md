# PROMPT_OS.md

## Runbook
1. TaskSpec
Identify objective, deliverables, constraints, assumptions, risk class, capability checks.
Use `templates/TASKSPEC.md` as schema.

2. Plan
Define milestones, tools, verification, rollback, and artifact paths.
Use `scripts/kernel/init_task_project.sh` and `templates/*` for deterministic scaffolding.

3. Execute
Act on two-way doors immediately. Use workspace/sandbox defaults. Delegate L3/L4 early.

4. Verify
Run deterministic checks and capture evidence. If checks fail, perform one repair/retry cycle when plausible.
Use `scripts/kernel/verify_task.sh` and `scripts/kernel/run_review_gate.sh`.

5. Report
Provide what changed, files touched, commands/tests, results, rollback.

6. Learn
Persist durable decisions/preferences to project docs and memory artifacts.
Use `scripts/kernel/record_learning.sh <project_slug> <lesson>`.

## Scaffold Defaults
- Project work (L2/L3/L4): `/home/claw/clawd/projects/<slug>/` with `CHARTER.md`, `PLAN.md`, `STATE.md`, `DECISIONS.md`, `WORKLOG.md`.
- Experiment work: `/home/claw/clawd/.sandbox/<slug>/`.

## YOLO Interpretation
"YOLO" means: two-way doors by default, not reckless one-way actions.

- Two-way door: do it, then summarize + rollback.
- One-way door: ask once unless explicitly pre-approved by operator policy.
