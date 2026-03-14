# Redis Cache — Short-Term Context Cache for Agents

`scripts/memory/redis_cache.js`

## Overview

Fast, ephemeral, per-agent key/value cache. Two-layer design:

| Layer | Backend | When used |
|-------|---------|-----------|
| Primary | Redis via `ioredis` | Redis reachable at startup |
| Fallback | In-memory LRU | Redis unavailable or `forceLru: true` |

This is the **fast/ephemeral layer**. LanceDB remains the **persistent/semantic layer** for long-term memory retrieval.

---

## Setup

### Prerequisites

```bash
# ioredis is already in package.json
npm install
```

### Redis (optional — cache works without it via LRU fallback)

```bash
# Ubuntu/Debian
sudo apt install redis-server
sudo systemctl enable --now redis

# Verify
redis-cli ping  # → PONG
```

### Environment variables

| Variable | Default | Description |
|----------|---------|-------------|
| `REDIS_URL` | `redis://127.0.0.1:6379` | Redis connection URL |
| `CACHE_TTL_MS` | `1800000` (30 min) | Default TTL in milliseconds |
| `LRU_MAX_SIZE` | `1000` | Max LRU entries (fallback mode) |

---

## API

### Factory (recommended)

```js
const { createCache } = require('./scripts/memory/redis_cache');

// Auto-detects Redis; falls back to LRU if unreachable
const cache = await createCache();

// Force LRU (useful in tests)
const cache = await createCache({ forceLru: true });

// Custom options
const cache = await createCache({
  redisUrl: 'redis://my-host:6379',
  defaultTtlMs: 10 * 60 * 1000,  // 10 min
  lruMaxSize: 500,
});
```

### Core operations

```js
const agentId = 'agent:main:abc123';

// Store a value (default TTL)
await cache.set(agentId, 'current_topic', { topic: 'Redis', turns: 3 });

// Store with custom TTL (5 minutes)
await cache.set(agentId, 'session_tokens', 1234, 5 * 60 * 1000);

// Retrieve (null if missing/expired)
const topic = await cache.get(agentId, 'current_topic');

// Delete a single key
await cache.del(agentId, 'current_topic');

// List all active keys for an agent
const keys = await cache.keys(agentId);
// → ['current_topic', 'session_tokens', ...]

// Check remaining TTL (ms); null = no expiry; -1 = not found
const remaining = await cache.ttl(agentId, 'session_tokens');

// Reset TTL on an existing key
await cache.expire(agentId, 'session_tokens', 15 * 60 * 1000);

// Store multiple keys at once
await cache.mset(agentId, {
  last_tool: 'web_search',
  last_query: 'ioredis docs',
  turn_count: 7,
});

// Flush ALL keys for an agent (e.g., on session end)
await cache.flush(agentId);

// Close Redis connection when done
await cache.close();
```

---

## Key Schema

```
oc:ctx:<agentId>:<key>
```

Examples:
- `oc:ctx:agent:main:abc123:current_topic`
- `oc:ctx:agent:subagent:xyz:last_tool`

---

## Integration Pattern

```js
// In your agent bootstrap
const { createCache } = require('../scripts/memory/redis_cache');
const { classifyMemory } = require('../scripts/memory/memory_categories');

const ctxCache = await createCache();

// On each turn: stash fast context
await ctxCache.mset(agentId, {
  last_user_msg: message,
  turn_number:   turn,
  active_tool:   toolName,
});

// Short-term recall (< 30 min window)
const lastMsg = await ctxCache.get(agentId, 'last_user_msg');

// Long-term recall: route to LanceDB via memory_categories classifier
const category = classifyMemory(message);
// → { category: 'episodic', ttlHint: 86400, ... }
// → index in LanceDB with appropriate TTL
```

---

## Architecture Notes

### TTL strategy

- **Default 30 min**: covers a typical interactive session.
- **Per-key override**: pass `ttlMs` to `set()` for short-lived scratch values (tool results, temp refs).
- **No expiry**: pass `ttlMs = 0` for values that should persist until explicit `del()`/`flush()`.

### Redis key isolation

Each agent gets its own namespace (`oc:ctx:<agentId>:`). `flush(agentId)` is a targeted wipe — other agents are unaffected.

### LRU eviction (fallback mode)

When Redis is unavailable, an in-memory LRU (default 1000 entries) provides the same API. LRU evicts the least-recently-used entry when `maxSize` is reached, in addition to TTL expiry.

### Graceful degradation

`createCache()` attempts a Redis connection with a 2-second timeout. On timeout or error, it silently falls back to LRU and continues. No exceptions surface to calling code.

---

## Running Tests

```bash
# No Redis required — all tests use LRU or mock Redis
node --test tests/redis_cache.test.js
```

Expected output: **36 tests passing** across 5 suites:
- `LRUCache` (13 tests)
- `AgentContextCache (LRU mode)` (11 tests)
- `AgentContextCache (Redis mock mode)` (7 tests)
- `createCache factory` (2 tests)
- `Module constants` (3 tests)
