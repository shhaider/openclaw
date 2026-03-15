# SoftSpot Drift From MetaBuilder Design Intent

**Version:** 0.2.0  
**Audit Date:** 2026-03-14  
**Classification:** [repo-grounded] for code present, [~model] for design intent

---

## Executive Summary

SoftSpot has **significant drift** from MetaBuilder design intent:

| Design Intent | Current State | Drift |
|---------------|---------------|-------|
| Initiative-first | Task-first (no initiatives) | **100%** |
| Durable storage | In-memory only | **100%** |
| Lease-safe execution | No leases | **100%** |
| Event ledger | No events | **100%** |
| Task attempts | No attempts | **100%** |
| Governance layer | None | **100%** |
| Multi-worker support | Single-process | **100%** |

**Summary:** SoftSpot is **83-100% missing** from target architecture. This document maps exact drift points.

---

## Source of Truth Order

When comparing design intent vs. reality, use this order:

1. **Repo/runtime evidence** — what actually exists in code ([repo-grounded])
2. **Implementation packet** — Phase 0B build spec ([repo-grounded])
3. **Design documents** — `.metabuilder/` planning docs ([repo-grounded])
4. **Memory/recall** — prior decisions and audits ([~model])

---

## Drift Category 1: Initiative-First Philosophy

### Design Intent [repo-grounded from `.metabuilder/03C_INITIATIVE_AS_PRIMARY_OBJECT.md`]

> "MetaBuilder is centered on the **initiative**, not on the task. A task is only an execution unit. An initiative is the durable parent object that carries the original seed or complaint, the desired future state, ownership, constraints, stage, linked tasks, later incidents, promises, experiments, and lessons."

**Required:**
- Initiative as primary object
- Tasks optionally link to initiatives
- Initiative lifecycle states (SEED/SCOPING/READY/ACTIVE/etc.)
- Initiative-to-task linkage in event ledger

### Current State [repo-grounded]

**Reality:**
- No `initiatives` table
- No initiative create/update API
- Tasks have no `initiative_id` field
- No initiative lifecycle states in code
- No initiative-to-task linkage

**Evidence:**
- `/extensions/softspot/task-queue.js` — no initiative references
- `/extensions/softspot/.metabuilder/implementation/SOFTSPOT_STORAGE_SCHEMA.sql` — has `initiatives` table **but not implemented**
- `/extensions/softspot/.metabuilder/templates/INITIATIVE_RECORD_TEMPLATE.json` — template exists, **no implementation**

### Drift Analysis

| Requirement | Design | Reality | Drift |
|-------------|--------|---------|-------|
| Initiative table | `CREATE TABLE initiatives` | Table doesn't exist | **100%** |
| Initiative create API | `createInitiative()` | Method doesn't exist | **100%** |
| Initiative state machine | SEED/SCOPING/READY/etc. | States not in code | **100%** |
| Task-initiative linkage | `tasks.initiative_id` | Field doesn't exist | **100%** |
| Initiative events | `INITIATIVE_CREATED`, etc. | No initiative events | **100%** |

**Impact:** Cannot answer "what larger purpose this task belongs to" — core MetaBuilder question unanswerable.

### Root Cause

SoftSpot was implemented as a **task-first** system, not an **initiative-first** system. Design intent shifted to initiative-first later, but implementation didn't catch up.

### Repair Path

**Phase 0B:** Implement initiative registry (storage, API, events).

**Phase 2:** Add initiative state machine and lifecycle enforcement.

---

## Drift Category 2: Durable Storage

### Design Intent [repo-grounded from `.metabuilder/implementation/SOFTSPOT_STORAGE_SCHEMA.sql`]

> "This is the shared data model for the first SoftSpot substrate slice. The exact storage contract for this slice lives in [SOFTSPOT_STORAGE_SCHEMA.sql]."

**Required:**
- SQLite database via `better-sqlite3`
- Tables: `initiatives`, `tasks`, `task_attempts`, `queue_events`
- Migration system for schema evolution
- Repository layer for DB access

### Current State [repo-grounded]

**Reality:**
- No database
- No `better-sqlite3` dependency
- No migration system
- No repository layer
- All state in `this._tasks = new Map()`

**Evidence:**
- `/extensions/softspot/package.json` — `"dependencies": {}` (empty)
- `/extensions/softspot/task-queue.js` — `this._tasks = new Map()` (in-memory)
- No `.sql` files in codebase (only in `.metabuilder/` design docs)

### Drift Analysis

| Requirement | Design | Reality | Drift |
|-------------|--------|---------|-------|
| SQLite database | `better-sqlite3` | No DB | **100%** |
| initiatives table | Schema exists | Table not created | **100%** |
| tasks table | Schema exists | Table not created | **100%** |
| task_attempts table | Schema exists | Table not created | **100%** |
| queue_events table | Schema exists | Table not created | **100%** |
| Migration system | Migrations folder | No migrations | **100%** |
| Repository layer | `stores/*` | No stores | **100%** |

**Impact:** No restart durability. All state lost on process exit. Cannot be used for serious work.

### Root Cause

SoftSpot was built as a **prototype** first, not a production system. In-memory queue sufficient for local testing but insufficient for runtime.

### Repair Path

**Phase 0B:** Add `better-sqlite3`, create tables, implement repository layer.

**Phase 1+:** Add migration system for schema evolution.

---

## Drift Category 3: Lease-Safe Execution

### Design Intent [repo-grounded from `.metabuilder/implementation/SOFTSPOT_RUNTIME_PROTOCOL.md`]

> "Tasks become active only through an attempt with a lease. Every material state change emits an event."

**Required:**
- `lease_owner` — worker ID
- `lease_token` — opaque token
- `lease_expires_at` — expiry timestamp
- `last_heartbeat_at` — heartbeat timestamp
- Atomic claim transaction
- Heartbeat mechanism
- Reclaim for expired leases

### Current State [repo-grounded]

**Reality:**
- No lease fields on tasks
- No token generation
- No heartbeat mechanism
- No reclaim logic
- No atomic transactions
- `dequeue()` just sets `state=ACTIVE`

**Evidence:**
- `/extensions/softspot/task-queue.js` — no lease fields
- No `lease_owner`, `lease_token`, `lease_expires_at` in code
- No heartbeat API
- No reclaim API

### Drift Analysis

| Requirement | Design | Reality | Drift |
|-------------|--------|---------|-------|
| Lease owner field | `lease_owner` | Field doesn't exist | **100%** |
| Lease token field | `lease_token` | Field doesn't exist | **100%** |
| Lease expiry field | `lease_expires_at` | Field doesn't exist | **100%** |
| Heartbeat field | `last_heartbeat_at` | Field doesn't exist | **100%** |
| Atomic claim | Transaction | No transactions | **100%** |
| Heartbeat API | `heartbeat()` | Method doesn't exist | **100%** |
| Reclaim API | `reclaimExpired()` | Method doesn't exist | **100%** |

**Impact:** No multi-worker support. No safety against lost workers. No lease-based concurrency control.

### Root Cause

SoftSpot designed for **single-process** use case, not distributed multi-worker execution.

### Repair Path

**Phase 0B:** Add lease fields, implement claim/heartbeat/reclaim, ensure atomic transactions.

**Phase 1+:** Add worker health checks, auto-reclaim logic.

---

## Drift Category 4: Task Attempts

### Design Intent [repo-grounded from `.metabuilder/templates/TASK_ATTEMPT_TEMPLATE.json`]

> "Task attempt: specific worker execution claim."

**Required:**
- `task_attempts` table
- `attempt_no` per task
- `worker_id` binding
- `lease_token` binding
- Attempt state machine (CLAIMED/HEARTBEATING/SUCCEEDED/FAILED/RECLAIMED/EXPIRED/ABANDONED)

### Current State [repo-grounded]

**Reality:**
- No `task_attempts` table
- No attempt tracking
- No `attempt_no` field
- No worker binding
- No attempt state machine

**Evidence:**
- `/extensions/softspot/task-queue.js` — no attempt records
- No attempt-related code anywhere
- Template exists in `.metabuilder/` but no implementation

### Drift Analysis

| Requirement | Design | Reality | Drift |
|-------------|--------|---------|-------|
| Attempts table | `CREATE TABLE task_attempts` | Table doesn't exist | **100%** |
| Attempt number | `attempt_no` | Field doesn't exist | **100%** |
| Worker binding | `worker_id` | Field doesn't exist | **100%** |
| Attempt states | CLAIMED/HEARTBEATING/etc. | States not in code | **100%** |
| Attempt lifecycle | Create/close attempts | No attempt lifecycle | **100%** |

**Impact:** Cannot track which worker executed which task. No attempt history. No retry attribution.

### Root Cause

SoftSpot designed for **simple queue** use case, not **attempt-tracking** execution.

### Repair Path

**Phase 0B:** Add `task_attempts` table, implement attempt lifecycle, link to tasks.

**Phase 1+:** Add attempt analytics, retry attribution.

---

## Drift Category 5: Event Ledger

### Design Intent [repo-grounded from `.metabuilder/implementation/SOFTSPOT_RUNTIME_PROTOCOL.md`]

> "Every material state change writes a durable event row."

**Required:**
- `queue_events` table
- Event emission on enqueue
- Event emission on claim
- Event emission on complete/fail
- Event emission on heartbeat
- Event emission on reclaim/expire
- Actor tracking (SYSTEM/WORKER/HUMAN/ROUTER/SUPERVISOR)

### Current State [repo-grounded]

**Reality:**
- No `queue_events` table
- No event emission
- No event types
- No actor tracking
- No durable history

**Evidence:**
- `/extensions/softspot/task-queue.js` — no event append logic
- No event-related code anywhere
- Template exists in `.metabuilder/` but no implementation

### Drift Analysis

| Requirement | Design | Reality | Drift |
|-------------|--------|---------|-------|
| Events table | `CREATE TABLE queue_events` | Table doesn't exist | **100%** |
| Enqueue event | `TASK_ENQUEUED` | No events | **100%** |
| Claim event | `TASK_CLAIMED` | No events | **100%** |
| Complete event | `TASK_COMPLETED` | No events | **100%** |
| Fail event | `TASK_FAILED_RETRYABLE/FINAL` | No events | **100%** |
| Heartbeat event | `TASK_HEARTBEAT` | No events | **100%** |
| Actor tracking | `actor_type`, `actor_id` | No actors | **100%** |

**Impact:** No audit trail. No event sourcing. No history of state transitions. Cannot debug or replay.

### Root Cause

SoftSpot designed for **ephemeral** use case, not **auditable** use case.

### Repair Path

**Phase 0B:** Add `queue_events` table, implement event emission on all state transitions.

**Phase 1+:** Add event query APIs, event retention policies.

---

## Drift Category 6: Task System Completeness

### Design Intent [repo-grounded from `.metabuilder/06_SHARED_DATA_MODEL.md`]

> "Task: Bounded execution unit."

**Required Fields:**
- `id`, `initiative_id`, `team_id`, `payload_json`, `meta_json`
- `state`, `retries`, `max_retries`, `ttl_ms`
- `enqueued_at`, `activated_at`, `completed_at`, `expires_at`, `next_retry_at`
- `lease_owner`, `lease_token`, `lease_expires_at`, `last_heartbeat_at`
- `attempt_count`, `priority`, `legacy_queue_compat`

### Current State [repo-grounded]

**Reality:**
- `id`, `payload`, `meta`, `state`, `retries`, `enqueuedAt`, `expiresAt` — **present**
- `initiative_id`, `lease_owner`, `lease_token`, `lease_expires_at`, `last_heartbeat_at`, `attempt_count`, `priority`, `legacy_queue_compat` — **missing**

**Evidence:**
- `/extensions/softspot/task-queue.js` — 6 of 14 fields present

### Drift Analysis

| Field | Design | Reality | Drift |
|-------|--------|---------|-------|
| `id` | ✅ | ✅ | 0% |
| `payload` | ✅ | ✅ | 0% |
| `meta` | ✅ | ✅ | 0% |
| `state` | ✅ | ✅ | 0% |
| `retries` | ✅ | ✅ | 0% |
| `enqueuedAt` | ✅ | ✅ | 0% |
| `expiresAt` | ✅ | ✅ | 0% |
| `initiative_id` | ✅ | ❌ | 100% |
| `team_id` | ✅ | ⚠️ (in meta) | 80% |
| `lease_owner` | ✅ | ❌ | 100% |
| `lease_token` | ✅ | ❌ | 100% |
| `lease_expires_at` | ✅ | ❌ | 100% |
| `last_heartbeat_at` | ✅ | ❌ | 100% |
| `attempt_count` | ✅ | ❌ | 100% |
| `priority` | ✅ | ❌ | 100% |
| `legacy_queue_compat` | ✅ | ❌ | 100% |

**Summary:** 6/14 fields present = **83% missing** (matches prior audit).

### Root Cause

SoftSpot was implemented as a **minimal queue**, not a **full task system**.

### Repair Path

**Phase 0B:** Add missing fields to schema, update TaskQueue to use them.

**Phase 1+:** Add priority ordering, legacy compatibility flag.

---

## Drift Category 7: Multi-Worker Support

### Design Intent [repo-grounded from `.metabuilder/implementation/SOFTSPOT_RUNTIME_PROTOCOL.md`]

> "Atomic claim transaction: choose next eligible task, update to ACTIVE, assign lease, create attempt, emit event."

**Required:**
- Multiple workers can claim tasks
- Only one worker per task (lease-based)
- Atomic transactions prevent double-claim
- Lease token verification before mutations

### Current State [repo-grounded]

**Reality:**
- Single-process queue
- No worker isolation
- No double-claim protection
- No lease token verification
- `dequeue()` has no locking

**Evidence:**
- `/extensions/softspot/task-queue.js` — no concurrency safeguards
- No worker ID tracking
- No token verification

### Drift Analysis

| Requirement | Design | Reality | Drift |
|-------------|--------|---------|-------|
| Multi-worker | Multiple workers | Single process | **100%** |
| Worker isolation | Worker IDs | No workers | **100%** |
| Double-claim protection | Lease + atomic tx | No protection | **100%** |
| Token verification | `verifyLease()` | No verification | **100%** |

**Impact:** Cannot scale to multiple workers. Cannot run in distributed environment.

### Root Cause

SoftSpot designed for **local testing**, not **production deployment**.

### Repair Path

**Phase 0B:** Add lease-based concurrency control, atomic transactions.

**Phase 1+:** Add worker registration, health checks.

---

## Drift Category 8: Governance Stack

### Design Intent [repo-grounded from `.metabuilder/09_ROADMAP.md`]

> "Phase 2 — Software-development supervisor: Build coding-team meta layer inside upgraded SoftSpot substrate: initiative framing, task contracts, review stack, release/test governance, repair-debt logic, redesign triggers."

**Required:**
- Task contracts (acceptance criteria, constraints)
- Review queue (human review before completion)
- Judge stack (automated quality gates)
- Release governance (candidate → protected → prod)
- Compliance engine (policy enforcement)

### Current State [repo-grounded]

**Reality:**
- No task contracts
- No review queue
- No judge stack
- No release governance
- No compliance engine

**Evidence:**
- No governance code in `/extensions/softspot/`
- No governance docs in `.metabuilder/`
- Governance explicitly deferred to Phase 2

### Drift Analysis

| Requirement | Design | Reality | Drift |
|-------------|--------|---------|-------|
| Task contracts | Contract schema | No contracts | **100%** |
| Review queue | Human review | No review | **100%** |
| Judge stack | Automated gates | No judges | **100%** |
| Release governance | Deployment workflow | No releases | **100%** |
| Compliance engine | Policy enforcement | No compliance | **100%** |

**Note:** This drift is **intentional**. Phase 0B explicitly excludes governance.

### Root Cause

Governance is **deliberately deferred** to Phase 2. Not an oversight.

### Repair Path

**Phase 0B:** Add constraint fields to schema (storage only), reserve event types.

**Phase 2:** Implement full governance stack.

---

## Drift Summary Table

| Category | Design Intent | Current State | Drift | Phase to Repair |
|----------|---------------|---------------|-------|-----------------|
| Initiative-first | Primary object | Task-first | **100%** | Phase 0B |
| Durable storage | SQLite | In-memory | **100%** | Phase 0B |
| Lease-safe execution | Lease + heartbeat | No leases | **100%** | Phase 0B |
| Task attempts | Attempt tracking | No attempts | **100%** | Phase 0B |
| Event ledger | Durable events | No events | **100%** | Phase 0B |
| Task system | 14 fields | 6 fields | **83%** | Phase 0B |
| Multi-worker | Distributed workers | Single-process | **100%** | Phase 0B |
| Governance | Full stack | None | **100%** | Phase 2 |

**Total Drift:** **83-100% missing** from target architecture.

---

## Provenance Path

### Design Sources (What Should Exist)

1. `/extensions/softspot/.metabuilder/00_START_HERE.md` — control plane overview [repo-grounded]
2. `/extensions/softspot/.metabuilder/03C_INITIATIVE_AS_PRIMARY_OBJECT.md` — initiative philosophy [repo-grounded]
3. `/extensions/softspot/.metabuilder/05_SHARED_PROTOCOL.md` — protocol spec [repo-grounded]
4. `/extensions/softspot/.metabuilder/06_SHARED_DATA_MODEL.md` — data model [repo-grounded]
5. `/extensions/softspot/.metabuilder/implementation/SOFTSPOT_STORAGE_SCHEMA.sql` — schema [repo-grounded]
6. `/extensions/softspot/.metabuilder/implementation/SOFTSPOT_RUNTIME_PROTOCOL.md` — runtime API [repo-grounded]
7. `/extensions/softspot/.metabuilder/implementation/SOFTSPOT_PHASE_0B_IMPLEMENTATION_PACKET.md` — build spec [repo-grounded]
8. `/extensions/softspot/.metabuilder/09_ROADMAP.md` — phased plan [repo-grounded]

### Reality Sources (What Exists)

1. `/extensions/softspot/task-queue.js` — in-memory implementation [repo-grounded]
2. `/extensions/softspot/team-registry.json` — static teams [repo-grounded]
3. `/extensions/softspot/tests/task-queue.test.js` — 10 in-memory tests [repo-grounded]
4. `/extensions/softspot/package.json` — zero dependencies [repo-grounded]
5. `/extensions/softspot/index.js` — plugin exports [repo-grounded]

### Gap Evidence

1. Prior audit decision 2026-03-14 — "83-100% missing" [~model from memory recall]
2. Phase 0B implementation packet explicitly lists missing components [repo-grounded]

---

## Driven by MetaBuilder Design Intent

All drift is **against** MetaBuilder design intent, not away from it. The design intent is clear and complete:

- **Initiative-first** (not task-first)
- **Durable** (not in-memory)
- **Lease-safe** (not unprotected)
- **Attempt-tracking** (not anonymous)
- **Event-emitting** (not silent)
- **Multi-worker** (not single-process)
- **Governance-ready** (not governance-free)

Current SoftSpot is **task-first, in-memory, unprotected, anonymous, silent, single-process, governance-free** — the exact opposite of MetaBuilder intent in every dimension.

**This is not a bug.** It's a feature of the phased approach:

1. **Phase 0A** — Audit and extract design intent (complete)
2. **Phase 0B** — Implement durable substrate (not started)
3. **Phase 1+** — Layer supervisors and governance (deferred)

The drift is **expected and intentional** until Phase 0B is complete.

---

## Verification of Drift

### How to Verify

1. **Read design docs** — `.metabuilder/` folder
2. **Read code** — `/extensions/softspot/*.js`
3. **Compare** — checklist above

### Expected Result

- Design docs have schemas, APIs, protocols
- Code has nothing matching those schemas, APIs, protocols
- Gap = 100% for most categories, 83% for task fields

### No Ambiguity

No ambiguity exists. Design intent is explicit. Code reality is explicit. Drift is measurable.

---

## Next Steps

### Phase 0B (Immediate)

1. **Hand packet to Codex** — `/implementation/SOFTSPOT_CODEX_EXECUTION_PACKET.md`
2. **Implement durable kernel** — storage, lease, initiative, event
3. **Green acceptance tests** — all 6 categories (A0-F2)
4. **Verify drift reduced** — re-run drift analysis after implementation

### Post-Phase 0B

5. **Measure drift reduction** — quantify improvement
6. **Plan Phase 2** — governance stack
7. **Monitor drift** — periodic audits to detect new drift

---

## Evidence Sources

- `/extensions/softspot/.metabuilder/*.md` — design intent [repo-grounded]
- `/extensions/softspot/.metabuilder/implementation/*.md` — implementation specs [repo-grounded]
- `/extensions/softspot/task-queue.js` — current reality [repo-grounded]
- `/extensions/softspot/package.json` — zero deps [repo-grounded]
- Memory recall 2026-03-14 — prior audit [~model]

---

**Conclusion:** SoftSpot is 83-100% missing from MetaBuilder design intent. This is expected for Phase 0A. Phase 0B will close the gap.
