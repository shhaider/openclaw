# REVIEW

## Proposed Outputs (not final)
- Concise bridge health report with immediate blockers and evidence.

## Evaluation Plan
- VERIFY_CMD: pwd | grep -Fx /home/claw/clawd && jq -e '.bridge_running == false and .paused == true and .current_task_id == null and .queue_depth.inbox >= 1' bridge/state/bridge_status.json
- VERIFY_CMD: jq -e '.status == "queued" and .cycle_count == 1 and (.last_action_summary | contains("re-queued"))' bridge/state/tasks/task_20260311T165338Z_20609/status.json && test ! -f bridge/state/worker.pid
- VERIFY_CMD: scripts/bridge/cowork_health.sh

## Verification Evidence
- Bridge status shows paused worker, no current task, and two inbox items.
- Task status shows cycle 1 re-queued before completion with no outbox result.
- Standalone `cowork_health.sh` now returns JSON, but the task event log recorded one earlier invocation failure from `bridge_lib.sh`.

## Failure Analysis
- assumption_recheck: staging root remains /home/claw/clawd via bridge/config.env.
- materially_different_retry: none; this cycle is report-only.
- blocker_if_any: worker is paused/stopped and the queue is not draining; the earlier health-helper failure appears environment-sensitive rather than persistent.

## Final Status
- verified: staging-only scope and current queue/status evidence.
- partially_verified: root cause of repeated worker stop is not isolated in this cycle.
- unverified: why bridge state says stopped while the original `codex exec` child remains live.
