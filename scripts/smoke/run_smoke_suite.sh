#!/usr/bin/env bash
# =============================================================================
# OpenClaw Baseline Smoke Suite
# scripts/smoke/run_smoke_suite.sh
#
# Runs all baseline smoke tests. Outputs one [PASS]/[FAIL] line per test.
# Exit code: 0 = all pass, 1 = any fail.
#
# Usage:
#   bash scripts/smoke/run_smoke_suite.sh [--json]
#
# Add new tests by defining a smoke_test_* function and registering it in
# SMOKE_TESTS at the bottom of this file. See README.md for details.
# =============================================================================

set -euo pipefail

# --- config ------------------------------------------------------------------
OPENCLAW_CONFIG="${OPENCLAW_CONFIG:-$HOME/.openclaw/openclaw.json}"
WORKSPACE="${WORKSPACE:-/home/claw/clawd}"
GATEWAY_PORT="${GATEWAY_PORT:-18790}"
PASS=0
FAIL=0
OUTPUT_JSON="${1:-}"

# --- helpers -----------------------------------------------------------------
COLOR_PASS="\033[0;32m"
COLOR_FAIL="\033[0;31m"
COLOR_RESET="\033[0m"

_pass() {
  local name="$1" detail="${2:-}"
  PASS=$((PASS + 1))
  if [[ -t 1 ]]; then
    printf "${COLOR_PASS}[PASS]${COLOR_RESET} %s%s\n" "$name" "${detail:+ — $detail}"
  else
    printf "[PASS] %s%s\n" "$name" "${detail:+ — $detail}"
  fi
}

_fail() {
  local name="$1" detail="${2:-}"
  FAIL=$((FAIL + 1))
  if [[ -t 1 ]]; then
    printf "${COLOR_FAIL}[FAIL]${COLOR_RESET} %s%s\n" "$name" "${detail:+ — $detail}"
  else
    printf "[FAIL] %s%s\n" "$name" "${detail:+ — $detail}"
  fi
}

_run_test() {
  local name="$1"
  local fn="smoke_test_$2"
  if "$fn" "$name" 2>/dev/null; then
    : # pass/fail printed inside fn
  else
    _fail "$name" "test function exited non-zero unexpectedly"
  fi
}

# --- smoke tests -------------------------------------------------------------

# TEST: config-read
# Verify openclaw.json exists and is valid JSON.
smoke_test_config_read() {
  local name="$1"
  if [[ ! -f "$OPENCLAW_CONFIG" ]]; then
    _fail "$name" "config file not found: $OPENCLAW_CONFIG"
    return 0
  fi
  if python3 -c "import json,sys; json.load(open(sys.argv[1]))" "$OPENCLAW_CONFIG" 2>/dev/null; then
    local keys
    keys=$(python3 -c "import json,sys; d=json.load(open(sys.argv[1])); print(len(d))" "$OPENCLAW_CONFIG")
    _pass "$name" "valid JSON with $keys top-level keys"
  else
    _fail "$name" "config file is not valid JSON: $OPENCLAW_CONFIG"
  fi
}

# TEST: config-write
# Write a temp JSON file and read it back without corruption.
smoke_test_config_write() {
  local name="$1"
  local tmp
  tmp=$(mktemp /tmp/openclaw-smoke-XXXXXX.json)
  local payload='{"smoke_test":true,"ts":"'"$(date -u +%Y-%m-%dT%H:%M:%SZ)"'"}'
  echo "$payload" > "$tmp"
  local readback
  readback=$(cat "$tmp")
  rm -f "$tmp"
  if [[ "$readback" == "$payload" ]]; then
    _pass "$name" "write+read roundtrip OK"
  else
    _fail "$name" "readback mismatch (got: $readback)"
  fi
}

# TEST: gateway-process
# Verify the gateway is running: check bound port or process.
smoke_test_gateway_process() {
  local name="$1"
  # Check if something is listening on the gateway port
  if ss -tlnp 2>/dev/null | grep -q ":${GATEWAY_PORT}"; then
    local pid
    pid=$(ss -tlnp 2>/dev/null | grep ":${GATEWAY_PORT}" | grep -oP 'pid=\K[0-9]+' | head -1 || true)
    _pass "$name" "port ${GATEWAY_PORT} listening${pid:+ (pid=$pid)}"
    return 0
  fi
  # Fallback: check for openclaw-gatewa process
  if pgrep -x "openclaw-gatewa" >/dev/null 2>&1 || pgrep -f "openclaw.*gateway" >/dev/null 2>&1; then
    _pass "$name" "gateway process found (port probe failed)"
    return 0
  fi
  _fail "$name" "nothing listening on port ${GATEWAY_PORT} and no gateway process found"
}

# TEST: channel-telegram
# Verify Telegram channel is configured in openclaw.json (dry-run, no send).
smoke_test_channel_telegram() {
  local name="$1"
  if [[ ! -f "$OPENCLAW_CONFIG" ]]; then
    _fail "$name" "config file not found"
    return 0
  fi
  local tg_present
  tg_present=$(python3 -c "
import json, sys
d = json.load(open(sys.argv[1]))
channels = d.get('channels', {})
has_tg = 'telegram' in channels
bot_token_key = channels.get('telegram', {}).get('botToken') or channels.get('telegram', {}).get('token') or ''
# Also check the telegram state dir
import os
tg_dir = os.path.expanduser('~/.openclaw/telegram')
has_tg_dir = os.path.isdir(tg_dir)
print('yes' if (has_tg or has_tg_dir) else 'no')
print('dir=' + str(has_tg_dir))
print('cfg=' + str(has_tg))
" "$OPENCLAW_CONFIG" 2>/dev/null)
  local first_line
  first_line=$(echo "$tg_present" | head -1)
  if [[ "$first_line" == "yes" ]]; then
    _pass "$name" "Telegram channel configured ($(echo "$tg_present" | tail -2 | tr '\n' ' '))"
  else
    _fail "$name" "Telegram channel not found in config or state dir"
  fi
}

# TEST: memory-roundtrip
# Verify memory SQLite DBs are readable and contain expected schema.
smoke_test_memory_roundtrip() {
  local name="$1"
  local mem_dir="$HOME/.openclaw/memory"
  if [[ ! -d "$mem_dir" ]]; then
    _fail "$name" "memory dir not found: $mem_dir"
    return 0
  fi
  local db_count
  db_count=$(find "$mem_dir" -name "*.sqlite" 2>/dev/null | wc -l)
  if [[ "$db_count" -eq 0 ]]; then
    _fail "$name" "no .sqlite files in $mem_dir"
    return 0
  fi
  # Pick first DB and verify schema (chunks table must exist)
  local first_db
  first_db=$(find "$mem_dir" -name "*.sqlite" | head -1)
  local has_chunks
  has_chunks=$(python3 -c "
import sqlite3, sys
db = sqlite3.connect(sys.argv[1])
tables = [r[0] for r in db.execute(\"SELECT name FROM sqlite_master WHERE type='table'\").fetchall()]
print('yes' if 'chunks' in tables else 'no')
print(','.join(tables[:5]))
" "$first_db" 2>/dev/null)
  local ok
  ok=$(echo "$has_chunks" | head -1)
  local tlist
  tlist=$(echo "$has_chunks" | tail -1)
  if [[ "$ok" == "yes" ]]; then
    _pass "$name" "$db_count DBs found; $(basename "$first_db") has tables: $tlist"
  else
    _fail "$name" "chunks table missing in $first_db (tables: $tlist)"
  fi
}

# TEST: cron-list
# Verify the cron jobs file is readable and valid JSON with a jobs array.
smoke_test_cron_list() {
  local name="$1"
  local cron_file="$HOME/.openclaw/cron/jobs.json"
  if [[ ! -f "$cron_file" ]]; then
    _fail "$name" "cron jobs file not found: $cron_file"
    return 0
  fi
  local result
  result=$(python3 -c "
import json, sys
d = json.load(open(sys.argv[1]))
jobs = d.get('jobs', [])
enabled = sum(1 for j in jobs if j.get('enabled', False))
print(f'{len(jobs)} jobs ({enabled} enabled)')
" "$cron_file" 2>/dev/null)
  if [[ -n "$result" ]]; then
    _pass "$name" "$result"
  else
    _fail "$name" "could not parse cron jobs file as JSON"
  fi
}

# TEST: workspace-read
# Verify AGENTS.md is readable in the workspace.
smoke_test_workspace_read() {
  local name="$1"
  local target="$WORKSPACE/AGENTS.md"
  if [[ ! -f "$target" ]]; then
    _fail "$name" "file not found: $target"
    return 0
  fi
  local lines
  lines=$(wc -l < "$target" 2>/dev/null || echo 0)
  local size
  size=$(wc -c < "$target" 2>/dev/null || echo 0)
  if [[ "$lines" -gt 0 ]]; then
    _pass "$name" "$target readable ($lines lines, $size bytes)"
  else
    _fail "$name" "file exists but appears empty: $target"
  fi
}

# =============================================================================
# SMOKE_TESTS: ordered list of "display name:function_suffix" pairs.
# Add new tests here. Function must be named smoke_test_<suffix>.
# =============================================================================
SMOKE_TESTS=(
  "config-read:config_read"
  "config-write:config_write"
  "gateway-process:gateway_process"
  "channel-telegram:channel_telegram"
  "memory-roundtrip:memory_roundtrip"
  "cron-list:cron_list"
  "workspace-read:workspace_read"
)

# --- main --------------------------------------------------------------------
main() {
  echo "OpenClaw Smoke Suite — $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "Workspace: $WORKSPACE | Config: $OPENCLAW_CONFIG | Gateway port: $GATEWAY_PORT"
  echo "---"

  for entry in "${SMOKE_TESTS[@]}"; do
    local display="${entry%%:*}"
    local suffix="${entry##*:}"
    _run_test "$display" "$suffix"
  done

  local total=$((PASS + FAIL))
  echo "---"
  echo "Smoke suite: $PASS/$total passed"

  if [[ "$FAIL" -gt 0 ]]; then
    exit 1
  fi
  exit 0
}

main "$@"
