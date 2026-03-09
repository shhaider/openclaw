#!/usr/bin/env bash
set -euo pipefail

agent="main"
session_id=""
timeout="180"
slug=""
message=""

while [ $# -gt 0 ]; do
  case "$1" in
    --agent) agent="$2"; shift 2 ;;
    --session-id) session_id="$2"; shift 2 ;;
    --timeout) timeout="$2"; shift 2 ;;
    --slug) slug="$2"; shift 2 ;;
    --message|-m) message="$2"; shift 2 ;;
    *) echo "unknown arg: $1" >&2; exit 2 ;;
  esac
done

if [ -z "$session_id" ] || [ -z "$message" ]; then
  echo "usage: $0 --session-id <id> --message <text> [--agent main] [--slug <slug>] [--timeout 180]" >&2
  exit 2
fi

if [ -z "$slug" ]; then
  slug="source_task_$(date +%Y%m%d_%H%M%S)"
fi

guard_out="$(/home/claw/clawd/scripts/kernel/source_task_guard.sh "$slug" source /home/claw/clawd "$message")"
echo "$guard_out"
project_dir="$(echo "$guard_out" | awk -F= '/^PROJECT_DIR=/{print $2}' | tail -n1)"

openclaw agent --agent "$agent" --session-id "$session_id" --timeout "$timeout" -m "$message"

if [ -n "$project_dir" ] && [ -d "$project_dir" ]; then
  if ! /home/claw/clawd/scripts/kernel/post_turn_source_compliance.sh "$project_dir"; then
    /home/claw/clawd/scripts/kernel/source_task_repair.sh "$slug" "$project_dir"
    /home/claw/clawd/scripts/kernel/post_turn_source_compliance.sh "$project_dir" || true
  fi
fi
