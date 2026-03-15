# Phase 0 Spec: SoftSpot Autonomous Development Setup

## Overview

Phase 0 establishes the foundation for autonomous development of SoftSpot (formerly clawcodex). This phase creates the staging environment, memory system, task protocol, and initial harness infrastructure.

## Mission

Build a Codex-native autonomous harness for SoftSpot that:
1. Preserves the live app
2. Works from a staging/dev clone or worktree
3. Has persistent project memory
4. Has a human-editable task inbox/active/outbox flow
5. Runs bounded dev → mandatory test → bounded fix cycles
6. Runs a bug discovery lane after tests
7. Monitors server health
8. Can be triggered manually, from tmux, and from cron
9. Is easy to pause/disable
10. Writes reports and learnings after every cycle

## Hard Rules

1. **Never operate directly on production data or production service paths**
2. **If current directory is live repo, create staging clone before autonomous changes**
3. **Keep staging DB, artifacts, logs, memory, and temp files separate from production**
4. **Use git. If staging clone has local user changes, preserve them**
5. **Prefer conservative defaults**
6. **Use locking so only one autonomous cycle runs at a time**
7. **Do not enable unattended cron until one manual smoke cycle passes**
8. **If existing task/memory/agent harness exists, integrate instead of duplicate**
9. **If Codex supports skills, MCP, or native multi-agent, use only if they reduce complexity**
10. **If Codex supports repo-local config or AGENTS mechanism, use canonical format**
11. **Work incrementally but continue through all stages unless blocked**
12. **At end, leave system ready to run**

## Phase 0 Success Criteria

By end of Phase 0, deliver:
- [x] A staging workspace (separate from production)
- [x] Repo-level AGENTS instructions
- [x] Persistent memory files (project_memory/)
- [x] Task inbox/active/outbox flow (project_tasks/)
- [ ] Autonomous harness scripts (Phase 1)
- [ ] Bug discovery scripts (Phase 1)
- [ ] Health-monitoring scripts (Phase 1)
- [ ] Cron entries or timer units prepared (Phase 1)
- [ ] Runbook with start/stop/inspect/course-correct instructions (Phase 1)
- [ ] Final summary with exact files changed and exact commands to use

## Implementation Stages

### Stage 0: Discovery and Safe Workspace

**Goal:** Understand environment and create safe staging isolation.

**Tasks:**

1. **Inspect current environment**
   - Identify repo path(s)
   - Check current branch
   - Review git status
   - Note any existing AGENTS.md
   - Find current test commands (in package.json)
   - Identify running clawcodex-related services
   - List existing cron entries
   - Check mounted disks / attached volumes
   - Get free disk / inode / memory / CPU summary
   - Identify likely production data paths for DB, artifacts, logs

2. **Decide workspace safety**
   - If current directory is safe: proceed
   - If not safe: create staging clone/worktree in safe path
   - Preferred: if attached writable data disk exists, place staging there
   - Otherwise: use clear sibling path like `~/workers/softspot-staging`

3. **Preserve strict separation**
   - DB files: separate from production
   - Artifact outputs: separate from production
   - Logs: separate from production
   - Project memory/tasks: separate from production

4. **Write findings**
   - Create `docs/agent/environment.md` with full environment report

**Deliverables for Stage 0:**
- Environment report in `docs/agent/environment.md`
- Staging workspace created (if needed)
- Data separation strategy documented
- Safety constraints defined

### Stage 1: Persistent Instructions, Memory, and Tasks

**Goal:** Create the memory and task infrastructure that enables persistent autonomous operation.

**Tasks:**

1. **Create/update AGENTS.md** at repo root
   - Rules for future Codex runs:
     - Always read `project_tasks/active.md` first
     - Then read recent `project_memory` summaries and latest logs
     - Work only in staging clone and staging data paths
     - Respect bounded dev/test/fix budgets
     - Always update tasks, memory, and cycle report before exiting
     - Prefer tests and invariants over broad rewrites
     - Pause feature work when high-severity invariant failure discovered
     - Never touch production paths
     - Use OpenAI developer docs MCP server for OpenAI/Codex/MCP questions (if available)

2. **Create project_memory/ structure**
   - `INDEX.md` - Index of all memory entries
   - `architecture.md` - Architectural decisions and patterns
   - `decisions.md` - Decision logs with rationale
   - `lessons.md` - Learned patterns and best practices (append-only)
   - `bugs.md` - Discovered bugs with repro steps
   - `experiments.md` - Experiment results and findings
   - `system_map.md` - System architecture overview
   - `summaries/latest.md` - Periodic summary of recent entries (auto-generated)

3. **Create project_tasks/ structure**
   - `active.md` - Current work in progress
   - `backlog.md` - Deferred tasks and future work
   - `blocked.md` - Tasks blocked by issues
   - `inbox/` - Human-added task or course-correction files
   - `outbox/` - Cycle reports written after each run
   - `archive/` - Completed tasks
   - `templates/`
     - `course_correction.md`
     - `task.md`
     - `bug.md`

4. **Define behavior requirements**
   - `project_memory` files are append-only by default
   - Periodic summary refreshes (every ~50 entries)
   - Inbox items are human-added
   - Each cycle ingests inbox items, updates active.md, archives processed inbox files
   - Outbox gets cycle report after every run

**Deliverables for Stage 1:**
- `AGENTS.md` created/updated
- `project_memory/` structure with all files
- `project_tasks/` structure with all directories
- Behavior requirements documented in README or comments

### Stage 2: Harness Config and Scripts

**Goal:** Create the bounded development cycle infrastructure.

**Tasks:**

1. **Create harness/config structure**
   - `harness/config.env` - Configuration variables
   - `harness/logs/` - Cycle logs
   - `harness/locks/` - Lock files for concurrency control
   - `harness/state/` - Runtime state (current task, status, etc.)
   - `harness/prompts/`
     - `cycle_system.txt` - System prompt for cycle
     - `cycle_user_template.txt` - User prompt template
     - `fix_template.txt` - Fix attempt prompt template
     - `discovery_template.txt` - Discovery prompt template

2. **Create scripts/agent/ directory**
   - `bootstrap_env.sh` - Setup environment variables
   - `apply_inbox.sh` - Ingest inbox items into active.md
   - `plan_cycle.sh` - Plan next cycle (no changes)
   - `run_cycle.sh` - Run full bounded cycle
   - `run_tests.sh` - Run mandatory tests
   - `run_discovery.sh` - Run bug discovery
   - `write_report.sh` - Write cycle report
   - `status_agent.sh` - Show current agent status
   - `stop_agent.sh` - Gracefully stop agent
   - `start_tmux_worker.sh` - Start tmux session for worker

3. **Define config defaults in harness/config.env**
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

4. **Implement run_cycle.sh logic**
   - Acquire lock with flock
   - Load config
   - Ingest inbox via apply_inbox.sh
   - Read active task + recent memory summary + latest health summary
   - Build bounded Codex prompt for one cycle
   - Invoke Codex in lowest-friction mode allowed (staging clone only)
   - Enforce dev-change budget
   - Once dev budget hit, run mandatory tests immediately
   - If tests fail, run bounded fix loop up to MAX_FIX_ATTEMPTS
   - Run bug discovery if enabled
   - Write cycle report to project_tasks/outbox and harness/logs
   - Append learnings/bugs/decisions as needed
   - Release lock

5. **Auto-detect project test commands**
   - Read package.json for test scripts
   - Do not hardcode test commands
   - Support multiple test frameworks if present

**Deliverables for Stage 2:**
- `harness/` structure with config and prompts
- `scripts/agent/` with all scripts
- `harness/config.env` with defaults
- `run_cycle.sh` implemented with full logic
- Test command auto-detection

### Stage 3: Bug Discovery Engine

**Goal:** Create the adversarial testing infrastructure.

**Tasks:**

1. **Create audit_cases/ structure**
   - `reasoning_checker_adversarial/`
   - `meaning_preservation_regression/`
   - `workflow_invariant_audit/`
   - `db_artifact_source_reconciliation/`

2. **Implement detection scripts**
   - Create at least one concrete working check per lane
   - Scripts can be under `scripts/agent/` or `tests/`
   - Adapt to repo's real architecture (not blindly assumed names)

3. **Define four discovery lanes** (see Bug Discovery Engine spec)
   - reasoning_checker_adversarial
   - meaning_preservation_regression
   - workflow_invariant_audit
   - db_artifact_source_reconciliation

4. **Implement failure-to-task pipeline**
   - When discovery finds failure:
     - Create minimal repro if practical
     - Append structured entry to `project_memory/bugs.md`
     - Create task file in `project_tasks/inbox/` or update active.md
     - Mark severity (low/medium/high/critical)
     - If severity is high: pause feature work, switch to stabilization mode

**Deliverables for Stage 3:**
- `audit_cases/` fixtures for each lane
- Detection scripts implemented
- Invariant definitions documented
- Failure-to-task pipeline working
- Sample failures recorded

### Stage 4: Health Monitoring

**Goal:** Create lightweight independent monitoring.

**Tasks:**

1. **Create scripts/ops/ directory**
   - `health_check.sh` - Full system health summary
   - `check_cpu.sh` - CPU usage and load average
   - `check_memory.sh` - RAM usage
   - `check_disk.sh` - Disk usage
   - `check_inodes.sh` - Inode usage
   - `check_mounts.sh` - Mount availability
   - `check_services.sh` - Service health
   - `check_cron.sh` - Cron job health

2. **Define health requirements**
   - Summarize CPU, RAM, disk, inode, load average
   - Check mount availability
   - Check relevant service health
   - Write latest status to `harness/state/health_latest.md` or JSON
   - If thresholds exceeded, future agent cycles log problem and reduce/skip heavy work
   - If attached storage exists, route new staging logs/memory/artifacts there only if obviously safe
   - Do not migrate production data

3. **Create cron entries**
   - Health check every 5 minutes
   - Separate from dev harness
   - Easy to disable

**Deliverables for Stage 4:**
- `scripts/ops/` with all monitoring scripts
- `harness/state/health_latest.md` or JSON output
- Cron entries or timer units prepared
- Proposed storage moves with risks documented

### Stage 5: Controlled Activation

**Goal:** Wire everything together and enable manual operation.

**Tasks:**

1. **Wire into manual-run workflow**
   - Do not enable unattended recurring runs yet
   - Verify:
     - Harness commands work
     - Mandatory tests run correctly
     - Bug discovery writes findings correctly
     - Memory/task updates are correct

2. **Create operator runbook**
   - How to start one bounded cycle
   - How to run test-only mode
   - How to run discovery-only mode
   - How to inspect memory/tasks
   - How to review proposed changes before merge
   - How to halt the harness

3. **Recommend cadence**
   - Manual cycles first
   - Then scheduled cycles (bounded, logged, easy to disable)
   - Only after smoke test passes

4. **Create final summary**
   - Exact files changed
   - Exact commands to use
   - Next steps for production deployment

**Deliverables for Stage 5:**
- Operator runbook created
- Activation recommendation
- Remaining blockers identified
- Final summary with exact files and commands

## Files Created in Phase 0

```
softspot/
├── AGENTS.md                          # Codex worker instructions
├── project_memory/                    # Persistent memory
│   ├── INDEX.md
│   ├── architecture.md
│   ├── decisions.md
│   ├── lessons.md
│   ├── bugs.md
│   ├── experiments.md
│   ├── system_map.md
│   └── summaries/
│       └── latest.md
├── project_tasks/                     # Task system
│   ├── active.md
│   ├── backlog.md
│   ├── blocked.md
│   ├── inbox/
│   ├── outbox/
│   ├── archive/
│   └── templates/
├── harness/                           # Dev harness
│   ├── config.env
│   ├── logs/
│   ├── locks/
│   ├── state/
│   └── prompts/
├── scripts/
│   ├── agent/
│   │   ├── bootstrap_env.sh
│   │   ├── apply_inbox.sh
│   │   ├── plan_cycle.sh
│   │   ├── run_cycle.sh
│   │   ├── run_tests.sh
│   │   ├── run_discovery.sh
│   │   ├── write_report.sh
│   │   ├── status_agent.sh
│   │   ├── stop_agent.sh
│   │   └── start_tmux_worker.sh
│   └── ops/
│       ├── health_check.sh
│       ├── check_cpu.sh
│       ├── check_memory.sh
│       ├── check_disk.sh
│       ├── check_inodes.sh
│       ├── check_mounts.sh
│       ├── check_services.sh
│       └── check_cron.sh
├── audit_cases/                       # Bug discovery fixtures
│   ├── reasoning_checker_adversarial/
│   ├── meaning_preservation_regression/
│   ├── workflow_invariant_audit/
│   └── db_artifact_source_reconciliation/
└── docs/
    └── agent/
        ├── environment.md
        └── runbook.md
```

## Commands to Use

### Start a Cycle
```bash
cd ~/workers/softspot-staging
./scripts/agent/run_cycle.sh
```

### Test-Only Mode
```bash
./scripts/agent/run_tests.sh
```

### Discovery-Only Mode
```bash
./scripts/agent/run_discovery.sh
```

### Inspect State
```bash
cat project_tasks/active.md
cat project_memory/summaries/latest.md
cat harness/state/health_latest.md
tail -f harness/logs/cycle.log
```

### Halt the Agent
```bash
touch harness/state/stop_requested
# Or kill tmux session
tmux kill-session -t softspot-worker
```

### Course Correction
Add file to `project_tasks/inbox/`:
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

## Next Steps After Phase 0

1. **Run manual smoke test** - Verify harness works end-to-end
2. **Review all outputs** - Ensure memory/tasks updated correctly
3. **Enable cron conservatively** - Start with long intervals (e.g., 60 minutes)
4. **Monitor for 24 hours** - Ensure no runaway loops or resource issues
5. **Adjust budgets** - Tune MAX_FILES_CHANGED and MAX_LINES_CHANGED based on observed behavior
6. **Add more discovery fixtures** - Expand adversarial test coverage
7. **Create skills** - Convert repeatable procedures to Codex skills
8. **Configure MCP** - Add MCP servers if they reduce complexity
9. **Enable multi-agent** - If Codex multi-agent reduces complexity

## Safety Notes

- **Never operate on production data**
- **Always use staging clone for autonomous work**
- **Always prefer tests and invariants over broad rewrites**
- **For every confirmed bug fix, add regression test if practical**
- **If bug discovery finds high-severity failure, pause feature work**
- **Do not let dev harness broadly reconfigure host**
- **Use attached storage for staging logs/artifacts when safe**

## Notes

- This spec is Phase 0 only (setup and scaffolding).
- Future phases will implement actual autonomous cycles and continuous operation.
- Update as you learn from real usage.
- Keep documentation current with implementation.
