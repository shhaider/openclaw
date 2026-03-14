#!/usr/bin/env bash
# test_health_watchdog.sh — Test suite for health_watchdog.sh and watchdog_lib.sh
#
# Tests cover:
#   T01 - watchdog_retry succeeds on first attempt
#   T02 - watchdog_retry retries on transient failure and eventually succeeds
#   T03 - watchdog_retry exhausts all attempts and returns failure
#   T04 - circuit breaker opens after CB_OPEN_THRESHOLD failures
#   T05 - circuit breaker blocks restart attempts when open
#   T06 - circuit breaker transitions to half-open after cooldown and allows one probe
#   T07 - circuit breaker closes on success after half-open probe
#   T08 - dead-letter queue push/list/count/ack
#   T09 - watchdog dry-run does not start real processes
#   T10 - duplicate-worker cleanup logic (integration stub)
#
set -euo pipefail

TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT_DIR="$(cd "$TESTS_DIR/.." && pwd)"

# ── Test harness ──────────────────────────────────────────────────────────────
PASS=0
FAIL=0
ERRORS=()

t_pass() { PASS=$(( PASS + 1 )); echo "  PASS: $1"; }
t_fail() {
  FAIL=$(( FAIL + 1 ))
  ERRORS+=("$1")
  echo "  FAIL: $1"
}
assert_eq() {
  local desc="$1" got="$2" want="$3"
  if [ "$got" = "$want" ]; then
    t_pass "$desc (got=$got)"
  else
    t_fail "$desc (got='$got' want='$want')"
  fi
}
assert_zero() {
  local desc="$1" rc="$2"
  if [ "$rc" -eq 0 ]; then t_pass "$desc"; else t_fail "$desc (rc=$rc)"; fi
}
assert_nonzero() {
  local desc="$1" rc="$2"
  if [ "$rc" -ne 0 ]; then t_pass "$desc (rc=$rc)"; else t_fail "$desc (expected non-zero)"; fi
}

run_test() {
  local name="$1"
  echo ""
  echo "── $name ──"
}

# ── Isolated scratch dir for each test run ────────────────────────────────────
SCRATCH="$(mktemp -d /tmp/watchdog_test.XXXXXX)"
trap 'rm -rf "$SCRATCH"' EXIT

# Override all watchdog paths to scratch space
export WATCHDOG_STATE_DIR="$SCRATCH/watchdog"
export WATCHDOG_DLQ_DIR="$SCRATCH/watchdog/dlq"
export WATCHDOG_LOG_FILE="$SCRATCH/watchdog/watchdog.log"
export WATCHDOG_CIRCUIT_FILE="$SCRATCH/watchdog/circuit.json"
export WATCHDOG_RELAY_FILE="$SCRATCH/relay.md"

# Circuit breaker thresholds (low for tests)
export CB_OPEN_THRESHOLD=3
export CB_HALF_OPEN_AFTER_SEC=2  # short for test speed

# Retry config (fast for tests)
export RETRY_MAX_ATTEMPTS=3
export RETRY_BASE_DELAY_SEC=0
export RETRY_MAX_DELAY_SEC=0

# Source the library
# shellcheck source=../watchdog_lib.sh
source "$SCRIPT_DIR/watchdog_lib.sh"
watchdog_bootstrap

# ── T01: retry succeeds on first attempt ─────────────────────────────────────
run_test "T01 - retry succeeds immediately"

_always_pass() { return 0; }
watchdog_retry "T01" 3 0 0 _always_pass
assert_zero "retry returns 0 on first-attempt success" $?

# ── T02: retry succeeds after transient failure ───────────────────────────────
run_test "T02 - retry recovers from transient failure"

_ATTEMPT_COUNT=0
_fail_once_then_pass() {
  _ATTEMPT_COUNT=$(( _ATTEMPT_COUNT + 1 ))
  [ "$_ATTEMPT_COUNT" -ge 2 ]  # fail on attempt 1, pass on 2+
}

watchdog_retry "T02" 3 0 0 _fail_once_then_pass
assert_zero "retry recovers after 1 transient failure" $?
assert_eq "attempt count is 2" "$_ATTEMPT_COUNT" "2"

# ── T03: retry exhausts all attempts and fails ────────────────────────────────
run_test "T03 - retry exhausts all attempts"

_always_fail() { return 1; }
watchdog_retry "T03" 3 0 0 _always_fail && _t03_rc=0 || _t03_rc=$?
assert_nonzero "retry returns non-zero after all attempts" "$_t03_rc"

# ── T04: circuit breaker opens after threshold failures ───────────────────────
run_test "T04 - circuit breaker opens on threshold"

# Fresh circuit
watchdog_circuit_reset

# Record CB_OPEN_THRESHOLD - 1 failures (should stay closed)
for i in $(seq 1 $(( CB_OPEN_THRESHOLD - 1 )) ); do
  watchdog_circuit_record_failure "T04"
done
state="$(watchdog_circuit_state)"
assert_eq "circuit is still closed before threshold" "$state" "closed"

# Record one more failure → should open
watchdog_circuit_record_failure "T04"
state="$(watchdog_circuit_state)"
assert_eq "circuit opens at threshold" "$state" "open"

# ── T05: circuit breaker blocks attempts when open ────────────────────────────
run_test "T05 - circuit open blocks restart"

# Circuit was opened in T04
watchdog_circuit_allow && _t05_rc=0 || _t05_rc=$?
assert_nonzero "watchdog_circuit_allow returns non-zero when circuit is open" "$_t05_rc"

# ── T06: circuit transitions to half-open after cooldown ─────────────────────
run_test "T06 - circuit transitions to half-open after cooldown"

# Ensure circuit is open with an old timestamp
local_epoch=$(( $(date +%s) - CB_HALF_OPEN_AFTER_SEC - 5 ))
jq --arg state "open" \
   --argjson failures "$CB_OPEN_THRESHOLD" \
   --argjson opened_at "$local_epoch" \
   '.state = $state | .failures = $failures | .opened_at_epoch = $opened_at' \
   "$WATCHDOG_CIRCUIT_FILE" > "$WATCHDOG_CIRCUIT_FILE.tmp" \
  && mv "$WATCHDOG_CIRCUIT_FILE.tmp" "$WATCHDOG_CIRCUIT_FILE"

sleep 1  # ensure epoch arithmetic is correct
state="$(watchdog_circuit_state)"
assert_eq "circuit transitions to half-open after cooldown" "$state" "half-open"

# In half-open state, watchdog_circuit_allow should return 0 (allow probe)
watchdog_circuit_allow
assert_zero "watchdog_circuit_allow returns 0 in half-open state" $?

# ── T07: circuit closes on success after half-open ───────────────────────────
run_test "T07 - circuit closes on probe success"

# Circuit is half-open from T06
watchdog_circuit_record_success "T07"
state="$(watchdog_circuit_state)"
assert_eq "circuit closes after successful probe" "$state" "closed"

failures="$(watchdog_circuit_get failures)"
assert_eq "failure count reset to 0" "$failures" "0"

# ── T08: dead-letter queue push/list/count/ack ────────────────────────────────
run_test "T08 - dead-letter queue operations"

# Reset DLQ
rm -rf "$WATCHDOG_DLQ_DIR" && mkdir -p "$WATCHDOG_DLQ_DIR"

watchdog_dlq_push "softspot-99" "test failure reason" '{}'
count="$(watchdog_dlq_count "softspot-99")"
assert_eq "DLQ count is 1 after push" "$count" "1"

list_output="$(watchdog_dlq_list)"
echo "$list_output" | grep -q '"softspot-99"'
assert_zero "DLQ list contains team_id" $?

echo "$list_output" | grep -q '"test failure reason"'
assert_zero "DLQ list contains reason" $?

watchdog_dlq_ack "softspot-99"
count="$(watchdog_dlq_count "softspot-99")"
assert_eq "DLQ count is 0 after ack" "$count" "0"

# ── T09: dry-run does not start processes ────────────────────────────────────
run_test "T09 - dry-run emits no real processes"

# Record PIDs before
before_pids="$(pgrep -fa "team_worker.sh 99" 2>/dev/null || true)"

# Run watchdog with non-existent team in dry-run mode; it should not crash
export WATCHDOG_TEAMS="99"
bash "$SCRIPT_DIR/health_watchdog.sh" --dry-run --teams 99 2>/dev/null || true

after_pids="$(pgrep -fa "team_worker.sh 99" 2>/dev/null || true)"
assert_eq "no new worker processes started in dry-run" "$before_pids" "$after_pids"
unset WATCHDOG_TEAMS

# ── T10: multiple DLQ pushes for same team accumulate ────────────────────────
run_test "T10 - DLQ accumulates multiple entries"

rm -rf "$WATCHDOG_DLQ_DIR" && mkdir -p "$WATCHDOG_DLQ_DIR"

watchdog_dlq_push "softspot-88" "first failure" '{}'
sleep 1  # ensure different epoch in filename
watchdog_dlq_push "softspot-88" "second failure" '{}'

count="$(watchdog_dlq_count "softspot-88")"
assert_eq "DLQ count is 2 after two pushes" "$count" "2"

# Ack clears all entries for the team
watchdog_dlq_ack "softspot-88"
count="$(watchdog_dlq_count "softspot-88")"
assert_eq "DLQ count is 0 after ack all" "$count" "0"

# ── Results ───────────────────────────────────────────────────────────────────
echo ""
echo "════════════════════════════════════════"
echo "Results: PASS=$PASS  FAIL=$FAIL"
if [ "${#ERRORS[@]}" -gt 0 ]; then
  echo "Failures:"
  for e in "${ERRORS[@]}"; do
    echo "  ✗ $e"
  done
  echo "════════════════════════════════════════"
  exit 1
fi
echo "All tests passed ✓"
echo "════════════════════════════════════════"
exit 0
