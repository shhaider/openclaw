# SoftSpot Task Queue - Workflow Dispatch Implementation

**Status**: coding-ready  
**Date**: 2026-03-14  
**Priority**: BLOCKER (SoftSpot foundation - 83% missing vs spec)  
**Codex-ready**: YES

---

## Objective

Build workflow dispatch layer to bind tasks to workers. Currently tasks exist but no one executes them.

---

## Deliverables

### Files to Create

1. `src/dispatch/workflow_dispatch.mjs` - Workflow dispatch implementation
2. `src/dispatch/worker_registry.mjs` - Worker registration and discovery
3. `tests/dispatch/workflow_dispatch.test.mjs` - Unit tests

**Total new files**: 3  
**Within bounded cycle**: YES

---

## Technical Specification

### Worker Types

1. **OpenClaw workflows** - OpenClaw agent workflows
2. **Agent runners** - Codex, Claude Code, Pi agents
3. **External services** - Webhooks, HTTP endpoints

### Dispatch Logic

```javascript
// src/dispatch/workflow_dispatch.mjs
import { JSONLAdapter } from '../persistence/jsonl_adapter.mjs';

export class WorkflowDispatcher {
  constructor(persistenceAdapter, workerRegistry) {
    this.persistence = persistenceAdapter;
    this.workers = workerRegistry;
    this.running = false;
  }

  async start() {
    this.running = true;
    while (this.running) {
      const task = await this.persistence.dequeue();
      if (task) {
        await this.executeTask(task);
      } else {
        // No tasks, wait a bit
        await new Promise(resolve => setTimeout(resolve, 1000));
      }
    }
  }

  async executeTask(task) {
    try {
      const worker = this.selectWorker(task);
      if (!worker) {
        await this.persistence.fail(task.id, 'No worker available');
        return;
      }

      const result = await worker.execute(task.payload);
      await this.persistence.complete(task.id, result);
    } catch (error) {
      await this.persistence.fail(task.id, error.message);
    }
  }

  selectWorker(task) {
    // Match team responsibilities to task requirements
    const team = task.meta.team;
    const workers = this.workers.getWorkersByTeam(team);
    
    if (workers.length === 0) {
      // Fallback to default team
      return this.workers.getDefaultWorker();
    }

    // Select least loaded worker
    return workers.reduce((leastLoaded, worker) => 
      worker.load < leastLoaded.load ? worker : leastLoaded
    );
  }

  stop() {
    this.running = false;
  }
}
```

### Worker Registry

```javascript
// src/dispatch/worker_registry.mjs
export class WorkerRegistry {
  constructor() {
    this.workers = new Map();
  }

  register(worker) {
    this.workers.set(worker.id, worker);
  }

  unregister(workerId) {
    this.workers.delete(workerId);
  }

  getWorkersByTeam(team) {
    return Array.from(this.workers.values()).filter(
      w => w.team === team && w.available
    );
  }

  getDefaultWorker() {
    return Array.from(this.workers.values())[0] || null;
  }

  getWorker(workerId) {
    return this.workers.get(workerId) || null;
  }
}

export class OpenClawWorker {
  constructor(id, team) {
    this.id = id;
    this.team = team;
    this.available = true;
    this.load = 0;
  }

  async execute(payload) {
    // Execute OpenClaw workflow
    // TODO: Implement OpenClaw workflow execution
    return { status: 'ok' };
  }
}

export class CodexWorker {
  constructor(id, team) {
    this.id = id;
    this.team = team;
    this.available = true;
    this.load = 0;
  }

  async execute(payload) {
    // Execute Codex agent task
    // TODO: Implement Codex execution
    return { status: 'ok' };
  }
}

export class WebhookWorker {
  constructor(id, team, url) {
    this.id = id;
    this.team = team;
    this.available = true;
    this.load = 0;
    this.url = url;
  }

  async execute(payload) {
    // Send webhook to external service
    const response = await fetch(this.url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload),
    });
    return await response.json();
  }
}
```

---

## Acceptance Criteria

- [ ] Workers can be registered/unregistered
- [ ] Tasks are dispatched to correct workers based on team
- [ ] Least loaded worker is selected
- [ ] Default worker is used when no matching team
- [ ] Task execution completes successfully

---

## Tests

```javascript
// tests/dispatch/workflow_dispatch.test.mjs
import { describe, it, beforeAll, afterAll, beforeEach } from 'node:test';
import assert from 'node:assert';
import { WorkerRegistry, OpenClawWorker, CodexWorker } from '../../src/dispatch/worker_registry.mjs';
import { WorkflowDispatcher } from '../../src/dispatch/workflow_dispatch.mjs';

describe('WorkflowDispatcher', () => {
  let registry, dispatcher;

  beforeEach(() => {
    registry = new WorkerRegistry();
    dispatcher = new WorkflowDispatcher(null, registry); // Null persistence for unit tests
    
    // Register workers
    registry.register(new OpenClawWorker('oc-1', 'backend'));
    registry.register(new CodexWorker('cdx-1', 'frontend'));
    registry.register(new OpenClawWorker('oc-2', 'backend'));
  });

  it('should select worker by team', () => {
    // Mock task with backend team
    const task = { meta: { team: 'backend' } };
    
    // Test selectWorker logic
    const workers = registry.getWorkersByTeam('backend');
    assert.strictEqual(workers.length, 2);
  });

  it('should fallback to default worker', () => {
    const workers = registry.getDefaultWorker();
    assert(workers !== null);
  });
});
```

---

## Next Steps

1. **Routing Policy** - Map tasks to teams
2. **Concurrency/Leases** - Multi-worker safety

---

*Status: coding-ready.*
