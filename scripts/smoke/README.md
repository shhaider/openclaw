# OpenClaw Baseline Smoke Suite

`scripts/smoke/run_smoke_suite.sh` — verifies core OpenClaw functionality.

## Usage

```bash
bash scripts/smoke/run_smoke_suite.sh
```

Output example:
```
OpenClaw Smoke Suite — 2026-03-14T04:30:00Z
Workspace: /home/claw/clawd | Config: ~/.openclaw/openclaw.json | Gateway port: 18790
---
[PASS] config-read — valid JSON with 17 top-level keys
[PASS] config-write — write+read roundtrip OK
[PASS] gateway-process — port 18790 listening (pid=1466703)
[PASS] channel-telegram — Telegram channel configured (dir=True cfg=True)
[PASS] memory-roundtrip — 10 DBs found; echo.sqlite has tables: meta,files,chunks,embedding_cache,chunks_fts
[PASS] cron-list — 1 jobs (1 enabled)
[PASS] workspace-read — /home/claw/clawd/AGENTS.md readable (243 lines, 10468 bytes)
---
Smoke suite: 7/7 passed
```

Exit code: `0` = all pass, `1` = any fail.

## Environment overrides

| Variable | Default | Description |
|---|---|---|
| `OPENCLAW_CONFIG` | `~/.openclaw/openclaw.json` | Path to main config file |
| `WORKSPACE` | `/home/claw/clawd` | Path to clawd workspace root |
| `GATEWAY_PORT` | `18790` | Gateway TCP port to probe |

## Tests

### `config-read`
**What it checks:** `~/.openclaw/openclaw.json` exists and is valid JSON.

**Why it matters:** A corrupted or missing config causes silent failures across all OpenClaw commands.

**Expected:** File parses with `json.load` without error.

---

### `config-write`
**What it checks:** The filesystem can write and read back a temp JSON file without corruption.

**Why it matters:** Catches disk-full or permissions problems that would corrupt config saves.

**Expected:** Written payload matches readback exactly. Temp file is deleted after test.

---

### `gateway-process`
**What it checks:** The OpenClaw gateway is running by probing its TCP port (default `18790`) or checking for a gateway process.

**Why it matters:** All agent turns, tool calls, and channel routing flow through the gateway. A dead gateway = complete loss of functionality.

**Expected:** `ss -tlnp` shows a listener on `$GATEWAY_PORT` OR `pgrep` finds `openclaw-gatewa`/`openclaw.*gateway`.

---

### `channel-telegram`
**What it checks:** Telegram channel is configured — either as a key in `openclaw.json` `channels` section or via the `~/.openclaw/telegram/` state directory.

**Why it matters:** Telegram is the primary user-facing channel. Missing config means the bot can't receive or route messages.

**Expected:** `channels.telegram` present in config OR `~/.openclaw/telegram/` directory exists.

**Note:** This is a **dry-run** — no messages are sent.

---

### `memory-roundtrip`
**What it checks:** Memory SQLite databases exist in `~/.openclaw/memory/` and contain the expected `chunks` table schema.

**Why it matters:** Memory is used for long-term context persistence. Corrupt or missing DBs break `memory_recall` and `memory_store` tools.

**Expected:** At least one `.sqlite` file found, and the first DB has a `chunks` table.

---

### `cron-list`
**What it checks:** `~/.openclaw/cron/jobs.json` exists, is valid JSON, and contains a `jobs` array.

**Why it matters:** The cron scheduler drives orchestration cycles. A broken cron config = no background automation.

**Expected:** File parses with a countable `jobs` array. Count is reported (enabled vs total).

---

### `workspace-read`
**What it checks:** `/home/claw/clawd/AGENTS.md` is readable and non-empty.

**Why it matters:** AGENTS.md is the primary workspace operating policy. If it's missing or empty, all sessions bootstrap with no operating context.

**Expected:** File exists with > 0 lines.

---

## Adding new tests

1. Define a function named `smoke_test_<suffix>` in `run_smoke_suite.sh`.
   - Call `_pass "test-name" "optional detail"` or `_fail "test-name" "reason"`.
   - Return `0` from the function in both cases (pass/fail is tracked internally).

2. Register it in the `SMOKE_TESTS` array:
   ```bash
   SMOKE_TESTS=(
     ...
     "my-test-display-name:my_suffix"
   )
   ```

3. Test it:
   ```bash
   bash scripts/smoke/run_smoke_suite.sh
   ```

### Example: adding a test for the WebSocket gateway response

```bash
smoke_test_gateway_ws() {
  local name="$1"
  # Try a quick WebSocket ping (requires wscat or websocat)
  if ! command -v websocat &>/dev/null; then
    _fail "$name" "websocat not installed"
    return 0
  fi
  local result
  result=$(echo '{"type":"ping"}' | websocat -n "ws://127.0.0.1:${GATEWAY_PORT}" 2>&1 | head -1)
  if echo "$result" | grep -q "pong"; then
    _pass "$name" "WebSocket ping→pong OK"
  else
    _fail "$name" "unexpected response: $result"
  fi
}

SMOKE_TESTS=(
  ...
  "gateway-ws:gateway_ws"
)
```

## CI integration

```yaml
# .github/workflows/smoke.yml (example)
- name: Run smoke suite
  run: bash scripts/smoke/run_smoke_suite.sh
```

Or in a cron job:
```bash
0 * * * * bash /home/claw/clawd/scripts/smoke/run_smoke_suite.sh >> /tmp/smoke.log 2>&1
```
