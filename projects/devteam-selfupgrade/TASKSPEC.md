# TASKSPEC: Team 7 Bootstrap — Full Specification

**Risk Class:** MEDIUM
**Complexity:** L3
**Worktree:** /home/claw/clawd/bridge/teams/softspot-7

## Objective
Bootstrap Team 7 with complete worker orchestration infrastructure, bounded dev cycle enforcement, and self-evaluation integration. This is the foundation layer that enables Codex-native autonomous development with memory, bug discovery, and bounded loops.

## Deliverables

### D1: Worker Bootstrap Script (devteam-orch-worker)
**Slug:** devteam-orch-worker
**Time estimate:** 45 minutes

**Spec:**
- Copy Team 5 worker pattern: `scripts/bridge/team_worker.sh --team softspot-7`
- Configure `config.env`:
  - `ACCP_AGENT_ID=<agent_id_from_agents_list>`
  - `MAX_FILES_CHANGED_DEV=8`
  - `MAX_LINES_CHANGED_DEV=400`
  - `MAX_FIX_ATTEMPTS=2`
- Wire `sessions_spawn` call with:
  ```json
  {
    "runtime": "acp",
    "agentId": "<configured_agent_id>",
    "thread": true,
    "mode": "session",
    "cwd": "/home/claw/clawd/bridge/teams/softspot-7"
  }
  ```
- Implement status.json lifecycle:
  - `status.json`: QUEUED → ACTIVE → DONE/FAILED/EXPIRED
  - `result.json`: completion status, scores, learnings
- Inject learnings from `/home/claw/clawd/projects/devteam-*/LEARNINGS.md`

**Verification:**
- Create test task in inbox: `scripts/bridge/queue_manager.sh add --team softspot-7 --slug test-worker --command "echo hello"`
- Run worker: `bash /home/claw/clawd/scripts/bridge/team_worker.sh --team softspot-7`
- Verify outbox/test-worker/result.json exists with status=ok
- Verify status.json shows DONE

### D2: Bounded Dev Cycle Scheduler (devteam-scheduler)
**Slug:** devteam-scheduler
**Time estimate:** 60 minutes

**Spec:**
- Create scheduler script: `scripts/bridge/devcycle_scheduler.sh`
- Implement gate checks (run after dev phase, before tests):
  ```bash
  FILES_CHANGED=$(git diff --name-only HEAD~1 | wc -l)
  LINES_CHANGED=$(git diff --numstat HEAD~1 | awk '{sum+=$1}END{print sum}')
  FIX_ATTEMPTS=$(jq -r '.fix_attempts // 0' task.json)
  
  if [ "$FILES_CHANGED" -gt 8 ]; then WARN "File limit exceeded: $FILES_CHANGED > 8"; exit 1; fi
  if [ "$LINES_CHANGED" -gt 400 ]; then WARN "Line limit exceeded: $LINES_CHANGED > 400"; exit 1; fi
  if [ "$FIX_ATTEMPTS" -ge 2 ]; then WARN "Fix attempts exhausted"; exit 1; fi
  ```
- Auto-pause logic:
  - If gate exceeded, write WARN to watchdog-relay.md
  - Pause task: move from active → inbox (retry next cycle)
  - Increment fix_attempts in task.json
- Report cycle stats in outbox/result.json

**Verification:**
- Create stress test task that changes 50 files
- Verify scheduler pauses and posts WARN to relay
- Verify task returns to inbox with incremented fix_attempts

### D3: Self-Eval Integration (devteam-self-eval-integration)
**Slug:** devteam-self-eval-integration
**Time estimate:** 15 minutes

**Spec:**
- Copy self-eval logic from `/home/claw/clawd/projects/devteam-self-eval/self_eval.sh`
- Add hook in worker post-dev-phase:
  ```bash
  bash /home/claw/clawd/projects/devteam-self-eval/self_eval.sh --task <task_slug>
  ```
- Store scores in result.json:
  ```json
  {
    "self_eval": {
      "completeness": 7,
      "correctness": 8,
      "issues": "...",
      "review_needed": false
    }
  }
  ```
- Flag for manual review if scores < 7

**Verification:**
- Run worker on existing task
- Verify self-eval scores appear in outbox/result.json
- Verify LEARNINGS.md updated with cycle findings

## Constraints

1. **Staging-only**: Team 7 never modifies production OpenClaw code without review
2. **Isolated sessions**: All workers run with limited context, no direct Telegram delivery
3. **Learnings must persist**: Every cycle commits findings to workspace memory
4. **No unbounded loops**: MAX_FIX_ATTEMPTS=2 enforced by scheduler
5. **Control-plane isolation**: Team 7 uses isolated sessions, no write to live direct scratchpad

## Acceptance Criteria

- [ ] Worker picks up task from inbox queue and completes
- [ ] Status.json lifecycle correctly updated (QUEUED→ACTIVE→DONE)
- [ ] Bounded dev cycle gates trigger correctly (verified with 50-file test)
- [ ] Self-eval scores stored in result.json
- [ ] LEARNINGS.md updated after each cycle
- [ ] WARN posted to watchdog-relay.md on gate violations
- [ ] All deliverables committed to Team 7 worktree

## Rollback Plan

- **Worker fails**: Revert to Team 5 worker pattern, keep configs unchanged
- **Scheduler blocks legitimate work**: Add `--force-unbounded` operator override flag
- **Self-eval false-positives**: Skip score, log issue, continue task
- **Status.json corruption**: Rebuild from outbox markers, log issue

## Integration Points

- **Team 5 softspot-upgrade**: Team 7 can parallelize; no dependencies
- **MASTER_BACKLOG**: Team 7 can consume P1/P2 tasks when idle
- **watchdog-relay.md**: Team 7 posts WARN/FAIL findings here
- **control_state.json**: Team 7 reads final state via cron-finish call

## References

- Team 5 worker pattern: `/home/claw/clawd/scripts/bridge/team_worker.sh`
- Self-eval harness: `/home/claw/clawd/projects/devteam-self-eval/self_eval.sh`
- Scheduler spec: `/home/claw/clawd/projects/phase-0-autonomous-setup.md` § Bounded Dev Cycle
- Bug discovery engine: `/home/claw/clawd/projects/bug-discovery-engine.md`
