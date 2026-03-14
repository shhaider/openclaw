# Cowork Bridge Runbook

## Paths

- Staging repo: `/home/claw/clawd`
- Bridge root: `/home/claw/clawd/bridge`
- Logs: `/home/claw/clawd/bridge/logs`
- Task state: `/home/claw/clawd/bridge/state/tasks/<task_id>`

## Submit a Task

File input:

```bash
/home/claw/clawd/scripts/bridge/bridge.sh submit /home/claw/clawd/bridge/examples/sample_task.json
```

STDIN input:

```bash
echo '{"goal":"Inspect bridge health","mode":"report-only"}' | /home/claw/clawd/scripts/bridge/bridge.sh submit --stdin
```

Plain-text STDIN:

```bash
echo 'Inspect the current queue and return a safe report-only summary.' | /home/claw/clawd/scripts/bridge/bridge.sh submit --stdin --mode report-only
```

Expected output is JSON containing `task_id`, `accepted_at`, `queue_state`, and result locations.

## Poll Status

```bash
/home/claw/clawd/scripts/bridge/bridge.sh status TASK_ID
```

This returns JSON with status, timestamps, cycle count, summary, and latest outbox path.

## Fetch Results

```bash
/home/claw/clawd/scripts/bridge/bridge.sh result TASK_ID
```

This returns the latest structured report for the task.

## Course-Correct a Task

JSON file:

```bash
/home/claw/clawd/scripts/bridge/cowork_course_correct.sh TASK_ID /path/to/correction.json
```

STDIN text:

```bash
echo 'Deprioritize feature work; focus on reasoning checker false positives.' | /home/claw/clawd/scripts/bridge/cowork_course_correct.sh TASK_ID --stdin
```

If the task was already archived, the bridge re-queues it for another bounded cycle.

## Pause or Resume

Pause:

```bash
/home/claw/clawd/scripts/bridge/bridge.sh pause
```

Resume:

```bash
/home/claw/clawd/scripts/bridge/bridge.sh resume
```

`resume` clears the pause flag and starts the worker if it is not already running.

## Inspect Health

```bash
/home/claw/clawd/scripts/bridge/bridge.sh health
```

This reports worker state, queue depth, backend selection, latest cycle time, and the last error.

## Inspect Logs

Main log:

```bash
/home/claw/clawd/scripts/bridge/bridge_tail_logs.sh
```

Task-specific logs:

```bash
/home/claw/clawd/scripts/bridge/bridge_tail_logs.sh TASK_ID
```

## Run Synthetic Evaluation Lanes

GUI synthetic scenario:

```bash
/home/claw/clawd/scripts/gui/run_gui_synthetic.sh
```

Pipeline quality scenario:

```bash
/home/claw/clawd/scripts/pipeline_quality/run_pipeline_scenario.sh
```

Create or refresh the active baseline:

```bash
/home/claw/clawd/scripts/experiments/run_experiment_cycle.sh baseline
```

Run prompt-only and logic-only comparisons against the active baseline:

```bash
/home/claw/clawd/scripts/experiments/run_experiment_cycle.sh prompt-only
/home/claw/clawd/scripts/experiments/run_experiment_cycle.sh logic-only
```

Run a bounded A/B comparison:

```bash
/home/claw/clawd/scripts/experiments/run_ab_test.sh
```

Rollback the active pipeline baseline pointer:

```bash
/home/claw/clawd/scripts/experiments/run_experiment_cycle.sh rollback pipeline BASELINE_ID
```

Structured outputs land in `tests/gui_synthetic/reports/`, `benchmarks/content_pipeline_quality/reports/`, `project_memory/baselines/`, `project_memory/experiments/`, and `project_tasks/outbox/`.

## Stop the Worker

```bash
/home/claw/clawd/scripts/bridge/bridge_stop.sh
```

## Backend Selection

- Default mode: `BRIDGE_BACKEND=auto`, which currently resolves to `codex-exec`
- Force `codex exec`: set `BRIDGE_SELECTED_BACKEND=codex-exec` in `bridge/config.env`
- App Server availability is detected and shown in health output, but this build does not enable an App Server adapter by default because the shipped interface is experimental for this SSH queue workflow

## State Locations

- Canonical task state: `bridge/state/tasks/<task_id>/task.json`
- Status: `bridge/state/tasks/<task_id>/status.json`
- Result: `bridge/state/tasks/<task_id>/result.json`
- Corrections: `bridge/state/tasks/<task_id>/corrections.jsonl`
- Queue markers: `bridge/queue/inbox`, `bridge/queue/active`, `bridge/queue/archive`
- Goal anchor: `project_memory/goal_anchor.md`
- Drift warnings: `project_tasks/outbox/*.json`
