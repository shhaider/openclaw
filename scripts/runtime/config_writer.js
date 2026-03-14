#!/usr/bin/env node
/**
 * config_writer.js — Serialized config writer with file-lock.
 *
 * Provides atomic, serialized writes to openclaw.json (or any target JSON file)
 * using a file-lock (flock-style via O_EXCL advisory lock file).
 *
 * Design:
 *  - Lock file: <target>.lock (created with O_EXCL for atomicity)
 *  - Lock timeout: 5 s — fail fast if held too long
 *  - Retry queue: up to 3 retries with 500 ms backoff
 *  - Write strategy: write to a .tmp file then rename (atomic on POSIX)
 *  - Complements atomic_config_write.sh (shell-side flock layer)
 *
 * Usage (programmatic):
 *   const { writeConfig, readConfig } = require('./config_writer');
 *   await writeConfig({ key: 'value' });
 *   const cfg = await readConfig();
 *
 * Usage (CLI):
 *   echo '{"foo":1}' | node config_writer.js write [target]
 *   node config_writer.js read [target]
 *   node config_writer.js merge '{"foo":2}' [target]
 */

'use strict';

const fs   = require('fs');
const os   = require('os');
const path = require('path');
const { evaluateWriteDecision } = require('./control_plane_guard');

// ── Defaults ──────────────────────────────────────────────────────────────────
const DEFAULT_CONFIG = path.join(os.homedir(), '.openclaw', 'openclaw.json');
const LOCK_TIMEOUT_MS = 5_000;
const RETRY_COUNT     = 3;
const RETRY_DELAY_MS  = 500;
const LOCK_POLL_MS    = 50;

// ── Helpers ───────────────────────────────────────────────────────────────────

/**
 * Sleep for `ms` milliseconds.
 * @param {number} ms
 * @returns {Promise<void>}
 */
function sleep(ms) {
  return new Promise(resolve => setTimeout(resolve, ms));
}

/**
 * Return the lock-file path for a given target file.
 * @param {string} targetPath
 * @returns {string}
 */
function lockPath(targetPath) {
  return targetPath + '.lock';
}

/**
 * Try to acquire the advisory lock file.
 * Uses O_EXCL (create-exclusive) so only one process succeeds.
 *
 * @param {string} lockFile
 * @returns {boolean} true if lock acquired
 */
function tryAcquireLock(lockFile) {
  try {
    // Ensure parent directory exists (target may be in a newly-created subdirectory)
    fs.mkdirSync(path.dirname(lockFile), { recursive: true });
    const fd = fs.openSync(lockFile, fs.constants.O_WRONLY | fs.constants.O_CREAT | fs.constants.O_EXCL);
    fs.writeSync(fd, String(process.pid));
    fs.closeSync(fd);
    return true;
  } catch (err) {
    if (err.code === 'EEXIST') return false;
    throw err; // unexpected error — propagate
  }
}

/**
 * Release the advisory lock file (unlink).
 * @param {string} lockFile
 */
function releaseLock(lockFile) {
  try {
    fs.unlinkSync(lockFile);
  } catch (_) {
    // best-effort; already gone is fine
  }
}

/**
 * Check whether a stale lock exists (lock file older than LOCK_TIMEOUT_MS).
 * If stale, remove it so the next acquire can succeed.
 * @param {string} lockFile
 */
function clearStaleLock(lockFile) {
  try {
    const stat = fs.statSync(lockFile);
    const ageMs = Date.now() - stat.mtimeMs;
    if (ageMs > LOCK_TIMEOUT_MS) {
      fs.unlinkSync(lockFile);
    }
  } catch (_) {
    // lock file not found — no-op
  }
}

/**
 * Acquire lock with polling until LOCK_TIMEOUT_MS.
 * Clears stale locks once before the poll loop starts; does NOT clear
 * during polling so that a lock held by an active (live) process is
 * respected for the full timeout window.
 *
 * @param {string} lockFile
 * @returns {Promise<void>} resolves when lock is held
 * @throws {Error} if lock cannot be acquired within timeout
 */
async function acquireLock(lockFile) {
  const deadline = Date.now() + LOCK_TIMEOUT_MS;

  // Before polling: evict any stale lock left by a previously crashed process.
  clearStaleLock(lockFile);

  while (Date.now() < deadline) {
    if (tryAcquireLock(lockFile)) return;
    await sleep(LOCK_POLL_MS);
  }
  throw new Error(`config_writer: lock timeout (${LOCK_TIMEOUT_MS} ms) on ${lockFile}`);
}

/**
 * Write `data` (object) to `targetPath` atomically:
 *   1. Serialize to JSON
 *   2. Write to .tmp file
 *   3. fsync
 *   4. rename (atomic on POSIX)
 *
 * @param {object} data
 * @param {string} targetPath
 */
function writeAtomic(data, targetPath) {
  const tmpPath = targetPath + '.tmp.' + process.pid;
  const json    = JSON.stringify(data, null, 2) + '\n';

  // Ensure parent directory exists
  const dir = path.dirname(targetPath);
  fs.mkdirSync(dir, { recursive: true });

  const fd = fs.openSync(tmpPath, 'w', 0o600);
  try {
    fs.writeSync(fd, json);
    fs.fsyncSync(fd);
  } finally {
    fs.closeSync(fd);
  }
  fs.renameSync(tmpPath, targetPath);
}

// ── Public API ────────────────────────────────────────────────────────────────

/**
 * Write `config` object to `targetPath` with file-lock serialization.
 * Retries up to RETRY_COUNT times with RETRY_DELAY_MS backoff if locked.
 *
 * @param {object} config       — JS object to serialize as JSON
 * @param {string} [targetPath] — defaults to ~/.openclaw/openclaw.json
 * @returns {Promise<void>}
 */
async function writeConfig(config, targetPath = DEFAULT_CONFIG) {
  if (typeof config !== 'object' || config === null) {
    throw new TypeError('config_writer: config must be a non-null object');
  }

  const lf = lockPath(targetPath);
  let lastErr;

  for (let attempt = 0; attempt <= RETRY_COUNT; attempt++) {
    if (attempt > 0) {
      await sleep(RETRY_DELAY_MS);
    }
    try {
      await acquireLock(lf);
      try {
        const candidatePath = targetPath + `.candidate.${process.pid}.json`;
        fs.writeFileSync(candidatePath, JSON.stringify(config, null, 2) + '\n', { mode: 0o600 });
        try {
          const decision = evaluateWriteDecision({
            kind: 'config',
            candidatePath,
            livePath: targetPath,
            auditPath: path.join(os.homedir(), '.openclaw', 'workspace', 'runtime', 'control_plane_audit.jsonl'),
          });
          if (!decision.ok) {
            const firstFinding = decision.report.findings && decision.report.findings[0];
            throw new Error(firstFinding ? `control-plane guard blocked config write: ${firstFinding.message}` : 'control-plane guard blocked config write');
          }
        } finally {
          try { fs.unlinkSync(candidatePath); } catch (_) {}
        }
        writeAtomic(config, targetPath);
      } finally {
        releaseLock(lf);
      }
      return; // success
    } catch (err) {
      lastErr = err;
      // If it's a lock-timeout, retry; otherwise rethrow immediately
      if (!err.message.startsWith('config_writer: lock timeout')) throw err;
    }
  }
  throw lastErr;
}

/**
 * Read and parse the config file.
 *
 * @param {string} [targetPath] — defaults to ~/.openclaw/openclaw.json
 * @returns {Promise<object>}
 */
async function readConfig(targetPath = DEFAULT_CONFIG) {
  const raw = fs.readFileSync(targetPath, 'utf8');
  return JSON.parse(raw);
}

/**
 * Deep-merge `patch` into the existing config and write it back.
 * Uses writeConfig internally so the write is still serialized.
 *
 * @param {object} patch
 * @param {string} [targetPath]
 * @returns {Promise<object>} the merged config
 */
async function mergeConfig(patch, targetPath = DEFAULT_CONFIG) {
  let existing = {};
  try { existing = await readConfig(targetPath); } catch (_) { /* file may not exist yet */ }
  const merged = deepMerge(existing, patch);
  await writeConfig(merged, targetPath);
  return merged;
}

/**
 * Recursive deep-merge (objects only; arrays replaced, not concatenated).
 * @param {object} target
 * @param {object} source
 * @returns {object}
 */
function deepMerge(target, source) {
  const out = Object.assign({}, target);
  for (const [k, v] of Object.entries(source)) {
    if (v && typeof v === 'object' && !Array.isArray(v) &&
        out[k] && typeof out[k] === 'object' && !Array.isArray(out[k])) {
      out[k] = deepMerge(out[k], v);
    } else {
      out[k] = v;
    }
  }
  return out;
}

// ── CLI entrypoint ────────────────────────────────────────────────────────────

if (require.main === module) {
  const [,, cmd, arg1, arg2] = process.argv;

  (async () => {
    try {
      if (cmd === 'read') {
        const target = arg1 || DEFAULT_CONFIG;
        const cfg = await readConfig(target);
        process.stdout.write(JSON.stringify(cfg, null, 2) + '\n');

      } else if (cmd === 'write') {
        const target = arg1 || DEFAULT_CONFIG;
        const chunks = [];
        for await (const chunk of process.stdin) chunks.push(chunk);
        const raw = Buffer.concat(chunks).toString('utf8').trim();
        const data = JSON.parse(raw);
        await writeConfig(data, target);
        console.log('config_writer: write OK →', target);

      } else if (cmd === 'merge') {
        const patch  = JSON.parse(arg1);
        const target = arg2 || DEFAULT_CONFIG;
        const result = await mergeConfig(patch, target);
        process.stdout.write(JSON.stringify(result, null, 2) + '\n');

      } else {
        console.error('Usage: config_writer.js <read|write|merge> [target] [patch]');
        process.exit(2);
      }
    } catch (err) {
      console.error('config_writer error:', err.message);
      process.exit(1);
    }
  })();
}

// ── Exports ───────────────────────────────────────────────────────────────────
module.exports = {
  writeConfig,
  readConfig,
  mergeConfig,
  deepMerge,
  // internals exposed for testing
  acquireLock,
  releaseLock,
  tryAcquireLock,
  clearStaleLock,
  lockPath,
  writeAtomic,
  LOCK_TIMEOUT_MS,
  RETRY_COUNT,
  RETRY_DELAY_MS,
};
