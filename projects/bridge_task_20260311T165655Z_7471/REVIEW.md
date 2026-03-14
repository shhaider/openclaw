# REVIEW

## Proposed Outputs (not final)
- Concise bridge health report with the current inconsistency and immediate blocker.

## Evaluation Plan
- VERIFY_CMD: pwd | grep -Fx /home/claw/clawd && git branch --show-current | grep -Fx productize/stage3d_engines_154544
- VERIFY_CMD: scripts/bridge/cowork_health.sh | jq -e '.current_task_id == "task_20260311T165655Z_7471" and .bridge_running == false and .paused == false and .queue_depth.active == 1 and .queue_depth.inbox == 4'
- VERIFY_CMD: jq -e '.status == "running" and .cycle_count == 1 and .backend_selected == "codex-exec"' bridge/state/tasks/task_20260311T165655Z_7471/status.json && test ! -f bridge/state/worker.pid && ps -p 3399841,3399952 -o pid= | wc -l | tr -d " " | grep -Fx 2

## Verification Evidence
- Staging root is `/home/claw/clawd` on non-live branch `productize/stage3d_engines_154544`.
- Health JSON shows `current_task_id=task_20260311T165655Z_7471`, `bridge_running=false`, `paused=false`, `active=1`, and `inbox=4`.
- Task status is still `running` for cycle 1 on `codex-exec`, while no `bridge/state/worker.pid` exists and the dispatch parent/child PIDs remain alive.

## Failure Analysis
- assumption_recheck:
- materially_different_retry: none; report-only cycle.
- blocker_if_any: bridge health under-reports liveness because it keys `bridge_running` off `worker.pid`, not the active dispatch process.

## Final Status
- verified: staging-only scope, live queue counts, current task state, and running dispatch PIDs.
- partially_verified: cause of repeated `bridge_stop.sh` events before this cycle.
- unverified: whether autostart failed or the worker was intentionally bypassed for this dispatch.
