#!/usr/bin/env bash
# validate_channel_contract.sh — Validate OpenClaw runtime state against CHANNEL_CONTRACT.md
#
# Usage:
#   validate_channel_contract.sh [CONFIG_PATH]
#
# Defaults:
#   CONFIG_PATH = ~/.openclaw/openclaw.json
#
# Exit codes:
#   0 — contract satisfied
#   1 — one or more contract violations found
#   2 — usage / dependency error

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
CONTRACT="${REPO_ROOT}/docs/CHANNEL_CONTRACT.md"

CONFIG_PATH="${1:-${OPENCLAW_CONFIG:-${HOME}/.openclaw/openclaw.json}}"

# ── Dependency check ──────────────────────────────────────────────────────────
if ! command -v jq &>/dev/null; then
  echo "ERROR: jq is required but not found in PATH" >&2
  exit 2
fi

if [[ ! -f "${CONFIG_PATH}" ]]; then
  echo "ERROR: config not found: ${CONFIG_PATH}" >&2
  exit 2
fi

if [[ ! -f "${CONTRACT}" ]]; then
  echo "ERROR: CHANNEL_CONTRACT.md not found: ${CONTRACT}" >&2
  exit 2
fi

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

# ── Header ────────────────────────────────────────────────────────────────────
echo "OpenClaw Channel Contract Validator"
echo "  contract : ${CONTRACT}"
echo "  config   : ${CONFIG_PATH}"
echo ""

# ── Contract checks ───────────────────────────────────────────────────────────

# CHECK 1: DM scope must be "main" (Telegram + WebChat share one scratchpad)
echo "[ §5 ] DM scope — shared scratchpad"
DM_SCOPE="$(jq -r '.session.dmScope // "null"' "${CONFIG_PATH}")"
if [[ "${DM_SCOPE}" == "main" ]]; then
  pass "session.dmScope == 'main' (shared scratchpad, not split)"
else
  fail "session.dmScope is '${DM_SCOPE}'; expected 'main'. Contract §5 requires Telegram+WebChat share one scratchpad."
fi

# CHECK 2: Telegram channel must exist and be enabled
echo ""
echo "[ §2 ] Telegram channel ownership"
TG_ENABLED="$(jq -r '.channels.telegram.enabled // false' "${CONFIG_PATH}")"
if [[ "${TG_ENABLED}" == "true" ]]; then
  pass "channels.telegram.enabled == true"
else
  fail "channels.telegram is absent or disabled; contract §2 requires telegram owned by agent:main:main"
fi

# CHECK 3: Telegram must have dmPolicy = "allowlist"
echo ""
echo "[ §3.1 ] Telegram DM policy"
TG_DM_POLICY="$(jq -r '.channels.telegram.dmPolicy // "null"' "${CONFIG_PATH}")"
if [[ "${TG_DM_POLICY}" == "allowlist" ]]; then
  pass "channels.telegram.dmPolicy == 'allowlist'"
else
  fail "channels.telegram.dmPolicy is '${TG_DM_POLICY}'; expected 'allowlist' per contract §3.1"
fi

# CHECK 4: Telegram allowFrom must be non-empty
echo ""
echo "[ §3.1 ] Telegram allowlist non-empty"
TG_ALLOW_COUNT="$(jq '.channels.telegram.allowFrom // [] | length' "${CONFIG_PATH}")"
if [[ "${TG_ALLOW_COUNT}" -gt 0 ]]; then
  pass "channels.telegram.allowFrom has ${TG_ALLOW_COUNT} entry(ies)"
else
  fail "channels.telegram.allowFrom is empty; at least one owner identity required per contract §3.1"
fi

# CHECK 5: No explicit routing override that could usurp main session
echo ""
echo "[ §2 ] Routing override check"
ROUTING="$(jq -r '.routing // "null"' "${CONFIG_PATH}")"
if [[ "${ROUTING}" == "null" ]]; then
  pass "routing is null — no override; agent:main:main owns telegram+webchat by default"
else
  # Routing config exists; warn but don't fail (might be valid extension)
  echo "  ⚠️  WARN: routing is set — ensure it does not redirect operator DMs away from agent:main:main"
  echo "           routing value: ${ROUTING}"
fi

# CHECK 6: session.identityLinks must link at least one owner identity
echo ""
echo "[ §5 ] Owner identity links"
OWNER_LINKS="$(jq '.session.identityLinks["user:owner"] // [] | length' "${CONFIG_PATH}")"
if [[ "${OWNER_LINKS}" -gt 0 ]]; then
  pass "session.identityLinks[\"user:owner\"] has ${OWNER_LINKS} identity(ies)"
else
  fail "session.identityLinks[\"user:owner\"] is empty; operator identity must be linked per contract §5"
fi

# CHECK 7: Group policy must not allow ungated group access (security)
echo ""
echo "[ §3.1 ] Telegram group policy"
TG_GROUP_POLICY="$(jq -r '.channels.telegram.groupPolicy // "disabled"' "${CONFIG_PATH}")"
if [[ "${TG_GROUP_POLICY}" == "disabled" ]]; then
  pass "channels.telegram.groupPolicy == 'disabled' (safe default)"
elif [[ "${TG_GROUP_POLICY}" == "allowlist" ]]; then
  TG_GROUP_ALLOW_COUNT="$(jq '.channels.telegram.groupAllowFrom // [] | length' "${CONFIG_PATH}")"
  if [[ "${TG_GROUP_ALLOW_COUNT}" -gt 0 ]]; then
    pass "channels.telegram.groupPolicy == 'allowlist' with ${TG_GROUP_ALLOW_COUNT} entry(ies)"
  else
    fail "channels.telegram.groupPolicy == 'allowlist' but groupAllowFrom is empty — unreachable or misconfigured"
  fi
else
  fail "channels.telegram.groupPolicy == '${TG_GROUP_POLICY}'; expected 'disabled' or 'allowlist'"
fi

# ── Summary ───────────────────────────────────────────────────────────────────
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Results: ${PASS} passed, ${FAIL} failed"
if [[ "${FAIL}" -gt 0 ]]; then
  echo ""
  echo "Contract violations:"
  for err in "${ERRORS[@]}"; do
    echo "  • ${err}"
  done
  echo ""
  echo "Reference: ${CONTRACT}"
  exit 1
fi
echo "Channel contract satisfied ✓"
exit 0
