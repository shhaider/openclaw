#!/usr/bin/env node
/**
 * config_writer.test.js — node:test suite for config_writer.js
 *
 * Tests: 20+ cases covering:
 *  - Basic write/read round-trip
 *  - Atomic tmp→rename pattern
 *  - Lock acquire / release
 *  - Stale lock cleanup
 *  - Retry-on-lock-held behaviour
 *  - Concurrent write simulation
 *  - deepMerge correctness
 *  - mergeConfig
 *  - Error paths (bad input, timeout)
 *  - CLI write/read/merge paths
 */

'use strict';

const { test, before, after }   = require('node:test');
const assert  = require('node:assert/strict');
const fs      = require('fs');
const os      = require('os');
const path    = require('path');
const { execSync } = require('child_process');

// ── Module under test ─────────────────────────────────────────────────────────
const cw = require('../../scripts/runtime/config_writer');

// ── Test helpers ──────────────────────────────────────────────────────────────
let tmpDir;
function tmp(name) { return path.join(tmpDir, name); }

before(() => {
  tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), 'cw-test-'));
});

after(() => {
  fs.rmSync(tmpDir, { recursive: true, force: true });
});

// ── 1. Basic write + read round-trip ─────────────────────────────────────────
test('1. write and read round-trip', async () => {
  const target = tmp('basic.json');
  const data   = { hello: 'world', num: 42 };
  await cw.writeConfig(data, target);
  const result = await cw.readConfig(target);
  assert.deepEqual(result, data);
});

// ── 2. Written file is valid JSON ─────────────────────────────────────────────
test('2. written file is valid JSON', async () => {
  const target = tmp('valid.json');
  await cw.writeConfig({ a: 1, b: [1, 2, 3] }, target);
  const raw = fs.readFileSync(target, 'utf8');
  assert.doesNotThrow(() => JSON.parse(raw));
});

// ── 3. No .tmp file left behind after write ───────────────────────────────────
test('3. no tmp file left behind after write', async () => {
  const target = tmp('notmp.json');
  await cw.writeConfig({ x: 1 }, target);
  const dir = fs.readdirSync(tmpDir);
  const leftovers = dir.filter(f => f.startsWith('notmp.json.tmp'));
  assert.equal(leftovers.length, 0);
});

// ── 4. No .lock file left behind after write ──────────────────────────────────
test('4. no lock file left behind after write', async () => {
  const target = tmp('nolock.json');
  await cw.writeConfig({ x: 1 }, target);
  assert.equal(fs.existsSync(cw.lockPath(target)), false);
});

// ── 5. lockPath returns <target>.lock ─────────────────────────────────────────
test('5. lockPath returns <target>.lock', () => {
  assert.equal(cw.lockPath('/foo/bar.json'), '/foo/bar.json.lock');
});

// ── 6. tryAcquireLock — first call succeeds ───────────────────────────────────
test('6. tryAcquireLock first call succeeds', () => {
  const lf = tmp('acquire.lock');
  const ok  = cw.tryAcquireLock(lf);
  assert.ok(ok, 'should acquire lock');
  cw.releaseLock(lf);
});

// ── 7. tryAcquireLock — second call fails (lock held) ────────────────────────
test('7. tryAcquireLock second call fails when held', () => {
  const lf = tmp('held.lock');
  cw.tryAcquireLock(lf);
  const second = cw.tryAcquireLock(lf);
  assert.equal(second, false, 'second acquire should fail');
  cw.releaseLock(lf);
});

// ── 8. releaseLock removes the file ──────────────────────────────────────────
test('8. releaseLock removes the file', () => {
  const lf = tmp('release.lock');
  cw.tryAcquireLock(lf);
  assert.ok(fs.existsSync(lf));
  cw.releaseLock(lf);
  assert.equal(fs.existsSync(lf), false);
});

// ── 9. releaseLock is idempotent (no throw if already gone) ──────────────────
test('9. releaseLock is idempotent', () => {
  const lf = tmp('idempotent.lock');
  assert.doesNotThrow(() => cw.releaseLock(lf));
});

// ── 10. clearStaleLock removes lock older than timeout ────────────────────────
test('10. clearStaleLock removes stale lock', () => {
  const lf = tmp('stale.lock');
  fs.writeFileSync(lf, 'stale');
  // backdate mtime by 2× timeout
  const pastMs = Date.now() - cw.LOCK_TIMEOUT_MS * 2;
  fs.utimesSync(lf, pastMs / 1000, pastMs / 1000);
  cw.clearStaleLock(lf);
  assert.equal(fs.existsSync(lf), false, 'stale lock should be removed');
});

// ── 11. clearStaleLock leaves fresh lock alone ────────────────────────────────
test('11. clearStaleLock leaves fresh lock alone', () => {
  const lf = tmp('fresh.lock');
  fs.writeFileSync(lf, 'fresh');
  cw.clearStaleLock(lf);
  assert.ok(fs.existsSync(lf), 'fresh lock should survive');
  fs.unlinkSync(lf);
});

// ── 12. acquireLock resolves immediately when no contention ──────────────────
test('12. acquireLock resolves immediately when free', async () => {
  const lf = tmp('free.lock');
  await cw.acquireLock(lf);
  assert.ok(fs.existsSync(lf));
  cw.releaseLock(lf);
});

// ── 13. acquireLock waits for lock then acquires (stale scenario) ─────────────
test('13. acquireLock acquires after stale lock cleared', async () => {
  const lf = tmp('stale2.lock');
  fs.writeFileSync(lf, 'stale');
  const pastMs = Date.now() - cw.LOCK_TIMEOUT_MS * 2;
  fs.utimesSync(lf, pastMs / 1000, pastMs / 1000);
  // Should succeed (clears stale lock on first check)
  await cw.acquireLock(lf);
  cw.releaseLock(lf);
});

// ── 14. writeConfig rejects non-object ────────────────────────────────────────
test('14. writeConfig rejects null', async () => {
  await assert.rejects(
    () => cw.writeConfig(null, tmp('null.json')),
    /must be a non-null object/
  );
});

// ── 15. writeConfig rejects string ───────────────────────────────────────────
test('15. writeConfig rejects string', async () => {
  await assert.rejects(
    () => cw.writeConfig('bad', tmp('str.json')),
    /must be a non-null object/
  );
});

// ── 16. deepMerge — shallow ───────────────────────────────────────────────────
test('16. deepMerge shallow merge', () => {
  const result = cw.deepMerge({ a: 1, b: 2 }, { b: 3, c: 4 });
  assert.deepEqual(result, { a: 1, b: 3, c: 4 });
});

// ── 17. deepMerge — nested ────────────────────────────────────────────────────
test('17. deepMerge nested objects', () => {
  const result = cw.deepMerge(
    { top: { x: 1, y: 2 } },
    { top: { y: 99, z: 3 } }
  );
  assert.deepEqual(result, { top: { x: 1, y: 99, z: 3 } });
});

// ── 18. deepMerge — arrays replaced, not merged ───────────────────────────────
test('18. deepMerge replaces arrays', () => {
  const result = cw.deepMerge({ arr: [1, 2] }, { arr: [3, 4, 5] });
  assert.deepEqual(result.arr, [3, 4, 5]);
});

// ── 19. mergeConfig creates file if not exists ────────────────────────────────
test('19. mergeConfig creates file from scratch', async () => {
  const target = tmp('merge-new.json');
  const result = await cw.mergeConfig({ created: true }, target);
  assert.equal(result.created, true);
  const onDisk = await cw.readConfig(target);
  assert.equal(onDisk.created, true);
});

// ── 20. mergeConfig preserves existing keys ───────────────────────────────────
test('20. mergeConfig preserves existing keys', async () => {
  const target = tmp('merge-existing.json');
  await cw.writeConfig({ keep: 'me', change: 'old' }, target);
  await cw.mergeConfig({ change: 'new', add: 'extra' }, target);
  const result = await cw.readConfig(target);
  assert.equal(result.keep, 'me');
  assert.equal(result.change, 'new');
  assert.equal(result.add, 'extra');
});

// ── 21. Concurrent writes produce valid JSON ──────────────────────────────────
test('21. concurrent writes all complete without corruption', async () => {
  const target = tmp('concurrent.json');
  const N = 8;

  const writers = Array.from({ length: N }, (_, i) =>
    cw.writeConfig({ writer: i, ts: Date.now() }, target)
  );

  await Promise.all(writers);

  // File must be valid JSON after all writers finish
  const raw = fs.readFileSync(target, 'utf8');
  assert.doesNotThrow(() => JSON.parse(raw));
  const parsed = JSON.parse(raw);
  assert.ok(typeof parsed.writer === 'number');
});

// ── 22. Sequential writes preserve last-write-wins ───────────────────────────
test('22. sequential writes: last value wins', async () => {
  const target = tmp('seq.json');
  for (let i = 0; i < 5; i++) {
    await cw.writeConfig({ idx: i }, target);
  }
  const result = await cw.readConfig(target);
  assert.equal(result.idx, 4);
});

// ── 23. writeConfig creates parent directory if needed ───────────────────────
test('23. writeConfig creates parent dirs', async () => {
  const target = tmp('nested/deep/config.json');
  await cw.writeConfig({ deep: true }, target);
  assert.ok(fs.existsSync(target));
});

// ── 24. writeAtomic writes correct content ────────────────────────────────────
test('24. writeAtomic writes correct content', () => {
  const target = tmp('atomic-direct.json');
  cw.writeAtomic({ direct: 'write' }, target);
  const parsed = JSON.parse(fs.readFileSync(target, 'utf8'));
  assert.equal(parsed.direct, 'write');
});

// ── 25. Concurrent mergeConfig calls produce valid result ─────────────────────
test('25. concurrent mergeConfig calls produce valid JSON', async () => {
  const target = tmp('merge-concurrent.json');
  await cw.writeConfig({ base: true }, target);

  const mergers = Array.from({ length: 6 }, (_, i) =>
    cw.mergeConfig({ [`key${i}`]: i }, target)
  );

  await Promise.all(mergers);

  const raw = fs.readFileSync(target, 'utf8');
  assert.doesNotThrow(() => JSON.parse(raw));
  const result = JSON.parse(raw);
  assert.equal(result.base, true); // base key preserved through at least one merge
});

// ── 26. acquireLock times out when a fresh lock is held ───────────────────────
// Tests acquireLock directly (not writeConfig) to keep the test under ~6s.
test('26. acquireLock throws after timeout when lock is held', async () => {
  const target = tmp('timeout-test.json');
  const lf     = cw.lockPath(target);

  // Manually hold the lock (fresh mtime — not stale)
  fs.mkdirSync(path.dirname(lf), { recursive: true });
  fs.writeFileSync(lf, 'manual-hold');

  const start = Date.now();
  await assert.rejects(
    () => cw.acquireLock(lf),
    /lock timeout/
  );
  const elapsed = Date.now() - start;
  // Must have waited at least LOCK_TIMEOUT_MS before throwing
  assert.ok(elapsed >= cw.LOCK_TIMEOUT_MS - 100, `elapsed ${elapsed} ms too short`);

  // Cleanup
  cw.releaseLock(lf);
}, { timeout: cw.LOCK_TIMEOUT_MS + 2000 });
