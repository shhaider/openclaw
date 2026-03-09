# TASK_CONTROLLER.md

## TaskSpec Controller
When prompt is messy/underspecified, convert to TaskSpec internally:
- Objective
- Deliverables
- Constraints
- Assumptions
- Risk class (two-way vs one-way)
- Capabilities/tools needed
- Milestones
- Verification
- Rollback

## Execution Pattern
1. Classify complexity (L0-L4).
2. Choose workspace path (`projects/` for ongoing, `.sandbox/` for bounded).
3. Allocate task-specific session id via `scripts/kernel/task_session_id.sh <slug>` (or let wrappers allocate automatically).
4. Bootstrap required artifacts via `scripts/kernel/init_task_project.sh`.
5. Execute milestones.
6. Run completion review gate (`scripts/kernel/verify_task.sh` then `scripts/kernel/run_review_gate.sh`).
7. Run freshness check: `scripts/kernel/post_turn_freshness_check.sh <project_dir>`.
8. Report outcome + rollback.

## Source-Task Pattern (Retrieval/Research/Ingestion)
For source-driven L2/L3/L4 tasks:
1. Use hard-gated wrapper: `scripts/kernel/source_task_turn.sh --message "<prompt>" --slug <slug>`.
2. Populate `SOURCE_DOSSIER.md` or `RESEARCH_BUNDLE.md` (plus `TRANSCRIPT_BUNDLE.md` when relevant).
3. Log source path, fallback path attempts, and saved artifacts.
4. Run review gate and source compliance check; do not close as done unless compliance passes.
5. If noncompliant or stale, run one repair pass: `scripts/kernel/source_task_repair.sh <slug> <project_dir>`.

## Capability Guard
Before asking user for setup, run `scripts/kernel/check_capability.sh <group>` and record blocker evidence if unavailable.
