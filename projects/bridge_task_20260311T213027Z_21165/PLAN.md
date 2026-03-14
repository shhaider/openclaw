# PLAN

## Milestones
- [x] M1: add a staging-only autonomous evaluation harness with GUI and pipeline lanes
- [x] M2: cover baseline, prompt-only, logic-only, A/B, and rollback paths with a smoke test

## Task Graph
- task_id:
  - owner:
  - depends_on:
  - output:

## Verification Commands
- VERIFY_CMD: /home/claw/clawd/tests/engines/autonomous_eval_smoke.sh

## Rollback Commands
- ROLLBACK_CMD: /home/claw/clawd/scripts/experiments/run_experiment_cycle.sh rollback pipeline BASELINE_ID
