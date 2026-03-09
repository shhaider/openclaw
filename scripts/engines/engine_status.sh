#!/usr/bin/env bash
set -euo pipefail
slug="${1:-}"
if [ -n "$slug" ]; then
  jq . "/home/claw/clawd/projects/$slug/engine_state.json"
  exit 0
fi
find /home/claw/clawd/projects -maxdepth 2 -name engine_state.json -print | while read -r f; do
  echo "--- $f"
  jq '{engine,phase,status,task_session_id,updated_at}' "$f"
done
