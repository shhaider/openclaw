# TASKSPEC: DevSelfEval Integration — Worker Self-Evaluation Hook

**Risk Class:** LOW  
**Complexity:** L2  
**Branch:** devteam-self-eval-integration  
**Worktree:** /home/claw/clawd  

## Objective
Integrate existing `self_eval.sh` into Team 7 worker flow to enable automated output quality assessment before human review.

## Deliverables

### 1. Self-Eval Hook
- Add `pre-submit` hook in worker workflow that runs `self_eval.sh`
- Parse `self_eval.sh` output (PASS/FAIL, quality score, flags)
- Store evaluation result in `state/evaluation.json`

### 2. Quality Gates
- **Auto-pass**: score ≥ 8/10 → task marked READY_FOR_REVIEW
- **Auto-fail**: score < 6/10 → task returns to DEV phase for rework
- **Manual review**: score 6-7.9 → task flagged for operator review

### 3. Integration Points
- Run after final code commit, before packaging
- Capture evaluation in `outbox/evaluation-<task_id>.json`
- Display scores in worker GUI (via `/home/claw/clawd/bridge/teams/softspot-7/state/evaluation.json`)

### 4. Reporting
- Generate weekly quality summary from evaluation history
- Track pass/fail rates per task type
- Flag recurring failure patterns for TASKSPEC revision

## Constraints
- `self_eval.sh` must run in sandboxed environment
- Evaluation cannot block critical bug fixes (override flag)
- All evaluation data retained for 30 days

## Verification
- `self_eval.sh` runs successfully on sample task
- Quality gates correctly classify PASS/FAIL/MANUAL
- Evaluation result visible in worker state
- No worker hangs or deadlocks from eval hook

## References
- `/home/claw/clawd/scripts/self_eval.sh` — existing evaluation script
- `/home/claw/clawd/projects/devteam-selfupgrade/` — worker framework
