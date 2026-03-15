# TASKSPEC: DevTeam Scheduler — Bounded Dev Cycle Orchestrator

**Risk Class:** MEDIUM  
**Complexity:** L3  
**Branch:** devteam-scheduler  
**Worktree:** /home/claw/clawd  

## Objective
Implement bounded development cycle scheduler with configurable gates to enforce:
- `MAX_FILES_CHANGED_DEV=8` per dev phase
- `MAX_LINES_CHANGED_DEV=400` per dev phase
- Mandatory test execution between dev and fix phases
- `MAX_FIX_ATTEMPTS=2` before escalation

## Deliverables

### 1. Scheduler Component
- Read task state from `bridge/queue/inbox/<task_id>/`
- Parse task constraints (file limits, line limits, priority)
- Dispatch to available Codex workers with bounded context
- Track files changed and lines changed per phase

### 2. Gate Enforcement
- **Pre-dev gate**: validate task scope against MAX_FILES/MAX_LINES
- **Post-dev gate**: count files changed, reject if exceeds limit → force refactor
- **Test gate**: run test suite before allowing fix phase
- **Fix gate**: limit repair attempts to MAX_FIX_ATTEMPTS=2

### 3. State Management
- Update `state/TASK_STATUS.json` with phases: QUEUED→ACTIVE→TEST→FIX→DONE/EXPIRED
- Log gate decisions to `logs/scheduler.log`
- Emit cycle reports to `outbox/cycle-<timestamp>.json`

### 4. Worker Coordination
- Assign tasks to Codex workers via `bridge/teams/softspot-7/inbox/<task_id>`
- Monitor worker progress via state files
- Reassign stuck tasks after timeout

## Constraints
- Never exceed MAX_FILES_CHANGED_DEV or MAX_LINES_CHANGED_DEV without explicit operator override
- Tests must pass before transition to FIX phase
- Fix phase limited to MAX_FIX_ATTEMPTS; beyond that → escalate to TASKSPEC revision
- All changes staged in sandbox `/home/claw/clawd/.sandbox/devteam-scheduler/`

## Verification
- Scheduler runs without exceeding file/line limits on test task
- Test gate blocks transition when tests fail
- Fix phase respects MAX_FIX_ATTEMPTS limit
- Cycle report generated with accurate metrics

## References
- `/home/claw/clawd/projects/devteam-selfupgrade/` — existing worker infrastructure
- `/home/claw/clawd/scripts/smoke/` — test harness patterns
- `autonomous-dev-architecture.md` — bounded dev cycle spec
