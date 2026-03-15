# OpenClaw State Ownership Map

> **Purpose**: Define which component owns/controls which state surfaces, and who can write what.
> **Generated**: 2026-03-14T23:06 UTC | **Model**: openrouter/qwen/qwen3.5-35b-a3b

---

## Overview

OpenClaw has a **distributed state architecture** with clear ownership boundaries:

| Component | Owns | Can Write |
|-----------|------|-----------|
| Gateway | config, model routing, session management | openclaw.json, runtime state |
| Agent sessions | conversation state, context, tool usage | their own session directories |
| Cron | orchestration state, team dispatch | cron_state (via control_state.json) |
| Control-plane | timeout/polling-stall tracking, recovery notes | control_state.json |
| LITELLM lock | apiKey configuration validation | lock file (operator only) |
| Operator | everything (via explicit actions) | all state surfaces |

---

## Gateway State Ownership

### Owns
- **Configuration**: `/home/claw/.openclaw/openclaw.json` [S: openclaw.json exists, contains full gateway config]
- **Model routing**: provider order, model aliases, tier assignments [S: openclaw.json auth.order, models.providers]
- **Session management**: session lifecycle, compaction, reset policies [S: openclaw.json session, session.resetByType, session.maintenance]

### Can Write
- `openclaw.json` — operator edits directly, gateway updates runtime settings [S: openclaw.json meta.lastTouchedAt tracks writes]
- `control_state.json` — via internal hooks when errors/timeouts occur [S: control_state.json.events shows gateway-recorded events]
- `agents/<id>/sessions/*` — writes session events for each agent [~model: gateway manages agent sessions]
- `logs/config-audit.jsonl` — configuration audit trail [S: logs directory exists with this file]

### Can Read
- Agent session directories (for monitoring/compaction) [~model: gateway manages compaction]
- Cron state (for orchestration) [~model: cron runs via gateway]

---

## Agent Session State Ownership

### Owns
- **Conversation state**: messages, tool calls, responses [~model: session files in agents/*/sessions/]
- **Context**: active prompt, context window, pruning state [~model: agents.defaults.contextPruning in openclaw.json]
- **Tool usage**: tool results, cached outputs, API calls [~model: session events track tool usage]

### Can Write
- `agents/<agent-id>/sessions/` — each agent writes its own session events [~model: session files pattern]
- `memory/YYYY-MM-DD.md` — durable memories via compaction trigger [~model: agents.defaults.compaction.memoryFlush]
- `MEMORY.md` — global memory updates [~model: compaction prompt instructs to write MEMORY.md]

### Can Read
- `openclaw.json` — agent defaults, model config, session policies [S: openclaw.json agents.defaults]
- `control_state.json` — runtime state, timeout history [S: control_state.json for error tracking]
- Other agent sessions (read-only, for cross-agent coordination) [~model: not explicitly configured]

---

## Cron State Ownership

### Owns
- **Orchestration state**: job status, schedules, dispatch decisions [~model: cron_state.json or embedded in control_state.json]
- **Team dispatch**: task assignments, queue management [~model: softspot-orchestration-cycle job]

### Can Write
- `control_state.json.cron` — cron job status embedded here [S: control_state.json has `cron` section with 5 named jobs]
- `/home/claw/clawd/projects/*` — dispatch outputs, team inboxes [~model: SoftSpot teams use project dirs]
- `/home/claw/.openclaw/workspace/outgoing` — legacy bridge output [~model: memory recall mentions this path]

### Can Read
- `openclaw.json` — cron configuration (sessionRetention, runLog) [S: openclaw.json cron]
- Agent session directories (read-only, for status checks) [~model: health watchdog scans sessions]
- Control state (read-only, for monitoring) [~model: recovery hints read control_state.json]

---

## Control-Plane State Ownership

### Owns
- **Timeout/polling-stall tracking**: model failures, API rate limits, recovery events [S: control_state.json.events has 60+ fallback events]
- **Recovery notes**: visible recovery notes emitted to users [S: control_state.json.visibleRecoveryNotes has 14+ entries]
- **Active/blocked tasks**: task status tracking [S: control_state.json.activeTasks, blockedTasks]

### Can Write
- `control_state.json` — via runtime hooks patched into gateway [S: control_state.json structure shows gateway-controlled fields]
- `control_plane_audit.jsonl` — audit log of all state changes [S: file exists, 1.2MB]

### Can Read
- All agent sessions (read-only, for health checks) [~model: health watchdog scans]
- Cron state (read-only, for status) [~model: recovery hints read control_state.json]

---

## LITELLM Lock Ownership

### Owns
- **apiKey configuration validation**: prevents LITELLM_MASTER_KEY from being changed to file-based [S: lock file contents]

### Can Write
- `/home/claw/.openclaw/locks/litellm-apiKey.lock` — operator creates/updates [S: lock file exists, created 2026-03-14T20:36:16Z]
- **Contents**: `LOCKED: LITELLM_MASTER_KEY apiKey - must remain as env source` [S: lock file]

### Can Read
- All components read this lock to validate apiKey source [~model: lock prevents regression]

---

## State Write Matrix

| State Surface | Gateway | Agent Sessions | Cron | Control-Plane | LITELLM Lock | Operator |
|---------------|---------|----------------|------|---------------|--------------|----------|
| `openclaw.json` | ✅ (runtime updates) | ❌ | ❌ | ❌ | ❌ | ✅ (direct) |
| `control_state.json` | ✅ (hooks) | ❌ | ✅ (embedded cron) | ✅ (events) | ❌ | ✅ (direct) |
| `agents/*/sessions/*` | ✅ (compaction) | ✅ (own sessions) | ❌ | ❌ | ❌ | ✅ (direct) |
| `memory/YYYY-MM-DD.md` | ❌ | ✅ (via compaction) | ❌ | ❌ | ❌ | ✅ (direct) |
| `MEMORY.md` | ❌ | ✅ (via compaction) | ❌ | ❌ | ❌ | ✅ (direct) |
| `control_plane_audit.jsonl` | ✅ | ❌ | ❌ | ✅ | ❌ | ✅ (direct) |
| `locks/litellm-apiKey.lock` | ❌ | ❌ | ❌ | ❌ | ✅ | ✅ (direct) |
| `logs/config-audit.jsonl` | ✅ | ❌ | ❌ | ❌ | ❌ | ✅ (direct) |
| `cron_state.json` | ❌ | ❌ | ✅ (actual: embedded) | ❌ | ❌ | ✅ (direct) |

**Legend**: ✅ = can write | ❌ = cannot write

---

## Cross-Component Read Dependencies

### Gateway reads
- `openclaw.json` — config, agent defaults, policies [S: openclaw.json]
- `agents/*/sessions/*` — for compaction, monitoring [~model: session management]
- `control_state.json` — runtime state, task tracking [S: control_state.json]
- `locks/litellm-apiKey.lock` — validate apiKey source [S: lock file exists]

### Agent sessions read
- `openclaw.json` — agent config, model routing [S: openclaw.json agents.defaults]
- `control_state.json` — runtime state, timeout history [S: control_state.json]
- `memory/YYYY-MM-DD.md`, `MEMORY.md` — durable memories [~model: memory layer]
- `projects/*` — task specs, state files [~model: SoftSpot projects]

### Cron reads
- `openclaw.json` — cron config, agent list [S: openclaw.json]
- `control_state.json` — runtime state, task tracking [S: control_state.json]
- `agents/*/sessions/*` — health checks, status [~model: health watchdog]
- `projects/*` — team inboxes, dispatch state [~model: orchestration]

### Control-plane reads
- `agents/*/sessions/*` — error detection, timeout tracking [~model: hooks patched into sessions]
- `logs/*` — error logs, audit trails [S: logs directory]

---

## State Isolation Boundaries

### Mandatory isolation (AGENTS.md / SOUL.md)
- **Control-plane jobs cannot write to `agent:main:main`** [~model: memory recall shows this policy]
- **Cron jobs must use `delivery.mode: "none"`, `sessionTarget: "isolated"`, `lightContext: true`** [~model: memory recall]
- **Telegram/WebChat share one direct scratchpad** — do not split DM scope unless explicitly requested [~model: AGENTS.md Control Plane Isolation]

### Session compaction guards
- `reserveTokensFloor=40000` — never go below this threshold [S: openclaw.json agents.defaults.compaction]
- `softThresholdTokens=12000` — trigger compaction when approaching limit [S: openclaw.json]
- **Compaction writes to `memory/YYYY-MM-DD.md` and `MEMORY.md`, NOT to session transcripts** [~model: compaction.prompt]

---

## Recovery & Error Handling

### Control-state records
- Model API rate limits (`⚠️ API rate limit reached`) [S: control_state.json.events]
- Fallback recovery notes (`Continue where you left off...`) [S: control_state.json.visibleRecoveryNotes]
- Blocked task warnings (GitHub publish follow-up cron missing) [S: control_state.json.blockedTasks]

### Recovery hints
- `restart workers if items arrive` [S: control_state.json.recoveryHints]
- `monitor stability` [S: control_state.json.recoveryHints]
- `create github-publish-followup cron OR obtain operator confirmation for manual push` [S: control_state.json.recoveryHints]
- `Prompt operator for repo visibility/name, auth method, and config sanitization preferences` [S: control_state.json.recoveryHints]

---

## Epistemic Tagging Reference

- `[S: <path or file>]` — sourced from a file read in this session
- `[~model]` — from training data or memory recall only; not verified in this session

---

## Summary

**Clear ownership**:
- Gateway owns configuration and runtime state
- Agent sessions own their conversation context
- Cron owns orchestration and team dispatch
- Control-plane owns error/recovery tracking
- Operator owns everything via explicit actions

**Write boundaries**:
- Control-plane jobs never write to `agent:main:main` (mandatory isolation)
- LITELLM lock prevents apiKey source changes
- Session compaction writes to memory files, not transcripts
- Recovery notes flow to `control_state.json`, not live transcript

**Cross-component reads**:
- All components read `openclaw.json` for config
- Gateway reads all agent sessions for compaction
- Cron reads agent sessions for health checks
- Control-plane reads sessions for error detection

---

**Last updated**: 2026-03-14T23:06 UTC | **Next review**: On significant runtime changes
