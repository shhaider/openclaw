#!/usr/bin/env bash
set -euo pipefail
slug="${1:-stage3d_resp_smoke_$(date +%Y%m%d_%H%M%S)}"
/home/claw/clawd/scripts/engines/init_software_project.sh "$slug" >/dev/null

/home/claw/clawd/scripts/engines/software_run_phase.sh "$slug" implement --cmd "sleep 4; echo done > /home/claw/clawd/projects/$slug/outputs/long_step.txt" >/tmp/${slug}_long.log 2>&1 &
PID=$!
sleep 1
STATUS_OUT="$(/home/claw/clawd/scripts/engines/engine_status.sh "$slug")"
wait "$PID"

echo "$STATUS_OUT" | rg -q '"status"'
echo "$slug"
