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
3. Bootstrap required artifacts.
4. Execute milestones.
5. Run completion review gate.
6. Report outcome + rollback.
