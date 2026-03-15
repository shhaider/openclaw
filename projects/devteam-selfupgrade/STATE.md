# DevTeam Self-Upgrade — State

**Last updated:** 2026-03-14T17:14Z
**Status:** PLANNED → READY TO DISPATCH

## Current State

### Completed
- ✅ TASKSPEC.md written (full specification)
- ✅ PLAN.md written (implementation plan)
- ✅ CHARTER.md written (project summary)
- ✅ INDEX.md updated (no orphan rule)
- ✅ MASTER_BACKLOG.md updated (Team 7 QUEUED tasks added)

### In Progress
- ⏳ Worker bootstrap (devteam-orch-worker)
- ⏳ Bounded dev cycle scheduler (devteam-scheduler)
- ⏳ Self-eval integration

### Blocked
- None (Team 7 is idle, no dependencies)

## Queue State

**Team 7 inbox:** EMPTY
**Team 7 status:** IDLE

## Next Actions

1. **Dispatch worker bootstrap** to Team 7 inbox
   - Task: `devteam-orch-worker`
   - Time estimate: 45 minutes
   - Blocker: None

2. **Run worker smoke test**
   - Create test task in inbox
   - Execute worker manually
   - Verify outbox/result.json

3. **Implement scheduler gates**
   - Write `scripts/bridge/devcycle_scheduler.sh`
   - Test with stress task (50 files)
   - Verify WARN posting

4. **Integrate self-eval**
   - Add post-dev-phase hook
   - Verify scores in result.json
   - Update LEARNINGS.md

## Metrics

- **Cycle time estimate:** 2 hours total
- **Risk level:** MEDIUM (staging-only, isolated sessions)
- **Dependencies:** None (can parallelize with Team 5)

## Decisions

- Team 7 will use `runtime="acp"` with Codex agent (not OpenClaw native)
- Bounded dev cycle gates: MAX_FILES_CHANGED_DEV=8, MAX_LINES_CHANGED_DEV=400, MAX_FIX_ATTEMPTS=2
- All Team 7 work stays in staging worktree, never prod

## Notes

- Team 7 is a "devselfupgrade" lane — it builds the infrastructure that enables Codex-native autonomous development
- Existing deliverables (mem0, playwright, worker-kg, self-eval) will be consumed, not re-implemented
- Team 7 can run in parallel with Team 5 softspot-upgrade
