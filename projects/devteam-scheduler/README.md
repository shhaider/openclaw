# Devteam Scheduler

Bounded development cycle scheduler for Codex autonomous development.

## Overview

Enforces change limits during development cycles to prevent runaway edits and maintain code quality:

- **Soft gates**: Warnings when approaching limits
- **Hard gates**: Auto-pause when exceeding 2x soft limits
- **Fix attempts**: Track repair cycles (max 2)

## Configuration

Edit `/home/claw/clawd/scripts/devteam/config.sh`:

```bash
MAX_FILES_CHANGED_DEV=8      # Soft gate for files
MAX_LINES_CHANGED_DEV=400    # Soft gate for lines
MAX_FILES_CHANGED_TOTAL=16   # Hard gate (2x soft)
MAX_LINES_CHANGED_TOTAL=800  # Hard gate (2x soft)
MAX_FIX_ATTEMPTS=2           # Max repair attempts before manual review
```

## Usage

```bash
# Start a new dev cycle
./scripts/devteam/scheduler.sh <task_id> start

# Check current changes against gates
./scripts/devteam/scheduler.sh <task_id> check

# Finish a completed cycle
./scripts/devteam/scheduler.sh <task_id> finish

# View current state
./scripts/devteam/scheduler.sh <task_id> status
```

## Output

- **State file**: `/home/claw/clawd/bridge/state/scheduler_<task_id>.json`
- **Cycle log**: `/home/claw/clawd/bridge/outbox/devteam/cycle_<task_id>.log`
- **Status endpoint**: `/home/claw/clawd/bridge/state/devteam_scheduler_status.json`

## Exit Codes

- `0`: Success
- `1`: Error (invalid state, cannot finish paused cycle)
- `2`: Hard gate breached (cycle paused)

## Tests

```bash
./scripts/devteam/verification/test_scheduler.sh
```

## Integration

The orchestrator calls `check` before dispatching tasks and after merges to ensure bounded cycles are respected.
