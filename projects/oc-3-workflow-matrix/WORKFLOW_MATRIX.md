# OpenClaw Workflow Matrix — Sprint 1 / oc-3
**Audit Date:** 2026-03-14T02:18 UTC  
**Host:** ubuntu-8gb-hel1-1  
**Source:** Config files, process checks, cron run logs — no live messages sent.

---

## Summary

| Workflow | Status | Evidence | Notes |
|---|---|---|---|
| Telegram channel | WORKING | Configured + active sessions | DM allowlist: 6313999288 |
| Webchat | PARTIAL | Active soak session exists | No explicit channel config in openclaw.json |
| Google Workspace (gog) | PARTIAL | CLI installed + creds present | Not a plugin entry; no plugin config |
| Cron: softspot-orchestration-cycle | WORKING | lastRunStatus=ok, 0 errors, last run 02:01 UTC | Had 2 timeouts ~3h ago; recovered |
| Cron: softspot-health-watchdog | BROKEN | consecutiveErrors=4, timed out each run | Last 3 runs: timeout at 01:39, 01:54, 02:09 UTC |
| Cron: softspot-roadmap-tracker | UNTESTED | Never run (no lastRunStatus) | Next scheduled: 2026-03-14T08:00Z |
| Cron: weekly-tier45-review | UNTESTED | Never run (no lastRunStatus) | Next scheduled: 2026-03-17T12:00Z |
| Cron: md-reference-watchdog | WORKING | lastRunStatus=ok, 0 errors | Next run: 2026-03-14T06:02Z |
| Cron: commitments-watchdog | WORKING | lastRunStatus=ok, 0 errors | Next run: 2026-03-14T06:15Z |
| Cron: commitments-llm-watchdog | WORKING | lastRunStatus=ok, 0 errors, last run 02:10 UTC | Runs every ~5min |
| Cron: commitment-message-audit | WORKING | lastRunStatus=ok, 0 errors | Next run: 2026-03-14T06:30Z |
| LiteLLM proxy (port 4010) | PARTIAL | Port listening, process pid=1278352 | /health returns 401 — no API key passed |
| Extension: acpx | WORKING | In plugins.allow + custom load path configured | Load path: /home/claw/openclaw-live-dev/extensions/acpx |
| Extension: telegram | WORKING | In plugins.allow + channel enabled=true | DMPolicy allowlist active |
| Extension: memory-lancedb | WORKING | Configured in plugins.entries, LanceDB data files exist | autoCapture/autoRecall=true |
| Extension: voice-call | UNTESTED | In plugins.allow, extension dir exists | No plugins.entries config; no .openclaw voice dirs |
| Memory (LanceDB data) | WORKING | /home/claw/.openclaw/memory/lancedb/memories.lance exists with data | Embedding: text-embedding-3-small via OpenAI |
| Bridge: softspot-5 worker | WORKING | PID 856380 alive | team_worker.pid present and process live |
| Bridge: softspot-7 worker | WORKING | PID 856410 alive | team_worker.pid present and process live |
| Bridge: softspot-1 worker | BROKEN | No team_worker.pid file | Worker not running |
| Bridge: softspot-2 worker | BROKEN | No team_worker.pid file | Worker not running |
| Bridge: softspot-3 worker | BROKEN | No team_worker.pid file | Worker not running |
| Bridge: softspot-4 worker | BROKEN | No team_worker.pid file | Worker not running |
| Bridge: softspot-6 worker | BROKEN | No team_worker.pid file | Worker not running |

---

## Detail: Telegram Channel

- **Config:** `channels.telegram.enabled = true`
- **DM Policy:** allowlist — only UID `6313999288`
- **Group Policy:** disabled
- **Streaming:** partial
- **Sessions:** 388 total session files in `/home/claw/.openclaw/agents/main/sessions/`; recent timestamps at 2026-03-14T02:18 UTC confirm active use
- **Status: WORKING**

---

## Detail: Webchat

- **Config:** Webchat is NOT in `openclaw.json` `.channels` (only `telegram` present)
- **Evidence of use:** Session `55284ddb-efaf-4c60-9431-8273494db6fe.jsonl` with `channel=webchat`, key `agent:main:soak:20260314`, last updated 2026-03-14T01:54 UTC; 41,904 tokens used
- **Status: PARTIAL** — soak/test session active, but channel not formally configured

---

## Detail: Google Workspace (gog)

- **CLI:** Found at `/home/claw/.npm-global/bin/gog`
- **Credentials:** `/home/claw/.openclaw/gog/credentials.json` — exists
- **Plugin config:** Not in `openclaw.json` (no `gog` entry in plugins.allow or plugins.entries)
- **Status: PARTIAL** — CLI + creds present; no OpenClaw plugin integration

---

## Detail: Cron Jobs (8 configured)

All jobs in `/home/claw/.openclaw/cron/jobs.json` (crons field in openclaw.json is null — crons managed separately).

| Job ID (short) | Name | Enabled | Last Status | Consecutive Errors | Next Run |
|---|---|---|---|---|---|
| bf38d190 | softspot-orchestration-cycle | ✅ | ok | 0 | 2026-03-14T02:26Z |
| efeecbcc | softspot-health-watchdog | ✅ | **error** | **4** | 2026-03-14T02:24Z |
| 60246b1c | softspot-roadmap-tracker | ✅ | null (never run) | null | 2026-03-14T08:00Z |
| 7ca20566 | weekly-tier45-review | ✅ | null (never run) | null | 2026-03-17T12:00Z |
| 6fc4c060 | md-reference-watchdog | ✅ | ok | 0 | 2026-03-14T06:02Z |
| 57201288 | commitments-watchdog | ✅ | ok | 0 | 2026-03-14T06:15Z |
| 6dd31125 | commitments-llm-watchdog | ✅ | ok | 0 | 2026-03-14T02:24Z |
| d1eadaaf | commitment-message-audit | ✅ | ok | 0 | 2026-03-14T06:30Z |

**Notable issue:** `softspot-health-watchdog` has been timing out (120s limit) for 4 consecutive runs from 01:39–02:09 UTC. Likely hitting a slow/blocked subprocess or LLM call inside the job.

`softspot-orchestration-cycle` had 2 timeouts earlier (bf38d190 run file shows errors ~19:00 UTC) but recovered and last run at 02:01 UTC was ok with 299s duration (just under 300s timeout).

---

## Detail: LiteLLM Proxy

- **Port 4010:** Listening — `ss -tlnp` shows `litellm` process pid=1278352 bound to `127.0.0.1:4010`
- **Health check:** `curl http://127.0.0.1:4010/health` → HTTP 401 `{"error":{"message":"Authentication Error, No api key passed in.","type":"auth_error"}}`
- **Assessment:** Process is running; proxy is up. Health endpoint requires auth — this may be expected behavior. Actual model routing untested.
- **Status: PARTIAL** — process running, auth behavior unclear (may need `LITELLM_MASTER_KEY` header)

---

## Detail: OpenClaw Extensions

- **Extensions directory:** `/home/claw/openclaw-live-dev/extensions/` — 38 extensions installed
- **Plugins allow list:** `["acpx", "telegram", "memory-lancedb", "voice-call"]`
- **Plugin load paths:** `/home/claw/openclaw-live-dev/extensions/acpx` (custom)
- **Plugin entries (configured):** Only `memory-lancedb` has an explicit entry with config
- **voice-call:** In allow list, extension dir present (`/home/claw/openclaw-live-dev/extensions/voice-call/`), but no `plugins.entries` config and no voice data dirs in `.openclaw`
- **38 other extensions** (discord, slack, whatsapp, etc.) — installed but NOT in allow list; not loaded

---

## Detail: Memory (LanceDB)

- **Plugin:** `memory-lancedb` — enabled, autoCapture=true, autoRecall=true
- **Embedding model:** `text-embedding-3-small` via OpenAI API key (`${OPENAI_API_KEY}`)
- **Data files:** `/home/claw/.openclaw/memory/lancedb/memories.lance` — exists with data files
- **Status: WORKING**

---

## Detail: Bridge / Team Workers

- **Teams configured:** softspot-1 through softspot-7 (7 teams)
- **PID files present:** softspot-5, softspot-7 only
- **Live workers:** softspot-5 (PID 856380 alive), softspot-7 (PID 856410 alive)
- **No PID file / not running:** softspot-1, softspot-2, softspot-3, softspot-4, softspot-6
- **Assessment:** 5 of 7 team workers are down. Only 2 active. This may be intentional (idle teams) or a residual from past failures. The health watchdog that would catch this (`softspot-health-watchdog`) is itself broken (see cron section).

---

## Issues Requiring Attention

1. **`softspot-health-watchdog` cron** — 4 consecutive timeouts (120s). Needs investigation; likely a hung subprocess in the health check script.
2. **Bridge workers 1–4, 6** — No PID files. Either intentionally idle or workers crashed without cleanup.
3. **voice-call extension** — In allow list but unconfigured (no entries config). May fail at runtime if invoked.
4. **LiteLLM /health auth** — Health check requires API key; actual routing not validated.
5. **2 cron jobs never run** — `softspot-roadmap-tracker` and `weekly-tier45-review` have no run history.
