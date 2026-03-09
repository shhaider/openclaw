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

if [ -z "$message" ]; then
  echo "usage: $0 --message <text> [--session-id <id>] [--agent main] [--slug <slug>] [--timeout 180]" >&2
  exit 2
fi

if [ -z "$slug" ]; then
  slug="source_task_$(date +%Y%m%d_%H%M%S)"
fi
if [ -z "$session_id" ]; then
  session_id="$(/home/claw/clawd/scripts/kernel/task_session_id.sh "$slug")"
fi

guard_out="$(/home/claw/clawd/scripts/kernel/source_task_guard.sh "$slug" source /home/claw/clawd "$message")"
echo "$guard_out"
project_dir="$(echo "$guard_out" | awk -F= '/^PROJECT_DIR=/{print $2}' | tail -n1)"
echo "SESSION_ID=$session_id"

openclaw agent --agent "$agent" --session-id "$session_id" --timeout "$timeout" -m "$message"

if [ -n "$project_dir" ] && [ -d "$project_dir" ]; then
  need_repair="false"
  if ! /home/claw/clawd/scripts/kernel/post_turn_source_compliance.sh "$project_dir"; then
    need_repair="true"
  fi
  if ! /home/claw/clawd/scripts/kernel/post_turn_freshness_check.sh "$project_dir"; then
    need_repair="true"
  fi
  if [ "$need_repair" = "true" ]; then
    /home/claw/clawd/scripts/kernel/source_task_repair.sh "$slug" "$project_dir"
    # Hard-gate repair follow-up turn: require the agent to write fresh artifacts.
    openclaw agent --agent "$agent" --session-id "$session_id" --timeout "$timeout" -m "Compliance/freshness remediation required. Continue this task using project dir $project_dir. Create/update source artifacts, provenance, and verification outputs for this invocation, then provide final answer with artifact paths and rollback." || true
    /home/claw/clawd/scripts/kernel/post_turn_source_compliance.sh "$project_dir" || true
    /home/claw/clawd/scripts/kernel/post_turn_freshness_check.sh "$project_dir" || true
  fi
fi
