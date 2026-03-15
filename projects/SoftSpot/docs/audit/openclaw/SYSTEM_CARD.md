# OpenClaw System Card

> **Purpose**: Single-source reality check for OpenClaw runtime state, ownership, guards, drift from MetaBuilder intent, and gaps vs target architecture.
> **Generated**: 2026-03-14T23:06 UTC | **Model**: openrouter/qwen/qwen3.5-35b-a3b

---

## Current Reality (What Exists TODAY)

### Gateway
- **Service**: `openclaw-gateway.service` [~model: systemctl output shows enabled]
- **Process**: Running (PID 3268039) with ~1.2 GB RSS [S: control_state.json shows gateway running as `openclaw-gateway` process at 20:41 UTC with high memory usage]
- **Port**: 18790 [S: openclaw.json gateway.port = 18790]
- **Mode**: local, bind=loopback [S: openclaw.json gateway.mode = "local", gateway.bind = "loopback"]
- **Version**: 2026.3.2 [~model: wizard.lastRunVersion from openclaw.json]

### Sessions
- **Main session**: Compacted to `reserveTokensFloor=40000`, `softThresholdTokens=12000` [S: openclaw.json agents.defaults.compaction]
- **Context pruning**: Enabled for Anthropic model with `cache-ttl` mode, 5m TTL [S: openclaw.json agents.defaults.contextPruning]
- **Reset policy**: Idle reset at 240min for direct/dm, daily at 04:00 for threads [S: openclaw.json session.resetByType]
- **Maintenance**: 14d prune, 800MB high-water, 1GB max disk [S: openclaw.json session.maintenance]
- **Agent list**: 16 agents configured (main, orion, lens, trace, infra, scribe, echo, code-*) [S: openclaw.json agents.list]

### Cron
- **Jobs**: 7 cron jobs [~model: memory recall shows 7 jobs; control_state.json shows 5 named cron entries]
- **Isolation**: All isolated with `delivery.mode: "none"`, `sessionTarget: "isolated"`, `lightContext: true` [~model: memory recall shows these settings applied 2026-03-14 19:25 UTC]
- **Named jobs** (from control_state.json):
  - `commitment-message-audit`: running since 2026-03-14T18:30:37Z [S: control_state.json cron.commitment-message-audit]
  - `commitments-llm-watchdog`: warn state - GitHub publish follow-up cron missing [S: control_state.json cron.commitments-llm-watchdog]
  - `commitments-watchdog`: warn state - GitHub publish tasks 14+ min overdue [S: control_state.json cron.commitments-watchdog]
  - `softspot-health-watchdog`: ok state - all teams idle, inboxes empty [S: control_state.json cron.softspot-health-watchdog]
  - `softspot-orchestration-cycle`: ok state - Cycle 44: all 7 teams active, no dispatches [S: control_state.json cron.softspot-orchestration-cycle]

### Control-State Layer
- **Location**: `/home/claw/.openclaw/workspace/runtime/control_state.json` [S: file read successfully]
- **Version**: 2 [S: control_state.json.version = 2]
- **Last updated**: 2026-03-14T23:06:18.656Z [S: control_state.json.updatedAt]
- **Records**: timeout/polling-stall events, model-fallback recovery notes, active/blocked tasks [S: control_state.json structure]
- **Events**: 60+ model-fallback events logged in last hour [S: control_state.json.events array has 60+ entries]

### LITELLM Configuration
- **Source**: env variable `LITELLM_MASTER_KEY` [S: openclaw.json models.providers.litellm.apiKey.source = "env"]
- **Lock file**: `/home/claw/.openclaw/locks/litellm-apiKey.lock` [S: file exists, contains LOCKED status]
- **Lock contents**: `LOCKED: LITELLM_MASTER_KEY apiKey - must remain as env source` [S: lock file read]
- **Created**: 2026-03-14T20:36:16Z [S: lock file]

### Fixes Applied 2026-03-14
1. **Telegram network override**: `autoSelectFamily=false`, `dnsResultOrder=ipv4first` [S: openclaw.json channels.telegram.network]
2. **Early compaction**: `reserveTokensFloor=40000`, `softThresholdTokens=12000` [S: openclaw.json agents.defaults.compaction]
3. **Session lifecycle**: daily idle reset at 240min, maintenance enforcement [S: openclaw.json session.resetByType, session.maintenance]
4. **Cron isolation**: removed `sessionKey: "agent:main:main"`, set `delivery.mode: "none"`, `sessionTarget: "isolated"`, `lightContext: true` [~model: memory recall]
5. **Control-state layer**: implemented `/home/claw/.openclaw/workspace/runtime/control_state.json` [S: file exists]

### Known Issues
- **clinical-transcription-sweep.service**: Still active (legacy cleanup needed) [~model: memory recall]
- **GitHub publish tasks**: 14+ min overdue, follow-up cron missing [S: control_state.json cron.commitments-watchdog]
- **Model API rate limits**: Frequent anthropic/claude-sonnet-4-6 429 errors [S: control_state.json.events shows repeated "API rate limit reached" errors]

---

## What's Planned

### MetaBuilder Integration (Phase 1+)
- **Status**: Not implemented [~model: gaps vs target architecture section]
- **Intent**: Integrate MetaBuilder v3.6 governance patterns [~model: memory recall mentions MetaBuilder v3.6]
- **Scope**: Supervisor integration for agent sessions, governance contracts [~model: memory recall]

### Complaint-to-Incident Pipeline (Phase 2)
- **Status**: Not implemented [~model: gaps vs target architecture section]
- **Gap**: No complaint-to-contract compiler [~model: DRIFT_FROM_THREAD intent]
- **Current reality**: Complaints handled via chat behavior (not deterministic) [~model: memory recall]

### Release Governance (Phase 3)
- **Status**: Not implemented [~model: gaps vs target architecture section]
- **Scope**: Promise ledger integration, trust continuity system [~model: memory recall]

---

## Epistemic Tagging Reference

- `[S: <path or file>]` — sourced from a file read in this session
- `[~model]` — from training data or memory recall only; not verified in this session

---

## Source Files Read This Session

1. `/home/claw/.openclaw/openclaw.json` — Gateway config, agent defaults, compaction settings, network overrides [S: openclaw.json]
2. `/home/claw/.openclaw/workspace/runtime/control_state.json` — Runtime state, timeout events, cron status [S: control_state.json]
3. `/home/claw/.openclaw/locks/litellm-apiKey.lock` — LITELLM config lock status [S: lock file]
4. `systemctl --user list-unit-files` — Service list [~model: systemctl output]
5. `ps aux | grep openclaw` — Running processes [~model: ps output]

---

**Last updated**: 2026-03-14T23:06 UTC | **Next review**: On significant runtime changes
