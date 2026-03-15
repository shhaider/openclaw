# SoftSpot Task Queue - Concurrency & Leases Implementation

**Status**: coding-ready  
**Date**: 2026-03-14  
**Priority**: BLOCKER (SoftSpot foundation)  
**Codex-ready**: YES

---

## Objective

Implement multi-worker safety with leases and heartbeats. Currently not safe for multi-worker.

---

## Deliverables

### Files to Create

1. `src/concurrency/leases.mjs` - Lease management
2. `src/concurrency/heartbeat.mjs` - Worker heartbeat mechanism
3. `src/concurrency/requeue.mjs` - Requeue on timeout
4. `tests/concurrency/leases.test.mjs` - Unit tests

**Total new files**: 4

---

## Technical Specification

### Lease Mechanism

```javascript
// src/concurrency/leases.mjs
export class LeaseManager {
  constructor(persistenceAdapter, options = {}) {
    this.persistence = persistenceAdapter;
    this.leaseDuration = options.leaseDuration || 300000; // 5 minutes
    this.heartbeats = new Map(); // taskId -> { workerId, lastHeartbeat }
  }

  async acquire(taskId, workerId) {
    const task = await this.persistence.getTask(taskId);
    if (!task) {
      return false;
    }

    // Check if already leased
    if (this.heartbeats.has(taskId)) {
      const existing = this.heartbeats.get(taskId);
      if (existing.workerId === workerId) {
        // Same worker, extend lease
        this._extendLease(taskId, workerId);
        return true;
      }
      return false; // Already leased by another worker
    }

    // Acquire lease
    this.heartbeats.set(taskId, {
      workerId,
      lastHeartbeat: Date.now(),
    });

    return true;
  }

  async release(taskId) {
    this.heartbeats.delete(taskId);
  }

  _extendLease(taskId, workerId) {
    const heartbeat = this.heartbeats.get(taskId);
    if (heartbeat) {
      heartbeat.lastHeartbeat = Date.now();
    }
  }

  async checkTimeouts() {
    const now = Date.now();
    const timeouts = [];

    for (const [taskId, heartbeat] of this.heartbeats) {
      if (now - heartbeat.lastHeartbeat > this.leaseDuration) {
        timeouts.push({ taskId, workerId: heartbeat.workerId });
      }
    }

    return timeouts;
  }
}
```

### Heartbeat Mechanism

```javascript
// src/concurrency/heartbeat.mjs
export class HeartbeatManager {
  constructor(leaseManager, options = {}) {
    this.leaseManager = leaseManager;
    this.heartbeatInterval = options.heartbeatInterval || 60000; // 1 minute
    this.running = false;
    this.heartbeatTask = null;
  }

  start() {
    this.running = true;
    this._sendHeartbeat();
    this.heartbeatTask = setInterval(() => {
      this._sendHeartbeat();
    }, this.heartbeatInterval);
  }

  stop() {
    this.running = false;
    if (this.heartbeatTask) {
      clearInterval(this.heartbeatTask);
    }
  }

  async _sendHeartbeat() {
    // Send heartbeats for all active tasks
    const timeouts = await this.leaseManager.checkTimeouts();
    
    for (const { taskId, workerId } of timeouts) {
      // Requeue task on timeout
      await this._requeueOnTimeout(taskId, workerId);
    }
  }

  async _requeueOnTimeout(taskId, workerId) {
    console.log(`Requeueing task ${taskId} due to worker ${workerId} timeout`);
    await this.leaseManager.release(taskId);
    // Requeue logic - mark task as QUEUED again
    await this._markQueued(taskId);
  }

  async _markQueued(taskId) {
    // TODO: Implement requeue logic
    // This should mark task as QUEUED in persistence
  }
}
```

---

## Acceptance Criteria

- [ ] Leases are acquired/released correctly
- [ ] Heartbeats extend leases
- [ ] Timeouts trigger requeue
- [ ] Multi-worker safety (no race conditions)

---

*Status: coding-ready.*
