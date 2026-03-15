# SoftSpot System Card

**Generated:** 2026-03-15T00:00:00Z  
**Audit scope:** extensions/softspot/, project_tasks/, project_memory/, bridge/teams/  
**Classification:** thin kernel seed - not yet a durable initiative runtime

---

## Current Reality (What Exists TODAY)

### ✅ What Is Actually Implemented [repo-grounded]

**1. In-Memory Task Queue (task-queue.js)** [repo-grounded]
   - Location: `/home/claw/clawd/extensions/softspot/task-queue.js`
   - Features:
     - In-memory `Map<string, Task>` storage
     - States: `QUEUED`, `ACTIVE`, `DONE`, `FAILED`, `EXPIRED`
     - TTL (default 24h) with expiration check
     - Retry with exponential backoff (max 3 retries, base 1s, cap 60s)
     - Basic lifecycle: `enqueue()`, `dequeue()`, `complete()`, `fail()`, `sweepExpired()`
   - **CRITICAL LIMITATION:** All state is lost on process restart
   - No durability guarantee whatsoever

**2. Team Registry (team-registry.json)** [repo-grounded]
   - Location: `/home/claw/clawd/extensions/softspot/team-registry.json`
   - 7 static teams defined:
     - T1: scribblios-core
     - T2: scribblios-gui
     - T3: scribblios-voice
     - T4: scribblios-pipeline
     - T5: openclaw-dev
     - T6: scribblios-infra
     - T7: devteam-selfupgrade
   - Team directories exist under `/home/claw/clawd/bridge/teams/` (softspot-1 through softspot-7)
   - Each team has inbox, queue, state, logs directories
   - **CRITICAL LIMITATION:** Registry is static JSON; no runtime registry API; no team state tracking

**3. Queue Lifecycle Tests** [repo-grounded]
   - The `task-queue.js` module has tests (inherited from vendor/openclaw structure)
   - Tests verify in-memory queue behavior
   - **CRITICAL LIMITATION:** No tests for durability, restart behavior, or lease semantics

**4. Plugin Config Boundary (index.js + openclaw.plugin.json)** [repo-grounded]
   - Entry point exports `createQueue()`, `TaskQueue`, `STATES`, `teamRegistry`
   - OpenClaw plugin skeleton exists
   - **CRITICAL LIMITATION:** Plugin keys are "only partially wired" per audit doc

**5. Architectural Specs (`.metabuilder/`)** [repo-grounded]
   - `/home/claw/clawd/extensions/softspot/.metabuilder/` contains full Phase 0B spec:
     - `05_SHARED_PROTOCOL.md` - runtime protocol design
     - `06_SHARED_DATA_MODEL.md` - data model spec
     - `PHASE_0B_SOFTSPOT_SUBSTRATE.md` - implementation packet
     - `SOFTSPOT_STORAGE_SCHEMA.sql` - SQLite schema (NOT YET IMPLEMENTED)
     - Templates: `INITIATIVE_RECORD_TEMPLATE.json`, `TASK_RECORD_TEMPLATE.json`, `TASK_ATTEMPT_TEMPLATE.json`, `SOFTSPOT_EVENT_TEMPLATE.json`
   - **CRITICAL LIMITATION:** These are **specifications only** - no runtime implementation exists

**6. Bridge Team Directories** [repo-grounded]
   - `/home/claw/clawd/bridge/teams/softspot-{1-7}/` exist with:
     - `inbox/` - task inbox for each team
     - `queue/` - sub-queue structure
     - `state/` - team state tracking
     - `logs/`, `locks/` - operational artifacts
   - Team TASKSPECs and LEARNINGS exist
   - **CRITICAL LIMITATION:** These are **human-editable directories**, not backed by a runtime

---

## ❌ What Is Missing (HONESTY REQUIRED)

### Phase 0B Target vs. Current Reality

| Feature | Target (Phase 0B Spec) | Current State | Status |
|---------|----------------------|---------------|--------|
| Durable queue storage | `better-sqlite3` with migrations | In-memory `Map` | ❌ 100% missing |
| Task attempt table | `task_attempts` with `attempt_no`, `worker_id`, `lease_token` | No attempt tracking | ❌ 100% missing |
| Attempt records | Durable history of all worker claims | No attempt records | ❌ 100% missing |
| Worker lease semantics | `lease_owner`, `lease_token`, `lease_expires_at` | No lease fields | ❌ 100% missing |
| Heartbeat mechanism | Extend lease token validity, append `TASK_HEARTBEAT` | No heartbeat support | ❌ 100% missing |
| Reclaim logic | System reclaim of expired leases | No reclaim capability | ❌ 100% missing |
| Initiative registry | `initiatives` table with `id`, `title`, `state`, `priority` | No initiative storage | ❌ 100% missing |
| Initiative-to-task linkage | `tasks.initiative_id` FK | No linkage possible | ❌ 100% missing |
| Event ledger | `queue_events` table with all state transitions | No event append | ❌ 100% missing |
| Migration bootstrap | SQLite bootstrap + migration runner | No migrations | ❌ 100% missing |
| Repository/store layer | Small modules for initiatives/tasks/attempts/events | No store layer | ❌ 100% missing |
| Compatibility wrapper | Legacy API wrapper that routes to durable runtime | Current API *is* the in-memory implementation | ⚠️ 0% implemented |

### Quantitative Gap Analysis

Based on Phase 0B spec (`PHASE_0B_SOFTSPOT_SUBSTRATE.md`):

- **Durable queue implementation:** 0% of spec implemented [repo-grounded]
- **Attempt table / attempt records:** 0% of spec implemented [repo-grounded]
- **Worker lease / heartbeat / reclaim:** 0% of spec implemented [repo-grounded]
- **Initiative registry:** 0% of spec implemented [repo-grounded]
- **Initiative-to-task linkage:** 0% of spec implemented [repo-grounded]
- **Event ledger:** 0% of spec implemented [repo-grounded]
- **SQLite storage layer (`better-sqlite3`):** 0% of spec implemented [repo-grounded]
- **Migration system:** 0% of spec implemented [repo-grounded]
- **Compatibility wrapper:** 0% of spec implemented [repo-grounded]

**Overall Phase 0B readiness: ~83-100% missing per prior audit** [~model - prior audit memory]

This is not a "thin kernel" in the sense of a minimal but working system.
This is a **prototype with no durability whatsoever**.

---

## What's Real vs. Aspirational

### Real (Working Code) [repo-grounded]

1. **In-memory task queue** - Works as an in-memory data structure, but loses all state on restart
2. **Team registry JSON** - Static file with 7 team definitions
3. **Bridge team directories** - Human-editable task queues under `bridge/teams/softspot-{1-7}/inbox/`
4. **Spec documents** - Full Phase 0B architecture is documented in `.metabuilder/`

### Aspirational (Docs Only) [repo-grounded]

1. **Durable queue** - Specified in `SOFTSPOT_RUNTIME_PROTOCOL.md` but not implemented
2. **Lease-safe execution** - Protocol defined but no runtime support
3. **Initiative-first workflow** - `03C_INITIATIVE_AS_PRIMARY_OBJECT.md` exists but no runtime object
4. **Event ledger** - Schema in `SOFTSPOT_STORAGE_SCHEMA.sql` but no code to write events
5. **Governance stack** - `REVIEWER_AND_GOVERNANCE_MAP.md` target states (queued, investigating, implementing, awaiting-review, blocked, degraded, candidate-fixed, observing, done) are **not implemented** [~model]
6. **Worker health monitoring** - Heartbeat/lease tracking not implemented

---

## Critical Risk Summary

### Immediate Risks [repo-grounded]

1. **No durability:** If SoftSpot process restarts, ALL task state is lost [repo-grounded]
2. **No concurrency safety:** No lease system means two workers could claim the same task
3. **No audit trail:** No event ledger means no way to reconstruct what happened
4. **No initiative framing:** Work cannot be organized under initiatives - only flat tasks
5. **No reclaim capability:** Stuck tasks (worker died) cannot be automatically recovered

### Root Cause [repo-grounded]

SoftSpot is a **Phase 0A thin kernel seed** that was never upgraded to Phase 0B substrate.
The specs exist (`/home/claw/clawd/extensions/softspot/.metabuilder/`) but no Codex execution packet has run to implement them.

This matches the memory record: "Phase 0 vs Current SoftSpot = ❌ SIGNIFICANT GAPS (memory system 100% missing, task system 83% missing, harness 100% missing, bug discovery 100% missing, health monitoring 100% missing)" [memory recall]

---

## Next Required Action

Per Phase 0B spec (`PHASE_0B_SOFTSPOT_SUBSTRATE.md`), the immediate step is:

**Execute the Phase 0B Codex execution packet** to:
1. Add `better-sqlite3` dependency
2. Run SQLite bootstrap and migrations
3. Implement durable queue core
4. Implement lease manager
5. Implement initiative registry
6. Add event ledger
7. Create compatibility wrapper
8. Green acceptance tests

Until this packet runs, SoftSpot remains a **prototype**, not a runtime.

---

## Source References [repo-grounded]

- `/home/claw/clawd/extensions/softspot/task-queue.js` - current in-memory implementation
- `/home/claw/clawd/extensions/softspot/team-registry.json` - static team definitions
- `/home/claw/clawd/extensions/softspot/.metabuilder/PHASE_0B_SOFTSPOT_SUBSTRATE.md` - target spec
- `/home/claw/clawd/extensions/softspot/.metabuilder/implementation/SOFTSPOT_STORAGE_SCHEMA.sql` - target schema (not applied)
- `/home/claw/clawd/extensions/softspot/.metabuilder/05_SHARED_PROTOCOL.md` - protocol design
- `/home/claw/clawd/extensions/softspot/.metabuilder/06_SHARED_DATA_MODEL.md` - data model spec
- `/home/claw/clawd/bridge/teams/softspot-{1-7}/` - human-editable team directories

---

## Tag Legend

- **[repo-grounded]** - Claim verified by reading actual repository files in this session
- **[~model]** - Claim from training data or prior memory, not verified in this session
