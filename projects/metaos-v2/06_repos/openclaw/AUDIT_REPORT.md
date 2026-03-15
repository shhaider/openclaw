# Repo Audit: OpenClaw

**Date**: 2026-03-14  
**Auditor**: MetaOS v2 Build  
**Path**: `/home/claw/openclaw-dev`  
**Version**: 2026.3.8

---

## Current State Summary

OpenClaw is a **local-first personal AI assistant platform** built around a single **Gateway** (control plane). It connects to multiple chat channels, runs tools, serves Web surfaces (Control UI / WebChat / Canvas), and exposes a typed WebSocket API for clients and device nodes.

**Key facts**:
- Single Gateway daemon owns all messaging surfaces (WhatsApp, Telegram, Slack, Discord, Signal, iMessage, WebChat)
- Control-plane clients (mac app, CLI, web UI, automations) connect via WebSocket on port 18789
- Nodes (macOS/iOS/Android/headless) also connect over WebSocket with `role: node`
- One Gateway per host; it is the only place that opens a WhatsApp session
- Uses Node.js v22.12+ requirement
- Main entry: `openclaw.mjs`, built output in `dist/`

---

## Key Components

### Core Structure

- `openclaw.mjs` — CLI bootstrap entrypoint (enforces Node minimum, loads `dist/*`)
- `dist/` — built runtime output (bundled JavaScript)
- `docs/` — documentation (architecture, onboarding, channels, tools, security)
- `extensions/` — bundled plugins/extensions (29+ extensions)
- `skills/` — bundled skills shipped with OpenClaw (55+ skills)

### Plugin System

- **Plugins (Extensions)** — in-process modules that add commands, tools, and Gateway RPC
- Run **in-process** with the Gateway (trusted code)
- Install via: `openclaw plugins install @openclaw/voice-call`
- Plugin specs are **registry-only** (package name + version; Git/URL/file specs rejected)

### Skill System

- **Skills** — AgentSkills-compatible instruction bundles (`SKILL.md`)
- Locations + precedence: `<workspace>/skills` → `~/.openclaw/skills` → bundled skills
- Plugins can ship their own skills by listing `skills` directories in `openclaw.plugin.json`

---

## Existing Systems

### ✅ Session Management (Complete)

**Session storage**:
- Store file: `~/.openclaw/agents/<agentId>/sessions/sessions.json` (per agent)
- Transcripts: `~/.openclaw/agents/<agentId>/sessions/<SessionId>.jsonl`
- Session keys follow patterns:
  - Direct: `agent:<agentId>:<mainKey>` (default `main`)
  - DM per-peer: `agent:<agentId>:dm:<peerId>`
  - Group: `agent:<agentId>:<channel>:group:<id>`
  - Telegram topic: append `:topic:<threadId>`

**Session scope modes** (`session.dmScope`):
- `main` (default): all DMs share main session
- `per-peer`: isolate by sender id
- `per-channel-peer`: isolate by channel + sender (recommended for multi-user inboxes)
- `per-account-channel-peer`: isolate by account + channel + sender (recommended for multi-account inboxes)

**Session maintenance** (`session.maintenance`):
- `mode`: `warn` | `enforce` (default: `warn`)
- `pruneAfter`: 30d (default)
- `maxEntries`: 500 (default)
- `rotateBytes`: 10mb (default)
- `maxDiskBytes`: unset (disabled by default)

**Session reset policies**:
- Daily reset: 4:00 AM local time on gateway host (default)
- Idle reset: configurable `idleMinutes`
- Reset triggers: `/new`, `/reset` (plus extras in `resetTriggers`)
- Manual reset: delete keys from store or remove JSONL transcript

**Session compaction**:
- Automatic pre-compaction memory flush
- `agents.defaults.compaction.memoryFlush` controls behavior
- Triggers silent agentic turn to write durable memory before context is compacted

### ✅ Memory System (Complete)

**Memory files** (Markdown source of truth):
- `memory/YYYY-MM-DD.md` — Daily log (append-only)
- `MEMORY.md` — Curated long-term memory (optional, load only in main/private session)

**Memory tools**:
- `memory_search` — semantic recall over indexed snippets
- `memory_get` — targeted read of specific Markdown file/line range
- Both tools degrade gracefully when files don't exist (return `{ text: "", path }`)

**Automatic memory flush** (`agents.defaults.compaction.memoryFlush`):
- Triggers when session nears auto-compaction
- Silent by default (prompt includes `NO_REPLY`)
- Two prompts: user prompt + system prompt reminder
- One flush per compaction cycle (tracked in `sessions.json`)
- Workspace must be writable (skipped if `workspaceAccess: "ro"` or `"none"`)

**Vector memory search**:
- Enabled by default
- Watches memory files for changes (debounced)
- Auto-selects provider: local → openai → gemini → voyage → mistral
- QMD backend (experimental) for hybrid search (BM25 + vectors + reranking)

**Hybrid search** (BM25 + vector):
- `vectorWeight`: 0.7 (default)
- `textWeight`: 0.3 (default)
- `candidateMultiplier`: 4 (default)
- MMR re-ranking (diversity): off by default (lambda=0.7)
- Temporal decay (recency boost): off by default (half-life=30 days)

### ✅ Gateway Architecture (Complete)

**WebSocket protocol**:
- Transport: WebSocket, text frames with JSON payloads
- First frame must be `connect`
- Requests: `{type:"req", id, method, params}` → `{type:"res", id, ok, payload|error}`
- Events: `{type:"event", event, payload, seq?, stateVersion?}`
- Idempotency keys required for side-effecting methods (`send`, `agent`)
- Nodes must include `role: "node"` plus caps/commands/permissions

**Pairing + local trust**:
- All WS clients include device identity on `connect`
- New device IDs require pairing approval
- Gateway issues device token for subsequent connects
- Local connects (loopback or gateway host's tailnet address) can be auto-approved
- All connects must sign `connect.challenge` nonce
- Non-local connects require explicit approval

**Invariants**:
- Exactly one Gateway controls single Baileys session per host
- Handshake mandatory; any non-JSON or non-connect first frame = hard close
- Events not replayed; clients must refresh on gaps

### ✅ Health Monitoring (Complete)

**Health endpoints**:
- `health` over WS (included in `hello-ok`)
- `openclaw status` — shows store path and recent sessions
- `openclaw gateway call health` — fetch health from running gateway

**Runtime monitoring**:
- Event loop stalls
- Timeout rates
- Provider failures
- Session growth
- Cron contamination signals

### ✅ Debugging Tools (Complete)

- `openclaw status` — shows runtime state
- `openclaw sessions --json` — dumps every session entry
- `openclaw gateway call sessions.list --params '{}'` — fetch sessions from running gateway
- `/status` — agent status in chat (reachability, token usage, thinking/verbose toggles)
- `/context list` or `/context detail` — see system prompt and injected workspace files
- `/stop` — abort current run, clear queued followups
- `/compact` — summarize older context and free window space
- `openclaw sessions cleanup` — trigger maintenance

---

## What's Working Well

1. **Session management is sophisticated**
   - Multiple scope modes (main, per-peer, per-channel-peer, per-account-channel-peer)
   - Maintenance system with pruneAfter, maxEntries, maxDiskBytes
   - Reset policies (daily, idle, triggers)
   - Pre-compaction memory flush

2. **Memory system is robust**
   - Markdown source of truth (plain text, version-control friendly)
   - Vector search enabled by default
   - Hybrid search (BM25 + vectors) available
   - MMR re-ranking for diversity
   - Temporal decay for recency
   - QMD backend (experimental) for advanced search

3. **Gateway architecture is solid**
   - Single Gateway per host (no distributed state complexity)
   - WebSocket protocol well-defined
   - Pairing + local trust system in place
   - Invariants clearly documented

4. **Plugin system is flexible**
   - In-process plugins for performance
   - Registry-only installs for simplicity
   - Plugins can ship their own skills

5. **Debugging tools are comprehensive**
   - Session inspection tools
   - Context viewing
   - Manual cleanup commands
   - Health endpoints

---

## Thread-Assumed vs Reality

### ✅ Assumptions Confirmed

**Session bloat**:
- Thread claimed: "Session bloat over time"
- **Reality**: Session maintenance exists (`session.maintenance`), but defaults to `mode: "warn"` not `mode: "enforce"`
- **Gap**: Users need to enable `mode: "enforce"` and set `maxDiskBytes` for hard bounds

**Timeout handling**:
- Thread claimed: "Timeout handling inconsistent"
- **Reality**: Timeout handling exists in code (`with-timeout-B8TG8aRr.js`), but no comprehensive timeout ledger system
- **Gap**: No authoritative timeout state tracking across session boundaries

**Memory system**:
- Thread claimed: "Memory system structure"
- **Reality**: Memory system is sophisticated with daily logs + MEMORY.md + vector search
- **Gap**: Memory is session-scoped (per agent), but no cross-session promise tracking

### ⚠️ Assumptions Needing Clarification

**Delegation state**:
- Thread claimed: "Delegation state lost across session gaps"
- **Reality**: Session state persists via `sessions.json` and JSONL transcripts
- **Question**: What specific delegation patterns are failing? Subtasks? Cron jobs?

**Complaint-to-repair loop**:
- Thread claimed: "Complaint-to-repair loop missing"
- **Reality**: No dedicated incident/repair system exists
- **Gap**: This is a major missing piece — exactly what RAW THREAD 2 emphasized

**Cron contamination**:
- Thread claimed: "Cron jobs can contaminate main session"
- **Reality**: Cron jobs use `cron:<job.id>` session keys (isolated)
- **Question**: What specific contamination patterns exist?

### ❌ Assumptions That Were Wrong

**Promise tracking**:
- Thread claimed: "No promise tracking"
- **Reality**: No promise ledger exists — this assumption was correct
- **Gap**: Major missing piece from RAW THREAD 2

**Safe-mode options**:
- Thread claimed: "Limited safe-mode options (only 'normal/broken')"
- **Reality**: Session maintenance exists, but no formal 7-state safe-mode architecture
- **Gap**: Needs 7-state model (normal → investigating → mitigated → degraded-safe → quarantined → candidate-fixed → resolved → observing)

---

## Major Gaps Identified

### 🔴 Critical Gaps (Block Implementation)

1. **No complaint-to-incident system**
   - Missing: Complaint grounding (referent resolution, confirmation quiz)
   - Missing: Broken contract classification
   - Missing: Promise ledger for tracking commitments
   - **Impact**: Cannot implement RAW THREAD 2's core architecture

2. **No meta-repair supervisor**
   - Missing: Triage supervisor (heavy reasoning role)
   - Missing: Spec writer (Codex-ready patch specs)
   - Missing: Reviewer (Codex report review)
   - **Impact**: Cannot implement self-repair loop

3. **No complaint-to-contract compiler**
   - Missing: Referent resolution over past context
   - Missing: Candidate list generation
   - Missing: Confirmation quiz
   - **Impact**: Cannot implement RAW THREAD 2's expansion

4. **No complexity governor**
   - Missing: Budget tracking for state/services/flags/loops/hot-patches
   - Missing: Green/yellow/red zone thresholds
   - **Impact**: Cannot prevent "patch spaghetti"

5. **No safe-mode architecture**
   - Missing: 7-state model for sick systems
   - Missing: State transition hooks
   - Missing: User communication templates per state
   - **Impact**: Cannot design for being sick gracefully

6. **No meta-problem expansion loop**
   - Missing: 7-pass bounded loop (solve → generalize → extend → orthogonal → simplify → strategic → stop)
   - Missing: Stop decision logic
   - **Impact**: Cannot implement RAW THREAD 2's meta-layer

### 🟡 Medium Priority Gaps

7. **No decision-rights-and-constraints system**
   - Missing: Constraint registry with revisability
   - Missing: Decision-rights matrix (autonomous vs human)
   - Missing: Hardness levels (hard, soft, historical, temporary)
   - **Impact**: Cannot implement RAW THREAD 2's constraint management

8. **No trust/UX communication layer**
   - Missing: Calm status language
   - Missing: Truthful but compact explanations
   - Missing: Visible recovery status
   - **Impact**: Cannot preserve trust during failure

9. **No lesson store with decay**
   - Missing: Confidence levels
   - Missing: Recency weighting
   - Missing: Expiry mechanisms
   - Missing: Conflict detection
   - **Impact**: Cannot implement RAW THREAD 2's learning system

10. **No strategic alternatives engine**
    - Missing: Build vs buy vs replace comparison
    - Missing: Migration effort analysis
    - Missing: Decision briefs for humans
    - **Impact**: Cannot implement RAW THREAD 2's architectural questioning

### 🟢 Nice-to-Have Gaps

11. **No blue/green deployment system**
    - Current: Single Gateway per host
    - Gap: No candidate environment for validation
    - **Impact**: Can implement later

12. **No full test ladder**
    - Current: Some debugging tools exist
    - Gap: No formal levels 1-7 test ladder (exact repro → regression → fault injection → soak → canary → acceptance)
    - **Impact**: Can implement later

---

## Cross-Repo Dependencies

### OpenClaw → Other Systems

OpenClaw supervisor is the **foundation** for MetaOS v2:
- All three systems (OpenClaw, Scribblios, Software Engine) share the same MetaOS core
- OpenClaw's complaint-to-contract compiler will be reused by other supervisors
- OpenClaw's lesson store will be shared across all systems

### Scribblios Dependencies

Scribblios supervisor needs:
- OpenClaw's complaint grounding (to understand user feedback on content)
- OpenClaw's promise tracking (to track content delivery commitments)
- OpenClaw's safe-mode architecture (for voice drift containment)

### Software Engine Dependencies

Software engine supervisor needs:
- OpenClaw's incident ledger (for tracking bug reports)
- OpenClaw's complexity governor (to prevent code bloat)
- OpenClaw's lesson store (for AI coding error patterns)

---

## Next Steps

### Immediate (Before Spec Hardening)

1. **Implement complaint-to-incident system**
   - Add incident ledger (SQLite table)
   - Add complaint grounding (referent resolution, confirmation quiz)
   - Add promise ledger for tracking commitments

2. **Implement meta-repair supervisor**
   - Add Triage supervisor (heavy reasoning)
   - Add Spec writer (Codex-ready specs)
   - Add Reviewer (Codex report review)

3. **Implement complexity governor**
   - Add budget tracking per category
   - Add green/yellow/red zone thresholds
   - Add mandatory consolidation triggers

4. **Implement safe-mode architecture**
   - Add 7-state model
   - Add state transition hooks
   - Add user communication templates

5. **Implement meta-problem expansion loop**
   - Add 7-pass bounded loop
   - Add stop decision logic
   - Add orthogonal scan passes

### Phase 1 Implementation Order

1. OpenClaw supervisor (complaint grounding + incident ledger + promise tracking)
2. Shared MetaOS core (incident ledger + promise ledger + lesson store)
3. Scribblios supervisor (digital-twin protection + three-ring identity)
4. Software engine supervisor (AI error defense + test ladder)
5. Full integration + release governance

---

## Recommendations

### For OpenClaw Specifically

1. **Enable session maintenance by default**
   ```json5
   {
     session: {
       maintenance: {
         mode: "enforce",
         maxDiskBytes: "1gb",
         highWaterBytes: "800mb",
       },
     },
   }
   ```

2. **Add complaint-to-contract compiler**
   - Implement referent resolution over recent context
   - Add confirmation quiz (short, 3-4 options)
   - Add broken contract classification

3. **Add promise ledger**
   - Track all promises made to users
   - Include: who, what, scope, status, update owed
   - Prevent false closure until promises fulfilled

4. **Add complexity governor**
   - Track new state surfaces, services, flags, loops
   - Set budget thresholds
   - Add mandatory consolidation when exceeded

### For MetaOS v2 Overall

1. **Start with OpenClaw supervisor**
   - Most immediate need
   - Complaint grounding is foundational
   - Reusable by other systems

2. **Build shared MetaOS core in parallel**
   - Incident ledger (can start as SQLite)
   - Promise ledger
   - Lesson store with decay
   - Complexity governor

3. **Harden specs after implementation starts**
   - Don't wait for perfect specs
   - Implement → learn → adjust
   - Use repo audit findings to guide implementation

---

## Summary

**Current state**: OpenClaw has sophisticated session management, memory system, and gateway architecture — but lacks the self-improving infrastructure described in RAW THREADS.

**Major gaps**: No complaint-to-incident system, no meta-repair supervisor, no promise tracking, no complexity governor, no safe-mode architecture, no meta-problem expansion loop.

**Next phase**: Implement OpenClaw supervisor + shared MetaOS core (incident ledger, promise ledger, lesson store, complexity governor).

**Timeline**: 2-3 weeks for OpenClaw supervisor, 4-6 weeks for full MetaOS core.

---

*Status: repo-audited (2026-03-14). Findings will inform Phase 1 spec hardening.*
