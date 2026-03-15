#!/bin/bash
# Unit tests for devteam scheduler

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCHEDULER="$SCRIPT_DIR/../scheduler.sh"
TEST_TASK="test_scheduler_$$"

pass=0
fail=0

run_test() {
    local name="$1"
    local cmd="$2"
    local expected="$3"
    
    if eval "$cmd" 2>/dev/null | grep -q "$expected"; then
        echo "✓ PASS: $name"
        ((pass++))
    else
        echo "✗ FAIL: $name"
        echo "  Expected: $expected"
        ((fail++))
    fi
}

echo "=== Devteam Scheduler Unit Tests ==="

# Test 1: Start cycle
run_test "Start cycle creates state" \
    "$SCHEDULER $TEST_TASK start" \
    "Cycle started"

# Test 2: Check cycle (no changes)
run_test "Check cycle returns status" \
    "$SCHEDULER $TEST_TASK check" \
    "Status:"

# Test 3: Check config values
run_test "Config has correct defaults" \
    "source $SCRIPT_DIR/../config.sh && echo \$MAX_FILES_CHANGED_DEV" \
    "8"

# Test 4: Status command
run_test "Status returns JSON" \
    "$SCHEDULER $TEST_TASK status" \
    "task_id"

# Test 5: Finish cycle
run_test "Finish cycle completes" \
    "$SCHEDULER $TEST_TASK finish" \
    "Cycle finished"

# Cleanup
rm -f /home/claw/clawd/bridge/state/scheduler_${TEST_TASK}.json

echo ""
echo "Results: $pass passed, $fail failed"

if [[ $fail -gt 0 ]]; then
    exit 1
fi
