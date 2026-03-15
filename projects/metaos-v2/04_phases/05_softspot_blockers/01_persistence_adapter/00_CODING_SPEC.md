# SoftSpot Task Queue - Persistence Implementation

**Status**: coding-ready  
**Date**: 2026-03-14  
**Priority**: BLOCKER (SoftSpot foundation - 83% missing vs spec)  
**Codex-ready**: YES (bounded cycle friendly)

---

## Objective

Build persistent task queue backend to replace in-memory-only implementation. Must survive process restarts.

**Decision**: Start with **JSONL** (simplest), migrate to SQLite if queries needed later.

---

## Deliverables

### Files to Create

1. `src/persistence/jsonl_adapter.mjs` - JSONL persistence adapter
2. `src/persistence/interfaces.mjs` - Persistence interface definition
3. `tests/persistence/jsonl_adapter.test.mjs` - Unit tests
4. `docs/persistence/DESIGN.md` - Design documentation

### Files to Modify

1. `src/queue/task_queue.mjs` - Replace in-memory storage with persistence adapter
2. `package.json` - Add `jest` dev dependency if not present

**Total new files**: 4  
**Total modified files**: 2  
**Within bounded cycle**: YES (MAX_FILES_CHANGED_DEV=8, MAX_LINES_CHANGED_DEV=400)

---

## Technical Specification

### JSONL Format

Each line is a JSON object with `type`, `timestamp`, and payload:

```json
{"type":"task_enqueued","task_id":"task-123","timestamp":"2026-03-14T16:00:00Z","payload":{"action":"generate_report"},"meta":{"team":"backend","priority":1}}
{"type":"task_dequeued","task_id":"task-123","timestamp":"2026-03-14T16:01:00Z","worker_id":"worker-456"}
{"type":"task_completed","task_id":"task-123","timestamp":"2026-03-14T16:05:00Z","result":{"status":"ok"}}
{"type":"task_failed","task_id":"task-123","timestamp":"2026-03-14T16:03:00Z","error":"timeout"}
{"type":"task_expired","task_id":"task-123","timestamp":"2026-03-14T17:00:00Z"}
```

### Persistence Interface

```javascript
// src/persistence/interfaces.mjs
export interface PersistenceAdapter {
  // Enqueue a task (persist to storage)
  enqueue(taskId: string, payload: object, meta: object): Promise<void>;
  
  // Dequeue next available task
  dequeue(): Promise<Task | null>;
  
  // Complete a task
  complete(taskId: string, result: object): Promise<void>;
  
  // Fail a task
  fail(taskId: string, error: string): Promise<void>;
  
  // Mark task as expired
  expire(taskId: string): Promise<void>;
  
  // Get task by ID
  getTask(taskId: string): Promise<Task | null>;
  
  // Get tasks by status
  getTasksByStatus(status: string): Promise<Task[]>;
  
  // Sweep expired tasks
  sweepExpired(): Promise<number>;
  
  // Load tasks from storage (for restart)
  loadAllTasks(): Promise<Task[]>;
}

export interface Task {
  id: string;
  status: 'QUEUED' | 'ACTIVE' | 'DONE' | 'FAILED' | 'EXPIRED';
  payload: object;
  meta: object;
  createdAt: Date;
  updatedAt: Date;
  enqueuedAt?: Date;
  activatedAt?: Date;
  completedAt?: Date;
  failedAt?: Date;
  expiredAt?: Date;
  expiresAt?: Date;
  workerId?: string;
  retryCount: number;
  nextRetryAt?: Date;
  error?: string;
  result?: object;
}
```

### JSONL Adapter Implementation

```javascript
// src/persistence/jsonl_adapter.mjs
import { writeFileSync, appendFileSync, readFileSync } from 'fs';
import { existsSync } from 'fs';
import { join } from 'path';

const TASKS_FILE = join(process.cwd(), '.tasks.jsonl');
const LOCK_FILE = join(process.cwd(), '.tasks.lock');

export class JSONLAdapter {
  constructor(options = {}) {
    this.tasksFile = options.tasksFile || TASKS_FILE;
    this.lockFile = options.lockFile || LOCK_FILE;
    this.tasks = new Map(); // Cache for in-memory operations
    this._load();
  }

  _load() {
    if (!existsSync(this.tasksFile)) {
      return;
    }
    try {
      const lines = readFileSync(this.tasksFile, 'utf-8').trim().split('\n');
      for (const line of lines) {
        if (!line.trim()) continue;
        const entry = JSON.parse(line);
        this._applyEntry(entry);
      }
    } catch (error) {
      console.error('Failed to load tasks.jsonl:', error);
    }
  }

  _applyEntry(entry) {
    const taskId = entry.task_id;
    if (!this.tasks.has(taskId)) {
      this.tasks.set(taskId, {
        id: taskId,
        status: 'QUEUED',
        payload: {},
        meta: {},
        createdAt: new Date(entry.timestamp),
        updatedAt: new Date(entry.timestamp),
      });
    }
    const task = this.tasks.get(taskId);

    switch (entry.type) {
      case 'task_enqueued':
        task.status = 'QUEUED';
        task.payload = entry.payload;
        task.meta = entry.meta;
        task.createdAt = new Date(entry.timestamp);
        task.enqueuedAt = new Date(entry.timestamp);
        break;

      case 'task_dequeued':
        task.status = 'ACTIVE';
        task.workerId = entry.worker_id;
        task.activatedAt = new Date(entry.timestamp);
        break;

      case 'task_completed':
        task.status = 'DONE';
        task.result = entry.result;
        task.completedAt = new Date(entry.timestamp);
        break;

      case 'task_failed':
        task.status = 'FAILED';
        task.error = entry.error;
        task.failedAt = new Date(entry.timestamp);
        break;

      case 'task_expired':
        task.status = 'EXPIRED';
        task.expiredAt = new Date(entry.timestamp);
        break;

      default:
        console.warn('Unknown entry type:', entry.type);
    }
    task.updatedAt = new Date(entry.timestamp);
  }

  async enqueue(taskId, payload, meta) {
    const entry = {
      type: 'task_enqueued',
      task_id: taskId,
      timestamp: new Date().toISOString(),
      payload,
      meta,
    };
    appendFileSync(this.tasksFile, JSON.stringify(entry) + '\n');
    this._applyEntry(entry);
  }

  async dequeue() {
    // Find first QUEUED task
    for (const [taskId, task] of this.tasks) {
      if (task.status === 'QUEUED') {
        const entry = {
          type: 'task_dequeued',
          task_id: taskId,
          timestamp: new Date().toISOString(),
          worker_id: 'default-worker',
        };
        appendFileSync(this.tasksFile, JSON.stringify(entry) + '\n');
        return task;
      }
    }
    return null;
  }

  async complete(taskId, result) {
    const entry = {
      type: 'task_completed',
      task_id: taskId,
      timestamp: new Date().toISOString(),
      result,
    };
    appendFileSync(this.tasksFile, JSON.stringify(entry) + '\n');
    this._applyEntry(entry);
  }

  async fail(taskId, error) {
    const entry = {
      type: 'task_failed',
      task_id: taskId,
      timestamp: new Date().toISOString(),
      error,
    };
    appendFileSync(this.tasksFile, JSON.stringify(entry) + '\n');
    this._applyEntry(entry);
  }

  async expire(taskId) {
    const entry = {
      type: 'task_expired',
      task_id: taskId,
      timestamp: new Date().toISOString(),
    };
    appendFileSync(this.tasksFile, JSON.stringify(entry) + '\n');
    this._applyEntry(entry);
  }

  async getTask(taskId) {
    return this.tasks.get(taskId) || null;
  }

  async getTasksByStatus(status) {
    return Array.from(this.tasks.values()).filter(t => t.status === status);
  }

  async sweepExpired() {
    const expiredTasks = await this.getTasksByStatus('EXPIRED');
    return expiredTasks.length;
  }

  async loadAllTasks() {
    return Array.from(this.tasks.values());
  }
}

export default JSONLAdapter;
```

---

## Acceptance Criteria

- [ ] Tasks persist to JSONL file on disk
- [ ] Tasks survive process restart (can load from JSONL)
- [ ] Enqueue/dequeue/complete/fail/expire all work correctly
- [ ] In-memory cache is updated correctly on each operation
- [ ] Unit tests pass (100% coverage for adapter methods)

---

## Tests

### Unit Tests

```javascript
// tests/persistence/jsonl_adapter.test.mjs
import { describe, it, beforeAll, afterAll, beforeEach, afterEach } from 'node:test';
import assert from 'node:assert';
import { existsSync, unlinkSync, writeFileSync } from 'fs';
import { JSONLAdapter } from '../../src/persistence/jsonl_adapter.mjs';
import { join } from 'path';

const TEST_FILE = join(process.cwd(), '.test_tasks.jsonl');

describe('JSONLAdapter', () => {
  let adapter;

  beforeEach(() => {
    // Clean up test file
    if (existsSync(TEST_FILE)) {
      unlinkSync(TEST_FILE);
    }
    adapter = new JSONLAdapter({ tasksFile: TEST_FILE });
  });

  afterAll(() => {
    // Clean up test file
    if (existsSync(TEST_FILE)) {
      unlinkSync(TEST_FILE);
    }
  });

  it('should enqueue a task', async () => {
    await adapter.enqueue('task-1', { action: 'test' }, { team: 'backend' });
    const task = await adapter.getTask('task-1');
    assert.strictEqual(task.status, 'QUEUED');
    assert.deepStrictEqual(task.payload, { action: 'test' });
    assert.deepStrictEqual(task.meta, { team: 'backend' });
  });

  it('should dequeue a task', async () => {
    await adapter.enqueue('task-1', { action: 'test' }, { team: 'backend' });
    const task = await adapter.dequeue();
    assert.strictEqual(task.status, 'ACTIVE');
    assert.strictEqual(task.workerId, 'default-worker');
  });

  it('should complete a task', async () => {
    await adapter.enqueue('task-1', { action: 'test' }, {});
    await adapter.complete('task-1', { status: 'ok' });
    const task = await adapter.getTask('task-1');
    assert.strictEqual(task.status, 'DONE');
    assert.deepStrictEqual(task.result, { status: 'ok' });
  });

  it('should fail a task', async () => {
    await adapter.enqueue('task-1', { action: 'test' }, {});
    await adapter.fail('task-1', 'timeout');
    const task = await adapter.getTask('task-1');
    assert.strictEqual(task.status, 'FAILED');
    assert.strictEqual(task.error, 'timeout');
  });

  it('should expire a task', async () => {
    await adapter.enqueue('task-1', { action: 'test' }, {});
    await adapter.expire('task-1');
    const task = await adapter.getTask('task-1');
    assert.strictEqual(task.status, 'EXPIRED');
  });

  it('should load tasks from file on restart', async () => {
    // Enqueue task
    await adapter.enqueue('task-1', { action: 'test' }, {});
    
    // Simulate restart by creating new adapter
    const newAdapter = new JSONLAdapter({ tasksFile: TEST_FILE });
    const task = await newAdapter.getTask('task-1');
    assert.strictEqual(task.status, 'QUEUED');
  });
});
```

---

## Rollback Plan

1. **Revert changes** - `git revert` of all new files
2. **Restore state** - Delete `.tasks.jsonl` file
3. **Document failure** - Record what went wrong
4. **Retry** - Fix issues and retry

---

## Next Steps After Completion

1. **Workflow Dispatch Layer** - Bind tasks to workers
2. **Routing Policy** - Map tasks to teams
3. **Concurrency/Leases** - Multi-worker safety

---

*Status: coding-ready. Ready for Codex execution.*
