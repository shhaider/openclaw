#!/usr/bin/env bash
# test_channel_contract.sh — Test suite for validate_channel_contract.sh
#
# Usage:
#   bash scripts/runtime/tests/test_channel_contract.sh
#
# Rules:
#   - Never touches live ~/.openclaw/openclaw.json
#   - All work done in /tmp/oc_channel_contract_test_*
#   - Exits 0 if all tests pass, 1 otherwise

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RUNTIME_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
VALIDATE="${RUNTIME_DIR}/validate_channel_contract.sh"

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

# Setup temp dir
TMPDIR="$(mktemp -d /tmp/oc_channel_contract_test_XXXX)"
trap 'rm -rf "${TMPDIR}"' EXIT

# ── Fixture helpers ───────────────────────────────────────────────────────────

# Writes a minimal valid config to $1
write_valid_config() {
  local path="$1"
  cat > "${path}" <<'EOF'
{
  "channels": {
    "telegram": {
      "enabled": true,
      "dmPolicy": "allowlist",
      "allowFrom": ["6313999288"],
      "groupPolicy": "disabled"
    }
  },
  "session": {
    "dmScope": "main",
    "identityLinks": {
      "user:owner": ["telegram:6313999288"]
    }
  },
  "routing": null
}
EOF
}

echo "======================================================"
echo " Channel Contract Test Suite"
echo " validator: ${VALIDATE}"
echo "======================================================"
echo ""

# ── TEST 1: Valid config passes all checks ─────────────────────────────────────
echo "--- TEST 1: Valid config satisfies contract ---"
CFG="${TMPDIR}/valid.json"
write_valid_config "${CFG}"
if bash "${VALIDATE}" "${CFG}" > /dev/null 2>&1; then
  pass "Valid config passes all contract checks"
else
  fail "Valid config unexpectedly failed contract checks"
fi

# ── TEST 2: DM scope split (webchat separate) violates contract §5 ─────────────
echo ""
echo "--- TEST 2: Split DM scope violates §5 ---"
CFG="${TMPDIR}/split_dm.json"
write_valid_config "${CFG}"
# Override dmScope to simulate a split (non-"main" value)
jq '.session.dmScope = "split"' "${CFG}" > "${CFG}.tmp" && mv "${CFG}.tmp" "${CFG}"
if bash "${VALIDATE}" "${CFG}" > /dev/null 2>&1; then
  fail "Split DM scope should have failed contract check §5 but passed"
else
  pass "Split DM scope correctly rejected (§5: shared scratchpad required)"
fi

# ── TEST 3: Empty telegram allowFrom violates contract §3.1 ───────────────────
echo ""
echo "--- TEST 3: Empty allowFrom violates §3.1 ---"
CFG="${TMPDIR}/empty_allowlist.json"
write_valid_config "${CFG}"
jq '.channels.telegram.allowFrom = []' "${CFG}" > "${CFG}.tmp" && mv "${CFG}.tmp" "${CFG}"
if bash "${VALIDATE}" "${CFG}" > /dev/null 2>&1; then
  fail "Empty allowFrom should have failed contract check §3.1 but passed"
else
  pass "Empty allowFrom correctly rejected (§3.1: operator identity required)"
fi

# ── TEST 4: Missing dmPolicy violates contract §3.1 ───────────────────────────
echo ""
echo "--- TEST 4: Missing dmPolicy violates §3.1 ---"
CFG="${TMPDIR}/no_dmpolicy.json"
write_valid_config "${CFG}"
jq 'del(.channels.telegram.dmPolicy)' "${CFG}" > "${CFG}.tmp" && mv "${CFG}.tmp" "${CFG}"
if bash "${VALIDATE}" "${CFG}" > /dev/null 2>&1; then
  fail "Missing dmPolicy should have failed contract check §3.1 but passed"
else
  pass "Missing dmPolicy correctly rejected (§3.1: allowlist required)"
fi

# ── TEST 5: Telegram disabled violates contract §2 ────────────────────────────
echo ""
echo "--- TEST 5: Telegram disabled violates §2 ---"
CFG="${TMPDIR}/tg_disabled.json"
write_valid_config "${CFG}"
jq '.channels.telegram.enabled = false' "${CFG}" > "${CFG}.tmp" && mv "${CFG}.tmp" "${CFG}"
if bash "${VALIDATE}" "${CFG}" > /dev/null 2>&1; then
  fail "Disabled telegram should have failed contract check §2 but passed"
else
  pass "Disabled telegram correctly rejected (§2: main agent must own telegram)"
fi

# ── TEST 6: Empty owner identity links violates contract §5 ───────────────────
echo ""
echo "--- TEST 6: Empty identity links violates §5 ---"
CFG="${TMPDIR}/no_identity.json"
write_valid_config "${CFG}"
jq '.session.identityLinks["user:owner"] = []' "${CFG}" > "${CFG}.tmp" && mv "${CFG}.tmp" "${CFG}"
if bash "${VALIDATE}" "${CFG}" > /dev/null 2>&1; then
  fail "Empty identityLinks should have failed contract check §5 but passed"
else
  pass "Empty identity links correctly rejected (§5: operator identity required)"
fi

# ── TEST 7: Group policy 'allowlist' with entries is valid ────────────────────
echo ""
echo "--- TEST 7: Group policy 'allowlist' with entries is valid ---"
CFG="${TMPDIR}/group_allowlist.json"
write_valid_config "${CFG}"
jq '.channels.telegram.groupPolicy = "allowlist" | .channels.telegram.groupAllowFrom = ["6313999288"]' \
  "${CFG}" > "${CFG}.tmp" && mv "${CFG}.tmp" "${CFG}"
if bash "${VALIDATE}" "${CFG}" > /dev/null 2>&1; then
  pass "Group allowlist with entries passes contract checks"
else
  fail "Group allowlist with entries unexpectedly failed"
fi

# ── TEST 8: Group policy 'allowlist' with empty entries is invalid ─────────────
echo ""
echo "--- TEST 8: Group allowlist with empty groupAllowFrom violates contract ---"
CFG="${TMPDIR}/group_allowlist_empty.json"
write_valid_config "${CFG}"
jq '.channels.telegram.groupPolicy = "allowlist" | .channels.telegram.groupAllowFrom = []' \
  "${CFG}" > "${CFG}.tmp" && mv "${CFG}.tmp" "${CFG}"
if bash "${VALIDATE}" "${CFG}" > /dev/null 2>&1; then
  fail "Group allowlist with empty groupAllowFrom should have failed but passed"
else
  pass "Group allowlist with empty groupAllowFrom correctly rejected"
fi

# ── Summary ───────────────────────────────────────────────────────────────────
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Results: ${PASS} passed, ${FAIL} failed"
if [[ "${FAIL}" -gt 0 ]]; then
  echo ""
  echo "Failed tests:"
  for err in "${ERRORS[@]}"; do
    echo "  • ${err}"
  done
  exit 1
fi
echo "All channel contract tests passed ✓"
exit 0
