#!/bin/bash
# Devteam Scheduler - Enforces bounded development cycles
# Usage: ./scheduler.sh <task_id> <action: start|check|finish|status>

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/config.sh"

TASK_ID="${1:-}"
ACTION="${2:-status}"

if [[ -z "$TASK_ID" ]]; then
    echo "Usage: $0 <task_id> <start|check|finish|status>"
    exit 1
fi

STATE_FILE="$DEVTEAM_STATE_DIR/scheduler_${TASK_ID}.json"
CYCLE_LOG="$DEVTEAM_OUTBOX_DIR/cycle_${TASK_ID}.log"

log_cycle() {
    local msg="$1"
    echo "[$(date -u +%Y-%m-%dT%H:%M:%SZ)] $msg" >> "$CYCLE_LOG"
}

init_state() {
    if [[ ! -f "$STATE_FILE" ]]; then
        cat > "$STATE_FILE" <<EOF
{
  "task_id": "$TASK_ID",
  "status": "idle",
  "cycle_start": null,
  "files_changed": 0,
  "lines_changed": 0,
  "fix_attempts": 0,
  "last_check": null,
  "warnings": [],
  "gates_breached": []
}
EOF
    fi
}

get_state() {
    cat "$STATE_FILE"
}

update_state() {
    local key="$1"
    local value="$2"
    local tmp="${STATE_FILE}.tmp"
    
    if [[ "$value" == "null" ]]; then
        jq ".${key} = null" "$STATE_FILE" > "$tmp" && mv "$tmp" "$STATE_FILE"
    elif [[ "$value" == "[]" ]]; then
        jq ".${key} = []" "$STATE_FILE" > "$tmp" && mv "$tmp" "$STATE_FILE"
    else
        jq ".${key} = $value" "$STATE_FILE" > "$tmp" && mv "$tmp" "$STATE_FILE"
    fi
}

count_changes() {
    local base="${3:-/home/claw/clawd}"
    local files=0
    local lines=0
    
    if [[ -d "$base/.git" ]]; then
        files=$(cd "$base" && git diff --numstat HEAD 2>/dev/null | wc -l || echo 0)
        lines=$(cd "$base" && git diff --numstat HEAD 2>/dev/null | awk '{sum += $1 + $2} END {print sum+0}')
    fi
    
    echo "$files $lines"
}

action_start() {
    init_state
    update_state "status" '"running"'
    update_state "cycle_start" "\"$(date -u +%Y-%m-%dT%H:%M:%SZ)\""
    update_state "fix_attempts" "0"
    update_state "warnings" "[]"
    update_state "gates_breached" "[]"
    log_cycle "Cycle started"
    echo "Cycle started for task $TASK_ID"
}

action_check() {
    init_state
    
    local status=$(jq -r '.status' "$STATE_FILE")
    if [[ "$status" != "running" ]]; then
        echo "No active cycle for task $TASK_ID"
        exit 0
    fi
    
    local result=$(count_changes)
    local files_changed=$(echo "$result" | cut -d' ' -f1)
    local lines_changed=$(echo "$result" | cut -d' ' -f2)
    
    update_state "files_changed" "$files_changed"
    update_state "lines_changed" "$lines_changed"
    update_state "last_check" "\"$(date -u +%Y-%m-%dT%H:%M:%SZ)\""
    
    local warnings=()
    local gates_breached=()
    
    # Check soft gates (warnings)
    if [[ $files_changed -ge $MAX_FILES_CHANGED_DEV ]]; then
        warnings+=("SOFT_GATEx1: Files changed ($files_changed) >= MAX_FILES_CHANGED_DEV ($MAX_FILES_CHANGED_DEV)")
    fi
    if [[ $lines_changed -ge $MAX_LINES_CHANGED_DEV ]]; then
        warnings+=("SOFT_GATEx1: Lines changed ($lines_changed) >= MAX_LINES_CHANGED_DEV ($MAX_LINES_CHANGED_DEV)")
    fi
    
    # Check hard gates (auto-pause)
    if [[ $files_changed -ge $MAX_FILES_CHANGED_TOTAL ]]; then
        gates_breached+=("HARD_GATE: Files changed ($files_changed) >= MAX_FILES_CHANGED_TOTAL ($MAX_FILES_CHANGED_TOTAL)")
        update_state "status" '"paused"'
    fi
    if [[ $lines_changed -ge $MAX_LINES_CHANGED_TOTAL ]]; then
        gates_breached+=("HARD_GATE: Lines changed ($lines_changed) >= MAX_LINES_CHANGED_TOTAL ($MAX_LINES_CHANGED_TOTAL)")
        update_state "status" '"paused"'
    fi
    
    # Update warnings and gates arrays
    if [[ ${#warnings[@]} -gt 0 ]]; then
        local warnings_json=$(printf '%s\n' "${warnings[@]}" | jq -R . | jq -s .)
        update_state "warnings" "$warnings_json"
    fi
    
    if [[ ${#gates_breached[@]} -gt 0 ]]; then
        local gates_json=$(printf '%s\n' "${gates_breached[@]}" | jq -R . | jq -s .)
        update_state "gates_breached" "$gates_json"
    fi
    
    log_cycle "Check: files=$files_changed, lines=$lines_changed, status=$status"
    
    # Output summary
    echo "=== Dev Cycle Check for $TASK_ID ==="
    echo "Status: $status"
    echo "Files changed: $files_changed (soft: $MAX_FILES_CHANGED_DEV, hard: $MAX_FILES_CHANGED_TOTAL)"
    echo "Lines changed: $lines_changed (soft: $MAX_LINES_CHANGED_DEV, hard: $MAX_LINES_CHANGED_TOTAL)"
    
    if [[ ${#warnings[@]} -gt 0 ]]; then
        echo "WARNINGS:"
        printf '  - %s\n' "${warnings[@]}"
    fi
    
    if [[ ${#gates_breached[@]} -gt 0 ]]; then
        echo "GATES BREACHED (PAUSED):"
        printf '  - %s\n' "${gates_breached[@]}"
        echo "Action: Cycle paused. Fix attempts: $(jq -r '.fix_attempts' "$STATE_FILE")/$MAX_FIX_ATTEMPTS"
    fi
    
    if [[ "$status" == "paused" ]]; then
        exit 2
    fi
}

action_finish() {
    init_state
    
    local status=$(jq -r '.status' "$STATE_FILE")
    if [[ "$status" == "paused" ]]; then
        echo "Cycle is paused. Cannot finish. Fix gates first."
        exit 1
    fi
    
    update_state "status" '"completed"'
    update_state "cycle_end" "\"$(date -u +%Y-%m-%dT%H:%M:%SZ)\""
    log_cycle "Cycle completed"
    
    echo "Cycle finished for task $TASK_ID"
}

action_status() {
    init_state
    cat "$STATE_FILE" | jq .
}

case "$ACTION" in
    start)
        action_start
        ;;
    check)
        action_check
        ;;
    finish)
        action_finish
        ;;
    status)
        action_status
        ;;
    *)
        echo "Unknown action: $ACTION"
        echo "Usage: $0 <task_id> <start|check|finish|status>"
        exit 1
        ;;
esac
