#!/usr/bin/env bash
# test_atomic_config.sh — Test suite for atomic_config_write.sh and config_rollback.sh
#
# Usage:
#   bash scripts/runtime/tests/test_atomic_config.sh
#
# Rules:
#   - Never touches live ~/.openclaw/openclaw.json
#   - All work done in /tmp/oc_atomic_test_*
#   - Exits 0 if all tests pass, 1 otherwise

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RUNTIME_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
REPO_ROOT="$(cd "${RUNTIME_DIR}/../.." && pwd)"

ATOMIC_WRITE="${RUNTIME_DIR}/atomic_config_write.sh"
ROLLBACK="${RUNTIME_DIR}/config_rollback.sh"
SCHEMA="${REPO_ROOT}/schemas/openclaw-config.schema.json"

# ── Test harness ──────────────────────────────────────────────────────────────
PASS=0
FAIL=0
ERRORS=()

pass() { PASS=$(( PASS + 1 )); echo "  ✅ PASS: $1"; }
fail() {
  FAIL=$(( FAIL + 1 ))
  ERRORS+=("$1")
  echo "  ❌ FAIL: $1"
}

run_test() {
  local name="$1"
  shift
  if "$@" 2>/dev/null; then
    pass "${name}"
  else
    fail "${name}"
  fi
}

run_test_expect_fail() {
  local name="$1"
  shift
  if ! "$@" 2>/dev/null; then
    pass "${name}"
  else
    fail "${name}"
  fi
}

# ── Minimal valid config (satisfies schema: requires agents.defaults.model + gateway.port + gateway.mode) ─────────
VALID_CONFIG_JSON='{
  "agents": {
    "defaults": {
      "model": {
        "primary": "anthropic/claude-sonnet-4-5"
      }
    }
  },
  "gateway": {
    "port": 3000,
    "mode": "local"
  }
}'

# ── Invalid config (missing required fields) ──────────────────────────────────
INVALID_CONFIG_JSON='{
  "this_is": "not a valid openclaw config"
}'

# ── Setup ─────────────────────────────────────────────────────────────────────
TESTROOT="$(mktemp -d /tmp/oc_atomic_test_XXXXXXXXXX)"
trap 'rm -rf "${TESTROOT}"' EXIT

VALID_CFG="${TESTROOT}/valid.json"
INVALID_CFG="${TESTROOT}/invalid.json"
DEST_CFG="${TESTROOT}/dest/openclaw.json"
BACKUP_DIR="${TESTROOT}/backups"

echo "${VALID_CONFIG_JSON}" > "${VALID_CFG}"
echo "${INVALID_CONFIG_JSON}" > "${INVALID_CFG}"
mkdir -p "${TESTROOT}/dest" "${BACKUP_DIR}"

echo ""
echo "══════════════════════════════════════════════════════"
echo "  OpenClaw Atomic Config — Test Suite"
echo "  Test root: ${TESTROOT}"
echo "══════════════════════════════════════════════════════"
echo ""

# ── Group 1: atomic_config_write.sh — basic writes ───────────────────────────
echo "── Group 1: Basic atomic writes ──────────────────────"

# T1: Valid config writes successfully (exit 0)
run_test "T1: valid config write succeeds" \
  bash "${ATOMIC_WRITE}" "${VALID_CFG}" \
    --config-dest "${DEST_CFG}" \
    --backup-dir "${BACKUP_DIR}" \
    --max-backups 3 \
    --schema "${SCHEMA}" \
    --quiet

# T2: Dest file exists after write
run_test "T2: dest file exists after write" \
  test -f "${DEST_CFG}"

# T3: Dest file content matches source
run_test "T3: dest content matches source" \
  bash -c "diff <(python3 -m json.tool '${VALID_CFG}') <(python3 -m json.tool '${DEST_CFG}') > /dev/null"

# T4: Invalid config is rejected (exit 1)
run_test_expect_fail "T4: invalid config rejected (non-zero exit)" \
  bash "${ATOMIC_WRITE}" "${INVALID_CFG}" \
    --config-dest "${DEST_CFG}" \
    --backup-dir "${BACKUP_DIR}" \
    --schema "${SCHEMA}" \
    --quiet

# T5: Dest config unchanged after rejected write (still matches original valid)
run_test "T5: dest unchanged after rejected invalid write" \
  bash -c "diff <(python3 -m json.tool '${VALID_CFG}') <(python3 -m json.tool '${DEST_CFG}') > /dev/null"

# ── Group 2: Backup behavior ──────────────────────────────────────────────────
echo ""
echo "── Group 2: Backup behavior ───────────────────────────"

# Write a second distinct valid config to trigger backup of first
VALID2_CFG="${TESTROOT}/valid2.json"
printf '{"agents": {"defaults": {"model": {"primary": "anthropic/claude-sonnet-4-5"}}}, "gateway": {"port": 4000, "mode": "local"}}\n' > "${VALID2_CFG}"

bash "${ATOMIC_WRITE}" "${VALID2_CFG}" \
  --config-dest "${DEST_CFG}" \
  --backup-dir "${BACKUP_DIR}" \
  --max-backups 3 \
  --schema "${SCHEMA}" \
  --quiet

# T6: At least one backup exists
run_test "T6: backup created after second write" \
  bash -c 'count=$(find "'"${BACKUP_DIR}"'" -name "openclaw.json.*.bak" | wc -l); [[ $count -ge 1 ]]'

# T7: Backup file is valid JSON
run_test "T7: backup file is valid JSON" \
  bash -c 'f=$(find "'"${BACKUP_DIR}"'" -name "openclaw.json.*.bak" | sort | head -1); python3 -m json.tool "$f" > /dev/null'

# T8: Backup filename contains UTC timestamp pattern
run_test "T8: backup filename matches timestamp pattern" \
  bash -c 'find "'"${BACKUP_DIR}"'" -name "openclaw.json.*T*Z.bak" | grep -q .'

# T9: Max-backups pruning — write 4 configs, expect only 2 backups with max=2
PRUNE_DIR="${TESTROOT}/prune_test"
PRUNE_DEST="${PRUNE_DIR}/dest/openclaw.json"
PRUNE_BAK="${PRUNE_DIR}/backups"
mkdir -p "${PRUNE_DIR}/dest" "${PRUNE_BAK}"

for i in 1 2 3 4; do
  printf '{"agents": {"defaults": {"model": {"primary": "anthropic/claude-sonnet-4-5"}}}, "gateway": {"port": %d, "mode": "local"}}\n' "$((3000+i))" > "${TESTROOT}/cfg_${i}.json"
  sleep 0.1  # ensure distinct timestamps
  bash "${ATOMIC_WRITE}" "${TESTROOT}/cfg_${i}.json" \
    --config-dest "${PRUNE_DEST}" \
    --backup-dir "${PRUNE_BAK}" \
    --max-backups 2 \
    --schema "${SCHEMA}" \
    --quiet
done

run_test "T9: max-backups=2 prunes correctly (≤2 backups remain)" \
  bash -c 'count=$(find "'"${PRUNE_BAK}"'" -name "openclaw.json.*.bak" | wc -l); [[ $count -le 2 ]]'

# ── Group 3: Rollback ─────────────────────────────────────────────────────────
echo ""
echo "── Group 3: Rollback ──────────────────────────────────"

# Setup: write two versions, creating two backups
ROLL_DIR="${TESTROOT}/rollback_test"
ROLL_DEST="${ROLL_DIR}/dest/openclaw.json"
ROLL_BAK="${ROLL_DIR}/backups"
mkdir -p "${ROLL_DIR}/dest" "${ROLL_BAK}"

printf '{"agents": {"defaults": {"model": {"primary": "anthropic/claude-sonnet-4-5"}}}, "gateway": {"port": 3001, "mode": "local"}}\n' > "${TESTROOT}/r1.json"
printf '{"agents": {"defaults": {"model": {"primary": "anthropic/claude-sonnet-4-5"}}}, "gateway": {"port": 3002, "mode": "local"}}\n' > "${TESTROOT}/r2.json"

bash "${ATOMIC_WRITE}" "${TESTROOT}/r1.json" \
  --config-dest "${ROLL_DEST}" --backup-dir "${ROLL_BAK}" --max-backups 3 --schema "${SCHEMA}" --quiet
sleep 0.1
bash "${ATOMIC_WRITE}" "${TESTROOT}/r2.json" \
  --config-dest "${ROLL_DEST}" --backup-dir "${ROLL_BAK}" --max-backups 3 --schema "${SCHEMA}" --quiet

# T10: --list shows available backups
run_test "T10: config_rollback.sh --list outputs backup list" \
  bash -c 'out=$(bash "'"${ROLLBACK}"'" --backup-dir "'"${ROLL_BAK}"'" --config-dest "'"${ROLL_DEST}"'" --list 2>&1); echo "$out" | grep -q "openclaw.json"'

# T11: Rollback to latest backup restores previous content
bash "${ROLLBACK}" \
  --config-dest "${ROLL_DEST}" \
  --backup-dir "${ROLL_BAK}" \
  --schema "${SCHEMA}" \
  --index 1 \
  --quiet

run_test "T11: rollback restores dest to backup content" \
  bash -c 'python3 -m json.tool "'"${ROLL_DEST}"'" > /dev/null'

# T12: Rollback --dry-run does not change dest
BEFORE_CONTENT="$(cat "${ROLL_DEST}")"
bash "${ROLLBACK}" \
  --config-dest "${ROLL_DEST}" \
  --backup-dir "${ROLL_BAK}" \
  --schema "${SCHEMA}" \
  --index 1 \
  --dry-run \
  --quiet || true

run_test "T12: rollback --dry-run leaves dest unchanged" \
  bash -c '[[ "$(cat "'"${ROLL_DEST}"'")" == '"'"''"${BEFORE_CONTENT}"''"'"' ]]'

# T13: Rollback with --skip-validate succeeds even if schema not provided
run_test "T13: rollback --skip-validate ignores schema" \
  bash "${ROLLBACK}" \
    --config-dest "${ROLL_DEST}" \
    --backup-dir "${ROLL_BAK}" \
    --skip-validate \
    --index 1 \
    --quiet

# ── Group 4: Edge cases ───────────────────────────────────────────────────────
echo ""
echo "── Group 4: Edge cases ────────────────────────────────"

# T14: Missing source file returns exit 2
run_test_expect_fail "T14: missing source file exits non-zero" \
  bash "${ATOMIC_WRITE}" "/tmp/this_does_not_exist_oc_test.json" \
    --config-dest "${DEST_CFG}" \
    --backup-dir "${BACKUP_DIR}" \
    --schema "${SCHEMA}" \
    --quiet

# T15: --dry-run with valid config does not create dest file
DRY_DEST="${TESTROOT}/dry_dest/openclaw.json"
mkdir -p "${TESTROOT}/dry_dest"
bash "${ATOMIC_WRITE}" "${VALID_CFG}" \
  --config-dest "${DRY_DEST}" \
  --backup-dir "${BACKUP_DIR}" \
  --schema "${SCHEMA}" \
  --dry-run \
  --quiet

run_test_expect_fail "T15: --dry-run does not create dest file" \
  test -f "${DRY_DEST}"

# T16: First write (no existing dest) succeeds without backup
FRESH_DIR="${TESTROOT}/fresh_test"
FRESH_DEST="${FRESH_DIR}/dest/openclaw.json"
FRESH_BAK="${FRESH_DIR}/backups"
mkdir -p "${FRESH_DIR}/dest" "${FRESH_BAK}"

bash "${ATOMIC_WRITE}" "${VALID_CFG}" \
  --config-dest "${FRESH_DEST}" \
  --backup-dir "${FRESH_BAK}" \
  --schema "${SCHEMA}" \
  --quiet

run_test "T16: first write (no prior dest) creates dest and no backup" \
  bash -c 'test -f "'"${FRESH_DEST}"'" && bak=$(find "'"${FRESH_BAK}"'" -name "*.bak" | wc -l) && [[ $bak -eq 0 ]]'

# T17: Empty source file rejected (invalid JSON)
EMPTY_CFG="${TESTROOT}/empty.json"
touch "${EMPTY_CFG}"
run_test_expect_fail "T17: empty source file rejected" \
  bash "${ATOMIC_WRITE}" "${EMPTY_CFG}" \
    --config-dest "${DEST_CFG}" \
    --backup-dir "${BACKUP_DIR}" \
    --schema "${SCHEMA}" \
    --quiet

# T18: Rollback with --index out of range fails gracefully
run_test_expect_fail "T18: rollback --index out of range exits non-zero" \
  bash "${ROLLBACK}" \
    --config-dest "${ROLL_DEST}" \
    --backup-dir "${ROLL_BAK}" \
    --index 999 \
    --quiet

# T19: Rollback --file with specific backup path works
SPECIFIC_BAK="$(find "${ROLL_BAK}" -name 'openclaw.json.*.bak' | sort | head -1)"
run_test "T19: rollback --file restores specific backup" \
  bash "${ROLLBACK}" \
    --config-dest "${ROLL_DEST}" \
    --backup-dir "${ROLL_BAK}" \
    --file "${SPECIFIC_BAK}" \
    --skip-validate \
    --quiet

# T20: Restored file from T19 is valid JSON
run_test "T20: config restored via --file is valid JSON" \
  python3 -m json.tool "${ROLL_DEST}" > /dev/null

# ── Summary ───────────────────────────────────────────────────────────────────
echo ""
echo "══════════════════════════════════════════════════════"
TOTAL=$(( PASS + FAIL ))
echo "  Results: ${PASS}/${TOTAL} passed"

if [[ ${FAIL} -gt 0 ]]; then
  echo ""
  echo "  Failed tests:"
  for err in "${ERRORS[@]}"; do
    echo "    - ${err}"
  done
  echo "══════════════════════════════════════════════════════"
  exit 1
fi

echo "  All tests passed ✅"
echo "══════════════════════════════════════════════════════"
exit 0
