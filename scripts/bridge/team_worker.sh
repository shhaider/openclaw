#!/usr/bin/env bash
set -euo pipefail
export PATH="/home/claw/.npm-global/bin:/home/claw/.local/bin:$PATH"

if [ $# -lt 1 ]; then
  echo "Usage: $0 <team_number>" >&2
  exit 1
fi

TEAM_NUM="$1"
TEAM_ID="softspot-$TEAM_NUM"
TEAM_CONFIG="/home/claw/clawd/bridge/teams/$TEAM_ID/config.env"

if [ ! -f "$TEAM_CONFIG" ]; then
  echo "CONFIG_NOT_FOUND: $TEAM_CONFIG" >&2
  exit 2
fi

# Load team config
set -a
. "$TEAM_CONFIG"
set +a

# Save team-specific directories before loading bridge_lib
TEAM_QUEUE_DIR="$BRIDGE_QUEUE_DIR"
TEAM_STATE_DIR="$BRIDGE_STATE_DIR"
TEAM_LOG_DIR="$BRIDGE_LOG_DIR"
TEAM_LOCK_DIR="$BRIDGE_LOCK_DIR"
TEAM_STAGING_ROOT="$BRIDGE_STAGING_ROOT"
TEAM_SANDBOX="$BRIDGE_CODEX_SANDBOX"

# Load bridge_lib for utility functions
. "$(cd "$(dirname "$0")" && pwd)/bridge_lib.sh"

# Restore team-specific directories
BRIDGE_QUEUE_DIR="$TEAM_QUEUE_DIR"
BRIDGE_STATE_DIR="$TEAM_STATE_DIR"
BRIDGE_LOG_DIR="$TEAM_LOG_DIR"
BRIDGE_LOCK_DIR="$TEAM_LOCK_DIR"
BRIDGE_STAGING_ROOT="$TEAM_STAGING_ROOT"
BRIDGE_CODEX_SANDBOX="$TEAM_SANDBOX"

bridge_bootstrap_dirs

# Check for required commands, but allow missing codex
for cmd in jq flock git timeout; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "MISSING_COMMAND: $cmd" >&2
    exit 3
  fi
done

LOCK_FILE="$BRIDGE_LOCK_DIR/team_worker.lock"
PID_FILE="$BRIDGE_STATE_DIR/team_worker.pid"

mkdir -p "$BRIDGE_LOCK_DIR" "$BRIDGE_STATE_DIR"

exec 8>"$LOCK_FILE"
if ! flock -n 8; then
  echo "WORKER_ALREADY_RUNNING" >&2
  exit 75
fi

echo "$$" > "$PID_FILE"
bridge_log "team worker $TEAM_NUM started pid=$$"

cleanup() {
  rm -f "$PID_FILE"
  bridge_log "team worker $TEAM_NUM stopped"
}
trap cleanup EXIT INT TERM

poll_seconds="${BRIDGE_POLL_SECONDS:-15}"

while true; do
  inbox_marker=$(find "$BRIDGE_QUEUE_DIR/inbox" -maxdepth 1 -type f ! -name '*.json' | sort | head -n 1 || true)
  
  if [ -z "$inbox_marker" ]; then
    sleep "$poll_seconds"
    continue
  fi
  
  task_id=$(basename "$inbox_marker")
  task_file="$BRIDGE_STATE_DIR/tasks/$task_id/task.json"
  
  if [ ! -f "$task_file" ]; then
    rm -f "$inbox_marker"
    continue
  fi
  
  task_prompt=$(jq -r '.prompt // empty' "$task_file" 2>/dev/null || echo "")
  
  if [ -z "$task_prompt" ]; then
    rm -f "$inbox_marker"
    continue
  fi
  
  # Inject LEARNINGS.md into prompt
  LEARNINGS_FILE="/home/claw/clawd/bridge/teams/$TEAM_ID/LEARNINGS.md"
  LEARNINGS_CONTENT=""
  if [ -f "$LEARNINGS_FILE" ]; then
    LEARNINGS_CONTENT="## MANDATORY LEARNINGS - READ BEFORE STARTING
$(cat "$LEARNINGS_FILE")

---

"
  fi
  FULL_PROMPT="${LEARNINGS_CONTENT}${task_prompt}"
  
  # Move to active
  active_marker="$BRIDGE_QUEUE_DIR/active/$task_id"
  mv "$inbox_marker" "$active_marker"
  
  bridge_log "team $TEAM_NUM executing task=$task_id"
  
  # Execute via codex in the staging root if available, otherwise simulate
  if command -v codex >/dev/null 2>&1; then
    codex exec --cd "$BRIDGE_STAGING_ROOT" --sandbox "$BRIDGE_CODEX_SANDBOX" "$FULL_PROMPT" >/dev/null 2>&1 || true
  else
    bridge_log "codex not found, simulating execution for team $TEAM_NUM task $task_id"
    sleep 2
  fi
  
  # Move to outbox
  outbox_marker="$BRIDGE_QUEUE_DIR/outbox/$task_id"
  touch "$outbox_marker"
  
  rm -f "$active_marker"
  bridge_log "team $TEAM_NUM completed task=$task_id"
done
