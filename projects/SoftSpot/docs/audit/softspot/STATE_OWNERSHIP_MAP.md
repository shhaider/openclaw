# SoftSpot State Ownership Map

**Version:** 0.2.0  
**Audit Date:** 2026-03-14  
**Classification:** [repo-grounded] for code present, [~model] for design intent

---

## Executive Summary

This map documents **what owns what state** in SoftSpot:

- **Initiative registry** — currently **100% missing**
- **Task registry** — currently **in-memory only**, 83% of target spec missing
- **Attempt registry** — currently **100% missing**
- **Event ledger** — currently **100% missing**

All registries are **planning vocabulary only** in `.metabuilder/` docs. No implementation exists.

---

## Current State Ownership [repo-grounded]

### 1. Initiative Registry

**Status:** **100% missing**

**What Exists:**
- None. No `initiatives` table. No initiative create/update API. No initiative records.

**Evidence:**
- `task-queue.js` has no reference to initiatives
- No `initiatives` table in any schema file (design docs have schema, code does not)
- No initiative lifecycle states in code

**What's Missing:**
- `initiatives` SQLite table
- `createInitiative()` API
- `getInitiative()` API
- `updateInitiative()` API
- `listInitiatives()` API
- Initiative-to-task linkage logic
- Initiative state machine (SEED/SCOPING/READY/etc.)
- Event emission for initiative transitions

**Design Intent (from `.metabuilder/06_SHARED_DATA_MODEL.md`):**
```sql
CREATE TABLE initiatives (
  id TEXT PRIMARY KEY,
  parent_initiative_id TEXT REFERENCES initiatives(id),
  kind TEXT NOT NULL DEFAULT 'software_work',
  title TEXT NOT NULL,
  seed_text TEXT NOT NULL,
  desired_outcome TEXT,
  state TEXT NOT NULL CHECK (state IN ('SEED','SCOPING','READY','ACTIVE','BLOCKED','REVIEW','DONE','ABANDONED','CANCELLED')),
  priority TEXT NOT NULL DEFAULT 'normal',
  owner_type TEXT NOT NULL DEFAULT 'human',
  owner_id TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  metadata_json TEXT NOT NULL DEFAULT '{}',
  constraints_json TEXT NOT NULL DEFAULT '[]'
);
```

**Reality:** This table **does not exist** in codebase.

---

### 2. Task Registry

**Status:** **83% missing** from target spec

**What Exists:**
- In-memory `Map<string, Task>` in `task-queue.js`
- Task object with fields: `id`, `payload`, `meta`, `state`, `retries`, `enqueuedAt`, `expiresAt`, `activatedAt`, `completedAt`, `error`, `nextRetryAt`

**Evidence:**
```javascript
this._tasks = new Map();  // in-memory only

class TaskQueue {
  enqueue(payload, meta = {}) {
    const task = {
      id: this._nextId(),
      payload,
      meta,
      state: STATES.QUEUED,
      retries: 0,
      enqueuedAt: now,
      expiresAt: now + this.ttlMs,
      activatedAt: null,
      completedAt: null,
      error: null,
      nextRetryAt: null,
    };
    this._tasks.set(id, task);
    return task;
  }
}
```

**What's Missing (from target spec):**
| Field | Status | Purpose |
|-------|--------|---------|
| `initiative_id` | ❌ missing | Link to initiative parent |
| `team_id` | ✅ present (in meta) | Team assignment |
| `lease_owner` | ❌ missing | Worker ID holding lease |
| `lease_token` | ❌ missing | Opaque lease token |
| `lease_expires_at` | ❌ missing | Lease expiry timestamp |
| `last_heartbeat_at` | ❌ missing | Last heartbeat timestamp |
| `attempt_count` | ❌ missing | Total attempts made |
| `parent_task_id` | ❌ missing | Parent task reference |
| `priority` | ❌ missing | Priority ordering |
| `legacy_queue_compat` | ❌ missing | Compatibility flag |

**State Machine:**
- ✅ `QUEUED`, `ACTIVE`, `DONE`, `FAILED`, `EXPIRED` — present
- ❌ `CANCELLED` — missing from current states

**Ownership:**
- **TaskQueue class** owns the `_tasks` Map
- **No external persistence** — all state lost on exit
- **No concurrent access control** — no locking, no transactions

---

### 3. Attempt Registry

**Status:** **100% missing**

**What Exists:**
- None. No attempt records. No `task_attempts` table. No worker binding.

**Evidence:**
- `task-queue.js` has no attempt tracking
- No `attempt_no` field on tasks
- No `worker_id` binding
- No `lease_token` generation

**What's Missing:**
- `task_attempts` SQLite table
- `attempt_no` field on tasks
- `worker_id` binding on tasks
- `lease_token` generation and storage
- Attempt state machine (CLAIMED/HEARTBEATING/SUCCEEDED/FAILED/RECLAIMED/EXPIRED/ABANDONED)
- Attempt close logic on task completion/failure
- Attempt history queries

**Design Intent (from `.metabuilder/templates/TASK_ATTEMPT_TEMPLATE.json`):**
```json
{
  "id": "",
  "task_id": "",
  "attempt_no": 1,
  "worker_id": "",
  "lease_token": "",
  "state": "CLAIMED",
  "claimed_at": 0,
  "first_heartbeat_at": null,
  "last_heartbeat_at": null,
  "ended_at": null,
  "error_text": null,
  "reclaim_reason": null,
  "metadata": {}
}
```

**Reality:** This object **does not exist** in codebase. No implementation.

---

### 4. Event Ledger

**Status:** **100% missing**

**What Exists:**
- None. No event table. No event emission on state transitions. No durable history.

**Evidence:**
- `task-queue.js` has no event append logic
- No `queue_events` table
- No event types defined
- No actor tracking

**What's Missing:**
- `queue_events` SQLite table
- Event emission on enqueue
- Event emission on claim
- Event emission on heartbeat
- Event emission on complete
- Event emission on fail (retryable/final)
- Event emission on reclaim
- Event emission on expire
- Event emission on initiative transitions
- Event query APIs

**Design Intent (from `.metabuilder/templates/SOFTSPOT_EVENT_TEMPLATE.json`):**
```json
{
  "id": "",
  "aggregate_type": "TASK",
  "aggregate_id": "",
  "initiative_id": null,
  "task_id": null,
  "attempt_id": null,
  "event_type": "TASK_ENQUEUED",
  "actor_type": "SYSTEM",
  "actor_id": null,
  "occurred_at": 0,
  "payload": {},
  "source": "softspot",
  "correlation_id": null,
  "causation_id": null
}
```

**Reality:** This object **does not exist** in codebase. No implementation.

---

## Target State Ownership (Phase 0B) [repo-grounded from .metabuilder docs]

### 1. Initiative Registry

**Ownership:** `InitiativeStore` class (new module)

**Methods:**
- `createInitiative(input)` — insert row, emit `INITIATIVE_CREATED`
- `getInitiative(id)` — select row
- `updateInitiative(id, updates)` — update row, emit `INITIATIVE_UPDATED`
- `listInitiatives(options)` — paginated list
- `deleteInitiative(id)` — soft delete or hard delete?

**State Machine:**
```
SEED → SCOPING → READY → ACTIVE → BLOCKED → REVIEW → DONE
  ↓          ↓          ↓         ↓         ↓         ↓
ABANDONED  ABANDONED  ABANDONED  ABANDONED  ABANDONED  ABANDONED
  ↓          ↓          ↓         ↓         ↓         ↓
CANCELLED  CANCELLED  CANCELLED  CANCELLED  CANCELLED  CANCELLED
```

**Event Emission:**
- `INITIATIVE_CREATED` on create
- `INITIATIVE_UPDATED` on update
- `INITIATIVE_STATE_CHANGED` on state transition

**Ownership Rules:**
- **InitiativeStore** owns the `initiatives` table
- **Runtime** owns state transitions (validates transitions)
- **EventStore** owns event emission
- **No direct DB access** — all via repository methods

---

### 2. Task Registry

**Ownership:** `TaskStore` class (new module) + `DurableQueue` runtime

**Methods:**
- `enqueueTask({ payload, meta, initiativeId?, teamId?, ... })` — insert row, emit `TASK_ENQUEUED` (+ `TASK_LINKED_TO_INITIATIVE` if linked)
- `getTask(id)` — select row
- `listTasks(options)` — paginated list, filter by state/team/initiative
- `updateTask(id, updates)` — update row (internal use)
- `deleteTask(id)` — soft delete?

**State Machine:**
```
QUEUED → ACTIVE → DONE
         │
         → FAILED (exhausted retries)
         → EXPIRED (TTL passed)
         → CANCELLED (manual cancel)
```

**Retry Logic:**
- If `retries < max_retries`: transition `ACTIVE → QUEUED`, set `next_retry_at`, increment `retries`
- Else: transition `ACTIVE → FAILED`, set `completed_at`

**Ownership Rules:**
- **TaskStore** owns the `tasks` table
- **DurableQueue** owns state transitions (via `claimNext()`, `completeTask()`, `failTask()`, etc.)
- **LeaseManager** owns lease field updates
- **EventStore** owns event emission
- **No direct DB access** — all via repository methods

**Field Ownership:**
| Field | Owner | Notes |
|-------|-------|-------|
| `id` | TaskStore | UUID generation |
| `initiative_id` | TaskStore (optional) | Foreign key to initiatives |
| `payload_json` | Caller | Arbitrary JSON |
| `meta_json` | Caller | Arbitrary JSON |
| `state` | DurableQueue | State machine transitions |
| `retries` | DurableQueue | Incremented on fail |
| `max_retries` | Caller (default 3) | Set on enqueue |
| `ttl_ms` | Caller (default 24h) | Set on enqueue |
| `lease_owner` | LeaseManager | Set on claim, cleared on complete/fail/reclaim |
| `lease_token` | LeaseManager | Generated on claim, verified on mutations |
| `lease_expires_at` | LeaseManager | Set on claim, extended on heartbeat |
| `attempt_count` | DurableQueue | Incremented on claim |
| `legacy_queue_compat` | DurableQueue | Flag for compatibility wrapper |

---

### 3. Attempt Registry

**Ownership:** `AttemptStore` class (new module) + `LeaseManager` runtime

**Methods:**
- `createAttempt({ taskId, workerId, leaseToken })` — insert row, return attempt
- `getAttempt(id)` — select row
- `getAttemptByTask(taskId)` — get current open attempt
- `closeAttempt(id, state, error?)` — update row, set `ended_at`
- `listAttempts(options)` — paginated list

**State Machine:**
```
CLAIMED → HEARTBEATING → SUCCEEDED
                     │
                     → FAILED
                     → RECLAIMED
                     → EXPIRED
                     → ABANDONED
```

**Ownership Rules:**
- **AttemptStore** owns the `task_attempts` table
- **LeaseManager** owns attempt creation on claim
- **DurableQueue** owns attempt closure on complete/fail
- **LeaseManager** owns attempt closure on reclaim/expiry
- **EventStore** owns event emission

**Relationship to Tasks:**
- One attempt per task at a time (one open attempt)
- `task_attempts.attempt_no` is monotonically increasing per task
- When task is claimed: increment `task.attempt_count`, insert new attempt row
- When task completes/fails/reclaims: close current attempt row

---

### 4. Event Ledger

**Ownership:** `EventStore` class (new module) + Runtime hooks

**Methods:**
- `appendEvent(event)` — insert row, return event id
- `listEvents(options)` — paginated list, filter by aggregate/type/actor
- `getEventsForAggregate(aggregateType, aggregateId)` — query by aggregate
- `getEventsForInitiative(initiativeId)` — query by initiative
- `getEventsForTask(taskId)` — query by task

**Event Types:**
| Type | Aggregate | When Emitted |
|------|-----------|--------------|
| `INITIATIVE_CREATED` | INITIATIVE | On initiative create |
| `INITIATIVE_UPDATED` | INITIATIVE | On initiative update |
| `TASK_ENQUEUED` | TASK | On task enqueue |
| `TASK_LINKED_TO_INITIATIVE` | TASK | On task enqueue with initiativeId |
| `TASK_CLAIMED` | TASK | On task claim |
| `TASK_HEARTBEAT` | TASK | On task heartbeat |
| `TASK_COMPLETED` | TASK | On task complete |
| `TASK_FAILED_RETRYABLE` | TASK | On task fail with retries remaining |
| `TASK_FAILED_FINAL` | TASK | On task fail with no retries |
| `TASK_RECLAIMED` | TASK | On task reclaim |
| `TASK_EXPIRED` | TASK | On task TTL expiry |
| `TASK_CANCELLED` | TASK | On task cancel |
| `ATTEMPT_CREATED` | ATTEMPT | On attempt create |
| `ATTEMPT_CLOSED` | ATTEMPT | On attempt close |

**Ownership Rules:**
- **EventStore** owns the `queue_events` table
- **Runtime** calls `appendEvent()` on every material transition
- **No direct DB access** — all via repository methods
- **Event ordering** — events ordered by `occurred_at` timestamp

**Event Schema Ownership:**
| Field | Owner | Notes |
|-------|-------|-------|
| `id` | EventStore | UUID generation |
| `aggregate_type` | Runtime | INITIATIVE/TASK/ATTEMPT/QUEUE |
| `aggregate_id` | Runtime | ID of aggregate |
| `initiative_id` | Runtime | Optional linkage |
| `task_id` | Runtime | Optional linkage |
| `attempt_id` | Runtime | Optional linkage |
| `event_type` | Runtime | See event types table |
| `actor_type` | Runtime | SYSTEM/WORKER/HUMAN/ROUTER/SUPERVISOR |
| `actor_id` | Runtime | Optional actor ID |
| `occurred_at` | Runtime | `Date.now()` at emission time |
| `payload_json` | Runtime | Event-specific payload |
| `source` | EventStore | Default "softspot" |
| `correlation_id` | Runtime | Optional correlation |
| `causation_id` | Runtime | Optional causation chain |

---

## State Transfer Between Owners

### Enqueue Flow

```
Caller → DurableQueue.enqueueTask()
       → TaskStore.insert()
       → EventStore.append(TASK_ENQUEUED)
       → if initiativeId: EventStore.append(TASK_LINKED_TO_INITIATIVE)
       → return Task
```

### Claim Flow (Atomic Transaction)

```
Caller → DurableQueue.claimNext(workerId)
       → Transaction Begin
       → TaskStore.selectClaimable()  -- QUEUED, not expired, retry-ready
       → TaskStore.updateToActive()   -- set ACTIVE, lease fields
       → TaskStore.incrementAttemptCount()
       → AttemptStore.insert()        -- create attempt row
       → EventStore.append(TASK_CLAIMED)
       → Transaction Commit
       → return { Task, leaseToken }
```

### Complete Flow

```
Caller → DurableQueue.completeTask({ taskId, workerId, leaseToken })
       → TaskStore.verifyLease(taskId, leaseToken)
       → AttemptStore.verifyOwner(taskId, workerId, leaseToken)
       → TaskStore.updateToDone()      -- set DONE, clear lease fields
       → AttemptStore.close(SUCCEEDED)
       → EventStore.append(TASK_COMPLETED)
       → return Task
```

### Fail Flow (Retryable)

```
Caller → DurableQueue.failTask({ taskId, workerId, leaseToken, error })
       → TaskStore.verifyLease(taskId, leaseToken)
       → AttemptStore.verifyOwner(taskId, workerId, leaseToken)
       → if retries < max_retries:
       │   → TaskStore.incrementRetries()
       │   → TaskStore.updateToQueued() -- clear lease fields, set nextRetryAt
       │   → AttemptStore.close(FAILED)
       │   → EventStore.append(TASK_FAILED_RETRYABLE)
       │   → return Task
       → else:
       │   → TaskStore.updateToFailed() -- set FAILED, clear lease fields
       │   → AttemptStore.close(FAILED)
       │   → EventStore.append(TASK_FAILED_FINAL)
       │   → return Task
```

---

## Ownership Boundaries

### 1. Repository Boundary

**Rule:** All database access must go through repository classes.

**Violations to Avoid:**
- Direct `db.prepare().run()` in runtime modules
- Direct SQL in `index.js` or plugin code
- In-memory state mixing with database state

**Correct Pattern:**
```javascript
// Runtime
class DurableQueue {
  async claimNext({ workerId, leaseMs }) {
    const db = this.db;  // injected DB connection
    return db.transaction(() => {
      const task = taskStore.selectClaimable(db);
      const leaseToken = ids.generate();
      taskStore.updateToActive(db, task.id, { lease_owner: workerId, lease_token: leaseToken, ... });
      const attempt = attemptStore.insert(db, { task_id: task.id, worker_id: workerId, lease_token: leaseToken, ... });
      eventStore.append(db, { aggregate_type: 'TASK', aggregate_id: task.id, event_type: 'TASK_CLAIMED', ... });
      return { task, leaseToken };
    })();
  }
}
```

### 2. Event Emission Boundary

**Rule:** Every material state change must emit an event.

**Material Changes:**
- Initiative create/update
- Task enqueue/claim/complete/fail/reclaim/expire/cancel
- Attempt create/close
- Any field that affects external behavior

**Non-Material Changes:**
- Internal caching
- Debug logging
- Metrics collection

**Verification:**
- Acceptance test `E1-E6` checks event emission
- Event ledger must have rows for all state transitions

### 3. Lease Verification Boundary

**Rule:** Only current lease token holder may mutate active task.

**Verification Steps:**
- `TaskStore.verifyLease(taskId, leaseToken)` — check token matches
- `AttemptStore.verifyOwner(taskId, workerId, leaseToken)` — check worker matches
- On failure: throw `LeaseVerificationError`

**Exceptions:**
- `reclaimExpired()` — system actor, no token verification needed
- `sweepExpired()` — system actor, no token verification needed

---

## State Access Patterns

### Read-Heavy (Querying)

**Use Cases:**
- List active tasks for dashboard
- Get task history for audit
- Count tasks by state for metrics
- Find tasks by initiative for reporting

**Patterns:**
- `TaskStore.listTasks({ state, teamId, initiativeId })` — filtered list
- `EventStore.getEventsForTask(taskId)` — task history
- `EventStore.getEventsForInitiative(initiativeId)` — initiative history
- `TaskStore.stats()` — counts by state

**Performance:**
- Use indexes on `tasks.state`, `tasks.initiative_id`, `tasks.team_id`
- Use indexes on `queue_events.aggregate_type`, `queue_events.occurred_at`
- Paginate large result sets

### Write-Heavy (Transitions)

**Use Cases:**
- Enqueue new tasks
- Claim tasks for workers
- Complete/fail tasks
- Heartbeat active tasks

**Patterns:**
- All writes via `DurableQueue` methods (not direct repo calls)
- Atomic transactions for multi-step operations
- Lease verification before mutations

**Performance:**
- Use transactions for claim/complete/fail
- Batch event appends if needed (not in Phase 0B)
- Use prepared statements for frequently-used queries

---

## Evidence Sources

- `/extensions/softspot/task-queue.js` — current in-memory implementation [repo-grounded]
- `/extensions/softspot/.metabuilder/implementation/SOFTSPOT_STORAGE_SCHEMA.sql` — target schema [repo-grounded]
- `/extensions/softspot/.metabuilder/templates/*.json` — object templates [repo-grounded]
- `/extensions/softspot/.metabuilder/implementation/SOFTSPOT_RUNTIME_PROTOCOL.md` — protocol spec [repo-grounded]
- Prior audit decision 2026-03-14 — "memory system 100% missing, task system 83% missing, harness 100% missing" [~model from memory recall]

---

## Next Steps

1. **Phase 0B implementation** — Create all four registries (initiative, task, attempt, event)
2. **Write repository classes** — `InitiativeStore`, `TaskStore`, `AttemptStore`, `EventStore`
3. **Write runtime classes** — `DurableQueue`, `LeaseManager`
4. **Wire event emission** — Every state transition emits event
5. **Green acceptance tests** — A0-F2 must pass
