# CHANNEL_CONTRACT.md — Canonical Owner-Channel Contract

**Sprint:** OpenClaw Sprint 2  
**Task:** oc-20-channel-contract  
**Status:** Active  
**Last Updated:** 2026-03-14

---

## 1. Purpose

This document is the **canonical, authoritative contract** defining which agent/session owns which channel, how messages are routed, how conflicts are resolved, and what the DM scope covers.

All control-plane routing decisions **must** reference this contract. Ambiguity in channel ownership is a defect; this contract resolves it.

---

## 2. Owner-Channel Mapping

| Channel    | Session Key         | Owner Agent    | Session Type | Notes                                       |
|------------|---------------------|----------------|--------------|---------------------------------------------|
| `telegram` | `agent:main:main`   | `main`         | `direct`     | Operator DMs; allowlist enforced            |
| `webchat`  | `agent:main:main`   | `main`         | `direct`     | Shares scratchpad with Telegram (see §5)    |
| `gateway`  | `agent:main:main`   | `main`         | `direct`     | Gateway-authenticated operator identity     |
| `cron`     | `agent:main:cron:*` | `main` (bg)    | `background` | Isolated; no live-session delivery          |
| `subagent` | `agent:main:subagent:*` | spawned    | `thread`     | Ephemeral; results push to requester only   |

### 2.1 Reserved Session Namespaces

```
agent:main:main          — live operator direct session (singleton)
agent:main:cron:<id>     — cron/watchdog background jobs
agent:main:subagent:<id> — spawned subagents (ephemeral)
agent:main:thread:<id>   — ACP harness thread sessions
```

No background job may use `agent:main:main` as its session key.

---

## 3. Message Routing Rules

### 3.1 Inbound Routing

| Source                        | Route To              | Conditions                                      |
|-------------------------------|-----------------------|-------------------------------------------------|
| Telegram DM from allowlisted user | `agent:main:main` | `dmPolicy: allowlist`; sender in `allowFrom`   |
| Telegram group (disabled)     | dropped               | `groupPolicy: disabled`                         |
| WebChat DM                    | `agent:main:main`     | Same scratchpad as Telegram (§5)                |
| Gateway authenticated session | `agent:main:main`     | Identity linked via `session.identityLinks`     |
| Cron trigger                  | `agent:main:cron:<id>` | Isolated; `delivery.mode: "none"`              |

### 3.2 Outbound Routing

| Originator            | Delivery Target          | Rules                                            |
|-----------------------|--------------------------|--------------------------------------------------|
| `agent:main:main`     | Telegram + WebChat       | Both channels receive replies from main session  |
| `agent:main:cron:*`   | `watchdog-relay.md`      | Never post directly to Telegram or live scratchpad |
| `agent:main:subagent:*` | Requester session only | Results auto-announce to spawning session        |

### 3.3 Control-Plane Output Paths

User-visible findings from background agents flow **only** through:
1. `/home/claw/clawd/watchdog-relay.md`
2. `/home/claw/.openclaw/workspace/runtime/control_state.json`

Direct writes to `agent:main:main` from any background session are a **contract violation**.

---

## 4. Conflict Resolution Policy

### 4.1 Channel Ownership Conflict

If two sessions claim the same channel:
1. **`agent:main:main` always wins** for `telegram` and `webchat`.
2. Background sessions (`cron:*`, `subagent:*`) must yield immediately.
3. Conflicting background session must switch to `delivery.mode: "none"` and route through relay files.

### 4.2 Routing Ambiguity

If the routing table above does not cover a case:
1. Default to `agent:main:main` for any operator-initiated message.
2. Default to isolation (no delivery) for any autonomously-initiated message.
3. Log the unhandled case to `/home/claw/.openclaw/workspace/runtime/control_state.json` under `routing_conflicts`.
4. File a task to extend this contract.

### 4.3 Session Collision

If `agent:main:main` is unavailable (reset in progress):
1. Hold inbound messages in channel queue until session is restored.
2. Do **not** redirect operator messages to a background session.
3. Do **not** promote a background session to live status.

---

## 5. DM Scope — Shared Scratchpad (Telegram + WebChat)

**Rule:** Telegram and WebChat share **one** direct scratchpad (`agent:main:main`).

This is intentional. Do **not** split them.

- `session.dmScope: "main"` in `openclaw.json` is the authoritative config key.
- Any change to split DM scope requires **explicit operator approval** and a config update.
- Identity is unified: `telegram:6313999288` and `gateway:thedoc@mygotodoc.com` are the same operator.

```json
// openclaw.json (reference)
"session": {
  "dmScope": "main",
  "identityLinks": {
    "user:owner": [
      "telegram:6313999288",
      "gateway:thedoc@mygotodoc.com"
    ]
  }
}
```

---

## 6. Session Lifecycle Rules

| Session Type  | Max Concurrent | Reset Policy              | Context Delivery      |
|---------------|----------------|---------------------------|-----------------------|
| `main`        | 1              | idle 240m or daily at 04:00 | Full (streaming)    |
| `cron`        | Unbounded      | Per-job (ephemeral)       | `none` (relay only)  |
| `subagent`    | Unbounded      | Ephemeral on completion   | Push to requester    |
| `thread`      | Unbounded      | daily at 04:00            | Thread-scoped only   |

---

## 7. Contract Versioning

| Version | Date       | Change                    |
|---------|------------|---------------------------|
| 1.0.0   | 2026-03-14 | Initial contract (oc-20)  |

Changes to this contract require:
1. Version bump.
2. Update to `/home/claw/clawd/docs/CHANNEL_CONTRACT.md`.
3. Validation via `scripts/runtime/validate_channel_contract.sh`.
4. Commit referencing the oc-* task.

---

## 8. Compliance Checks

Run `scripts/runtime/validate_channel_contract.sh` to verify:
- `openclaw.json` has `session.dmScope: "main"` (shared scratchpad, not split).
- `telegram` channel has `dmPolicy: "allowlist"`.
- `routing` field does not override main session ownership.
- No background session key matches `agent:main:main`.

Test suite: `scripts/runtime/tests/test_channel_contract.sh`
