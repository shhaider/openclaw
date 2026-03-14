#!/usr/bin/env bash
# ============================================================================
# oc-memory-smoke: LanceDB store+recall smoke test
# ============================================================================
# Tests that the OpenClaw memory-lancedb plugin can:
#   1. Connect to the LanceDB database
#   2. Store a memory entry (with OpenAI embedding)
#   3. Recall it via semantic vector search
#
# Exit codes:
#   0 = PASS
#   1 = FAIL
#   2 = SKIP (prerequisites not met)
#
# Prerequisites:
#   - Node.js v18+
#   - @lancedb/lancedb installed at /home/claw/openclaw-live-dev/node_modules/
#   - OPENAI_API_KEY set (or present in ~/.openclaw/openclaw.json env section)
#   - LanceDB directory at ~/.openclaw/memory/lancedb
# ============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
RUNNER="$SCRIPT_DIR/memory_smoke_runner.mjs"

LANCEDB_MOD="/home/claw/openclaw-live-dev/node_modules/@lancedb/lancedb"
DB_PATH="$HOME/.openclaw/memory/lancedb"
OPENCLAW_CFG="$HOME/.openclaw/openclaw.json"

echo "========================================"
echo " oc-memory-smoke: LanceDB smoke test"
echo "========================================"
echo ""

# ── Prerequisite checks ───────────────────────────────────────────────────────

SKIP_REASON=""

# Check Node.js
if ! command -v node &>/dev/null; then
  SKIP_REASON="Node.js not found in PATH"
fi

# Check runner script
if [[ -z "$SKIP_REASON" && ! -f "$RUNNER" ]]; then
  SKIP_REASON="Runner script not found: $RUNNER"
fi

# Check @lancedb/lancedb module
if [[ -z "$SKIP_REASON" && ! -d "$LANCEDB_MOD" ]]; then
  SKIP_REASON="@lancedb/lancedb not found at $LANCEDB_MOD"
fi

# Check LanceDB data directory
if [[ -z "$SKIP_REASON" && ! -d "$DB_PATH" ]]; then
  SKIP_REASON="LanceDB database not found at $DB_PATH"
fi

# Check OpenAI API key (env var or openclaw.json)
OPENAI_API_KEY="${OPENAI_API_KEY:-}"
if [[ -z "$OPENAI_API_KEY" && -f "$OPENCLAW_CFG" ]]; then
  OPENAI_API_KEY="$(python3 -c "
import json, sys
d = json.load(open('$OPENCLAW_CFG'))
k = d.get('env', {}).get('OPENAI_API_KEY', '')
print(k)
" 2>/dev/null || true)"
fi
if [[ -z "$SKIP_REASON" && -z "$OPENAI_API_KEY" ]]; then
  SKIP_REASON="OPENAI_API_KEY not set and not found in $OPENCLAW_CFG"
fi

# ── Handle SKIP ───────────────────────────────────────────────────────────────

if [[ -n "$SKIP_REASON" ]]; then
  echo "SKIP: $SKIP_REASON"
  echo ""
  echo "Setup instructions:"
  echo "  1. Install OpenClaw live-dev: ensure /home/claw/openclaw-live-dev exists"
  echo "     and run: cd /home/claw/openclaw-live-dev && npm install"
  echo "  2. Enable memory-lancedb plugin in ~/.openclaw/openclaw.json:"
  echo '     "plugins": { "slots": { "memory": "memory-lancedb" }, ... }'
  echo "  3. Set OPENAI_API_KEY in environment or ~/.openclaw/openclaw.json env section"
  echo "  4. Start OpenClaw gateway once to initialize the LanceDB tables"
  echo "     (or run: openclaw gateway start)"
  echo ""
  echo "See docs/memory-smoke-findings.md for full analysis."
  exit 2
fi

# ── Run the Node.js smoke test ────────────────────────────────────────────────

echo "Prerequisites:"
echo "  [✓] Node.js: $(node --version)"
echo "  [✓] @lancedb/lancedb: $LANCEDB_MOD"
echo "  [✓] LanceDB DB: $DB_PATH"
echo "  [✓] OPENAI_API_KEY: ${OPENAI_API_KEY:0:10}..."
echo ""

# Export the key so the runner can pick it up from env
export OPENAI_API_KEY

EXIT_CODE=0
node "$RUNNER" || EXIT_CODE=$?

echo ""
if [[ $EXIT_CODE -eq 0 ]]; then
  echo "SMOKE TEST: PASS"
elif [[ $EXIT_CODE -eq 2 ]]; then
  echo "SMOKE TEST: SKIP"
else
  echo "SMOKE TEST: FAIL (exit code $EXIT_CODE)"
fi

exit $EXIT_CODE
