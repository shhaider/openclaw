'use strict';

/**
 * SoftSpot TaskQueue — lifecycle tests
 *
 * Covers:
 *  1. Enqueue creates a QUEUED task with correct fields
 *  2. Dequeue transitions QUEUED → ACTIVE
 *  3. Complete transitions ACTIVE → DONE
 *  4. Fail with retries remaining → QUEUED with backoff, then eventually FAILED
 *  5. Fail exhausting retries transitions ACTIVE → FAILED
 *  6. Expired tasks are not dequeued; sweepExpired marks them EXPIRED
 *  7. Fail on an expired ACTIVE task throws and marks EXPIRED
 *  8. stats() reports correct counts
 *  9. listTasks() filters by state
 * 10. backoffDelay grows exponentially and is capped
 */

const assert = require('node:assert/strict');
const { describe, it } = require('node:test');
const { TaskQueue, STATES, backoffDelay } = require('../task-queue');

// Helper: queue with controllable clock
function makeQueue(opts = {}) {
  let t = opts.startTime ?? 1_000_000;
  const clock = { now: () => t, advance: (ms) => { t += ms; } };
  const q = new TaskQueue({ baseBackoffMs: 100, ...opts, now: clock.now });
  return { q, clock };
}

// ---------------------------------------------------------------------------
// Test 1 — Enqueue creates QUEUED task
// ---------------------------------------------------------------------------
describe('enqueue', () => {
  it('creates a QUEUED task with correct fields', () => {
    const { q, clock } = makeQueue({ ttlMs: 5000 });
    const task = q.enqueue({ work: 'build' }, { team: 'T5' });

    assert.equal(task.state, STATES.QUEUED);
    assert.equal(task.retries, 0);
    assert.deepEqual(task.payload, { work: 'build' });
    assert.deepEqual(task.meta, { team: 'T5' });
    assert.equal(task.enqueuedAt, clock.now());
    assert.equal(task.expiresAt, clock.now() + 5000);
    assert.equal(task.activatedAt, null);
    assert.equal(task.completedAt, null);
    assert.equal(task.error, null);
  });
});

// ---------------------------------------------------------------------------
// Test 2 — Dequeue transitions QUEUED → ACTIVE
// ---------------------------------------------------------------------------
describe('dequeue', () => {
  it('transitions QUEUED to ACTIVE and returns the task', () => {
    const { q, clock } = makeQueue({ ttlMs: 10_000 });
    const enqueued = q.enqueue({ work: 'process' });

    clock.advance(100); // move time forward slightly
    const active = q.dequeue();

    assert.ok(active, 'dequeue should return a task');
    assert.equal(active.id, enqueued.id);
    assert.equal(active.state, STATES.ACTIVE);
    assert.equal(active.activatedAt, clock.now());
  });

  it('returns null when no tasks are available', () => {
    const { q } = makeQueue();
    assert.equal(q.dequeue(), null);
  });

  it('skips tasks waiting for retry backoff', () => {
    const { q, clock } = makeQueue({ ttlMs: 60_000, baseBackoffMs: 10_000 });
    q.enqueue({ work: 'retry-me' });
    const t = q.dequeue(); // ACTIVE
    q.fail(t.id, 'oops');  // → QUEUED with nextRetryAt in future

    // nextRetryAt is in the future — should not be dequeued now
    assert.equal(q.dequeue(), null);

    // After backoff elapses, should be dequeued
    clock.advance(11_000);
    const retried = q.dequeue();
    assert.ok(retried);
    assert.equal(retried.state, STATES.ACTIVE);
  });
});

// ---------------------------------------------------------------------------
// Test 3 — Complete transitions ACTIVE → DONE
// ---------------------------------------------------------------------------
describe('complete', () => {
  it('transitions ACTIVE to DONE', () => {
    const { q, clock } = makeQueue({ ttlMs: 10_000 });
    q.enqueue({ work: 'finish' });
    const active = q.dequeue();
    clock.advance(50);
    const done = q.complete(active.id);

    assert.equal(done.state, STATES.DONE);
    assert.equal(done.completedAt, clock.now());
  });

  it('throws if task is not ACTIVE', () => {
    const { q } = makeQueue({ ttlMs: 10_000 });
    q.enqueue({ work: 'x' });
    // Not yet dequeued — still QUEUED
    const task = Array.from(q._tasks.values())[0];
    assert.throws(() => q.complete(task.id), /not ACTIVE/);
  });
});

// ---------------------------------------------------------------------------
// Test 4 — Retry with backoff
// ---------------------------------------------------------------------------
describe('retry-with-backoff', () => {
  it('re-queues task with nextRetryAt after first failure', () => {
    const { q, clock } = makeQueue({ ttlMs: 60_000, baseBackoffMs: 100 });
    q.enqueue({ work: 'flaky' });
    const active = q.dequeue();
    const now = clock.now();
    const failed = q.fail(active.id, 'timeout');

    assert.equal(failed.state, STATES.QUEUED, 'should be QUEUED for retry');
    assert.equal(failed.retries, 1);
    assert.equal(failed.error, 'timeout');
    // backoff for attempt 0 = 100 * 2^0 = 100ms
    assert.equal(failed.nextRetryAt, now + 100);
  });

  it('increments retries and backoff on each failure', () => {
    const { q, clock } = makeQueue({ ttlMs: 600_000, baseBackoffMs: 100 });
    q.enqueue({ work: 'multi-fail' });

    // Retry 1
    let t = q.dequeue();
    q.fail(t.id, 'err1');
    assert.equal(t.retries, 1);
    clock.advance(200); // past backoff

    // Retry 2
    t = q.dequeue();
    const now2 = clock.now();
    q.fail(t.id, 'err2');
    assert.equal(t.retries, 2);
    // backoff attempt 1 = 100 * 2^1 = 200ms
    assert.equal(t.nextRetryAt, now2 + 200);
    clock.advance(400); // past backoff

    // Retry 3
    t = q.dequeue();
    const now3 = clock.now();
    q.fail(t.id, 'err3');
    assert.equal(t.retries, 3);
    // backoff attempt 2 = 100 * 2^2 = 400ms
    assert.equal(t.nextRetryAt, now3 + 400);
  });
});

// ---------------------------------------------------------------------------
// Test 5 — Exhausted retries → FAILED
// ---------------------------------------------------------------------------
describe('fail-exhausted', () => {
  it('transitions to FAILED after maxRetries exceeded', () => {
    const { q, clock } = makeQueue({ ttlMs: 600_000, baseBackoffMs: 50, maxRetries: 3 });
    q.enqueue({ work: 'doomed' });

    for (let i = 0; i < 3; i++) {
      const t = q.dequeue();
      q.fail(t.id, `err${i}`);
      clock.advance(1000); // skip past all backoffs
    }

    // 4th attempt: should fail permanently
    const t = q.dequeue();
    const result = q.fail(t.id, 'final error');

    assert.equal(result.state, STATES.FAILED);
    assert.equal(result.retries, 3, 'retries should not increment past max');
    assert.equal(result.completedAt, clock.now());
  });
});

// ---------------------------------------------------------------------------
// Test 6 — Expiry: expired tasks skipped during dequeue; sweepExpired works
// ---------------------------------------------------------------------------
describe('expiry', () => {
  it('does not dequeue an expired task', () => {
    const { q, clock } = makeQueue({ ttlMs: 500 });
    q.enqueue({ work: 'short-lived' });

    clock.advance(600); // past TTL
    const result = q.dequeue();
    assert.equal(result, null, 'expired task should not be dequeued');

    const task = Array.from(q._tasks.values())[0];
    assert.equal(task.state, STATES.EXPIRED);
  });

  it('sweepExpired marks QUEUED and ACTIVE tasks that have elapsed TTL', () => {
    const { q, clock } = makeQueue({ ttlMs: 1000 });
    q.enqueue({ work: 'will-expire-queued' });
    q.enqueue({ work: 'will-become-active' });
    const active = q.dequeue(); // second task starts ACTIVE

    clock.advance(2000); // both expire

    const expired = q.sweepExpired();
    assert.equal(expired.length, 2);
    assert.ok(expired.every((t) => t.state === STATES.EXPIRED));
    assert.ok(expired.some((t) => t.id === active.id));
  });
});

// ---------------------------------------------------------------------------
// Test 7 — Fail on expired ACTIVE task
// ---------------------------------------------------------------------------
describe('fail-expired', () => {
  it('throws when completing an already-expired active task', () => {
    const { q, clock } = makeQueue({ ttlMs: 500 });
    q.enqueue({ work: 'fast-expire' });
    const t = q.dequeue();

    clock.advance(600); // past TTL

    assert.throws(() => q.complete(t.id), /expired/);
    assert.equal(t.state, STATES.EXPIRED);
  });
});

// ---------------------------------------------------------------------------
// Test 8 — stats()
// ---------------------------------------------------------------------------
describe('stats', () => {
  it('returns correct counts per state', () => {
    const { q, clock } = makeQueue({ ttlMs: 60_000, baseBackoffMs: 50 });
    q.enqueue({ work: 'a' });
    q.enqueue({ work: 'b' });
    q.enqueue({ work: 'c' });

    const t1 = q.dequeue(); // ACTIVE
    q.complete(t1.id);      // DONE

    const t2 = q.dequeue(); // ACTIVE
    q.fail(t2.id, 'boom');  // QUEUED (retry)
    clock.advance(200);
    const t2r = q.dequeue(); // ACTIVE again
    // exhaust retries
    q.fail(t2r.id, 'boom2');
    clock.advance(500);
    const t2r2 = q.dequeue();
    q.fail(t2r2.id, 'boom3');
    clock.advance(1000);
    const t2r3 = q.dequeue();
    q.fail(t2r3.id, 'boom4'); // FAILED permanently

    // t3 still QUEUED
    const s = q.stats();
    assert.equal(s[STATES.DONE], 1);
    assert.equal(s[STATES.FAILED], 1);
    assert.equal(s[STATES.QUEUED], 1);
    assert.equal(s[STATES.ACTIVE], 0);
    assert.equal(s[STATES.EXPIRED], 0);
  });
});

// ---------------------------------------------------------------------------
// Test 9 — listTasks() filters
// ---------------------------------------------------------------------------
describe('listTasks', () => {
  it('filters tasks by state', () => {
    const { q } = makeQueue({ ttlMs: 60_000 });
    q.enqueue({ work: 'x' });
    q.enqueue({ work: 'y' });
    const t = q.dequeue();
    q.complete(t.id);

    const queued = q.listTasks(STATES.QUEUED);
    const done = q.listTasks(STATES.DONE);

    assert.equal(queued.length, 1);
    assert.equal(done.length, 1);

    const all = q.listTasks();
    assert.equal(all.length, 2);
  });
});

// ---------------------------------------------------------------------------
// Test 10 — backoffDelay
// ---------------------------------------------------------------------------
describe('backoffDelay', () => {
  it('grows exponentially and is capped at 60s', () => {
    assert.equal(backoffDelay(0, 1000), 1000);      // 1000 * 2^0 = 1000
    assert.equal(backoffDelay(1, 1000), 2000);      // 1000 * 2^1 = 2000
    assert.equal(backoffDelay(2, 1000), 4000);      // 1000 * 2^2 = 4000
    assert.equal(backoffDelay(10, 1000), 60_000);   // capped
    assert.equal(backoffDelay(20, 1000), 60_000);   // still capped
  });
});
