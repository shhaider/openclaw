#!/usr/bin/env bash
# run_tests.sh — Config schema gate test suite.
#
# Tests:
#   TC1  valid config                  → PASS (exit 0)
#   TC2  missing required key          → FAIL (exit 1)
#   TC3  wrong type (port as string)   → FAIL (exit 1)
#   TC4  extra unknown keys at root    → PASS (exit 0, additionalProperties:true)
#   TC5  empty file                    → FAIL (exit 1)
#   TC6  invalid enum value (mode)     → FAIL (exit 1)
#   TC7  port out of range (99999)     → FAIL (exit 1)

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
VALIDATOR="${REPO_ROOT}/scripts/runtime/validate_config.sh"
FIXTURES="${SCRIPT_DIR}/fixtures"
SCHEMA="${REPO_ROOT}/schemas/openclaw-config.schema.json"

PASS=0
FAIL=0
ERRORS=()

run_test() {
  local name="$1"
  local fixture="$2"
  local expect="$3"   # "pass" or "fail"

  bash "${VALIDATOR}" "${fixture}" "${SCHEMA}" >/dev/null 2>&1
  local exit_code=$?

  if [[ "${expect}" == "pass" && "${exit_code}" -eq 0 ]]; then
    echo "  ✅  ${name}"
    (( PASS++ )) || true
  elif [[ "${expect}" == "fail" && "${exit_code}" -eq 1 ]]; then
    echo "  ✅  ${name}"
    (( PASS++ )) || true
  else
    echo "  ❌  ${name}  (expected=${expect}, got exit ${exit_code})"
    ERRORS+=("${name}")
    (( FAIL++ )) || true
  fi
}

echo "============================================================"
echo " OpenClaw Config Schema Gate — Test Suite"
echo " Schema   : ${SCHEMA}"
echo " Validator : ${VALIDATOR}"
echo "============================================================"
echo ""

run_test "TC1  valid config passes"                  "${FIXTURES}/tc1_valid.json"           "pass"
run_test "TC2  missing required field 'gateway'"     "${FIXTURES}/tc2_missing_required.json" "fail"
run_test "TC3  wrong type (port as string)"          "${FIXTURES}/tc3_wrong_type.json"       "fail"
run_test "TC4  extra unknown keys at root"           "${FIXTURES}/tc4_extra_keys.json"       "pass"
run_test "TC5  empty file"                           "${FIXTURES}/tc5_empty.json"            "fail"
run_test "TC6  invalid enum (gateway.mode)"          "${FIXTURES}/tc6_invalid_enum.json"     "fail"
run_test "TC7  port out of range (99999)"            "${FIXTURES}/tc7_port_out_of_range.json" "fail"

echo ""
echo "------------------------------------------------------------"
echo " Results: ${PASS} passed, ${FAIL} failed"
echo "------------------------------------------------------------"

if [[ ${FAIL} -gt 0 ]]; then
  echo ""
  echo "Failed tests:"
  for e in "${ERRORS[@]}"; do
    echo "  - ${e}"
  done
  exit 1
fi

echo ""
echo "All tests passed. ✅"
exit 0
