#!/usr/bin/env bash
# watchdog_lib.sh — Shared library for the softspot health watchdog
# Provides: retry/backoff, circuit breaker, dead-letter queue, structured logging
# Source this file; do not execute directly.

# ── Constants ─────────────────────────────────────────────────────────────────
WATCHDOG_LIB_VERSION="1.0.0"

# Default paths (override before sourcing or via env)
: "${WATCHDOG_STATE_DIR:=/home/claw/clawd/bridge/watchdog}"
: "${WATCHDOG_DLQ_DIR:=$WATCHDOG_STATE_DIR/dlq}"
: "${WATCHDOG_LOG_FILE:=$WATCHDOG_STATE_DIR/watchdog.log}"
: "${WATCHDOG_CIRCUIT_FILE:=$WATCHDOG_STATE_DIR/circuit.json}"
: "${WATCHDOG_RELAY_FILE:=/home/claw/clawd/watchdog-relay.md}"

# Circuit-breaker thresholds
: "${CB_OPEN_THRESHOLD:=5}"       # consecutive failures to open circuit
: "${CB_HALF_OPEN_AFTER_SEC:=300}" # seconds before trying again (half-open)

# Retry/backoff config
: "${RETRY_MAX_ATTEMPTS:=3}"
: "${RETRY_BASE_DELAY_SEC:=5}"     # first retry wait
: "${RETRY_MAX_DELAY_SEC:=60}"     # cap exponential backoff

# ── Bootstrap ─────────────────────────────────────────────────────────────────
watchdog_bootstrap() {
  mkdir -p "$WATCHDOG_STATE_DIR" "$WATCHDOG_DLQ_DIR"
  touch "$WATCHDOG_LOG_FILE"
  if [ ! -f "$WATCHDOG_CIRCUIT_FILE" ]; then
    watchdog_circuit_reset
  fi
}

# ── Structured Logging ────────────────────────────────────────────────────────
# watchdog_log LEVEL TAG message
watchdog_log() {
  local level="$1"
  local tag="$2"
  shift 2
  local msg="$*"
  local ts
  ts="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
  printf '%s [%s] [%s] %s\n' "$ts" "$level" "$tag" "$msg" | tee -a "$WATCHDOG_LOG_FILE" >&2
}

watchdog_log_ok()   { watchdog_log "OK"   "$1" "${@:2}"; }
watchdog_log_warn() { watchdog_log "WARN" "$1" "${@:2}"; }
watchdog_log_fail() { watchdog_log "FAIL" "$1" "${@:2}"; }
watchdog_log_info() { watchdog_log "INFO" "$1" "${@:2}"; }

# Emit to relay file (for orch-cycle to fold)
watchdog_relay() {
  local level="$1"    # OK | WARN | FAIL
  local tag="$2"
  shift 2
  local msg="$*"
  local ts
  ts="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
  printf '[%s] [HEALTH-WATCHDOG] [%s] [%s] %s\n' "$ts" "$tag" "$level" "$msg" >> "$WATCHDOG_RELAY_FILE"
}

# ── Retry with Exponential Backoff ────────────────────────────────────────────
# watchdog_retry TAG MAX_ATTEMPTS BASE_DELAY_SEC MAX_DELAY_SEC <cmd> [args...]
# Returns 0 on success, 1 if all attempts exhausted
watchdog_retry() {
  local tag="$1"
  local max_attempts="$2"
  local base_delay="$3"
  local max_delay="$4"
  shift 4
  local cmd=("$@")
  local attempt=1
  local delay="$base_delay"

  while [ "$attempt" -le "$max_attempts" ]; do
    watchdog_log_info "$tag" "attempt $attempt/$max_attempts: ${cmd[*]}"
    local rc=0
    if "${cmd[@]}"; then
      rc=0
    else
      rc=$?
    fi
    if [ "$rc" -eq 0 ]; then
      watchdog_log_ok "$tag" "succeeded on attempt $attempt"
      return 0
    fi
    watchdog_log_warn "$tag" "attempt $attempt failed (rc=$rc)"
    if [ "$attempt" -lt "$max_attempts" ]; then
      watchdog_log_info "$tag" "backing off ${delay}s before retry"
      sleep "$delay"
      # Exponential backoff: delay * 2, capped at max_delay
      delay=$(( delay * 2 ))
      if [ "$delay" -gt "$max_delay" ]; then
        delay="$max_delay"
      fi
    fi
    attempt=$(( attempt + 1 ))
  done

  watchdog_log_fail "$tag" "all $max_attempts attempts failed"
  return 1
}

# ── Circuit Breaker ───────────────────────────────────────────────────────────
# State file schema: {"state":"closed|open|half-open","failures":N,"opened_at_epoch":0}

watchdog_circuit_reset() {
  printf '{"state":"closed","failures":0,"opened_at_epoch":0}\n' > "$WATCHDOG_CIRCUIT_FILE"
}

watchdog_circuit_get() {
  local field="$1"
  jq -r ".$field // empty" "$WATCHDOG_CIRCUIT_FILE" 2>/dev/null || echo ""
}

watchdog_circuit_state() {
  local state
  state="$(watchdog_circuit_get state)"
  local opened_at
  opened_at="$(watchdog_circuit_get opened_at_epoch)"
  local now
  now="$(date +%s)"

  if [ "$state" = "open" ]; then
    if [ -n "$opened_at" ] && [ "$opened_at" != "0" ]; then
      local elapsed=$(( now - opened_at ))
      if [ "$elapsed" -ge "$CB_HALF_OPEN_AFTER_SEC" ]; then
        # Transition to half-open: allow one probe attempt
        jq --arg now "$now" \
          '.state = "half-open" | .opened_at_epoch = ($now | tonumber)' \
          "$WATCHDOG_CIRCUIT_FILE" > "$WATCHDOG_CIRCUIT_FILE.tmp" \
          && mv "$WATCHDOG_CIRCUIT_FILE.tmp" "$WATCHDOG_CIRCUIT_FILE"
        echo "half-open"
        return
      fi
    fi
    echo "open"
    return
  fi
  echo "$state"
}

watchdog_circuit_record_success() {
  local tag="$1"
  jq '.state = "closed" | .failures = 0 | .opened_at_epoch = 0' \
    "$WATCHDOG_CIRCUIT_FILE" > "$WATCHDOG_CIRCUIT_FILE.tmp" \
    && mv "$WATCHDOG_CIRCUIT_FILE.tmp" "$WATCHDOG_CIRCUIT_FILE"
  watchdog_log_ok "$tag" "circuit closed (success recorded)"
}

watchdog_circuit_record_failure() {
  local tag="$1"
  local failures
  failures="$(watchdog_circuit_get failures)"
  failures=$(( ${failures:-0} + 1 ))
  local now
  now="$(date +%s)"
  local new_state
  new_state="$(watchdog_circuit_get state)"

  if [ "$failures" -ge "$CB_OPEN_THRESHOLD" ]; then
    new_state="open"
    watchdog_log_fail "$tag" "circuit OPENED after $failures consecutive failures"
    watchdog_relay "FAIL" "$tag" "circuit OPENED after $failures consecutive failures — worker recovery suspended for ${CB_HALF_OPEN_AFTER_SEC}s"
  else
    watchdog_log_warn "$tag" "failure $failures/$CB_OPEN_THRESHOLD before circuit opens"
  fi

  jq \
    --arg state "$new_state" \
    --argjson failures "$failures" \
    --arg now "$now" \
    '.state = $state | .failures = $failures | .opened_at_epoch = (if $state == "open" then ($now | tonumber) else .opened_at_epoch end)' \
    "$WATCHDOG_CIRCUIT_FILE" > "$WATCHDOG_CIRCUIT_FILE.tmp" \
    && mv "$WATCHDOG_CIRCUIT_FILE.tmp" "$WATCHDOG_CIRCUIT_FILE"
}

# Returns 0 if we may proceed, 1 if circuit is open (blocked)
watchdog_circuit_allow() {
  local state
  state="$(watchdog_circuit_state)"
  case "$state" in
    closed|half-open) return 0 ;;
    open)
      watchdog_log_warn "CIRCUIT" "circuit is OPEN — skipping restart attempts"
      return 1
      ;;
    *)
      watchdog_log_warn "CIRCUIT" "unknown circuit state '$state', treating as open"
      return 1
      ;;
  esac
}

# ── Dead-Letter Queue ─────────────────────────────────────────────────────────
# Append a failure record to the DLQ when a worker cannot be restarted
# watchdog_dlq_push TEAM_ID REASON EXTRA_JSON
watchdog_dlq_push() {
  local team_id="$1"
  local reason="$2"
  local extra
  extra="${3-}"
  [ -z "$extra" ] && extra="{}"
  local ts
  ts="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
  local epoch
  epoch="$(date +%s)"
  local dlq_file="$WATCHDOG_DLQ_DIR/${team_id}_${epoch}.json"

  jq -n \
    --arg ts "$ts" \
    --arg team_id "$team_id" \
    --arg reason "$reason" \
    --argjson extra "$extra" \
    '{
      enqueued_at: $ts,
      team_id: $team_id,
      reason: $reason,
      extra: $extra
    }' > "$dlq_file"

  watchdog_log_fail "DLQ" "pushed $team_id → $dlq_file (reason: $reason)"
  watchdog_relay "FAIL" "DLQ" "team=$team_id pushed to dead-letter queue: $reason"
}

# List all DLQ entries as compact JSON lines
watchdog_dlq_list() {
  find "$WATCHDOG_DLQ_DIR" -maxdepth 1 -type f -name '*.json' | sort | while IFS= read -r f; do
    jq -c '.' "$f"
  done
}

# Count DLQ entries for a team
watchdog_dlq_count() {
  local team_id="$1"
  find "$WATCHDOG_DLQ_DIR" -maxdepth 1 -type f -name "${team_id}_*.json" | wc -l | tr -d ' '
}

# Acknowledge (remove) a DLQ entry after human/auto review
watchdog_dlq_ack() {
  local team_id="$1"
  find "$WATCHDOG_DLQ_DIR" -maxdepth 1 -type f -name "${team_id}_*.json" | while IFS= read -r f; do
    rm -f "$f"
    watchdog_log_info "DLQ" "acked $f"
  done
}

# ── Worker PID helpers ────────────────────────────────────────────────────────
# Returns PID of running worker for team, or empty string
watchdog_worker_pid() {
  local team_id="$1"
  local pid_file="/home/claw/clawd/bridge/teams/${team_id}/state/team_worker.pid"
  if [ -f "$pid_file" ]; then
    local pid
    pid="$(cat "$pid_file" 2>/dev/null || true)"
    if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then
      echo "$pid"
      return 0
    fi
  fi
  echo ""
  return 1
}

# True (0) if worker is alive
watchdog_worker_alive() {
  local team_id="$1"
  local pid
  pid="$(watchdog_worker_pid "$team_id")"
  [ -n "$pid" ]
}

# Count running team_worker.sh processes for a team (by PID file + kill -0)
watchdog_count_processes() {
  local team_num="$1"
  pgrep -fa "team_worker.sh $team_num" 2>/dev/null | wc -l | tr -d ' '
}

# ── Inbox check ───────────────────────────────────────────────────────────────
watchdog_has_inbox_work() {
  local team_id="$1"
  local inbox_dir="/home/claw/clawd/bridge/teams/${team_id}/queue/inbox"
  [ -d "$inbox_dir" ] && [ -n "$(find "$inbox_dir" -maxdepth 1 -type f ! -name '.gitkeep' 2>/dev/null | head -n 1)" ]
}
