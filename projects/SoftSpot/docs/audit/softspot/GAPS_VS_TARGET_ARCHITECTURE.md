# SoftSpot Gaps vs Target Architecture

**Version:** 0.2.0  
**Audit Date:** 2026-03-14  
**Classification:** [repo-grounded] for code present, [~model] for design intent

---

## Executive Summary

This document lists the **exact hard work needed** to transform SoftSpot from its current state to the target MetaBuilder architecture.

**Summary of Gaps:**

| Gap Category | Work Required | Effort Estimate | Phase |
|--------------|---------------|-----------------|-------|
| Durable queue storage | SQLite + migrations + repos | 1-2 weeks | 0B |
| Worker lease / heartbeat / reclaim | Lease manager + atomic claims | 1 week | 0B |
| Initiative registry | Initiative store + API | 3-5 days | 0B |
| Initiative-to-task linkage | Foreign keys + events | 2-3 days | 0B |
| Event ledger | Event store + emission hooks | 3-5 days | 0B |
| Compatibility wrapper | Legacy API adapter | 2-3 days | 0B |
| Tests | New acceptance tests | 1 week | 0B |

**Total Phase 0B effort:** ~5-7 weeks for full implementation + testing.

---

## Gap 1: Durable Queue Storage

### What's Missing

| Component | Status | Details |
|-----------|--------|---------|
| SQLite database | ❌ | No database file, no `better-sqlite3` dependency |
| Schema | ❌ | `SOFTSPOT_STORAGE_SCHEMA.sql` exists in design docs but not implemented |
| Migration system | ❌ | No migration runner, no version tracking |
| Repository layer | ❌ | No `stores/*` modules |
| Connection pooling | ❌ | No connection management |

### Hard Work Required

#### 1.1 Add `better-sqlite3` Dependency

**File:** `/extensions/softspot/package.json`

**Change:**
```json
{
  "dependencies": {
    "better-sqlite3": "^9.4.3"  // or compatible with Node v22
  }
}
```

**Verification:**
- `npm install` succeeds
- `require('better-sqlite3')` loads without error
- Test on target platform: Node v22, x86_64 Linux

#### 1.2 Create SQLite Bootstrap Module

**File:** `/extensions/softspot/storage/sqlite.js`

**Responsibilities:**
- Open database connection
- Run migrations
- Return DB instance to callers
- Handle connection errors

**API:**
```javascript
class SQLiteStorage {
  constructor({ dbPath })
  async open()
  close()
  transaction(fn)
}
```

**Implementation:**
```javascript
class SQLiteStorage {
  constructor({ dbPath }) {
    this.dbPath = dbPath;
    this.db = null;
  }

  async open() {
    const Database = require('better-sqlite3');
    this.db = new Database(this.dbPath);
    this.db.pragma('foreign_keys = ON');
    
    // Run migrations
    await this.runMigrations();
    
    return this;
  }

  close() {
    if (this.db) this.db.close();
  }

  transaction(fn) {
    return this.db.transaction(fn);
  }

  async runMigrations() {
    // Read and execute migration files
    const migrations = [
      '001_init_softspot.sql'
    ];
    
    for (const migration of migrations) {
      const sql = await fs.readFile(
        path.join(__dirname, '../migrations', migration),
        'utf8'
      );
      this.db.exec(sql);
    }
  }
}
```

#### 1.3 Create Migration Files

**File:** `/extensions/softspot/migrations/001_init_softspot.sql`

**Content:** Copy schema from `.metabuilder/implementation/SOFTSPOT_STORAGE_SCHEMA.sql`

**Tables:**
- `initiatives`
- `tasks`
- `task_attempts`
- `queue_events`

**Indexes:**
- `idx_initiatives_state`
- `idx_tasks_claim`
- `idx_tasks_initiative`
- `idx_tasks_lease_expiry`
- `idx_attempts_task`
- `idx_attempts_worker`
- `idx_events_aggregate`
- `idx_events_initiative`
- `idx_events_task`

#### 1.4 Create Repository Modules

**Files:**
- `/extensions/softspot/stores/initiative-store.js`
- `/extensions/softspot/stores/task-store.js`
- `/extensions/softspot/stores/attempt-store.js`
- `/extensions/softspot/stores/event-store.js`

**Responsibilities:**
- CRUD operations for each table
- No business logic (storage only)
- Return plain objects (no ORM)

**Example: TaskStore**
```javascript
class TaskStore {
  constructor(db) {
    this.db = db;
  }

  async create(task) {
    const sql = `
      INSERT INTO tasks (
        id, initiative_id, payload_json, meta_json, state,
        retries, max_retries, ttl_ms, enqueued_at, expires_at,
        created_at, updated_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    `;
    this.db.run(sql, [
      task.id, task.initiative_id, task.payload_json, task.meta_json,
      task.state, task.retries, task.max_retries, task.ttl_ms,
      task.enqueued_at, task.expires_at, Date.now(), Date.now()
    ]);
  }

  async findById(id) {
    const sql = 'SELECT * FROM tasks WHERE id = ?';
    return this.db.get(sql, [id]);
  }

  async listClaims() {
    const sql = `
      SELECT * FROM tasks 
      WHERE state = 'QUEUED' 
        AND expires_at > ? 
        AND (next_retry_at IS NULL OR next_retry_at <= ?)
      ORDER BY priority ASC, enqueued_at ASC, id ASC
      LIMIT 1
    `;
    return this.db.get(sql, [Date.now(), Date.now()]);
  }

  async updateToActive(id, { lease_owner, lease_token, lease_expires_at }) {
    const sql = `
      UPDATE tasks 
      SET state = 'ACTIVE', 
          activated_at = ?, 
          lease_owner = ?, 
          lease_token = ?, 
          lease_expires_at = ?, 
          updated_at = ?
      WHERE id = ?
    `;
    this.db.run(sql, [
      Date.now(), lease_owner, lease_token, lease_expires_at,
      Date.now(), id
    ]);
  }

  async incrementAttemptCount(id) {
    const sql = 'UPDATE tasks SET attempt_count = attempt_count + 1, updated_at = ? WHERE id = ?';
    this.db.run(sql, [Date.now(), id]);
  }
}
```

### Verification

**Acceptance Test A1:** Queued task survives restart

```javascript
it('queued task survives restart', async () => {
  // Create runtime
  const runtime = await createRuntime({ dbPath: ':memory:' });
  
  // Enqueue task
  const task = await runtime.enqueueTask({ payload: { work: 'build' } });
  
  // Tear down
  await runtime.close();
  
  // Reopen runtime
  const runtime2 = await createRuntime({ dbPath: ':memory:' });
  
  // Verify task persists
  const task2 = await runtime2.getTask(task.id);
  assert.equal(task2.state, 'QUEUED');
  assert.equal(task2.payload.work, 'build');
});
```

---

## Gap 2: Worker Lease / Heartbeat / Reclaim

### What's Missing

| Component | Status | Details |
|-----------|--------|---------|
| Lease fields | ❌ | `lease_owner`, `lease_token`, `lease_expires_at`, `last_heartbeat_at` |
| Token generation | ❌ | No UUID generation |
| Atomic claim | ❌ | No transactional claim |
| Heartbeat API | ❌ | No `heartbeat()` method |
| Reclaim logic | ❌ | No `reclaimExpired()` method |
| Lease verification | ❌ | No token verification on mutations |

### Hard Work Required

#### 2.1 Add Lease Fields to Schema

**File:** `/extensions/softspot/migrations/001_init_softspot.sql`

**Add to `tasks` table:**
```sql
lease_owner TEXT,
lease_token TEXT,
lease_expires_at INTEGER,
last_heartbeat_at INTEGER,
```

**Add to `task_attempts` table:**
```sql
lease_token TEXT NOT NULL UNIQUE,
```

#### 2.2 Create Lease Manager Module

**File:** `/extensions/softspot/runtime/lease-manager.js`

**Responsibilities:**
- Generate lease tokens
- Track lease state
- Extend leases on heartbeat
- Reclaim expired leases

**API:**
```javascript
class LeaseManager {
  constructor({ db, leaseMs = 30000, heartbeatIntervalMs = 10000 })
  async claim(task, workerId)
  async heartbeat(taskId, workerId, leaseToken)
  async reclaimExpired({ now, limit })
}
```

**Implementation:**
```javascript
class LeaseManager {
  constructor({ db, leaseMs = 30000, heartbeatIntervalMs = 10000 }) {
    this.db = db;
    this.leaseMs = leaseMs;
    this.heartbeatIntervalMs = heartbeatIntervalMs;
  }

  async claim(task, workerId) {
    const leaseToken = generateUUID();
    const now = Date.now();
    const leaseExpiresAt = now + this.leaseMs;

    // Atomic transaction
    return this.db.transaction(() => {
      // Update task
      this.db.prepare(`
        UPDATE tasks 
        SET state = 'ACTIVE', 
            activated_at = ?, 
            lease_owner = ?, 
            lease_token = ?, 
            lease_expires_at = ?,
            attempt_count = attempt_count + 1,
            updated_at = ?
        WHERE id = ?
      `).run(now, workerId, leaseToken, leaseExpiresAt, now, task.id);

      // Create attempt
      this.db.prepare(`
        INSERT INTO task_attempts (
          id, task_id, attempt_no, worker_id, lease_token,
          state, claimed_at
        ) VALUES (?, ?, (
          SELECT COALESCE(MAX(attempt_no), 0) + 1 FROM task_attempts WHERE task_id = ?
        ), ?, ?, 'CLAIMED', ?)
      `).run(generateUUID(), task.id, task.id, workerId, leaseToken, now);

      // Emit event
      this.db.prepare(`
        INSERT INTO queue_events (
          id, aggregate_type, aggregate_id, event_type,
          actor_type, occurred_at, payload_json
        ) VALUES (?, 'TASK', ?, 'TASK_CLAIMED', 'WORKER', ?, ?)
      `).run(generateUUID(), task.id, now, JSON.stringify({ worker_id: workerId }));

      return { task, leaseToken };
    })();
  }

  async heartbeat(taskId, workerId, leaseToken) {
    const now = Date.now();
    const leaseExpiresAt = now + this.leaseMs;

    // Verify lease
    const task = this.db.get(
      'SELECT * FROM tasks WHERE id = ? AND lease_token = ?',
      [taskId, leaseToken]
    );

    if (!task || task.lease_owner !== workerId) {
      throw new LeaseVerificationError('Invalid lease');
    }

    // Extend lease
    this.db.prepare(`
      UPDATE tasks 
      SET lease_expires_at = ?, 
          last_heartbeat_at = ?, 
          updated_at = ?
      WHERE id = ?
    `).run(leaseExpiresAt, now, now, taskId);

    // Emit event
    this.db.prepare(`
      INSERT INTO queue_events (
        id, aggregate_type, aggregate_id, event_type,
        actor_type, occurred_at, payload_json
      ) VALUES (?, 'TASK', ?, 'TASK_HEARTBEAT', 'WORKER', ?, ?)
    `).run(generateUUID(), taskId, now, JSON.stringify({ worker_id: workerId }));
  }

  async reclaimExpired({ now = Date.now(), limit = 100 }) {
    const expired = this.db.prepare(`
      SELECT * FROM tasks 
      WHERE state = 'ACTIVE' 
        AND lease_expires_at <= ?
      LIMIT ?
    `).all(now, limit);

    const reclaimed = [];

    for (const task of expired) {
      // Close attempt
      this.db.prepare(`
        UPDATE task_attempts 
        SET state = 'RECLAIMED', 
            ended_at = ?, 
            reclaim_reason = 'lease_expired'
        WHERE task_id = ? AND state = 'HEARTBEATING'
      `).run(now, task.id);

      // Re-queue task
      this.db.prepare(`
        UPDATE tasks 
        SET state = 'QUEUED', 
            lease_owner = NULL, 
            lease_token = NULL, 
            lease_expires_at = NULL,
            next_retry_at = ?,
            updated_at = ?
        WHERE id = ?
      `).run(now, now, task.id);

      // Emit event
      this.db.prepare(`
        INSERT INTO queue_events (
          id, aggregate_type, aggregate_id, event_type,
          actor_type, occurred_at, payload_json
        ) VALUES (?, 'TASK', ?, 'TASK_RECLAIMED', 'SYSTEM', ?, ?)
      `).run(generateUUID(), task.id, now, JSON.stringify({ reason: 'lease_expired' }));

      reclaimed.push(task);
    }

    return reclaimed;
  }
}
```

#### 2.3 Integrate Lease Manager into Runtime

**File:** `/extensions/softspot/runtime/durable-queue.js`

**Change:**
```javascript
class DurableQueue {
  constructor(options) {
    this.db = options.db;
    this.leaseManager = new LeaseManager({ 
      db: this.db,
      leaseMs: options.leaseMs || 30000 
    });
  }

  async claimNext({ workerId }) {
    const claimable = await this.taskStore.listClaimable();
    if (!claimable) return null;

    return await this.leaseManager.claim(claimable, workerId);
  }

  async heartbeat(taskId, workerId, leaseToken) {
    return await this.leaseManager.heartbeat(taskId, workerId, leaseToken);
  }

  async reclaimExpired() {
    return await this.leaseManager.reclaimExpired();
  }
}
```

### Verification

**Acceptance Test B1:** Only one worker claims a queued task

```javascript
it('only one worker claims a queued task', async () => {
  const runtime = await createRuntime({ dbPath: ':memory:' });
  await runtime.enqueueTask({ payload: { work: 'test' } });

  const worker1 = await runtime.claimNext({ workerId: 'worker-1' });
  const worker2 = await runtime.claimNext({ workerId: 'worker-2' });

  assert.ok(worker1);
  assert.notOk(worker2);
});
```

**Acceptance Test B3:** Wrong lease token cannot complete

```javascript
it('wrong lease token cannot complete', async () => {
  const runtime = await createRuntime({ dbPath: ':memory:' });
  const task = await runtime.enqueueTask({ payload: { work: 'test' } });
  const { leaseToken } = await runtime.claimNext({ workerId: 'worker-1' });

  assert.throws(() => runtime.completeTask({
    taskId: task.id,
    workerId: 'worker-1',
    leaseToken: 'wrong-token'
  }), /LeaseVerificationError/);
});
```

---

## Gap 3: Initiative Registry

### What's Missing

| Component | Status | Details |
|-----------|--------|---------|
| Table | ❌ | `initiatives` table not created |
| Create API | ❌ | No `createInitiative()` method |
| Get API | ❌ | No `getInitiative()` method |
| Update API | ❌ | No `updateInitiative()` method |
| List API | ❌ | No `listInitiatives()` method |
| State machine | ❌ | No state transition logic |
| Events | ❌ | No `INITIATIVE_CREATED` events |

### Hard Work Required

#### 3.1 Create Initiative Store

**File:** `/extensions/softspot/stores/initiative-store.js`

**API:**
```javascript
class InitiativeStore {
  constructor(db)
  create(initiative)
  findById(id)
  update(id, updates)
  list({ state, limit, offset })
}
```

**Implementation:**
```javascript
class InitiativeStore {
  constructor(db) {
    this.db = db;
  }

  create(initiative) {
    const now = Date.now();
    const sql = `
      INSERT INTO initiatives (
        id, kind, title, seed_text, desired_outcome,
        state, priority, owner_type, owner_id,
        created_at, updated_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    `;
    
    this.db.run(sql, [
      generateUUID(),
      initiative.kind || 'software_work',
      initiative.title,
      initiative.seed_text,
      initiative.desired_outcome || null,
      initiative.state || 'SEED',
      initiative.priority || 'normal',
      initiative.owner_type || 'human',
      initiative.owner_id || null,
      now,
      now
    ]);

    return this.findById(generateUUID()); // return created row
  }

  findById(id) {
    return this.db.get('SELECT * FROM initiatives WHERE id = ?', [id]);
  }

  update(id, updates) {
    const allowed = ['title', 'desired_outcome', 'state', 'priority', 'metadata', 'constraints'];
    const setParts = [];
    const values = [];

    for (const key of Object.keys(updates)) {
      if (allowed.includes(key)) {
        setParts.push(`${key} = ?`);
        values.push(updates[key]);
      }
    }

    if (setParts.length === 0) return;

    setParts.push('updated_at = ?');
    values.push(Date.now());
    values.push(id);

    this.db.run(
      `UPDATE initiatives SET ${setParts.join(', ')} WHERE id = ?`,
      values
    );
  }

  list({ state, limit = 100, offset = 0 } = {}) {
    let sql = 'SELECT * FROM initiatives WHERE 1=1';
    const params = [];

    if (state) {
      sql += ' AND state = ?';
      params.push(state);
    }

    sql += ' ORDER BY created_at DESC LIMIT ? OFFSET ?';
    params.push(limit, offset);

    return this.db.prepare(sql).all(...params);
  }
}
```

#### 3.2 Add Initiative API to Runtime

**File:** `/extensions/softspot/runtime/durable-queue.js`

**Add:**
```javascript
class DurableQueue {
  async createInitiative(input) {
    const initiative = {
      id: generateUUID(),
      title: input.title,
      seed_text: input.seedText,
      desired_outcome: input.desiredOutcome,
      state: input.state || 'SEED',
      priority: input.priority || 'normal',
      owner_type: input.ownerType || 'human',
      owner_id: input.ownerId,
      metadata: input.metadata || {},
      constraints: input.constraints || []
    };

    const created = this.initiativeStore.create(initiative);

    // Emit event
    this.eventStore.append({
      aggregate_type: 'INITIATIVE',
      aggregate_id: created.id,
      event_type: 'INITIATIVE_CREATED',
      actor_type: 'HUMAN',
      actor_id: input.ownerId,
      occurred_at: Date.now(),
      payload_json: JSON.stringify(initiative)
    });

    return created;
  }
}
```

### Verification

**Acceptance Test D1:** Create initiative

```javascript
it('create initiative', async () => {
  const runtime = await createRuntime({ dbPath: ':memory:' });
  
  const initiative = await runtime.createInitiative({
    title: 'Test Initiative',
    seedText: 'Test seed text'
  });

  assert.equal(initiative.title, 'Test Initiative');
  assert.equal(initiative.state, 'SEED');
  
  // Verify event emitted
  const events = await runtime.eventStore.listEventsForAggregate('INITIATIVE', initiative.id);
  assert.ok(events.some(e => e.event_type === 'INITIATIVE_CREATED'));
});
```

---

## Gap 4: Initiative-to-Task Linkage

### What's Missing

| Component | Status | Details |
|-----------|--------|---------|
| Foreign key | ❌ | `tasks.initiative_id` not in code |
| Linkage validation | ❌ | No validation of initiative_id |
| Event emission | ❌ | No `TASK_LINKED_TO_INITIATIVE` event |
| Query by initiative | ❌ | No `listTasksByInitiative()` method |

### Hard Work Required

#### 4.1 Update Task Schema

**File:** `/extensions/softspot/migrations/001_init_softspot.sql`

**Add to `tasks` table:**
```sql
initiative_id TEXT REFERENCES initiatives(id) ON DELETE SET NULL,
parent_task_id TEXT REFERENCES tasks(id) ON DELETE SET NULL,
```

#### 4.2 Update Enqueue API

**File:** `/extensions/softspot/runtime/durable-queue.js`

**Change:**
```javascript
async enqueueTask({ payload, meta, initiativeId, teamId, ... }) {
  const now = Date.now();
  const expiresAt = now + (meta.ttlMs || DEFAULT_TTL_MS);

  const task = {
    id: generateUUID(),
    initiative_id: initiativeId || null,
    team_id: teamId || null,
    payload_json: JSON.stringify(payload),
    meta_json: JSON.stringify(meta || {}),
    state: 'QUEUED',
    retries: 0,
    max_retries: meta.maxRetries || 3,
    ttl_ms: meta.ttlMs || DEFAULT_TTL_MS,
    enqueued_at: now,
    expires_at: expiresAt,
    created_at: now,
    updated_at: now
  };

  await this.taskStore.create(task);

  // Emit TASK_ENQUEUED event
  await this.eventStore.append({
    aggregate_type: 'TASK',
    aggregate_id: task.id,
    event_type: 'TASK_ENQUEUED',
    actor_type: 'ROUTER',
    occurred_at: now,
    payload_json: JSON.stringify({ payload, meta })
  });

  // Emit TASK_LINKED_TO_INITIATIVE if linked
  if (initiativeId) {
    await this.eventStore.append({
      aggregate_type: 'TASK',
      aggregate_id: task.id,
      initiative_id: initiativeId,
      event_type: 'TASK_LINKED_TO_INITIATIVE',
      actor_type: 'ROUTER',
      occurred_at: now,
      payload_json: JSON.stringify({ initiative_id: initiativeId })
    });
  }

  return task;
}
```

#### 4.3 Add Query by Initiative

**File:** `/extensions/softspot/stores/task-store.js`

**Add:**
```javascript
async listByInitiative(initiativeId, { state, limit, offset } = {}) {
  let sql = 'SELECT * FROM tasks WHERE initiative_id = ?';
  const params = [initiativeId];

  if (state) {
    sql += ' AND state = ?';
    params.push(state);
  }

  sql += ' ORDER BY enqueued_at ASC LIMIT ? OFFSET ?';
  params.push(limit || 100, offset || 0);

  return this.db.prepare(sql).all(...params);
}
```

### Verification

**Acceptance Test D2:** Enqueue linked task

```javascript
it('enqueue linked task', async () => {
  const runtime = await createRuntime({ dbPath: ':memory:' });
  const initiative = await runtime.createInitiative({
    title: 'Test',
    seedText: 'Test'
  });

  const task = await runtime.enqueueTask({
    payload: { work: 'build' },
    initiativeId: initiative.id
  });

  assert.equal(task.initiative_id, initiative.id);

  // Verify events
  const events = await runtime.eventStore.listEventsForTask(task.id);
  assert.ok(events.some(e => e.event_type === 'TASK_ENQUEUED'));
  assert.ok(events.some(e => e.event_type === 'TASK_LINKED_TO_INITIATIVE'));
});
```

---

## Gap 5: Event Ledger

### What's Missing

| Component | Status | Details |
|-----------|--------|---------|
| Table | ❌ | `queue_events` table not created |
| Append API | ❌ | No `appendEvent()` method |
| List API | ❌ | No `listEvents()` method |
| Emission hooks | ❌ | No emission on state transitions |
| Query by aggregate | ❌ | No `listEventsForAggregate()` method |

### Hard Work Required

#### 5.1 Create Event Store

**File:** `/extensions/softspot/stores/event-store.js`

**API:**
```javascript
class EventStore {
  constructor(db)
  append(event)
  list({ aggregate_type, aggregate_id, event_type, limit, offset })
  listForAggregate(aggregate_type, aggregate_id, { limit, offset })
  listForInitiative(initiativeId, { limit, offset })
  listForTask(taskId, { limit, offset })
}
```

**Implementation:**
```javascript
class EventStore {
  constructor(db) {
    this.db = db;
  }

  append(event) {
    const sql = `
      INSERT INTO queue_events (
        id, aggregate_type, aggregate_id, initiative_id, task_id, attempt_id,
        event_type, actor_type, actor_id, occurred_at, payload_json, source
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    `;

    this.db.run(sql, [
      generateUUID(),
      event.aggregate_type,
      event.aggregate_id,
      event.initiative_id || null,
      event.task_id || null,
      event.attempt_id || null,
      event.event_type,
      event.actor_type,
      event.actor_id || null,
      event.occurred_at || Date.now(),
      JSON.stringify(event.payload || {}),
      event.source || 'softspot'
    ]);

    return this.findById(generateUUID()); // return created event
  }

  findById(id) {
    return this.db.get('SELECT * FROM queue_events WHERE id = ?', [id]);
  }

  list({ aggregate_type, aggregate_id, event_type, limit = 100, offset = 0 } = {}) {
    let sql = 'SELECT * FROM queue_events WHERE 1=1';
    const params = [];

    if (aggregate_type) {
      sql += ' AND aggregate_type = ?';
      params.push(aggregate_type);
    }

    if (aggregate_id) {
      sql += ' AND aggregate_id = ?';
      params.push(aggregate_id);
    }

    if (event_type) {
      sql += ' AND event_type = ?';
      params.push(event_type);
    }

    sql += ' ORDER BY occurred_at DESC LIMIT ? OFFSET ?';
    params.push(limit, offset);

    return this.db.prepare(sql).all(...params);
  }

  listForAggregate(aggregate_type, aggregate_id, { limit = 100, offset = 0 } = {}) {
    return this.list({ aggregate_type, aggregate_id, limit, offset });
  }

  listForInitiative(initiativeId, { limit = 100, offset = 0 } = {}) {
    let sql = `
      SELECT * FROM queue_events 
      WHERE (initiative_id = ? OR aggregate_id = ?)
      ORDER BY occurred_at DESC LIMIT ? OFFSET ?
    `;
    return this.db.prepare(sql).all(initiativeId, initiativeId, limit, offset);
  }

  listForTask(taskId, { limit = 100, offset = 0 } = {}) {
    let sql = `
      SELECT * FROM queue_events 
      WHERE (task_id = ? OR aggregate_id = ?)
      ORDER BY occurred_at DESC LIMIT ? OFFSET ?
    `;
    return this.db.prepare(sql).all(taskId, taskId, limit, offset);
  }
}
```

#### 5.2 Wire Event Emission

**File:** `/extensions/softspot/runtime/durable-queue.js`

**Add emission hooks to all state transitions:**

```javascript
class DurableQueue {
  async completeTask({ taskId, workerId, leaseToken }) {
    // Verify lease
    const task = await this.verifyLease(taskId, leaseToken);
    
    // Update task
    await this.taskStore.updateToDone(taskId);
    
    // Close attempt
    await this.attemptStore.close(taskId, 'SUCCEEDED');
    
    // Emit event
    await this.eventStore.append({
      aggregate_type: 'TASK',
      aggregate_id: taskId,
      event_type: 'TASK_COMPLETED',
      actor_type: 'WORKER',
      actor_id: workerId,
      occurred_at: Date.now(),
      payload_json: JSON.stringify({ worker_id: workerId })
    });
    
    return task;
  }

  async failTask({ taskId, workerId, leaseToken, error }) {
    // Verify lease
    const task = await this.verifyLease(taskId, leaseToken);
    
    if (task.retries < task.max_retries) {
      // Retryable fail
      await this.taskStore.incrementRetries(taskId);
      await this.taskStore.updateToQueued(taskId, {
        next_retry_at: Date.now() + this.backoffDelay(task.retries)
      });
      await this.attemptStore.close(taskId, 'FAILED');
      
      await this.eventStore.append({
        aggregate_type: 'TASK',
        aggregate_id: taskId,
        event_type: 'TASK_FAILED_RETRYABLE',
        actor_type: 'WORKER',
        actor_id: workerId,
        occurred_at: Date.now(),
        payload_json: JSON.stringify({ error, retries: task.retries + 1 })
      });
      
      return task;
    } else {
      // Final fail
      await this.taskStore.updateToFailed(taskId);
      await this.attemptStore.close(taskId, 'FAILED');
      
      await this.eventStore.append({
        aggregate_type: 'TASK',
        aggregate_id: taskId,
        event_type: 'TASK_FAILED_FINAL',
        actor_type: 'WORKER',
        actor_id: workerId,
        occurred_at: Date.now(),
        payload_json: JSON.stringify({ error })
      });
      
      return task;
    }
  }
}
```

### Verification

**Acceptance Test E1-E6:** Event emission tests

```javascript
describe('event ledger', () => {
  it('enqueue emits event', async () => {
    const runtime = await createRuntime({ dbPath: ':memory:' });
    await runtime.enqueueTask({ payload: { work: 'test' } });
    
    const events = await runtime.eventStore.listEvents({ event_type: 'TASK_ENQUEUED' });
    assert.equal(events.length, 1);
  });

  it('claim emits event', async () => {
    const runtime = await createRuntime({ dbPath: ':memory:' });
    await runtime.enqueueTask({ payload: { work: 'test' } });
    await runtime.claimNext({ workerId: 'worker-1' });
    
    const events = await runtime.eventStore.listEvents({ event_type: 'TASK_CLAIMED' });
    assert.equal(events.length, 1);
  });

  // E3-E6...
});
```

---

## Gap 6: Compatibility Wrapper

### What's Missing

| Component | Status | Details |
|-----------|--------|---------|
| Legacy API | ✅ | `enqueue`, `dequeue`, `complete`, `fail` exist |
| Durable routing | ❌ | Not routed through durable runtime |
| Lease map | ❌ | No `Map<taskId, leaseToken>` for legacy |
| Warning logs | ❌ | No deprecation warnings |

### Hard Work Required

#### 6.1 Create Compatibility Wrapper

**File:** `/extensions/softspot/task-queue.js` (updated)

**Change:**
```javascript
class TaskQueue {
  constructor(options = {}) {
    // Create durable runtime underneath
    this.runtime = new DurableQueue({
      dbPath: options.dbPath || ':memory:',
      leaseMs: options.leaseMs,
      heartbeatIntervalMs: options.heartbeatIntervalMs
    });

    // Compatibility lease map for legacy callers
    this._compatLeaseMap = new Map();
    this._compatWorkerId = options.compatibilityWorkerId || 'compat-queue-1';
  }

  // Legacy API preserved
  enqueue(payload, meta = {}) {
    return this.runtime.enqueueTask({ 
      payload, 
      meta,
      legacyCompat: true 
    });
  }

  dequeue(options = {}) {
    return this.runtime.claimNext({ 
      workerId: this._compatWorkerId 
    }).then(({ task, leaseToken }) => {
      this._compatLeaseMap.set(task.id, leaseToken);
      return task;
    });
  }

  complete(id, options = {}) {
    const leaseToken = this._compatLeaseMap.get(id);
    if (!leaseToken) {
      throw new Error(`No lease found for task ${id}`);
    }
    return this.runtime.completeTask({
      taskId: id,
      workerId: this._compatWorkerId,
      leaseToken
    });
  }

  fail(id, error = null, options = {}) {
    const leaseToken = this._compatLeaseMap.get(id);
    if (!leaseToken) {
      throw new Error(`No lease found for task ${id}`);
    }
    return this.runtime.failTask({
      taskId: id,
      workerId: this._compatWorkerId,
      leaseToken,
      error
    });
  }

  // Legacy API preserved
  sweepExpired() {
    return this.runtime.sweepExpired();
  }

  getTask(id) {
    return this.runtime.getTask(id);
  }

  listTasks(state) {
    return this.runtime.listTasks(state);
  }

  stats() {
    return this.runtime.stats();
  }
}
```

### Verification

**Acceptance Test F1:** Legacy queue methods still work

```javascript
it('legacy queue methods still work', async () => {
  const q = new TaskQueue({ dbPath: ':memory:' });
  
  const task = await q.enqueue({ work: 'build' }, { team: 'T5' });
  assert.equal(task.state, 'QUEUED');

  const active = await q.dequeue();
  assert.equal(active.state, 'ACTIVE');

  const done = await q.complete(active.id);
  assert.equal(done.state, 'DONE');
});
```

---

## Gap 7: Tests

### What's Missing

| Test Category | Status | Details |
|---------------|--------|---------|
| Restart durability | ❌ | No A1-A3 tests |
| Lease safety | ❌ | No B1-B4 tests |
| Reclaim and expiry | ❌ | No C1-C3 tests |
| Initiative registry | ❌ | No D1-D3 tests |
| Event ledger | ❌ | No E1-E6 tests |
| Compatibility | ❌ | No F1-F2 tests |

### Hard Work Required

#### 7.1 Create Test Suite

**Files:**
- `/extensions/softspot/tests/durable-queue.test.js`
- `/extensions/softspot/tests/lease-reclaim.test.js`
- `/extensions/softspot/tests/initiative-registry.test.js`
- `/extensions/softspot/tests/event-ledger.test.js`
- `/extensions/softspot/tests/compatibility-queue.test.js`

**Structure:**
```javascript
// tests/durable-queue.test.js
const assert = require('node:assert/strict');
const { createRuntime } = require('../runtime/durable-queue');

describe('durable queue', () => {
  it('queued task survives restart', async () => {
    // A1
  });

  it('active task survives restart', async () => {
    // A2
  });

  it('retry metadata survives restart', async () => {
    // A3
  });
});
```

#### 7.2 Run All Acceptance Tests

**Command:**
```bash
cd /home/claw/clawd/extensions/softspot
npm test
```

**Expected:** All tests green (A0-F2, ~60+ tests)

---

## Gap Summary and Effort Estimates

| Gap | Work Items | Effort | Phase |
|-----|------------|--------|-------|
| Durable storage | SQLite + migrations + repos | 1-2 weeks | 0B |
| Lease system | Lease manager + atomic claims | 1 week | 0B |
| Initiative registry | Initiative store + API | 3-5 days | 0B |
| Task linkage | Foreign keys + events | 2-3 days | 0B |
| Event ledger | Event store + emission | 3-5 days | 0B |
| Compatibility | Legacy wrapper | 2-3 days | 0B |
| Tests | New test suite | 1 week | 0B |
| **Total** | | **~5-7 weeks** | **0B** |

---

## Phasing Strategy

### Phase 0B (Now)

**Focus:** Durable kernel only

**Deliverables:**
1. ✅ SQLite storage
2. ✅ Lease-safe execution
3. ✅ Initiative registry
4. ✅ Initiative-to-task linkage
5. ✅ Event ledger
6. ✅ Compatibility wrapper
7. ✅ Acceptance tests

**Out of Scope:**
- ❌ Governance stack
- ❌ Capability routing
- ❌ Multi-tenant UI
- ❌ Advanced supervisors

### Phase 1 (After 0B Green)

**Focus:** OpenClaw supervisor

**Deliverables:**
- Local supervisor architecture
- OpenClaw-specific governance
- Integration with OpenClaw runtime

### Phase 2 (After Phase 1)

**Focus:** Software development supervisor

**Deliverables:**
- Task contracts
- Review queue
- Judge stack
- Release governance
- Compliance engine

---

## Verification Checklist

Before declaring Phase 0B complete:

- [ ] All acceptance tests green (A0-F2)
- [ ] Tasks survive restart
- [ ] Active work can be reclaimed safely
- [ ] Initiatives exist as first-class records
- [ ] Tasks can point to initiatives
- [ ] Event history exists for all transitions
- [ ] Legacy queue API still works
- [ ] No double-claim bugs
- [ ] Lease verification works
- [ ] Documentation updated

---

## Evidence Sources

- `/extensions/softspot/.metabuilder/implementation/SOFTSPOT_STORAGE_SCHEMA.sql` — target schema [repo-grounded]
- `/extensions/softspot/.metabuilder/implementation/SOFTSPOT_RUNTIME_PROTOCOL.md` — protocol spec [repo-grounded]
- `/extensions/softspot/.metabuilder/implementation/SOFTSPOT_ACCEPTANCE_TEST_PLAN.md` — test plan [repo-grounded]
- `/extensions/softspot/.metabuilder/implementation/SOFTSPOT_PHASE_0B_IMPLEMENTATION_PACKET.md` — implementation packet [repo-grounded]
- `/extensions/softspot/.metabuilder/implementation/SOFTSPOT_MODULE_BOUNDARIES.md` — file structure [repo-grounded]

---

**Next Action:** Hand Phase 0B implementation packet to Codex. Execute in dedicated branch. Green acceptance tests. Do not widen scope.
