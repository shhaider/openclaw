# TEAM 7 PLAN — Dev Team Self-Upgrade

## Current State (2026-03-14)
- Team 7 worktree exists but has no TASKSPEC or PLAN
- Existing deliverables in `/home/claw/clawd/projects/`:
  - `devteam-mem0-workers` — mem0/Redis memory for Codex workers (DONE)
  - `devteam-playwright-codex` — Playwright + visual regression (DONE)
  - `devteam-worker-kg` — Worker knowledge graph (DONE)
  - `devteam-self-eval` — Self-evaluation harness (DONE)
- Team 7 is IDLE; no worker bootstrapped yet
- Operator directive: "everything he asks should be researched, specced, and launched without waiting for approval"

## This Cycle (2026-03-14T17:14Z)

### Priority 1: Bootstrap Worker Infrastructure (devteam-orch-worker)
**Owner:** Team 7
**Time estimate:** 45 minutes
**Dependencies:** None (can run in parallel with Team 5 softspot-upgrade)

**Steps:**
1. Copy Team 5 worker script pattern to Team 7:
   - `scripts/bridge/team_worker.sh --team softspot-7`
2. Configure `config.env` for Team 7:
   - Set `ACCP_AGENT_ID` from `agents_list` output
   - Set `MAX_FILES_CHANGED_DEV=8`, `MAX_LINES_CHANGED_DEV=400`
3. Wire `sessions_spawn` call with `runtime="acp"` and `thread=true`
4. Add status.json lifecycle tracking (QUEUED→ACTIVE→DONE)
5. Test with dummy task

**Verification:**
- `cat /home/claw/clawd/bridge/queue/inbox/task_*.json` → create test task
- Run worker manually: `bash /home/claw/clawd/scripts/bridge/team_worker.sh --team softspot-7`
- Verify outbox/result.json created with status=ok

### Priority 2: Implement Bounded Dev Cycle (devteam-scheduler)
**Owner:** Team 7
**Time estimate:** 60 minutes
**Dependencies:** Worker bootstrap complete

**Steps:**
1. Create scheduler script: `scripts/bridge/devcycle_scheduler.sh`
2. Implement gate checks:
   - Count files changed in last cycle (git diff --name-only)
   - Count lines changed (git diff --numstat)
   - Check MAX_FIX_ATTEMPTS counter in task.json
3. Add auto-pause logic:
   - If gate exceeded, write WARN to relay, pause task
   - Notify operator via watchdog-relay.md
4. Test with synthetic high-change task

**Verification:**
- Create test task that changes 50 files
- Verify scheduler pauses at first gate violation
- Verify WARN posted to relay file

### Priority 3: Integrate Self-Eval Harness
**Owner:** Team 7
**Time estimate:** 15 minutes
**Dependencies:** Worker bootstrap complete

**Steps:**
1. Copy self-eval logic from `/home/claw/clawd/projects/devteam-self-eval/`
2. Call `self_eval.sh` in worker post-dev-phase hook
3. Store scores in result.json
4. Flag for manual review if scores < 7

**Verification:**
- Run worker on existing task
- Verify self-eval scores in outbox/result.json
- Verify LEARNINGS.md updated

## Rollback Plan
- If worker fails: revert to Team 5 worker pattern, keep configs
- If scheduler blocks legitimate work: add `--force-unbounded` flag for operator override
- If self-eval scores false-positive: skip score, log issue, continue

## Next Cycle Checklist
- [ ] Worker tested with real task from MASTER_BACKLOG
- [ ] Scheduler gates verified with stress test
- [ ] Self-eval integrated and scoring correctly
- [ ] Team 7 added to bridge workers startup list
- [ ] Documentation updated in TEAM_ROADMAP.md
