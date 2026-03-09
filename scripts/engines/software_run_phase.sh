#!/usr/bin/env bash
set -euo pipefail
slug="${1:-}"; phase="${2:-}"; shift 2 || true
[ -n "$slug" ] && [ -n "$phase" ] || { echo "usage: $0 <slug> <phase> [args...]" >&2; exit 2; }
base="/home/claw/clawd/projects/$slug"
[ -d "$base" ] || base="$(/home/claw/clawd/scripts/engines/init_software_project.sh "$slug")"
session_id="$(/home/claw/clawd/scripts/kernel/task_session_id.sh "$slug")"
state_json="$base/engine_state.json"
now(){ date -Is; }
write_state(){ jq -n --arg phase "$phase" --arg status "$1" --arg sid "$session_id" --arg ts "$(now)" --arg m "${2:-}" '{engine:"software",phase:$phase,status:$status,task_session_id:$sid,milestone:$m,updated_at:$ts}' > "$state_json"; }

write_state running "$phase"
mkdir -p "$base/verification" "$base/outputs"
touch "$base/.turn_started_at"

echo "- [$(now)] phase=$phase" >> "$base/WORKLOG.md"

case "$phase" in
  intake)
    prompt="${*:-unspecified software request}"
    {
      echo "- Objective: $prompt"
      echo "- Deliverables: runnable implementation + verification outputs"
      echo "- Risk Class (two-way/one-way): two-way"
      echo "- Required Capabilities: filesystem, git, local runtime"
    } >> "$base/TASKSPEC.md"
    ;;
  plan)
    {
      echo "- Milestone: scaffold + implementation"
      echo "- Milestone: verify"
      echo "- Verification Commands: run project checks/scripts"
    } >> "$base/PLAN.md"
    ;;
  implement)
    # optional command payload after --cmd
    if [ "${1:-}" = "--cmd" ] && [ -n "${2:-}" ]; then
      if ! bash -lc "$2" > "$base/verification/implement_cmd.log" 2>&1; then
        write_state needs_repair "$phase"
        cat "$state_json"
        exit 1
      fi
    else
      echo "No external implement command provided" > "$base/outputs/implement_note.txt"
    fi
    ;;
  verify)
    if [ "${1:-}" = "--cmd" ] && [ -n "${2:-}" ]; then
      if ! bash -lc "$2" > "$base/verification/verify.log" 2>&1; then
        write_state needs_repair "$phase"
        cat "$state_json"
        exit 1
      fi
    else
      if ! /home/claw/clawd/scripts/kernel/verify_task.sh "$base" > "$base/verification/verify.log" 2>&1; then
        write_state needs_repair "$phase"
        cat "$state_json"
        exit 1
      fi
    fi
    ;;
  repair)
    echo "Repair pass: inspect verification and apply alternative fix" > "$base/verification/repair.log"
    ;;
  review)
    if [ -x /home/claw/clawd/agi-system/agi/council.sh ]; then
      /home/claw/clawd/agi-system/agi/council.sh > "$base/verification/council_template.log" 2>&1 || true
    fi
    if ! /home/claw/clawd/scripts/engines/software_review_gate.sh "$slug" > "$base/verification/review_gate.log" 2>&1; then
      write_state needs_repair "$phase"
      cat "$state_json"
      exit 1
    fi
    ;;
  finalize)
    if ! /home/claw/clawd/scripts/engines/software_review_gate.sh "$slug" > "$base/verification/final_gate.log" 2>&1; then
      write_state needs_repair "$phase"
      cat "$state_json"
      exit 1
    fi
    ;;
  *)
    echo "unknown phase: $phase" >&2
    exit 2
    ;;
esac

last_ts="$(find "$base" -type f -printf '%T@\n' | sort -nr | head -n1 || true)"
write_state complete "$phase"
jq --arg ts "$last_ts" '. + {last_artifact_ts:$ts}' "$state_json" > "$state_json.tmp" && mv "$state_json.tmp" "$state_json"
cat "$state_json"
