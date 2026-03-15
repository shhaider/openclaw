#!/usr/bin/env bash
# gateway_monitor.sh — Self-healing gateway monitor
# Stored: /home/claw/clawd/scripts/host_admin/ (git-tracked)

set -euo pipefail

GATEWAY_URL="http://127.0.0.1:18790"
CHAT_ID="6313999288"
BOT_TOKEN_FILE="/home/claw/.openclaw/.env"
LOCK_FILE="/tmp/gateway_monitor.lock"
LOCK_MAX_AGE=900    # 15 min hard ceiling — give whichever agent is running time to finish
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
  [[ -z "$token" ]] && { log "No Telegram token, skipping notify"; return; }
  curl -s --max-time 10 \
    "https://api.telegram.org/bot${token}/sendMessage" \
    -d "chat_id=${CHAT_ID}" \
    -d "text=${msg}" \
    -d "parse_mode=Markdown" >/dev/null 2>&1 || log "Telegram notify failed (non-fatal)"
}

gateway_up() {
  curl -s --max-time 5 -o /dev/null -w "%{http_code}" "$GATEWAY_URL/" 2>/dev/null | grep -qE "^[23]"
}

# Fast path — gateway is up
if gateway_up; then
  # If lock exists and gateway is now up, clear it (Codex fixed it or it self-recovered)
  if [[ -f "$LOCK_FILE" ]]; then
    log "Gateway recovered — releasing lock"
    tg_notify "✅ *Gateway back online*. Auto-recovery complete."
    rm -f "$LOCK_FILE"
  fi
  exit 0
fi

log "Gateway check failed — entering recovery sequence"

# Retry a few times (rules out transient blips)
for i in $(seq 1 $RETRY_COUNT); do
  sleep $RETRY_WAIT
  if gateway_up; then
    log "Gateway recovered on retry $i — no action needed"
    exit 0
  fi
  log "Retry $i/$RETRY_COUNT: still down"
done

# Check lock — if held, Codex is already working on it
if [[ -f "$LOCK_FILE" ]]; then
  local_age=$(( $(date +%s) - $(stat -c %Y "$LOCK_FILE" 2>/dev/null || echo 0) ))
  if [[ $local_age -lt $LOCK_MAX_AGE ]]; then
    log "Lock held (${local_age}s) — Codex already dispatched, waiting"
    exit 0
  else
    log "Lock expired after ${local_age}s — gateway still down, re-escalating"
    rm -f "$LOCK_FILE"
  fi
fi

touch "$LOCK_FILE"

log "Gateway down after retries — attempting systemd restart"
tg_notify "⚠️ *Gateway down* — attempting automatic restart\.\.\."

systemctl --user restart openclaw-gateway.service 2>/dev/null || true
sleep 15

if gateway_up; then
  log "Gateway recovered after systemd restart ✓"
  tg_notify "✅ *Gateway auto-restarted* and is back online\."
  rm -f "$LOCK_FILE"
  exit 0
fi

# Pre-flight check for known agent-induced config breaks
log "Running pre-flight checks for known break patterns"
if [[ -x "/home/claw/clawd/scripts/ops/litellm-protect.sh" ]]; then
  if ! /home/claw/clawd/scripts/ops/litellm-protect.sh 2>&1 | grep -q "is correctly locked"; then
    log "LITELLM config was broken and auto-reverted"
    if gateway_up; then
      log "Gateway recovered after litellm fix"
      tg_notify "🔧 *Gateway recovered* — auto-fixed LITELLM config.\nLock in place to prevent regression."
      rm -f "$LOCK_FILE"
      exit 0
    fi
  fi
fi

# Restart didn't work — escalate to Codex
log "Restart failed — escalating to Codex"
tg_notify "🚨 *Gateway still down* after restart\. Dispatching Codex to diagnose\.\.\."

if [[ -x "/home/claw/clawd/scripts/bridge/cowork_submit.sh" ]]; then
  TASK='{"prompt":"openclaw-gateway is down. Run: systemctl --user status openclaw-gateway.service && journalctl --user -u openclaw-gateway.service -n 50 --no-pager. Diagnose and fix it. Verify with: curl -s http://127.0.0.1:18790/"}'
  /home/claw/clawd/scripts/bridge/cowork_submit.sh "$TASK" >/dev/null 2>&1 \
    && log "Codex task submitted via bridge" \
    || log "Bridge submit failed"
else
  log "Bridge not available"
fi
# Lock stays until next cycle where gateway_up() clears it
