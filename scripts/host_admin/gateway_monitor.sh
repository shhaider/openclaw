#!/usr/bin/env bash
# gateway_monitor.sh — Self-healing gateway monitor
# Stored in: /home/claw/clawd/scripts/host_admin/ (git-tracked, never wiped)
# Design principles:
#   1. Scripts in git repo, not .openclaw (which gets reset)
#   2. Telegram notification via direct bot API curl (no openclaw needed)
#   3. Restart first, Codex only if restart fails
#   4. Lockfile prevents dispatch storm
#   5. No dependency on the thing being monitored

set -euo pipefail

GATEWAY_URL="http://127.0.0.1:18790"
CHAT_ID="6313999288"
BOT_TOKEN_FILE="/home/claw/.openclaw/.env"
LOCK_FILE="/tmp/gateway_monitor.lock"
LOCK_STALE_SECS=600   # 10 min — if Codex dispatch hangs, unlock after this
RETRY_COUNT=3
RETRY_WAIT=8
LOG_TAG="gateway-monitor"

log() { logger -t "$LOG_TAG" "$*" || true; echo "[$(date -u +%Y-%m-%dT%H:%M:%SZ)] $*" >&2; }

get_bot_token() {
  grep -m1 '^TELEGRAM_BOT_TOKEN=' "$BOT_TOKEN_FILE" 2>/dev/null | cut -d= -f2- | tr -d '"' || echo ""
}

tg_notify() {
  local msg="$1"
  local token; token="$(get_bot_token)"
  [[ -z "$token" ]] && { log "No Telegram token found, skipping notify"; return; }
  curl -s --max-time 10 \
    "https://api.telegram.org/bot${token}/sendMessage" \
    -d "chat_id=${CHAT_ID}" \
    -d "text=${msg}" \
    -d "parse_mode=Markdown" >/dev/null 2>&1 || log "Telegram notify failed (non-fatal)"
}

gateway_up() {
  curl -s --max-time 5 -o /dev/null -w "%{http_code}" "$GATEWAY_URL/" 2>/dev/null | grep -qE "^[23]"
}

acquire_lock() {
  # Stale lock cleanup
  if [[ -f "$LOCK_FILE" ]]; then
    local age=$(( $(date +%s) - $(stat -c %Y "$LOCK_FILE" 2>/dev/null || echo 0) ))
    if [[ $age -gt $LOCK_STALE_SECS ]]; then
      log "Stale lock ($age sec old), removing"
      rm -f "$LOCK_FILE"
    else
      log "Lock held ($age sec old), skipping this cycle"
      exit 0
    fi
  fi
  touch "$LOCK_FILE"
}

dispatch_codex() {
  log "Dispatching Codex autopilot to diagnose/fix gateway"
  local task='{"prompt":"The openclaw-gateway service appears to be down or unhealthy. Run: systemctl --user status openclaw-gateway.service; journalctl --user -u openclaw-gateway.service -n 50 --no-pager. Diagnose the root cause and fix it. Then verify with: curl -s http://127.0.0.1:18790/ and confirm the service is active. Use YOLO mode.", "model":"claude-sonnet-4-5"}'
  if [[ -x "/home/claw/clawd/scripts/bridge/cowork_submit.sh" ]]; then
    /home/claw/clawd/scripts/bridge/cowork_submit.sh "$task" >/dev/null 2>&1 && log "Codex task submitted via bridge" || log "Bridge dispatch failed"
  else
    log "Bridge not available — attempting direct codex exec"
    codex exec --dangerously-skip-permissions-check \
      "systemctl --user status openclaw-gateway.service && systemctl --user restart openclaw-gateway.service" \
      >/dev/null 2>&1 || true
  fi
}

# ── Main ──────────────────────────────────────────────────────────────────────

# Fast path — gateway is up, nothing to do
if gateway_up; then
  exit 0
fi

log "Gateway check failed — entering recovery sequence"

# Retry a few times before acting (rules out transient network blips)
for i in $(seq 1 $RETRY_COUNT); do
  sleep $RETRY_WAIT
  if gateway_up; then
    log "Gateway recovered on retry $i — no action needed"
    exit 0
  fi
  log "Retry $i/$RETRY_COUNT: still down"
done

# Gateway is genuinely down — acquire lock to prevent storm
acquire_lock

log "Gateway confirmed down after $RETRY_COUNT retries — attempting systemd restart"
tg_notify "⚠️ *Gateway down* — attempting automatic restart..."

# Step 1: try systemctl restart
systemctl --user restart openclaw-gateway.service 2>/dev/null || true
sleep 15

if gateway_up; then
  log "Gateway recovered after systemd restart ✓"
  tg_notify "✅ *Gateway recovered* after auto-restart. No action needed."
  rm -f "$LOCK_FILE"
  exit 0
fi

# Step 2: restart didn't fix it — escalate to Codex
log "Restart did not recover gateway — escalating to Codex"
tg_notify "🚨 *Gateway still down* after restart. Dispatching Codex to diagnose and fix..."

dispatch_codex

log "Codex dispatched. Lock held for ${LOCK_STALE_SECS}s to prevent re-dispatch."
# Lock remains — will auto-expire after LOCK_STALE_SECS
# Codex will fix it; next monitor cycle will clear naturally once gateway is up
