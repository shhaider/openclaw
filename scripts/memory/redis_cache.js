/**
 * redis_cache.js
 * OpenClaw Memory — Redis-backed short-term context cache per agent.
 *
 * Architecture:
 *   - Primary:  Redis via ioredis (fast, ephemeral, shared across processes)
 *   - Fallback: In-memory LRU map (single-process, used when Redis is unavailable)
 *
 * This is the fast/ephemeral layer. LanceDB is the persistent/semantic layer.
 *
 * Key schema: `oc:ctx:<agentId>:<key>`
 * Default TTL: 30 minutes (configurable via `defaultTtlMs` or `CACHE_TTL_MS` env var)
 */

'use strict';

const DEFAULT_TTL_MS = parseInt(process.env.CACHE_TTL_MS || '1800000', 10); // 30 min
const LRU_MAX_SIZE   = parseInt(process.env.LRU_MAX_SIZE   || '1000',    10);
const REDIS_PREFIX   = 'oc:ctx:';

// ---------------------------------------------------------------------------
// In-memory LRU fallback
// ---------------------------------------------------------------------------

class LRUCache {
  /**
   * @param {number} maxSize  Maximum number of entries before evicting LRU
   * @param {number} defaultTtlMs  Default TTL in milliseconds
   */
  constructor(maxSize = LRU_MAX_SIZE, defaultTtlMs = DEFAULT_TTL_MS) {
    this.maxSize      = maxSize;
    this.defaultTtlMs = defaultTtlMs;
    /** @type {Map<string, {value: any, expiresAt: number}>} */
    this._store = new Map();
  }

  _isExpired(entry) {
    return entry.expiresAt !== null && Date.now() > entry.expiresAt;
  }

  _evictExpired() {
    const now = Date.now();
    for (const [key, entry] of this._store) {
      if (entry.expiresAt !== null && now > entry.expiresAt) {
        this._store.delete(key);
      }
    }
  }

  _evictLRU() {
    // Map preserves insertion order; first entry is LRU
    const firstKey = this._store.keys().next().value;
    if (firstKey !== undefined) this._store.delete(firstKey);
  }

  set(key, value, ttlMs = this.defaultTtlMs) {
    // Refresh: delete then re-insert to update LRU order
    if (this._store.has(key)) this._store.delete(key);

    if (this._store.size >= this.maxSize) {
      this._evictExpired();
      if (this._store.size >= this.maxSize) this._evictLRU();
    }

    const expiresAt = ttlMs > 0 ? Date.now() + ttlMs : null;
    this._store.set(key, { value, expiresAt });
    return true;
  }

  get(key) {
    const entry = this._store.get(key);
    if (!entry) return null;
    if (this._isExpired(entry)) {
      this._store.delete(key);
      return null;
    }
    // Move to end to mark as recently used
    this._store.delete(key);
    this._store.set(key, entry);
    return entry.value;
  }

  del(key) {
    return this._store.delete(key);
  }

  /** Return remaining TTL in ms, or null if no expiry, or -1 if missing/expired */
  ttl(key) {
    const entry = this._store.get(key);
    if (!entry) return -1;
    if (this._isExpired(entry)) { this._store.delete(key); return -1; }
    if (entry.expiresAt === null) return null;
    return Math.max(0, entry.expiresAt - Date.now());
  }

  /** Delete all keys matching prefix */
  deleteByPrefix(prefix) {
    let count = 0;
    for (const key of this._store.keys()) {
      if (key.startsWith(prefix)) { this._store.delete(key); count++; }
    }
    return count;
  }

  /** Scan keys matching prefix */
  keysByPrefix(prefix) {
    this._evictExpired();
    return [...this._store.keys()].filter(k => k.startsWith(prefix));
  }

  get size() { this._evictExpired(); return this._store.size; }

  flush() { this._store.clear(); }
}

// ---------------------------------------------------------------------------
// Redis backend wrapper
// ---------------------------------------------------------------------------

class RedisBackend {
  constructor(ioredisClient) {
    this.client = ioredisClient;
  }

  async set(key, value, ttlMs) {
    const serialized = JSON.stringify(value);
    if (ttlMs > 0) {
      await this.client.set(key, serialized, 'PX', ttlMs);
    } else {
      await this.client.set(key, serialized);
    }
    return true;
  }

  async get(key) {
    const raw = await this.client.get(key);
    if (raw === null) return null;
    try { return JSON.parse(raw); } catch { return raw; }
  }

  async del(key) {
    return (await this.client.del(key)) > 0;
  }

  /** Returns TTL in ms, null if no expiry, -1 if not found */
  async ttl(key) {
    const pttl = await this.client.pttl(key);
    if (pttl === -2) return -1;   // key does not exist
    if (pttl === -1) return null; // key exists but no expiry
    return pttl;
  }

  async deleteByPrefix(prefix) {
    // Use SCAN to avoid blocking
    let cursor = '0';
    let count  = 0;
    do {
      const [nextCursor, keys] = await this.client.scan(cursor, 'MATCH', `${prefix}*`, 'COUNT', 100);
      cursor = nextCursor;
      if (keys.length > 0) {
        await this.client.del(...keys);
        count += keys.length;
      }
    } while (cursor !== '0');
    return count;
  }

  async keysByPrefix(prefix) {
    let cursor = '0';
    const results = [];
    do {
      const [nextCursor, keys] = await this.client.scan(cursor, 'MATCH', `${prefix}*`, 'COUNT', 100);
      cursor = nextCursor;
      results.push(...keys);
    } while (cursor !== '0');
    return results;
  }
}

// ---------------------------------------------------------------------------
// AgentContextCache — main export
// ---------------------------------------------------------------------------

class AgentContextCache {
  /**
   * @param {object} opts
   * @param {object|null}  [opts.redisClient]   ioredis client (or null to force LRU)
   * @param {number}       [opts.defaultTtlMs]  Default TTL in ms (default: 30 min)
   * @param {number}       [opts.lruMaxSize]    Max LRU entries (default: 1000)
   * @param {boolean}      [opts.forceLru]      Force LRU even if Redis is available
   */
  constructor({
    redisClient  = null,
    defaultTtlMs = DEFAULT_TTL_MS,
    lruMaxSize   = LRU_MAX_SIZE,
    forceLru     = false,
  } = {}) {
    this.defaultTtlMs = defaultTtlMs;
    this._mode        = 'uninitialized';

    if (redisClient && !forceLru) {
      this._backend = new RedisBackend(redisClient);
      this._mode    = 'redis';
    } else {
      this._backend = new LRUCache(lruMaxSize, defaultTtlMs);
      this._mode    = 'lru';
    }
  }

  /** Which backend is active: 'redis' | 'lru' */
  get mode() { return this._mode; }

  // ---- Key helpers --------------------------------------------------------

  _key(agentId, key) {
    return `${REDIS_PREFIX}${agentId}:${key}`;
  }

  _agentPrefix(agentId) {
    return `${REDIS_PREFIX}${agentId}:`;
  }

  // ---- Core operations ----------------------------------------------------

  /**
   * Store a value for an agent.
   * @param {string} agentId
   * @param {string} key
   * @param {*}      value   Any JSON-serializable value
   * @param {number} [ttlMs] TTL override in ms; 0 = no expiry; default = instance default
   * @returns {Promise<boolean>}
   */
  async set(agentId, key, value, ttlMs = this.defaultTtlMs) {
    const fullKey = this._key(agentId, key);
    return this._backend.set(fullKey, value, ttlMs);
  }

  /**
   * Retrieve a value for an agent (null if missing/expired).
   * @param {string} agentId
   * @param {string} key
   * @returns {Promise<*>}
   */
  async get(agentId, key) {
    const fullKey = this._key(agentId, key);
    return this._backend.get(fullKey);
  }

  /**
   * Delete a single key for an agent.
   * @param {string} agentId
   * @param {string} key
   * @returns {Promise<boolean>}
   */
  async del(agentId, key) {
    const fullKey = this._key(agentId, key);
    return this._backend.del(fullKey);
  }

  /**
   * Return remaining TTL in ms.
   * null = no expiry set; -1 = key not found/expired
   * @param {string} agentId
   * @param {string} key
   * @returns {Promise<number|null>}
   */
  async ttl(agentId, key) {
    const fullKey = this._key(agentId, key);
    return this._backend.ttl(fullKey);
  }

  /**
   * Flush ALL keys for a specific agent.
   * @param {string} agentId
   * @returns {Promise<number>} keys deleted
   */
  async flush(agentId) {
    return this._backend.deleteByPrefix(this._agentPrefix(agentId));
  }

  /**
   * List all active keys for an agent (short names, no prefix).
   * @param {string} agentId
   * @returns {Promise<string[]>}
   */
  async keys(agentId) {
    const prefix = this._agentPrefix(agentId);
    const rawKeys = await this._backend.keysByPrefix(prefix);
    return rawKeys.map(k => k.slice(prefix.length));
  }

  /**
   * Expire a key with a new TTL.
   * Convenience: get + set with updated TTL.
   * @param {string} agentId
   * @param {string} key
   * @param {number} ttlMs
   * @returns {Promise<boolean>} false if key not found
   */
  async expire(agentId, key, ttlMs) {
    const value = await this.get(agentId, key);
    if (value === null) return false;
    return this.set(agentId, key, value, ttlMs);
  }

  /**
   * Convenience: set multiple key/value pairs for an agent in one call.
   * @param {string} agentId
   * @param {object} entries  { key: value, ... }
   * @param {number} [ttlMs]
   */
  async mset(agentId, entries, ttlMs = this.defaultTtlMs) {
    await Promise.all(
      Object.entries(entries).map(([k, v]) => this.set(agentId, k, v, ttlMs))
    );
  }

  /**
   * Gracefully shut down (disconnects Redis if applicable).
   */
  async close() {
    if (this._mode === 'redis' && typeof this._backend.client.quit === 'function') {
      await this._backend.client.quit();
    }
  }
}

// ---------------------------------------------------------------------------
// Factory — auto-detects Redis availability
// ---------------------------------------------------------------------------

/**
 * Create an AgentContextCache, auto-connecting to Redis if available.
 *
 * @param {object} opts
 * @param {string}  [opts.redisUrl]     Redis connection URL (default: redis://127.0.0.1:6379)
 * @param {number}  [opts.connectTimeoutMs]  Redis connect timeout (default: 2000)
 * @param {number}  [opts.defaultTtlMs] Default TTL in ms
 * @param {number}  [opts.lruMaxSize]   LRU max entries
 * @param {boolean} [opts.forceLru]     Force LRU fallback (useful for tests)
 * @returns {Promise<AgentContextCache>}
 */
async function createCache({
  redisUrl         = process.env.REDIS_URL || 'redis://127.0.0.1:6379',
  connectTimeoutMs = 2000,
  defaultTtlMs     = DEFAULT_TTL_MS,
  lruMaxSize       = LRU_MAX_SIZE,
  forceLru         = false,
} = {}) {
  if (forceLru) {
    return new AgentContextCache({ defaultTtlMs, lruMaxSize, forceLru: true });
  }

  let Redis;
  try {
    Redis = require('ioredis');
  } catch {
    // ioredis not installed — fall back to LRU
    return new AgentContextCache({ defaultTtlMs, lruMaxSize });
  }

  return new Promise((resolve) => {
    const client = new Redis(redisUrl, {
      connectTimeout: connectTimeoutMs,
      lazyConnect:    true,
      maxRetriesPerRequest: 1,
      enableReadyCheck: true,
    });

    const fallback = () => {
      client.disconnect();
      resolve(new AgentContextCache({ defaultTtlMs, lruMaxSize }));
    };

    const timer = setTimeout(fallback, connectTimeoutMs);

    client.connect().then(() => {
      clearTimeout(timer);
      resolve(new AgentContextCache({ redisClient: client, defaultTtlMs, lruMaxSize }));
    }).catch(() => {
      clearTimeout(timer);
      fallback();
    });
  });
}

// ---------------------------------------------------------------------------
// Exports
// ---------------------------------------------------------------------------

module.exports = {
  AgentContextCache,
  LRUCache,
  RedisBackend,
  createCache,
  DEFAULT_TTL_MS,
  LRU_MAX_SIZE,
  REDIS_PREFIX,
};
