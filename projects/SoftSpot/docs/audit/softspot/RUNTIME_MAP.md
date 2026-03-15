# SoftSpot Runtime Map

**Generated:** 2026-03-15T00:00:00Z  
**Purpose:** Map existing runtime artifacts to actual file locations and identify gaps between real and aspirational state

---

## Runtime Component Map

### 1. Task Queue

**Where it lives [repo-grounded]:**
- Implementation: `/home/claw/clawd/extensions/softspot/task-queue.js`
- Entry point: `/home/claw/clawd/extensions/softspot/index.js` (exports `createQueue()`)
- Team inbox directories: `/home/claw/clawd/bridge/teams/softspot-{1-7}/inbox/`

**What it actually does [repo-grounded]:**
- In-memory `Map<string, Task>` storage (`this._tasks` in `TaskQueue` class)
- Lifecycle: `QUEUED → ACTIVE → DONE | FAILED | EXPIRED`
- Features: TTL (24h), retry with exponential backoff (max 3), basic CRUD
- No persistence: all state lost on process exit
- No concurrency control: two workers could call `dequeue()` simultaneously and get same task

**What it's supposed to do [repo-grounded]:**
Per `SOFTSPOT_RUNTIME_PROTOCOL.md` and `SOFTSPOT_PHASE_0B_IMPLEMENTATION_PACKET.md`:
- SQLite-backed durable storage
- Worker lease / heartbeat / reclaim
- Atomic claim operations
- Event append on all state transitions
- Compatibility wrapper for legacy callers

**Gap: 100% missing** [repo-grounded]

---

### 2. Team Registry

**Where it lives [repo-grounded]:**
- Registry file: `/home/claw/clawd/extensions/softspot/team-registry.json`
- Team directories: `/home/claw/clawd/bridge/teams/softspot-{1-7}/`
- Each team has: `inbox/`, `queue/`, `state/`, `logs/`, `locks/`, `config.env`, `TASKSPEC.md`, `LEARNINGS.md`

**What it actually does [repo-grounded]:**
- Static JSON file with 7 team definitions:
  - T1: scribblios-core
  - T2: scribblios-gui
  - T3: scribblios-voice
  - T4: scribblios-pipeline
  - T5: openclaw-dev
  - T6: scribblios-infra
  - T7: devteam-selfupgrade
- Teams are imported as plain JSON, no runtime API
- No team state tracking, no team health monitoring
- No dynamic team creation or modification

**What it's supposed to do [repo-grounded]:**
Per Phase 0B spec:
- Runtime registry with create/read/update/list
- Team health and load tracking
- Dynamic team registration
- Capability-based routing to teams

**Gap: ~50% missing** - registry exists but no runtime API or health tracking [repo-grounded]

---

### 3. Plugin/Config Boundary

**Where it lives [repo-grounded]:**
- Extension entry: `/home/claw/clawd/extensions/softspot/index.js`
- Plugin config: `/home/claw/clawd/extensions/softspot/openclaw.plugin.json` (mentioned in audit as "partially wired")
- Team configs: `/home/claw/clawd/bridge/teams/softspot-{1-7}/config.env`

**What it actually does [repo-grounded]:**
- `index.js` exports:
  ```js
  module.exports = {
    id: 'softspot',
    version: require('./package.json').version,
    createQueue(options) { return new TaskQueue(options); },
    teamRegistry,
    TaskQueue,
    STATES,
    DEFAULT_TTL_MS,
    MAX_RETRIES,
    backoffDelay,
  };
  ```
- `createQueue()` returns a fresh in-memory `TaskQueue` instance
- No config-driven behavior (TTL, retries, storage backend are all hardcoded or optional)
- No OpenClaw integration beyond exports

**What it's supposed to do [repo-grounded]:**
Per `SOFTSPOT_MODULE_BOUNDARIES.md`:
- Config-driven storage backend selection
- Plugin lifecycle hooks (init, start, stop, restart)
- Runtime state persistence across plugin reloads
- Configurable lease duration, heartbeat interval, reclaim scan interval

**Gap: ~80% missing** - basic exports exist but no plugin lifecycle or config-driven behavior [repo-grounded]

---

### 4. Initiative Registry

**Where it lives [~model]:**
- Spec: `/home/claw/clawd/extensions/softspot/.metabuilder/03C_INITIATIVE_AS_PRIMARY_OBJECT.md`
- Template: `/home/claw/clawd/extensions/softspot/.metabuilder/templates/INITIATIVE_RECORD_TEMPLATE.json`
- Schema: `/home/claw/clawd/extensions/softspot/.metabuilder/implementation/SOFTSPOT_STORAGE_SCHEMA.sql` (initiatives table)

**What it actually does [repo-grounded]:**
- **Nothing.** No initiative storage, no initiative API, no initiative concept in runtime.

**What it's supposed to do [repo-grounded]:**
Per `03C_INITIATIVE_AS_PRIMARY_OBJECT.md`:
- Create/read/update/list initiatives
- Initiative state machine: `SEED → SCOPING → READY → ACTIVE → BLOCKED → REVIEW → DONE`
- Initiative-to-task linkage via `initiative_id` FK
- Initiative-level event ledger

**Gap: 100% missing** [repo-grounded]

---

### 5. Task Attempt Tracking

**Where it lives [~model]:**
- Template: `/home/claw/clawd/extensions/softspot/.metabuilder/templates/TASK_ATTEMPT_TEMPLATE.json`
- Schema: `/home/claw/clawd/extensions/softspot/.metabuilder/implementation/SOFTSPOT_STORAGE_SCHEMA.sql` (task_attempts table)

**What it actually does [repo-grounded]:**
- **Nothing.** The in-memory `TaskQueue` has no concept of attempts, workers, or lease tokens.

**What it's supposed to do [repo-grounded]:**
Per `05_SHARED_PROTOCOL.md`:
- `task_attempts` table with: `id`, `task_id`, `attempt_no`, `worker_id`, `lease_token`, `state`
- State machine: `CLAIMED → HEARTBEATING → SUCCEEDED | FAILED | RECLAIMED | EXPIRED | ABANDONED`
- Lease token issuance at claim time
- Attempt history for all claims (not just current)

**Gap: 100% missing** [repo-grounded]

---

### 6. Worker Lease System

**Where it lives [~model]:**
- Protocol: `/home/claw/clawd/extensions/softspot/.metabuilder/05_SHARED_PROTOCOL.md` ("Lease rules" section)
- Schema: `SOFTSPOT_STORAGE_SCHEMA.sql` (tasks table has `lease_owner`, `lease_token`, `lease_expires_at` columns)

**What it actually does [repo-grounded]:**
- **Nothing.** No lease fields in current implementation.

**What it's supposed to do [repo-grounded]:**
Per `05_SHARED_PROTOCOL.md`:
- `lease_owner` = worker id
- `lease_token` = opaque token generated at claim time
- `lease_expires_at` = claim time + lease duration (recommended 30s)
- `last_heartbeat_at` updated on heartbeat
- Heartbeat interval: 10s
- Reclaim scan interval: 15s
- Only lease holder can heartbeat, complete, or fail

**Gap: 100% missing** [repo-grounded]

---

### 7. Event Ledger

**Where it lives [~model]:**
- Schema: `/home/claw/clawd/extensions/softspot/.metabuilder/implementation/SOFTSPOT_STORAGE_SCHEMA.sql` (queue_events table)
- Template: `/home/claw/clawd/extensions/softspot/.metabuilder/templates/SOFTSPOT_EVENT_TEMPLATE.json`
- Protocol: `/home/claw/clawd/extensions/softspot/.metabuilder/05_SHARED_PROTOCOL.md` ("Event minimum" section)

**What it actually does [repo-grounded]:**
- **Nothing.** No event append mechanism in current implementation.

**What it's supposed to do [repo-grounded]:**
Per `05_SHARED_PROTOCOL.md`, emit these events:
- `INITIATIVE_CREATED`, `INITIATIVE_UPDATED`
- `TASK_ENQUEUED`, `TASK_LINKED_TO_INITIATIVE`
- `TASK_CLAIMED`, `TASK_HEARTBEAT`, `TASK_COMPLETED`
- `TASK_FAILED_RETRYABLE`, `TASK_FAILED_FINAL`
- `TASK_RECLAIMED`, `TASK_EXPIRED`, `TASK_CANCELLED`

**Gap: 100% missing** [repo-grounded]

---

### 8. SQLite Storage Layer

**Where it lives [~model]:**
- Schema: `/home/claw/clawd/extensions/softspot/.metabuilder/implementation/SOFTSPOT_STORAGE_SCHEMA.sql`
- Dependencies: `better-sqlite3` (required per `SOFTSPOT_ENVIRONMENT_DECISION.md`)

**What it actually does [repo-grounded]:**
- **Nothing.** No SQLite code, no migrations, no storage layer.

**What it's supposed to do [repo-grounded]:**
Per `PHASE_0B_IMPLEMENTATION_PACKET.md`:
- SQLite bootstrap module
- Migration execution runner
- Repository/store layer for initiatives, tasks, attempts, events
- Transaction support for atomic operations

**Gap: 100% missing** [repo-grounded]

---

## Real vs. Aspirational Summary

| Component | Real (Implementation Exists) | Aspirational (Spec Only) |
|-----------|----------------------------|--------------------------|
| Task queue | ✅ In-memory `task-queue.js` | ❌ Durable SQLite queue |
| Team registry | ✅ Static `team-registry.json` | ❌ Runtime registry API |
| Team directories | ✅ `bridge/teams/softspot-{1-7}/` | ❌ Stateful team runtime |
| Plugin boundary | ✅ Basic `index.js` exports | ❌ Plugin lifecycle hooks |
| Initiative registry | ❌ Not implemented | ✅ Spec in `.metabuilder/` |
| Task attempts | ❌ Not implemented | ✅ Spec in `.metabuilder/` |
| Worker lease system | ❌ Not implemented | ✅ Spec in `.metabuilder/` |
| Event ledger | ❌ Not implemented | ✅ Spec in `.metabuilder/` |
| SQLite storage | ❌ Not implemented | ✅ Schema exists, no code |

---

## Runtime Flow (Current) [repo-grounded]

```
User → createQueue() → new TaskQueue() (in-memory)
     → enqueue(payload, meta) → add to this._tasks Map
     → dequeue() → find first QUEUED task, mark ACTIVE
     → complete(id) → mark DONE
     → fail(id, error) → retry or mark FAILED
     → process exits → ALL data lost
```

## Runtime Flow (Target) [repo-grounded]

```
User → createQueue(options) → DurableQueue (SQLite-backed)
     → enqueue(payload, meta) → insert task row, append TASK_ENQUEUED event
     → claim(workerId) → atomic claim, insert attempt row, assign lease_token, append TASK_CLAIMED event
     → heartbeat(leaseToken) → extend lease_expires_at, append TASK_HEARTBEAT event
     → complete(leaseToken) → mark DONE, close attempt as SUCCEEDED, append TASK_COMPLETED event
     → fail(leaseToken, error) → retry logic or mark FAILED, append appropriate event
     → process exits → ALL data persists in SQLite
     → process restarts → restore all state from SQLite
```

---

## Critical Path Forward

Per `PHASE_0B_SOFTSPOT_SUBSTRATE.md`, the execution order is:

1. **Storage bootstrap** - Add `better-sqlite3`, create migration runner
2. **Repository/store layer** - initiatives, tasks, attempts, events repositories
3. **Durable queue core** - replace in-memory with SQLite-backed
4. **Lease manager** - implement claim/heartbeat/reclaim
5. **Initiative registry** - create/initiative/update/list APIs
6. **Event ledger** - append events on all state transitions
7. **Compatibility wrapper** - preserve legacy API
8. **Tests** - green acceptance tests for durability and lease safety

Until step 1 completes, SoftSpot is **not a runtime** - it's a prototype.

---

## Source References [repo-grounded]

- `/home/claw/clawd/extensions/softspot/task-queue.js` - current implementation
- `/home/claw/clawd/extensions/softspot/index.js` - plugin entry
- `/home/claw/clawd/extensions/softspot/team-registry.json` - static teams
- `/home/claw/clawd/bridge/teams/softspot-{1-7}/` - team directories
- `/home/claw/clawd/extensions/softspot/.metabuilder/05_SHARED_PROTOCOL.md` - protocol spec
- `/home/claw/clawd/extensions/softspot/.metabuilder/06_SHARED_DATA_MODEL.md` - data model spec
- `/home/claw/clawd/extensions/softspot/.metabuilder/PHASE_0B_SOFTSPOT_SUBSTRATE.md` - implementation packet
- `/home/claw/clawd/extensions/softspot/.metabuilder/implementation/SOFTSPOT_STORAGE_SCHEMA.sql` - target schema

---

## Tag Legend

- **[repo-grounded]** - Claim verified by reading actual repository files in this session
- **[~model]** - Claim from training data or prior memory, not verified in this session
