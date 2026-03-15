# SoftSpot Autonomous Development Architecture

## Overview

SoftSpot is a fully autonomous multi-agent writing and development system. This document specifies the autonomous development architecture, bug discovery framework, and bounded development cycles for the SoftSpot codebase.

## Core Principles

1. **Autonomous Operation**: System runs without human intervention while maintaining strict safety boundaries
2. **Bounded Cycles**: Development work is limited and followed by mandatory testing
3. **Persistent Memory**: All learnings, bugs, and decisions are stored in structured files
4. **Bug Discovery**: Continuous adversarial testing feeds failures back into development
5. **Separation of Concerns**: Dev loop, health monitoring, and production are isolated

## Architecture Pattern

```
┌─────────────────────────────────────────────────────────────┐
│                    CONTROL PLANE (Mac)                       │
│  - Chat/model for strategy and review                       │
│  - Course corrections via task/inbox                        │
│  - Lightweight oversight                                    │
└─────────────────────────────────────────────────────────────┘
                            │
                            │ Shared protocol
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                  EXECUTION PLANE (Server)                    │
│  - Autonomous dev loop in staging clone                     │
│  - Bounded cycles with mandatory tests                      │
│  - Bug discovery engine                                     │
│  - Health monitoring (separate cron)                        │
└─────────────────────────────────────────────────────────────┘
```

## Shared Protocol Files

### `project_tasks/inbox/`
Human-added task or course-correction files that trigger development cycles.

### `project_tasks/active.md`
Current work in progress. Updated by each cycle.

### `project_tasks/backlog.md`
Deferred tasks and future work.

### `project_tasks/blocked.md`
Tasks that cannot proceed due to blockers.

### `project_tasks/outbox/`
Cycle reports written after each autonomous run.

### `project_memory/`
Append-only learning repository:
- `INDEX.md` - Index of all memory entries
- `architecture.md` - Architectural decisions
- `decisions.md` - Decision logs with rationale
- `lessons.md` - Learned patterns and best practices
- `bugs.md` - Discovered bugs with repro steps
- `experiments.md` - Experiment results and findings
- `system_map.md` - System architecture overview
- `summaries/latest.md` - Periodic summary of recent entries

## Bounded Dev Cycle Config

### Default Values

```bash
MAX_FILES_CHANGED_DEV=8
MAX_LINES_CHANGED_DEV=400
MAX_FILES_CHANGED_TOTAL=24
MAX_LINES_CHANGED_TOTAL=1200
MAX_FIX_ATTEMPTS=2
CYCLE_TIMEOUT_MIN=35
DISCOVERY_ENABLED=1
HEALTH_GATING_ENABLED=1
REPORT_ONLY_DEFAULT=0
CRON_CYCLE_MINUTES=30
HEALTH_CHECK_MINUTES=5
```

### Cycle Flow

1. **Load context**: Read active.md + recent memory summaries + health status
2. **Dev phase**: Perform bounded development work (up to dev limit)
3. **Mandatory tests**: Run unit + integration + discovery tests
4. **Fix phase**: If tests fail, attempt bounded fixes (up to MAX_FIX_ATTEMPTS)
5. **Report**: Write cycle report to outbox, update memory and tasks
6. **Stop**: Exit (do not auto-loop unattended until verified)

## Bug Discovery Engine

### Discovery Lanes

#### 1. reasoning_checker_adversarial
Stress the highest-risk reasoning/logic validation paths.

**Tests:**
- Section titles that almost match wrong section card
- Missing or duplicated [V##] source IDs
- Source ledgers with partial or malformed entries
- Transcript snippets that contradict source summaries
- Reasoning checker false positives/negatives
- Bad grounding (critique from model priors not provided sources)
- Checker misses severe contradictions
- Checker hallucinates source issues not present in context

**Invariant:**
- Every draft section maps to exactly one intended card
- Every cited V-id resolves to a real source ledger entry
- Reasoning checker only critiques claims grounded in provided context

#### 2. meaning_preservation_regression

**Tests:**
- Numbers preserved across rewrites
- Dates preserved across rewrites
- Names preserved across rewrites
- Institutions preserved across rewrites
- Factual claims unchanged
- No new claims introduced
- No claims removed
- Citation integrity preserved
- Word counts within ±10%
- Persona tone system does not alter meaning

**Invariant:**
- Rewriters must preserve all factual content
- Numbers, dates, names, institutions must be exact
- No transformation should change meaning

#### 3. workflow_invariant_audit

**Tests:**
- Stage should loop but exits early
- Stage should terminate but keeps retrying
- Approval gate bypass attempts
- Required artifact missing but downstream proceeds
- Illegal state transitions
- Stuck stages without progress
- Retry storms (same state repeated N times)
- Pagination breaking on page 2
- Worker exits after one item

**Invariant:**
- Every queued task eventually completes/fails/cancels
- No item stays "processing" beyond threshold
- All legal transitions work
- All illegal transitions fail
- Terminal states really terminate

#### 4. db_artifact_source_reconciliation

**Tests:**
- "DB says it exists but file doesn't"
- "File exists but DB doesn't know"
- Source ledger entries referenced but missing
- Deploy items referencing non-existent sources
- Section cards lacking ledger linkage
- Orphan runs and approvals
- Incomplete publish/package records
- Tenant-scope drift
- Backup/restore correctness

**Invariant:**
- DB row count matches index count
- Files referenced in DB exist on disk
- Memory metadata has retrievable content
- Output docs link to existing source artifacts

### Failure Protocol

When a failure is found:
1. Create minimal repro if practical
2. Append structured entry to `project_memory/bugs.md`
3. Create task file in `project_tasks/inbox/` or update active.md
4. Mark severity (low/medium/high/critical)
5. If high severity: pause feature work, switch to stabilization mode

## Health Monitoring (Separate Cron)

### Scripts

- `scripts/ops/health_check.sh` - Full system health summary
- `scripts/ops/check_cpu.sh` - CPU usage and load average
- `scripts/ops/check_memory.sh` - RAM usage
- `scripts/ops/check_disk.sh` - Disk usage
- `scripts/ops/check_inodes.sh` - Inode usage
- `scripts/ops/check_mounts.sh` - Mount availability
- `scripts/ops/check_services.sh` - Service health
- `scripts/ops/check_cron.sh` - Cron job health

### Output

- Status written to `harness/state/health_latest.md` or JSON
- Alerts if thresholds exceeded
- Attached storage routing (do not migrate prod data)

### Independent from Dev Loop

Health monitoring is NOT part of the dev harness. It's a separate cron that:
- Monitors system resources
- Logs issues
- Does NOT reconfigure host automatically
- Does NOT depend on dev agent being healthy

## Safety Gates

### Gate A: Workspace Separation
- [ ] Staging workspace is separate from production
- [ ] DB, artifacts, logs, memory are isolated
- [ ] Attached storage routing plan defined

### Gate B: Codex in Staging
- [ ] Codex works only in staging clone
- [ ] Production paths are off-limits
- [ ] Git is used for all changes

### Gate C: Manual Smoke Test
- [ ] One manual cycle completes successfully
- [ ] Tests run at gate
- [ ] Bug discovery writes findings
- [ ] Memory/tasks updated correctly

### Gate D: Discovery Integration
- [ ] Discovery creates tasks/memory entries
- [ ] High-severity findings pause feature work
- [ ] Minimal repros saved

### Gate E: Runbook Complete
- [ ] How to start cycle
- [ ] How to stop cycle
- [ ] How to course-correct
- [ ] How to inspect state
- [ ] System is easy to stop

## Course Correction Protocol

Short, specific directives for autonomous agent:

- "Focus on reasoning_checker false positives"
- "Lower dev budget to 6 files / 250 lines"
- "No host-level changes this cycle"
- "Run discovery-only after tests"
- "Pause feature work until stabilization"
- "Prioritize bug fixes over feature work"

## Implementation Stages

### Stage 0: Discovery and Safe Workspace
- Inspect environment (repo, services, cron, storage)
- Create staging clone if needed
- Define data separation strategy
- Write `docs/agent/environment.md`

### Stage 1: Persistent Instructions, Memory, and Tasks
- Create/update `AGENTS.md` with worker instructions
- Create `project_memory/` structure
- Create `project_tasks/` structure
- Define inbox/outbox protocol

### Stage 2: Harness Config and Scripts
- Create `harness/config.env`
- Create `scripts/agent/` scripts:
  - `bootstrap_env.sh`
  - `apply_inbox.sh`
  - `plan_cycle.sh`
  - `run_cycle.sh`
  - `run_tests.sh`
  - `run_discovery.sh`
  - `write_report.sh`
  - `status_agent.sh`
  - `stop_agent.sh`
- Implement lock file to prevent concurrent runs

### Stage 3: Bug Discovery Engine
- Create `audit_cases/` fixtures for each lane
- Implement detection scripts
- Create failure-to-task pipeline
- Add severity gating

### Stage 4: Health Monitoring
- Create health check scripts
- Set up cron entries
- Create status output format
- Do not give dev harness host reconfiguration power

### Stage 5: Controlled Activation
- Wire into manual-run workflow
- Verify all components work
- Create operator runbook
- Recommend cadence for scheduled cycles
- Enable cron conservatively after verification

## Operator Runbook

### Starting a Cycle

```bash
cd ~/workers/clawcodex-staging
./scripts/agent/run_cycle.sh --max-files 8 --max-lines 400
```

### Test-Only Mode

```bash
./scripts/agent/run_tests.sh
```

### Discovery-Only Mode

```bash
./scripts/agent/run_discovery.sh
```

### Inspecting State

```bash
cat project_tasks/active.md
cat project_memory/summaries/latest.md
cat harness/state/health_latest.md
tail -f harness/logs/cycle.log
```

### Halting the Agent

```bash
touch harness/state/stop_requested
# Or kill the tmux session
tmux kill-session -t clawcodex-worker
```

### Course Correction

Add a file to `project_tasks/inbox/`:

```
TASK_ID: 2026-03-14-01
MODE: bounded-cycle
PRIORITY: high
GOAL: reduce reasoning-checker false positives
CONSTRAINTS:
- no host-level changes
- max 6 files / 300 lines before test gate
- run discovery suite after tests
SUCCESS:
- add at least one regression test
- update bugs.md and lessons.md
```

## Notes

- This is a living document. Update as you learn.
- Never operate on production data.
- Always prefer tests and invariants over broad rewrites.
- For every confirmed bug fix, add or update a regression test if practical.
- If the bug discovery engine finds a new high-severity invariant failure, pause broad feature work and switch to stabilization/triage mode.
