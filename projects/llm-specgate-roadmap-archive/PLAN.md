# PLAN

## Milestones
- [x] M1: harden staging autonomous live-review/release-gate calibration and independent recheck lane
- [ ] M2: research and implement LLM-backed stat accessibility and promise/payoff review stages in mirror
- [ ] M3: choose and merge the best confirmed server-local baseline into the mirror
- [ ] M4: add spec-research/roadmap integration and restart autonomous software work on current roadmap items
- [ ] M5: hand off to archive/transcript program after software phase is actively running

## Task Graph
- task_id: staging-review-hardening
  - owner: main rollout
  - depends_on: none
  - output: calibrated live review + automatic recheck
- task_id: llm-review-design
  - owner: main rollout + explorer
  - depends_on: staging-review-hardening
  - output: design decision and prompt/handler changes
- task_id: mirror-implementation
  - owner: main rollout
  - depends_on: llm-review-design
  - output: code + tests in mirror
- task_id: baseline-merge
  - owner: main rollout + explorer
  - depends_on: mirror-implementation
  - output: merge decision and integrated local server state
- task_id: roadmap-spec-lane
  - owner: main rollout
  - depends_on: baseline-merge
  - output: roadmap-linked project management updates and new agent role/prompt

## Verification Commands
- VERIFY_CMD: `node --test tests/live_review.test.js tests/runtime_pipeline_correction.test.js`
- VERIFY_CMD: `node benchmarks/autonomous_agent/live_review/lib/live_review.js --cycle cycle_20260312T041805Z --recheck`
- VERIFY_CMD: mirror newsroom tests to be appended as new review-step work lands

## Rollback Commands
- ROLLBACK_CMD: `git -C /mnt/HC_Volume_104749342/openclaw-data/workers/clawcodex-staging diff`
- ROLLBACK_CMD: `git -C /home/claw/clawcodex-mirror-specgate diff`
