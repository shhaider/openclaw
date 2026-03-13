# Cowork Codex Bridge

This bridge exposes the local Codex CLI as a queue-backed, non-interactive interface that Claude Cowork can drive over SSH with plain shell commands.

## Backend

- Selected backend: `codex exec`
- App Server detection is recorded in health output, but the bridge defaults to `codex exec` for the current install because it provides the most stable schema-driven, one-shot contract for SSH automation.
- All bridge activity stays local to `/home/claw/clawd` and loopback-only services.

## Directories

- `bridge/queue/inbox`: queued task markers
- `bridge/queue/active`: active task markers
- `bridge/queue/outbox`: per-cycle result reports
- `bridge/queue/archive`: archived task snapshots
- `bridge/state/tasks/<task_id>`: canonical task, status, result, corrections, and prompt artifacts
- `bridge/logs`: main bridge log and per-task cycle logs

## Commands

- `scripts/bridge/bridge.sh`
- `scripts/bridge/cowork_submit.sh`
- `scripts/bridge/cowork_status.sh`
- `scripts/bridge/cowork_result.sh`
- `scripts/bridge/cowork_course_correct.sh`
- `scripts/bridge/cowork_pause.sh`
- `scripts/bridge/cowork_resume.sh`
- `scripts/bridge/cowork_health.sh`
- `scripts/bridge/bridge_worker.sh`
- `scripts/bridge/bridge_dispatch.sh`
- `scripts/bridge/bridge_smoke_test.sh`
- `scripts/bridge/bridge_stop.sh`
- `scripts/bridge/bridge_tail_logs.sh`

## Synthetic Evaluation Lanes

- GUI synthetic lane: `scripts/gui/run_gui_synthetic.sh [scenario_json]`
- Pipeline quality lane: `scripts/pipeline_quality/run_pipeline_scenario.sh [scenario_json]`
- Baseline + bounded experiments: `scripts/experiments/run_experiment_cycle.sh baseline|prompt-only|logic-only ...`
- A/B comparisons: `scripts/experiments/run_ab_test.sh [scenario_json] [left_candidate] [right_candidate]`

These staging-only lanes write structured reports to `tests/gui_synthetic/reports/`, `benchmarks/content_pipeline_quality/reports/`, `project_memory/baselines/`, `project_memory/experiments/`, and `project_tasks/outbox/`. They keep baseline pointers explicit and require rollback through the experiment command instead of silently replacing the active baseline.

## Safety

- Refuses to run outside `BRIDGE_STAGING_ROOT`.
- Forces `allow_host_changes=false`.
- Writes every cycle to bridge logs and outbox reports.
- Checks `project_memory/goal_anchor.md` before development work and blocks drifted tasks.
- Uses `flock` to prevent overlapping dispatch.
