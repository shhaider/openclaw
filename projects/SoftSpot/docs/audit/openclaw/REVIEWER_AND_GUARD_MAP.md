# OpenClaw Reviewer and Guard Map

> **Purpose**: Document existing reviewers/guards and missing governance integrations.
> **Generated**: 2026-03-14T23:06 UTC | **Model**: openrouter/qwen/qwen3.5-35b-a3b

---

## Existing Reviewers and Guards

### 1. LITELLM Config Lock

- **Lock file**: `/home/claw/.openclaw/locks/litellm-apiKey.lock` [S: file exists]
- **Purpose**: Prevent LITELLM_MASTER_KEY apiKey from being changed to file-based source
- **Contents**: `LOCKED: LITELLM_MASTER_KEY apiKey - must remain as env source` [S: lock file]
- **Created**: 2026-03-14T20:36:16Z [S: lock file]
- **Reviewer**: Operator (manual enforcement)
- **Guard type**: File-based lock, pre-commit validation
- **Prevents**: Regression to insecure file-based apiKey storage
- **Status**: ✅ ACTIVE

### 2. Cron Isolation Guards

- **Location**: Cron job configurations (embedded in control_state.json)
- **Settings applied**:
  - `delivery.mode: "none"` — no direct output to Telegram/WebChat [~model: memory recall]
  - `sessionTarget: "isolated"` — isolated sessions, no `agent:main:main` contamination [~model: memory recall]
  - `lightContext: true` — minimal context loading for efficiency [~model: memory recall]
- **Reviewer**: Operator (manual configuration)
- **Guard type**: Configuration-level isolation
- **Prevents**: Cron/watchdog jobs polluting live Telegram transcript with ops chatter
- **Implemented**: 2026-03-14T19:25 UTC [~model: memory recall]
- **Status**: ✅ ACTIVE

### 3. Telegram Network Override

- **Location**: `/home/claw/.openclaw/openclaw.json` → `channels.telegram.network` [S: openclaw.json]
- **Settings**:
  ```json
  {
    "network": {
      "autoSelectFamily": false,
      "dnsResultOrder": "ipv4first"
    }
  }
  ```
- **Purpose**: Fix Telegram transport instability (sendChatAction/sendMessage failures)
- **Root cause**: Node.js `autoSelectFamily=true` + Happy Eyeballs causing intermittent undici/Telegram connectivity issues on VPS network [~model: memory recall]
- **Reviewer**: Operator (manual config edit)
- **Guard type**: Transport-layer override
- **Prevents**: Network-induced API failures, typing TTL reached errors
- **Implemented**: 2026-03-14 [~model: memory recall]
- **Status**: ✅ ACTIVE

### 4. Session Compaction Guards

- **Location**: `/home/claw/.openclaw/openclaw.json` → `agents.defaults.compaction` [S: openclaw.json]
- **Settings**:
  ```json
  {
    "mode": "safeguard",
    "reserveTokensFloor": 40000,
    "memoryFlush": {
      "enabled": true,
      "softThresholdTokens": 12000,
      "prompt": "Write lasting notes to memory/YYYY-MM-DD.md and MEMORY.md when appropriate. Reply NO_REPLY if nothing durable needs storing.",
      "systemPrompt": "Session nearing compaction. Store durable memories now."
    }
  }
  ```
- **Purpose**: Prevent session bloat (was ~2.39 MB with 565 events, 194k-200k tokens on simple turns) [~model: memory recall]
- **Reviewer**: Auto-triggered by gateway when thresholds reached
- **Guard type**: Token-count-based compaction with memory flush
- **Prevents**: Session memory exhaustion, performance degradation
- **Implemented**: 2026-03-14 [~model: memory recall]
- **Status**: ✅ ACTIVE

### 5. Control-Plane Policy (AGENTS.md / SOUL.md)

- **Location**: `/home/claw/clawd/AGENTS.md`, `/home/claw/clawd/SOUL.md` [S: files exist in workspace]
- **Rules**:
  - Control plane isolation mandatory: no background job may bind to `agent:main:main` [~model: memory recall]
  - Internal control-plane jobs must use isolated sessions, `delivery.mode: "none"`, `sessionTarget: "isolated"` [~model: memory recall]
  - Never fix session slowdown by amputating the control plane [~model: SOUL.md]
  - Control-plane findings flow only to `control_state.json` and `watchdog-relay.md`, never to live transcript [~model: SOUL.md]
- **Reviewer**: Human (policy document), auto-enforced by gateway config
- **Guard type**: Policy-level constraints
- **Prevents**: Control-plane contamination, session degradation, loss of telemetry
- **Status**: ✅ ACTIVE

### 6. Session Reset Policies

- **Location**: `/home/claw/.openclaw/openclaw.json` → `session.resetByType` [S: openclaw.json]
- **Settings**:
  - Direct/dm: idle reset at 240 minutes [S: openclaw.json]
  - Group: idle reset at 120 minutes [S: openclaw.json]
  - Thread: daily reset at 04:00 UTC [S: openclaw.json]
- **Purpose**: Prevent unbounded session growth
- **Reviewer**: Auto-triggered by gateway
- **Guard type**: Time/idle-based reset
- **Prevents**: Session bloat, context accumulation
- **Status**: ✅ ACTIVE

### 7. Session Maintenance Policy

- **Location**: `/home/claw/.openclaw/openclaw.json` → `session.maintenance` [S: openclaw.json]
- **Settings**:
  - Mode: enforce [S: openclaw.json]
  - Prune after: 14 days [S: openclaw.json]
  - Max entries: 500 [S: openclaw.json]
  - Rotate bytes: 10 MB [S: openclaw.json]
  - Max disk bytes: 1 GB [S: openclaw.json]
  - High water bytes: 800 MB [S: openclaw.json]
- **Purpose**: Bounded disk usage, automatic pruning
- **Reviewer**: Auto-triggered by gateway
- **Guard type**: Disk-based maintenance
- **Prevents**: Disk exhaustion, unbounded log growth
- **Status**: ✅ ACTIVE

### 8. Context Pruning (Anthropic Model)

- **Location**: `/home/claw/.openclaw/openclaw.json` → `agents.defaults.contextPruning` [S: openclaw.json]
- **Settings**:
  - Mode: `cache-ttl` [S: openclaw.json]
  - TTL: 5 minutes [S: openclaw.json]
  - Keep last assistants: 3 [S: openclaw.json]
  - Soft trim ratio: 0.3 [S: openclaw.json]
  - Hard clear ratio: 0.5 [S: openclaw.json]
  - Min prunable tool chars: 50000 [S: openclaw.json]
- **Purpose**: Reduce context window pressure, improve performance
- **Reviewer**: Auto-triggered by gateway
- **Guard type**: Context-size-based pruning
- **Prevents**: Context window exhaustion, slow responses
- **Status**: ✅ ACTIVE

### 9. Control-State Layer

- **Location**: `/home/claw/.openclaw/workspace/runtime/control_state.json` [S: file exists, 44KB]
- **Purpose**: Unified runtime state layer recording:
  - Timeout/polling-stall events
  - Model fallback recovery notes
  - Active/blocked task tracking
  - Cron job status [S: control_state.json structure]
- **Reviewer**: Gateway (auto-record via hooks)
- **Guard type**: Stateful error tracking
- **Prevents**: Fragmented state across multiple files, lost error telemetry
- **Implemented**: 2026-03-14T19:25 UTC [~model: memory recall]
- **Status**: ✅ ACTIVE

---

## Missing Guards and Integrations

### 1. MetaBuilder Governance Integration (Phase 1+)

- **Gap**: No MetaBuilder supervisor integration for agent sessions [~model: gaps vs target architecture]
- **Intent**: MetaBuilder v3.6 supervisor patterns for bounded dev cycles, memory/task protocol, bug discovery
- **Missing components**:
  - Supervisor agent for session governance [~model: memory recall]
  - Memory/task protocol enforcement [~model: memory recall]
  - Bug discovery lanes (reasoning_checker_adversarial, meaning_preservation_regression, workflow_invariant_audit, db_artifact_source_reconciliation) [~model: memory recall]
- **Guard type**: Governance supervisor
- **Status**: ❌ NOT IMPLEMENTED

### 2. Complaint-to-Contract Compiler (Phase 2)

- **Gap**: No deterministic complaint handling pipeline [~model: DRIFT_FROM_THREAD intent]
- **Thread intent**: "complaint handling into deterministic incident/promise lane" [~model: memory recall]
- **Current reality**: Complaints handled via chat behavior (not deterministic) [~model: memory recall]
- **Missing components**:
  - Complaint intake → contract compiler [~model: memory recall]
  - Promise ledger integration [~model: gaps vs target architecture]
  - Trust continuity system [~model: gaps vs target architecture]
- **Guard type**: Deterministic incident pipeline
- **Status**: ❌ NOT IMPLEMENTED

### 3. Repair Lane + Strategic Alternatives Lane

- **Gap**: No formalized repair/recovery lane for system drift [~model: gaps vs target architecture]
- **Intent**: Structured repair process for governance/protocol violations
- **Missing components**:
  - Repair lane scheduler [~model: memory recall]
  - Strategic alternatives queue [~model: memory recall]
  - Referent retrieval for complaints [~model: gaps vs target architecture]
  - Confirming quiz for complaint resolution [~model: gaps vs target architecture]
- **Guard type**: Repair governance
- **Status**: ❌ NOT IMPLEMENTED

### 4. Legacy Service Cleanup

- **Gap**: `clinical-transcription-sweep.service` still active (dead path, auto-restart loop) [~model: memory recall]
- **Evidence**: 
  - Systemd unit exists but disabled/inactive [~exec: systemctl status shows inactive (dead), restart counter at 34360]
  - Points to `/home/claw/.openclaw/workspace/scripts/` (MODULE_NOT_FOUND) [~model: memory recall]
- **Missing action**: Manual disable/removal of legacy unit
- **Guard type**: Legacy service cleanup
- **Status**: ⚠️ NEEDS CLEANUP

### 5. Agent Session Isolation (MetaBuilder Supervisor)

- **Gap**: Cron isolation implemented, but agent sessions need MetaBuilder supervisor integration [~model: gaps vs target architecture]
- **Current state**: 
  - Cron jobs use `delivery.mode: "none"`, `sessionTarget: "isolated"` [~model: memory recall]
  - But agent sessions themselves not governed by MetaBuilder supervisor
- **Missing**:
  - MetaBuilder supervisor agent
  - Session governance hooks
  - Bounded dev cycle enforcement (MAX_FILES_CHANGED_DEV=8, MAX_LINES_CHANGED_DEV=400) [~model: memory recall]
- **Guard type**: Agent session governance
- **Status**: ⚠️ PARTIAL (cron isolated, sessions not)

---

## Guard Status Summary

| Guard | Status | Location | Implemented | Notes |
|-------|--------|----------|-------------|-------|
| LITELLM config lock | ✅ ACTIVE | `/home/claw/.openclaw/locks/litellm-apiKey.lock` | 2026-03-14T20:36:16Z | env source locked |
| Cron isolation | ✅ ACTIVE | Cron config | 2026-03-14T19:25 UTC | delivery.mode: none, isolated sessions |
| Telegram network override | ✅ ACTIVE | `openclaw.json` channels.telegram.network | 2026-03-14 | autoSelectFamily=false |
| Session compaction | ✅ ACTIVE | `openclaw.json` agents.defaults.compaction | 2026-03-14 | reserveTokensFloor=40000 |
| Control-plane policy | ✅ ACTIVE | AGENTS.md, SOUL.md | Ongoing | Policy-level constraints |
| Session reset policies | ✅ ACTIVE | `openclaw.json` session.resetByType | Ongoing | 240min idle, daily threads |
| Session maintenance | ✅ ACTIVE | `openclaw.json` session.maintenance | Ongoing | 14d prune, 800MB high-water |
| Context pruning | ✅ ACTIVE | `openclaw.json` contextPruning | Ongoing | cache-ttl mode, 5m TTL |
| Control-state layer | ✅ ACTIVE | `control_state.json` | 2026-03-14T19:25 UTC | Unified runtime state |
| MetaBuilder supervisor | ❌ NOT IMPLEMENTED | — | — | Phase 1+ |
| Complaint-to-contract compiler | ❌ NOT IMPLEMENTED | — | — | Phase 2 |
| Promise ledger | ❌ NOT IMPLEMENTED | — | — | Phase 2 |
| Trust continuity system | ❌ NOT IMPLEMENTED | — | — | Phase 2 |
| Repair lane | ❌ NOT IMPLEMENTED | — | — | Phase 3 |
| Legacy service cleanup | ⚠️ NEEDS CLEANUP | `clinical-transcription-sweep.service` | N/A | Auto-restart loop, 34360 restarts |
| Agent session isolation (MetaBuilder) | ⚠️ PARTIAL | Cron only | 2026-03-14 | Sessions not yet governed |

---

## Guard Enforcement Mechanisms

### Manual Enforcement
- **Lock files**: Operator must explicitly remove/add locks [S: lock file format]
- **Policy documents**: AGENTS.md, SOUL.md require human review [S: files exist]
- **Legacy cleanup**: Manual `systemctl disable` and file removal required

### Auto-Enforcement
- **Gateway hooks**: Patched into `reply-DeXK9BLT.js`, `reply-UQ7w3uFC.js`, `pi-embedded-CrsFdYam.js` to record errors to control_state [~model: memory recall]
- **Compaction triggers**: Auto-fire when tokens exceed thresholds [S: openclaw.json agents.defaults.compaction]
- **Reset policies**: Auto-fire based on idle time or schedule [S: openclaw.json session.resetByType]
- **Context pruning**: Auto-fire based on cache TTL [S: openclaw.json contextPruning]

### Cross-Component Validation
- **Control-state hooks**: Gateway writes timeout/recovery events to `control_state.json` [S: control_state.json.events]
- **Recovery notes**: Emitted via `visibleRecoveryNotes` when fallbacks succeed [S: control_state.json.visibleRecoveryNotes]
- **Blocked tasks**: Tracked separately when tasks cannot proceed [S: control_state.json.blockedTasks]

---

## Epistemic Tagging Reference

- `[S: <path or file>]` — sourced from a file read in this session
- `[~model]` — from training data or memory recall only; not verified in this session
- `[~exec]` — from shell command output in this session

---

## Action Items

### Immediate (cleanup needed)
1. **Disable legacy service**: `systemctl --user disable clinical-transcription-sweep.service` [~model: systemctl shows it's disabled but restarting]
2. **Remove legacy unit file**: `rm /home/claw/.config/systemd/user/clinical-transcription-sweep.service` [~model: systemctl shows unit file location]

### Phase 1+ (MetaBuilder integration)
3. **Implement supervisor agent**: Bounded dev cycle governance, memory/task protocol enforcement
4. **Implement bug discovery lanes**: 4 lanes (reasoning_checker_adversarial, meaning_preservation_regression, workflow_invariant_audit, db_artifact_source_reconciliation)
5. **Implement health monitoring**: Separate from dev loop [~model: memory recall]

### Phase 2+ (Complaint pipeline)
6. **Implement complaint-to-contract compiler**: Deterministic incident handling
7. **Implement promise ledger**: Track commitments, recovery notes
8. **Implement trust continuity system**: Stateful trust management across conversations

### Phase 3+ (Repair governance)
9. **Implement repair lane**: Structured recovery for governance violations
10. **Implement strategic alternatives lane**: Alternative paths for complex complaints
11. **Implement referent retrieval**: Fetch relevant context for complaints
12. **Implement confirming quiz**: Verify complaint resolution with operator

---

**Last updated**: 2026-03-14T23:06 UTC | **Next review**: On significant runtime changes
