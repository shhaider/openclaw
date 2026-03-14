#!/usr/bin/env bash
# health_watchdog.sh — Hardened SoftSpot team-worker health watchdog
#
# Features:
#   - Retry/backoff on transient restart failures
#   - Circuit breaker: stops hammering workers after CB_OPEN_THRESHOLD failures
#   - Dead-letter queue: records workers that can't be recovered
#   - Structured failure log via watchdog_lib
#   - Duplicate-worker cleanup (kill extra processes, keep newest)
#   - Idempotent: safe to run from cron every 5-15 minutes
#
# Usage: health_watchdog.sh [--teams 1,2,3,4,5,6,7] [--dry-run]
# Exit codes: 0=ok  1=warn (some workers degraded)  2=fail (circuit open or DLQ entries)
#
set -euo pipefail
export PATH="/home/claw/.npm-global/bin:/home/claw/.local/bin:$PATH"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=watchdog_lib.sh
source "$SCRIPT_DIR/watchdog_lib.sh"

# ── Config ────────────────────────────────────────────────────────────────────
TEAMS_DIR="/home/claw/clawd/bridge/teams"
WORKER_SCRIPT="/home/claw/clawd/scripts/bridge/team_worker.sh"
ORCHESTRATOR_LOG="/home/claw/clawd/bridge/ORCHESTRATOR_LOG.md"

# Hard time budget to avoid cron overruns / restart storms
: "${WATCHDOG_MAX_SECONDS:=55}"

# Parse args
DRY_RUN=0
TEAMS_CSV="${WATCHDOG_TEAMS:-1,2,3,4,5,6,7}"
while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run)  DRY_RUN=1; shift ;;
    --teams)    TEAMS_CSV="$2"; shift 2 ;;
    --teams=*)  TEAMS_CSV="${1#*=}"; shift ;;
    *)          echo "Unknown arg: $1" >&2; exit 1 ;;
  esac
done

IFS=',' read -ra TEAM_NUMS <<< "$TEAMS_CSV"

# ── Bootstrap ─────────────────────────────────────────────────────────────────
watchdog_bootstrap

OVERALL_STATUS="ok"          # ok | warn | fail
WORKERS_CHECKED=0
WORKERS_HEALTHY=0
WORKERS_RESTARTED=0
WORKERS_DLQ=0
WORKERS_CIRCUIT_BLOCKED=0
DUPLICATES_KILLED=0

# ── Helper: start a worker with retry/backoff ─────────────────────────────────
start_worker_once() {
  local team_num="$1"
  local team_id="softspot-$team_num"
  local log_dir="$TEAMS_DIR/$team_id/logs"
  local log_file="$log_dir/worker.log"
  mkdir -p "$log_dir"

  if [ "$DRY_RUN" -eq 1 ]; then
    watchdog_log_info "DRY-RUN" "would start worker for $team_id"
    return 0
  fi

  nohup bash "$WORKER_SCRIPT" "$team_num" >> "$log_file" 2>&1 &
  local pid=$!

  # Give it a moment to settle and write its PID file
  sleep 2

  # Verify the worker actually started and is alive
  if kill -0 "$pid" 2>/dev/null; then
    watchdog_log_ok "WORKER-$team_id" "started pid=$pid"
    return 0
  fi

  # Check if PID file was written (worker may have exited normally after writing it)
  local pid_file="$TEAMS_DIR/$team_id/state/team_worker.pid"
  if [ -f "$pid_file" ]; then
    local stored_pid
    stored_pid="$(cat "$pid_file" 2>/dev/null || true)"
    if [ -n "$stored_pid" ] && kill -0 "$stored_pid" 2>/dev/null; then
      watchdog_log_ok "WORKER-$team_id" "confirmed via pid_file pid=$stored_pid"
      return 0
    fi
  fi

  watchdog_log_warn "WORKER-$team_id" "worker exited immediately (pid=$pid)"
  return 1
}

# ── Helper: kill duplicate workers (keep highest PID / newest) ────────────────
kill_duplicate_workers() {
  local team_num="$1"
  local team_id="softspot-$team_num"

  # Collect all matching PIDs (process-group leader style)
  local pids=()
  while IFS= read -r line; do
    local p
    p="$(echo "$line" | awk '{print $1}')"
    [ -n "$p" ] && pids+=("$p")
  done < <(pgrep -fa "team_worker.sh $team_num" 2>/dev/null || true)

  local count="${#pids[@]}"
  if [ "$count" -le 1 ]; then
    return 0
  fi

  watchdog_log_warn "WORKER-$team_id" "found $count duplicate workers — killing all but newest"

  # Sort numerically; highest PID = most recently started
  local sorted_pids
  sorted_pids="$(printf '%s\n' "${pids[@]}" | sort -n)"
  local newest_pid
  newest_pid="$(printf '%s\n' "${pids[@]}" | sort -n | tail -n 1)"

  while IFS= read -r pid; do
    [ "$pid" = "$newest_pid" ] && continue
    if [ "$DRY_RUN" -eq 0 ]; then
      kill -TERM "$pid" 2>/dev/null || true
      watchdog_log_info "WORKER-$team_id" "sent SIGTERM to duplicate pid=$pid"
    else
      watchdog_log_info "DRY-RUN" "would kill duplicate pid=$pid for $team_id"
    fi
    DUPLICATES_KILLED=$(( DUPLICATES_KILLED + 1 ))
  done <<< "$sorted_pids"
}

# ── Per-team check ────────────────────────────────────────────────────────────
check_team() {
  local team_num="$1"
  local team_id="softspot-$team_num"

  WORKERS_CHECKED=$(( WORKERS_CHECKED + 1 ))
  watchdog_log_info "CHECK" "team=$team_id"

  # ── Step 1: Kill duplicates
  kill_duplicate_workers "$team_num"

  # ── Step 2: Check if alive
  if watchdog_worker_alive "$team_id"; then
    local pid
    pid="$(watchdog_worker_pid "$team_id")"
    watchdog_log_ok "WORKER-$team_id" "alive pid=$pid"
    WORKERS_HEALTHY=$(( WORKERS_HEALTHY + 1 ))
    return 0
  fi

  # Worker is down — does it have inbox work that needs it?
  if ! watchdog_has_inbox_work "$team_id"; then
    watchdog_log_info "WORKER-$team_id" "down but inbox empty — no restart needed"
    WORKERS_HEALTHY=$(( WORKERS_HEALTHY + 1 ))
    return 0
  fi

  watchdog_log_warn "WORKER-$team_id" "DOWN with inbox work pending — attempting restart"

  # ── Step 3: Circuit breaker check
  if ! watchdog_circuit_allow; then
    watchdog_log_warn "CIRCUIT" "circuit open — skip restart of $team_id"
    WORKERS_CIRCUIT_BLOCKED=$(( WORKERS_CIRCUIT_BLOCKED + 1 ))
    OVERALL_STATUS="fail"
    return 0
  fi

  # ── Step 4: Retry with backoff
  local tag="RESTART-$team_id"
  if watchdog_retry "$tag" "$RETRY_MAX_ATTEMPTS" "$RETRY_BASE_DELAY_SEC" "$RETRY_MAX_DELAY_SEC" \
      start_worker_once "$team_num"; then
    watchdog_circuit_record_success "$tag"
    WORKERS_RESTARTED=$(( WORKERS_RESTARTED + 1 ))
    [ "$OVERALL_STATUS" = "ok" ] && OVERALL_STATUS="warn"  # restart is noteworthy
    watchdog_relay "WARN" "RESTART-$team_id" "worker was DOWN, successfully restarted"
  else
    # All retry attempts failed → DLQ
    watchdog_circuit_record_failure "$tag"
    local dlq_extra
    dlq_extra="$(jq -n \
      --arg ts "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
      --arg team_num "$team_num" \
      --argjson retry_max "$RETRY_MAX_ATTEMPTS" \
      '{failed_at:$ts,team_num:($team_num|tonumber),retry_max:$retry_max}')"
    watchdog_dlq_push "$team_id" "worker failed to restart after ${RETRY_MAX_ATTEMPTS} attempts" "$dlq_extra"
    WORKERS_DLQ=$(( WORKERS_DLQ + 1 ))
    OVERALL_STATUS="fail"
    watchdog_relay "FAIL" "RESTART-$team_id" "worker could not be restarted — pushed to DLQ"
  fi
}

# ── Main ──────────────────────────────────────────────────────────────────────
TS_START="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
START_EPOCH="$(date +%s)"
watchdog_log_info "START" "health_watchdog starting teams=$TEAMS_CSV dry_run=$DRY_RUN max_seconds=$WATCHDOG_MAX_SECONDS"

for team_num in "${TEAM_NUMS[@]}"; do
  now_epoch="$(date +%s)"
  elapsed=$(( now_epoch - START_EPOCH ))
  if [ "$elapsed" -ge "$WATCHDOG_MAX_SECONDS" ]; then
    watchdog_log_warn "BUDGET" "time budget exceeded (${elapsed}s >= ${WATCHDOG_MAX_SECONDS}s); stopping early"
    watchdog_relay "WARN" "BUDGET" "time budget exceeded; watchdog stopped early after ${elapsed}s"
    [ "$OVERALL_STATUS" = "ok" ] && OVERALL_STATUS="warn"
    break
  fi
  team_num="$(echo "$team_num" | tr -d ' ')"
  [ -z "$team_num" ] && continue
  team_id="softspot-$team_num"

  # Skip teams that don't have a config
  if [ ! -d "$TEAMS_DIR/$team_id" ]; then
    watchdog_log_info "SKIP" "team=$team_id dir not found"
    continue
  fi

  check_team "$team_num" || true  # never let one team crash the whole watchdog
done

TS_END="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"

# ── Summary ───────────────────────────────────────────────────────────────────
SUMMARY="status=$OVERALL_STATUS checked=$WORKERS_CHECKED healthy=$WORKERS_HEALTHY restarted=$WORKERS_RESTARTED dlq=$WORKERS_DLQ circuit_blocked=$WORKERS_CIRCUIT_BLOCKED duplicates_killed=$DUPLICATES_KILLED"
watchdog_log_info "DONE" "$SUMMARY"

# Write to orchestrator log
if [ -f "$ORCHESTRATOR_LOG" ] || [ -d "$(dirname "$ORCHESTRATOR_LOG")" ]; then
  printf '- [%s] [HEALTH-WATCHDOG] %s\n' "$TS_END" "$SUMMARY" >> "$ORCHESTRATOR_LOG" 2>/dev/null || true
fi

# Emit relay entry when anything noteworthy happened
if [ "$OVERALL_STATUS" != "ok" ]; then
  watchdog_relay "$( [ "$OVERALL_STATUS" = "warn" ] && echo "WARN" || echo "FAIL" )" \
    "SUMMARY" "$SUMMARY"
fi

# DLQ report
if [ "$WORKERS_DLQ" -gt 0 ]; then
  watchdog_log_fail "DLQ" "DLQ has $WORKERS_DLQ entry/entries — manual intervention required"
  watchdog_dlq_list | while IFS= read -r line; do
    watchdog_log_info "DLQ-ENTRY" "$line"
  done
fi

# Exit code
case "$OVERALL_STATUS" in
  ok)   exit 0 ;;
  warn) exit 1 ;;
  fail) exit 2 ;;
  *)    exit 2 ;;
esac
