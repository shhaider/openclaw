# DevTeam Self-Upgrade (Team 7)

**Status:** PLANNED (2026-03-14T17:14Z)
**Owner:** Team 7 (softspot-7)
**Mission:** Bootstrap Team 7 worker infrastructure, bounded dev cycle enforcement, and self-evaluation integration for Codex-native autonomous development.

## Deliverables

### 1. Worker Bootstrap (devteam-orch-worker)
- Codex worker script with `sessions_spawn` runtime="acp"
- Bounded dev cycle gates: MAX_FILES_CHANGED_DEV=8, MAX_LINES_CHANGED_DEV=400
- Status.json lifecycle tracking

### 2. Bounded Dev Cycle Scheduler (devteam-scheduler)
- Dev → test → bounded fix (MAX_FIX_ATTEMPTS=2)
- Auto-pause on gate violations
- WARN posting to watchdog-relay.md

### 3. Self-Eval Integration
- Harness from `devteam-self-eval/` integrated into worker flow
- Scores stored in result.json
- Manual review flagging

## Files

- [TASKSPEC.md](/home/claw/clawd/bridge/teams/softspot-7/TASKSPEC.md) — Full specification
- [PLAN.md](/home/claw/clawd/bridge/teams/softspot-7/PLAN.md) — Implementation plan
- [TEAM_ROADMAP.md](/home/claw/clawd/bridge/teams/softspot-7/TEAM_ROADMAP.md) — Roadmap reference

## Pre-completed Work (from other projects)

These deliverables exist and will be integrated:
- `projects/devteam-mem0-workers/` — mem0/Redis memory for workers (DONE)
- `projects/devteam-playwright-codex/` — Playwright + visual regression (DONE)
- `projects/devteam-worker-kg/` — Worker knowledge graph (DONE)
- `projects/devteam-self-eval/` — Self-evaluation harness (DONE)

Team 7's job is to bootstrap the orchestration layer that consumes these pieces.

## Next Actions

1. Dispatch worker bootstrap task to Team 7 inbox
2. Run worker smoke test
3. Verify bounded dev cycle gates
4. Integrate self-eval into worker flow
5. Commit to Team 7 worktree
