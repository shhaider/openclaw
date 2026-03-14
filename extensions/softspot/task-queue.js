'use strict';

/**
 * SoftSpot Task Queue
 *
 * Lifecycle: QUEUED → ACTIVE → DONE | FAILED | EXPIRED
 *
 * Features:
 *  - Configurable TTL (default 24h)
 *  - Retry-with-backoff for failed tasks (max 3 retries, exponential)
 *  - Status tracking with timestamps
 */

const STATES = Object.freeze({
  QUEUED: 'QUEUED',
  ACTIVE: 'ACTIVE',
  DONE: 'DONE',
  FAILED: 'FAILED',
  EXPIRED: 'EXPIRED',
});

const DEFAULT_TTL_MS = 24 * 60 * 60 * 1000; // 24 hours
const MAX_RETRIES = 3;
const BASE_BACKOFF_MS = 1000; // 1 second base for exponential backoff

/**
 * Calculate exponential backoff delay.
 * delay = base * 2^attempt  (capped at 60s)
 *
 * @param {number} attempt - 0-indexed retry attempt number
 * @param {number} [baseMs=BASE_BACKOFF_MS]
 * @returns {number} delay in milliseconds
 */
function backoffDelay(attempt, baseMs = BASE_BACKOFF_MS) {
  return Math.min(baseMs * Math.pow(2, attempt), 60_000);
}

/**
 * TaskQueue
 *
 * In-memory task queue for the SoftSpot extension.
 * Suitable for use as a building block; callers own persistence.
 */
class TaskQueue {
  /**
   * @param {object} [options]
   * @param {number} [options.ttlMs=DEFAULT_TTL_MS] - Task TTL in milliseconds
   * @param {number} [options.maxRetries=MAX_RETRIES]
   * @param {number} [options.baseBackoffMs=BASE_BACKOFF_MS]
   * @param {() => number} [options.now] - Injectable clock (for testing)
   */
  constructor(options = {}) {
    this.ttlMs = options.ttlMs ?? DEFAULT_TTL_MS;
    this.maxRetries = options.maxRetries ?? MAX_RETRIES;
    this.baseBackoffMs = options.baseBackoffMs ?? BASE_BACKOFF_MS;
    this._now = options.now ?? (() => Date.now());

    /** @type {Map<string, Task>} */
    this._tasks = new Map();
    this._idCounter = 0;
  }

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  /**
   * Add a task to the queue.
   *
   * @param {object} payload - Arbitrary task data
   * @param {object} [meta] - Optional metadata (team, priority, etc.)
   * @returns {Task} The created task
   */
  enqueue(payload, meta = {}) {
    const id = this._nextId();
    const now = this._now();
    const task = {
      id,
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

  /**
   * Dequeue the next available task (QUEUED, not expired, not waiting for retry).
   * Marks it ACTIVE.
   *
   * @returns {Task|null} The next task, or null if none available
   */
  dequeue() {
    const now = this._now();
    for (const task of this._tasks.values()) {
      if (task.state !== STATES.QUEUED) continue;
      if (now >= task.expiresAt) {
        this._expire(task, now);
        continue;
      }
      if (task.nextRetryAt !== null && now < task.nextRetryAt) continue;
      task.state = STATES.ACTIVE;
      task.activatedAt = now;
      return task;
    }
    return null;
  }

  /**
   * Mark an ACTIVE task as DONE.
   *
   * @param {string} id
   * @returns {Task}
   */
  complete(id) {
    const task = this._getActive(id);
    const now = this._now();
    this._checkExpiry(task, now);
    task.state = STATES.DONE;
    task.completedAt = now;
    return task;
  }

  /**
   * Mark an ACTIVE task as FAILED.
   * If retries remain, transitions back to QUEUED with a backoff delay.
   * Otherwise transitions to FAILED permanently.
   *
   * @param {string} id
   * @param {Error|string} [error]
   * @returns {Task}
   */
  fail(id, error = null) {
    const task = this._getActive(id);
    const now = this._now();

    task.error = error instanceof Error ? error.message : (error ?? null);

    if (task.retries < this.maxRetries) {
      const delay = backoffDelay(task.retries, this.baseBackoffMs);
      task.retries += 1;
      task.state = STATES.QUEUED;
      task.nextRetryAt = now + delay;
    } else {
      task.state = STATES.FAILED;
      task.completedAt = now;
    }
    return task;
  }

  /**
   * Scan all tasks and expire any that have passed their TTL.
   *
   * @returns {Task[]} Newly expired tasks
   */
  sweepExpired() {
    const now = this._now();
    const expired = [];
    for (const task of this._tasks.values()) {
      if (
        task.state === STATES.QUEUED ||
        task.state === STATES.ACTIVE
      ) {
        if (now >= task.expiresAt) {
          this._expire(task, now);
          expired.push(task);
        }
      }
    }
    return expired;
  }

  /**
   * Get a task by id.
   *
   * @param {string} id
   * @returns {Task|undefined}
   */
  getTask(id) {
    return this._tasks.get(id);
  }

  /**
   * Return all tasks, optionally filtered by state.
   *
   * @param {string} [state]
   * @returns {Task[]}
   */
  listTasks(state) {
    const all = Array.from(this._tasks.values());
    return state ? all.filter((t) => t.state === state) : all;
  }

  /**
   * Number of tasks by state.
   *
   * @returns {object}
   */
  stats() {
    const counts = {};
    for (const s of Object.values(STATES)) counts[s] = 0;
    for (const task of this._tasks.values()) counts[task.state]++;
    return counts;
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  _nextId() {
    return `task-${++this._idCounter}-${this._now()}`;
  }

  _getActive(id) {
    const task = this._tasks.get(id);
    if (!task) throw new Error(`Task not found: ${id}`);
    if (task.state !== STATES.ACTIVE) {
      throw new Error(`Task ${id} is not ACTIVE (current state: ${task.state})`);
    }
    return task;
  }

  _checkExpiry(task, now) {
    if (now >= task.expiresAt) {
      this._expire(task, now);
      throw new Error(`Task ${task.id} expired before completion`);
    }
  }

  _expire(task, now) {
    task.state = STATES.EXPIRED;
    task.completedAt = now;
  }
}

module.exports = { TaskQueue, STATES, DEFAULT_TTL_MS, MAX_RETRIES, backoffDelay };
