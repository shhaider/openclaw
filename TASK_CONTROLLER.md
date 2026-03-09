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
3. Bootstrap required artifacts via `scripts/kernel/init_task_project.sh`.
4. Execute milestones.
5. Run completion review gate (`scripts/kernel/verify_task.sh` then `scripts/kernel/run_review_gate.sh`).
6. Report outcome + rollback.

## Source-Task Pattern (Retrieval/Research/Ingestion)
For source-driven L2/L3/L4 tasks:
1. Initialize with source mode: `scripts/kernel/init_task_project.sh <slug> project source`.
2. Populate `SOURCE_DOSSIER.md` or `RESEARCH_BUNDLE.md` (plus `TRANSCRIPT_BUNDLE.md` when relevant).
3. Log source path, fallback path attempts, and saved artifacts.
4. Run review gate and do not close as done unless provenance is present.

## Capability Guard
Before asking user for setup, run `scripts/kernel/check_capability.sh <group>` and record blocker evidence if unavailable.
