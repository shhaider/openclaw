# serialize-writers — Serialized Config Writer

**Ticket:** oc-13-serialize-writers  
**Branch:** dev-team-7  
**File:** `scripts/runtime/config_writer.js`

---

## Problem

Multiple processes (cron jobs, watchdog, orchestrator, CLI) may try to write
`~/.openclaw/openclaw.json` simultaneously. Without serialization, concurrent
writes can produce a partially-written or interleaved file — corrupting the
config.

---

## Design

### Two-layer safety model

```
Layer 1 (shell):  atomic_config_write.sh   — flock(1) + write-to-tmp + mv
Layer 2 (Node):   config_writer.js         — O_EXCL lock file + writeAtomic()
```

Both layers are complementary. Shell scripts use `atomic_config_write.sh`;
Node.js code uses `config_writer.js`. The lock file is the same path
(`<target>.lock`) so either layer will respect the other.

### Lock mechanism

- **Lock file:** `<target>.lock` (e.g. `openclaw.json.lock`)
- **Acquisition:** `open(O_WRONLY | O_CREAT | O_EXCL)` — atomic on POSIX; only
  one caller gets the file descriptor, others get `EEXIST`.
- **Stale lock cleanup:** On each `acquireLock` call, before polling starts,
  any lock file older than `LOCK_TIMEOUT_MS` is removed (handles crashed
  processes that never released). Stale cleanup does NOT run during the poll
  loop so that a live/active lock is respected for the full timeout window.
- **Lock timeout:** 5 000 ms — fail fast if lock is held too long.
- **Poll interval:** 50 ms.

### Retry queue

```
for attempt in 0..RETRY_COUNT (3):
  if attempt > 0: sleep(RETRY_DELAY_MS=500)
  acquireLock()  →  writeAtomic()  →  releaseLock()
  on lock-timeout: retry
  on other error:  propagate immediately
```

Total worst-case wait before final failure:  
`LOCK_TIMEOUT_MS × (RETRY_COUNT + 1) + RETRY_DELAY_MS × RETRY_COUNT`  
= `5 000 × 4 + 500 × 3` = **21 500 ms**.

### Atomic write

```
1. JSON.stringify(data, null, 2)
2. open(<target>.tmp.<pid>, 'w', 0o600)
3. write + fsync
4. rename(<target>.tmp.<pid>, <target>)    ← atomic on POSIX
```

The `.tmp` file is keyed on PID so concurrent processes don't stomp each
other's temp files.

---

## API

### `writeConfig(config, [targetPath])` → `Promise<void>`

Write `config` (JS object) to the target JSON file under file-lock.

```js
const { writeConfig } = require('./scripts/runtime/config_writer');
await writeConfig({ key: 'value' });
// defaults to ~/.openclaw/openclaw.json
```

### `readConfig([targetPath])` → `Promise<object>`

Read and parse the JSON config file.

```js
const cfg = await readConfig();
```

### `mergeConfig(patch, [targetPath])` → `Promise<object>`

Deep-merge `patch` into the existing config and write back atomically.
Arrays are replaced (not concatenated). Returns the merged result.

```js
const result = await mergeConfig({ agent: { timeout: 30 } });
```

### Internal helpers (exported for testing)

| Export             | Description                                    |
|--------------------|------------------------------------------------|
| `acquireLock(lf)`  | Poll until lock acquired; throws on timeout    |
| `releaseLock(lf)`  | Unlink lock file (idempotent)                  |
| `tryAcquireLock(lf)` | Single O_EXCL attempt; returns bool          |
| `clearStaleLock(lf)` | Remove lock if older than LOCK_TIMEOUT_MS    |
| `writeAtomic(data, target)` | tmp + rename write                  |
| `deepMerge(a, b)`  | Recursive object merge                         |
| `lockPath(target)` | Returns `<target>.lock`                        |

### Constants

| Constant            | Value  | Meaning                           |
|---------------------|--------|-----------------------------------|
| `LOCK_TIMEOUT_MS`   | 5 000  | Max wait before lock error (ms)   |
| `RETRY_COUNT`       | 3      | Max retry attempts on lock-held   |
| `RETRY_DELAY_MS`    | 500    | Backoff between retries (ms)      |

---

## CLI Usage

```bash
# Read current config
node scripts/runtime/config_writer.js read

# Write from stdin
echo '{"foo":1}' | node scripts/runtime/config_writer.js write

# Write to a custom path
echo '{"foo":1}' | node scripts/runtime/config_writer.js write /tmp/test.json

# Merge a patch (JSON arg)
node scripts/runtime/config_writer.js merge '{"agent":{"timeout":30}}'

# Merge into a custom path
node scripts/runtime/config_writer.js merge '{"x":1}' /tmp/test.json
```

---

## Relation to `atomic_config_write.sh`

`atomic_config_write.sh` (oc-12, T4) uses the shell `flock(1)` utility.
`config_writer.js` uses an O_EXCL lock file — a different mechanism but the
same `.lock` path convention, so the two layers cooperate:

- Shell writes acquire `openclaw.json.lock` via `flock`.
- Node writes acquire `openclaw.json.lock` via O_EXCL.
- Either layer will block the other while a write is in progress.

Run Node writes through `config_writer.js` and shell writes through
`atomic_config_write.sh` for full end-to-end serialization.

---

## Tests

```
tests/runtime/config_writer.test.js  — 26 tests (node:test)
```

Coverage includes:
- Basic write/read round-trip
- Valid JSON output
- No tmp/lock file leakage
- Lock acquire / release / idempotent release
- Stale lock cleanup (removes when old, leaves when fresh)
- Lock timeout enforcement
- Retry logic (mergeConfig concurrent test)
- deepMerge (shallow, nested, array replacement)
- mergeConfig (create-from-scratch, preserve-existing)
- Concurrent write simulation (8 simultaneous writes)
- Sequential last-write-wins
- Parent directory auto-creation
- writeAtomic direct path

Run with:
```bash
node --test tests/runtime/config_writer.test.js
```
