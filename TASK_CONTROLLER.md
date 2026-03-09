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

## Capability Guard
Before asking user for setup, run `scripts/kernel/check_capability.sh <group>` and record blocker evidence if unavailable.
