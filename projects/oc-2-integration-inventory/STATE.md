# STATE.md — oc-2-integration-inventory

**Status:** DONE  
**Completed:** 2026-03-14T00:44 UTC  
**Team:** T5

## Artifacts

| Artifact | Path | Description |
|----------|------|-------------|
| INTEGRATION_INVENTORY.md | `projects/oc-2-integration-inventory/INTEGRATION_INVENTORY.md` | Full integration and channel inventory |
| STATE.md | `projects/oc-2-integration-inventory/STATE.md` | This file |

## Data Sources Inspected
- `/home/claw/.openclaw/openclaw.json` — main config (channels, plugins, models, agents, gateway, cron, tools, auth)
- `/home/claw/.openclaw/secrets.json` — secret key presence (values not logged)
- `/home/claw/.openclaw/backups/20260313T224132Z-prephase-user/jobs.json` — cron job definitions + state
- `/home/claw/.openclaw/workspace/runtime/control_state.json` — live cron run state
- `/home/claw/.openclaw/devices/paired.json` + `pending.json` — node/device connections
- `/home/claw/.openclaw/gog/credentials.json` — Google Workspace OAuth credentials
- `/home/claw/openclaw-live-dev/extensions/` — installed extension list (40 extensions)
- `/home/claw/.npm-global/lib/node_modules/openclaw/skills/` — installed skills (52 skills)
- `curl http://127.0.0.1:4010/health` — LiteLLM local proxy liveness check

## Key Findings
- Only **Telegram** is an active channel (1 of 18 installed)
- **8 cron jobs** all enabled; 3 running every 15m, 5 on cron schedules
- **40 extensions** installed in live-dev path; only **memory-lancedb** has an active plugin entry
- **4 LLM providers** active: Anthropic, OpenAI Codex (OAuth), LiteLLM (local proxy), OpenRouter
- **No paired nodes/devices** (files exist but contain null data)
- **LiteLLM proxy** running at `127.0.0.1:4010` (confirmed responding, auth required)
- **Google Workspace** credentials present but active token freshness unknown
