# Team 7 — Dev Team Self-Upgrade

**Mission:** Bootstrap Codex worker orchestration with bounded dev cycle enforcement and self-evaluation.

**Status:** PLANNED (2026-03-14T17:14Z) — Ready to dispatch

## What We're Building

Team 7 is the "devselfupgrade" lane — it builds the infrastructure that enables Codex-native autonomous development with:
- Memory (mem0 + Redis)
- Bug discovery (4 lanes)
- Bounded loops (MAX_FILES_CHANGED_DEV=8, MAX_LINES_CHANGED_DEV=400, MAX_FIX_ATTEMPTS=2)
- Self-evaluation harness

## Team 7 Deliverables

1. **Worker Bootstrap** (devteam-orch-worker)
   - Codex worker script with `sessions_spawn` runtime="acp"
   - Status.json lifecycle tracking
   - Test with dummy task

2. **Bounded Dev Cycle Scheduler** (devteam-scheduler)
   - Dev → test → bounded fix gates
   - Auto-pause on gate violations
   - WARN posting to watchdog-relay.md

3. **Self-Eval Integration** (devteam-self-eval-integration)
   - Harness from `devteam-self-eval/` integrated
   - Scores stored in result.json
   - Manual review flagging

## Files

- `TASKSPEC.md` — Full specification
- `PLAN.md` — Implementation plan
- `STATE.md` — Current state
- `README.md` — This file
- `config.env` — Worker configuration

## How to Dispatch

```bash
# Add task to inbox
scripts/bridge/queue_manager.sh add --team softspot-7 --slug devteam-orch-worker --command "bash /home/claw/clawd/scripts/bridge/team_worker.sh --team softspot-7"

# Run worker manually (for testing)
bash /home/claw/clawd/scripts/bridge/team_worker.sh --team softspot-7
```

## Integration Points

- **Parallel with Team 5:** No dependencies, can run simultaneously
- **Consumes existing deliverables:**
  - `projects/devteam-mem0-workers/` — mem0/Redis memory
  - `projects/devteam-playwright-codex/` — Playwright testing
  - `projects/devteam-worker-kg/` — Knowledge graph
  - `projects/devteam-self-eval/` — Self-eval harness
- **Posts to watchdog-relay.md:** WARN/FAIL findings
- **Updates control_state.json:** Final state via cron-finish

## References

- [Master Backlog](/home/claw/clawd/bridge/MASTER_BACKLOG.md) — Team 7 tasks
- [Phase 0 Autonomy Setup](/home/claw/clawd/projects/phase-0-autonomous-setup.md) — Bounded dev cycle spec
- [Bug Discovery Engine](/home/claw/clawd/projects/bug-discovery-engine.md) — 4 discovery lanes
- [SoftSpot Architecture](/home/claw/clawd/projects/autonomous-dev-architecture.md) — Full architecture

## Notes

- Team 7 is staging-only: never modifies production OpenClaw code without review
- All workers run in isolated sessions with limited context
- No direct Telegram delivery: findings go to watchdog-relay.md and control_state.json
