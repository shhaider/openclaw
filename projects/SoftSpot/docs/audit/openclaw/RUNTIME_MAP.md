# OpenClaw Runtime Map

> **Purpose**: Map all runtime surfaces, entry points, and state locations for OpenClaw.
> **Generated**: 2026-03-14T23:06 UTC | **Model**: openrouter/qwen/qwen3.5-35b-a3b

---

## Gateway Surface

### HTTP Endpoint
- **URL**: `http://127.0.0.1:18790/` [S: openclaw.json gateway.port = 18790, gateway.mode = "local", gateway.bind = "loopback"]
- **Mode**: local, loopback-only [S: openclaw.json]
- **Auth**: token-based (token redacted in config) [S: openclaw.json gateway.auth.mode = "token"]
- **Tailscale**: disabled [S: openclaw.json gateway.tailscale.mode = "off"]
- **HTTP Endpoints**:
  - `/responses`: enabled [S: openclaw.json gateway.http.endpoints.responses.enabled = true]

### Process Status
- **PID**: 3268039 [~model: ps output]
- **RSS**: ~1.2 GB [~model: control_state.json shows high memory usage]
- **Started**: ~20:41 UTC [~model: ps shows runtime from 20:41]

---

## Agent Sessions

### State Directory
- **Location**: `/home/claw/.openclaw/agents/` [S: directory exists with 19 agent subdirs]
- **Contents**: 19 agent directories (main, orion, lens, trace, infra, scribe, echo, code-*) [S: ls output]

### Session Scratchpads
- **Pattern**: `/home/claw/.openclaw/agents/<agent-id>/sessions/` [S: openclaw.json agents.list shows agentId -> agentDir mapping]
- **Example paths**:
  - `/home/claw/.openclaw/agents/main/sessions/`
  - `/home/claw/.openclaw/agents/orion/agent/sessions/`
  - `/home/claw/.openclaw/agents/lens/agent/sessions/`
  - `/home/claw/.openclaw/agents/infra/agent/sessions/`
  - `/home/claw/.openclaw/agents/scribe/agent/sessions/`
  - `/home/claw/.openclaw/agents/trace/agent/sessions/`
  - `/home/claw/.openclaw/agents/code-anthropic-t1/agent/sessions/`
  - ... (all 16 configured agents) [S: openclaw.json agents.list]

### Agent List (from openclaw.json)
| Agent ID | Workspace | Primary Model | Fallbacks |
|----------|-----------|---------------|-----------|
| main | /home/claw/clawd | anthropic/claude-sonnet-4-6 | openrouter/qwen/*, litellm/tier* |
| orion | /home/claw/clawd/agents/orion | anthropic/claude-sonnet-4-6 | openai-codex/gpt-5.2, litellm/tier2 |
| lens | /home/claw/clawd/agents/lens | anthropic/claude-sonnet-4-6 | openai-codex/gpt-5.2, litellm/tier2 |
| trace | /home/claw/clawd/agents/trace | anthropic/claude-opus-4-6 | openai-codex/gpt-5.3-codex, litellm/tier3 |
| infra | /home/claw/clawd/agents/infra | openai-codex/gpt-5.2 | litellm/tier2, anthropic/claude-sonnet-4-6 |
| scribe | /home/claw/clawd/agents/scribe | anthropic/claude-haiku-4-5 | openai-codex/gpt-5.1-codex-mini, litellm/tier1 |
| echo | /home/claw/clawd/agents/echo | litellm/tier1 | openai-codex/gpt-5.1-codex-mini, anthropic/claude-haiku-4-5 |
| code-anthropic-t1 | /home/claw/clawd/agents/code-anthropic-t1 | anthropic/claude-haiku-4-5 | openai-codex/gpt-5.1-codex-mini, litellm/tier1 |
| code-anthropic-t2 | /home/claw/clawd/agents/code-anthropic-t2 | anthropic/claude-sonnet-4-6 | openai-codex/gpt-5.2, litellm/tier2 |
| code-anthropic-t3 | /home/claw/clawd/agents/code-anthropic-t3 | anthropic/claude-opus-4-6 | openai-codex/gpt-5.3-codex, litellm/tier3 |
| code-openai-t1 | /home/claw/clawd/agents/code-openai-t1 | openai-codex/gpt-5.1-codex-mini | litellm/tier1, anthropic/claude-haiku-4-5 |
| code-openai-t2 | /home/claw/clawd/agents/code-openai-t2 | openai-codex/gpt-5.2 | litellm/tier2, anthropic/claude-sonnet-4-6 |
| code-openai-t3 | /home/claw/clawd/agents/code-openai-t3 | openai-codex/gpt-5.3-codex | litellm/tier3, anthropic/claude-opus-4-6 |
| code-litellm-t1 | /home/claw/clawd/agents/code-litellm-t1 | litellm/tier1 | openai-codex/gpt-5.1-codex-mini, anthropic/claude-haiku-4-5 |
| code-litellm-t2 | /home/claw/clawd/agents/code-litellm-t2 | litellm/tier2 | openai-codex/gpt-5.2, anthropic/claude-sonnet-4-6 |
| code-litellm-t3 | /home/claw/clawd/agents/code-litellm-t3 | litellm/tier3 | openai-codex/gpt-5.3-codex, anthropic/claude-opus-4-6 |

---

## Cron State

### Location
- **File**: `/home/claw/.openclaw/workspace/runtime/cron_state.json` [~model: memory recall mentions this file, but it does NOT exist - see error: ENOENT]
- **Actual state**: Cron state is tracked in `control_state.json` instead [S: control_state.json has `cron` section with 5 named jobs]

### Cron State in control_state.json
- **Location**: `/home/claw/.openclaw/workspace/runtime/control_state.json` [S: file exists]
- **Section**: `cron` object with 5 named jobs [S: control_state.json]
- **Jobs**:
  - `commitment-message-audit`: running since 2026-03-14T18:30:37Z [S: control_state.json]
  - `commitments-llm-watchdog`: warn - GitHub publish follow-up cron missing [S: control_state.json]
  - `commitments-watchdog`: warn - GitHub publish tasks 14+ min overdue [S: control_state.json]
  - `softspot-health-watchdog`: ok - all teams idle [S: control_state.json]
  - `softspot-orchestration-cycle`: ok - Cycle 44, all 7 teams active [S: control_state.json]

### Cron Configuration (openclaw.json)
- **Session retention**: 12h [S: openclaw.json cron.sessionRetention]
- **Run log**: max 3MB, keep last 1500 lines [S: openclaw.json cron.runLog]

---

## Control State Layer

### Primary File
- **Location**: `/home/claw/.openclaw/workspace/runtime/control_state.json` [S: file exists, 44KB]
- **Version**: 2 [S: control_state.json.version]
- **Last updated**: 2026-03-14T23:06:18.656Z [S: control_state.json.updatedAt]
- **Structure**:
  - `version`: 2
  - `updatedAt`: timestamp
  - `lastUserVisibleReplyAt`: 2026-03-14T19:35:42Z
  - `lastEmbeddedTimeoutAt`: 2026-03-14T16:58:42Z
  - `lastHeartbeatSummary`: GitHub publish tasks status
  - `activeTasks`: array of task objects
  - `blockedTasks`: array of blocked task objects
  - `recoveryHints`: array of strings
  - `visibleRecoveryNotes`: array of recovery note objects
  - `cron`: object with 5 named cron jobs
  - `events`: array of 60+ model-fallback events

### Audit Log
- **Location**: `/home/claw/.openclaw/workspace/runtime/control_plane_audit.jsonl` [S: file exists, 1.2MB]
- **Format**: JSONL (one JSON object per line)

---

## Logs

### Location
- **Directory**: `/home/claw/.openclaw/logs/` [S: directory exists]
- **Contents**: `config-audit.jsonl` (68KB) [S: ls output]

### Gateway Logs
- **Location**: Not explicitly configured, likely stdout/stderr to systemd journal [~model: gateway runs as systemd service]

---

## Gateway Configuration

### Primary Config
- **Location**: `/home/claw/.openclaw/openclaw.json` [S: file read successfully, 13KB]
- **Last touched**: 2026-03-14T09:41:08.668Z [S: openclaw.json.meta.lastTouchedAt]
- **Version**: 2026.3.8 [S: openclaw.json.meta.lastTouchedVersion]

### Key Sections
- `env`: API keys (ELEVENLABS, GEMINI, OPENAI) [S: openclaw.json]
- `auth`: Provider profiles (litellm, openai-codex, openrouter, openai) [S: openclaw.json]
- `models`: Model routing (litellm tier1/2/3, openai models) [S: openclaw.json]
- `agents`: Defaults and agent list (16 agents) [S: openclaw.json]
- `channels`: Telegram (enabled, allowlist) and Google Chat (enabled, open) [S: openclaw.json]
- `gateway`: Port 18790, local mode, loopback bind [S: openclaw.json]
- `session`: DM scope, reset policies, maintenance settings [S: openclaw.json]
- `cron`: Session retention, run log config [S: openclaw.json]
- `plugins`: ACpx, Telegram, memory-lancedb, voice-call, googlechat [S: openclaw.json]

---

## Entry Points

### Telegram
- **Channel ID**: 6313999288 [S: openclaw.json channels.telegram.allowFrom]
- **Policy**: allowlist-only for DMs, disabled for groups [S: openclaw.json channels.telegram]
- **Commands**: native + nativeSkills enabled [S: openclaw.json channels.telegram.commands]
- **Network override**: `autoSelectFamily=false`, `dnsResultOrder=ipv4first` [S: openclaw.json]
- **Streaming**: partial [S: openclaw.json channels.telegram.streaming]

### WebChat / Gateway
- **Endpoint**: `http://127.0.0.1:18790/` [S: openclaw.json]
- **Auth**: token-based [S: openclaw.json gateway.auth]
- **HTTP responses**: enabled at `/responses` endpoint [S: openclaw.json]

### Cron Jobs
- **Job list**:
  - `commitment-message-audit` [S: control_state.json]
  - `commitments-llm-watchdog` [S: control_state.json]
  - `commitments-watchdog` [S: control_state.json]
  - `softspot-health-watchdog` [S: control_state.json]
  - `softspot-orchestration-cycle` [S: control_state.json]
- **Delivery mode**: `none` (isolated, no direct output) [~model: memory recall]
- **Session target**: `isolated` [~model: memory recall]

### UI Servers (additional entry points)
- **openclaw-agent-ui-server**: vite preview on 127.0.0.1:5173 [~model: ps output]
- **openclaw-tool-call-viewer**: server.js on port 3847, reads from main agent sessions [~model: ps output]
- **openclaw-dashboard**: enabled service [~model: systemctl output]
- **openclaw-webui**: enabled service [~model: systemctl output]

---

## Lock Files

### Location
- **Directory**: `/home/claw/.openclaw/locks/` [S: directory exists]
- **Locks**:
  - `litellm-apiKey.lock` — prevents LITELLM config regression [S: ls output, file read]
  - **Contents**: `LOCKED: LITELLM_MASTER_KEY apiKey - must remain as env source` [S: lock file]
  - **Created**: 2026-03-14T20:36:16Z [S: lock file]

---

## Epistemic Tagging Reference

- `[S: <path or file>]` — sourced from a file read in this session
- `[~model]` — from training data or memory recall only; not verified in this session

---

## Quick Reference Table

| Surface | Location / URL | Owner | Write Access |
|---------|----------------|-------|--------------|
| Gateway config | `/home/claw/.openclaw/openclaw.json` | Gateway | operator + gateway itself |
| Agent sessions | `/home/claw/.openclaw/agents/<id>/sessions/` | Agent sessions | agent itself |
| Control state | `/home/claw/.openclaw/workspace/runtime/control_state.json` | Control-plane | gateway hooks |
| Cron state | embedded in control_state.json | Cron | gateway cron scheduler |
| Locks | `/home/claw/.openclaw/locks/` | operator | operator only |
| Logs | `/home/claw/.openclaw/logs/` | gateway | gateway itself |
| Entry points | Telegram, WebChat, cron | multi | users, system |

---

**Last updated**: 2026-03-14T23:06 UTC | **Next review**: On significant runtime changes
