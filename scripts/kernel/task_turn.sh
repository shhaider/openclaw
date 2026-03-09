#!/usr/bin/env bash
set -euo pipefail
agent="main"
session_id=""
timeout="180"
slug=""
message=""
mode="project"

while [ $# -gt 0 ]; do
  case "$1" in
    --agent) agent="$2"; shift 2 ;;
    --session-id) session_id="$2"; shift 2 ;;
    --timeout) timeout="$2"; shift 2 ;;
    --slug) slug="$2"; shift 2 ;;
    --mode) mode="$2"; shift 2 ;;
    --message|-m) message="$2"; shift 2 ;;
    *) echo "unknown arg: $1" >&2; exit 2 ;;
  esac
done

if [ -z "$message" ]; then
  echo "usage: $0 --message <text> [--session-id <id>] [--slug <slug>] [--mode project|sandbox]" >&2
  exit 2
fi
[ -n "$slug" ] || slug="task_$(date +%Y%m%d_%H%M%S)"
[ -n "$session_id" ] || session_id="$(/home/claw/clawd/scripts/kernel/task_session_id.sh "$slug")"
project_dir="$(/home/claw/clawd/scripts/kernel/init_task_project.sh "$slug" "$mode" standard)"
date -Is > "$project_dir/.turn_started_at"

printf 'SESSION_ID=%s\nPROJECT_DIR=%s\n' "$session_id" "$project_dir"
openclaw agent --agent "$agent" --session-id "$session_id" --timeout "$timeout" -m "$message"

if ! /home/claw/clawd/scripts/kernel/post_turn_freshness_check.sh "$project_dir"; then
  openclaw agent --agent "$agent" --session-id "$session_id" --timeout "$timeout" -m "Your previous response did not create fresh task artifacts for this invocation. Use project dir $project_dir. Create/update verification artifacts and run verification commands now; then summarize with paths and rollback." || true
  /home/claw/clawd/scripts/kernel/post_turn_freshness_check.sh "$project_dir" || true
fi
