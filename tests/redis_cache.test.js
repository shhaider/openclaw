/**
 * redis_cache.test.js
 * Tests for scripts/memory/redis_cache.js
 *
 * All tests run in LRU fallback mode — no live Redis required.
 * Redis-path is tested via a minimal mock that satisfies the RedisBackend interface.
 */

'use strict';

const { describe, it, before, beforeEach } = require('node:test');
const assert = require('node:assert/strict');

const {
  AgentContextCache,
  LRUCache,
  RedisBackend,
  createCache,
  DEFAULT_TTL_MS,
  LRU_MAX_SIZE,
  REDIS_PREFIX,
} = require('../scripts/memory/redis_cache.js');

// ---------------------------------------------------------------------------
// Minimal Redis mock
// ---------------------------------------------------------------------------

function makeMockRedis() {
  const store = new Map(); // key → { raw, expiresAt }

  function isExpired(entry) {
    return entry.expiresAt !== null && Date.now() > entry.expiresAt;
  }

  return {
    _store: store,
    async set(key, value, ...args) {
      // args: ['PX', ms] or nothing
      let expiresAt = null;
      if (args[0] === 'PX') expiresAt = Date.now() + args[1];
      store.set(key, { raw: value, expiresAt });
      return 'OK';
    },
    async get(key) {
      const entry = store.get(key);
      if (!entry || isExpired(entry)) { store.delete(key); return null; }
      return entry.raw;
    },
    async del(...keys) {
      let n = 0;
      for (const k of keys) if (store.delete(k)) n++;
      return n;
    },
    async pttl(key) {
      const entry = store.get(key);
      if (!entry) return -2;
      if (isExpired(entry)) { store.delete(key); return -2; }
      if (entry.expiresAt === null) return -1;
      return Math.max(0, entry.expiresAt - Date.now());
    },
    async scan(cursor, _match, pattern, _count, count) {
      // Simple mock: return all matching keys in one shot
      const prefix = pattern.replace(/\*$/, '');
      const now    = Date.now();
      const keys   = [];
      for (const [k, entry] of store) {
        if (k.startsWith(prefix) && !(entry.expiresAt !== null && now > entry.expiresAt)) {
          keys.push(k);
        }
      }
      return ['0', keys];
    },
    async quit() {},
  };
}

// ---------------------------------------------------------------------------
// LRUCache unit tests
// ---------------------------------------------------------------------------

describe('LRUCache', () => {
  it('set and get a value', () => {
    const lru = new LRUCache();
    lru.set('k1', 'hello');
    assert.equal(lru.get('k1'), 'hello');
  });

  it('returns null for missing key', () => {
    const lru = new LRUCache();
    assert.equal(lru.get('missing'), null);
  });

  it('expires a key after TTL', async () => {
    const lru = new LRUCache();
    lru.set('k2', 'world', 50); // 50 ms TTL
    await new Promise(r => setTimeout(r, 80));
    assert.equal(lru.get('k2'), null);
  });

  it('does not expire when ttlMs=0 (no expiry)', async () => {
    const lru = new LRUCache();
    lru.set('k3', 'persist', 0);
    await new Promise(r => setTimeout(r, 30));
    assert.equal(lru.get('k3'), 'persist');
  });

  it('del removes a key', () => {
    const lru = new LRUCache();
    lru.set('k4', 42);
    lru.del('k4');
    assert.equal(lru.get('k4'), null);
  });

  it('ttl returns remaining ms', async () => {
    const lru = new LRUCache();
    lru.set('k5', 'x', 500);
    const remaining = lru.ttl('k5');
    assert.ok(remaining > 400 && remaining <= 500, `ttl=${remaining}`);
  });

  it('ttl returns null for no-expiry key', () => {
    const lru = new LRUCache();
    lru.set('k6', 'y', 0);
    assert.equal(lru.ttl('k6'), null);
  });

  it('ttl returns -1 for missing key', () => {
    const lru = new LRUCache();
    assert.equal(lru.ttl('nope'), -1);
  });

  it('evicts LRU when maxSize reached', () => {
    const lru = new LRUCache(3, 0);
    lru.set('a', 1, 0);
    lru.set('b', 2, 0);
    lru.set('c', 3, 0);
    lru.set('d', 4, 0); // should evict 'a'
    assert.equal(lru.get('a'), null);
    assert.equal(lru.get('b'), 2);
    assert.equal(lru.get('d'), 4);
  });

  it('deleteByPrefix removes matching keys', () => {
    const lru = new LRUCache(100, 0);
    lru.set('oc:ctx:agent1:foo', 1, 0);
    lru.set('oc:ctx:agent1:bar', 2, 0);
    lru.set('oc:ctx:agent2:baz', 3, 0);
    const n = lru.deleteByPrefix('oc:ctx:agent1:');
    assert.equal(n, 2);
    assert.equal(lru.get('oc:ctx:agent2:baz'), 3);
  });

  it('keysByPrefix returns matching keys only', () => {
    const lru = new LRUCache(100, 0);
    lru.set('oc:ctx:a1:x', 1, 0);
    lru.set('oc:ctx:a1:y', 2, 0);
    lru.set('oc:ctx:a2:z', 3, 0);
    const keys = lru.keysByPrefix('oc:ctx:a1:');
    assert.deepEqual(keys.sort(), ['oc:ctx:a1:x', 'oc:ctx:a1:y']);
  });

  it('flush clears all entries', () => {
    const lru = new LRUCache(100, 0);
    lru.set('a', 1, 0); lru.set('b', 2, 0);
    lru.flush();
    assert.equal(lru.size, 0);
  });

  it('stores complex objects', () => {
    const lru = new LRUCache();
    const obj = { messages: ['hello', 'world'], count: 2, nested: { ok: true } };
    lru.set('complex', obj);
    assert.deepEqual(lru.get('complex'), obj);
  });
});

// ---------------------------------------------------------------------------
// AgentContextCache — LRU mode
// ---------------------------------------------------------------------------

describe('AgentContextCache (LRU mode)', () => {
  let cache;

  beforeEach(() => {
    cache = new AgentContextCache({ forceLru: true, defaultTtlMs: 5000 });
  });

  it('mode is lru', () => {
    assert.equal(cache.mode, 'lru');
  });

  it('set and get a value', async () => {
    await cache.set('agent1', 'ctx', { role: 'user' });
    const v = await cache.get('agent1', 'ctx');
    assert.deepEqual(v, { role: 'user' });
  });

  it('returns null for missing key', async () => {
    assert.equal(await cache.get('agent1', 'ghost'), null);
  });

  it('del removes a key', async () => {
    await cache.set('agent1', 'tmp', 'gone');
    await cache.del('agent1', 'tmp');
    assert.equal(await cache.get('agent1', 'tmp'), null);
  });

  it('flush removes all agent keys', async () => {
    await cache.set('agent1', 'a', 1);
    await cache.set('agent1', 'b', 2);
    await cache.set('agent2', 'c', 3);
    await cache.flush('agent1');
    assert.equal(await cache.get('agent1', 'a'), null);
    assert.equal(await cache.get('agent1', 'b'), null);
    assert.equal(await cache.get('agent2', 'c'), 3); // untouched
  });

  it('keys() returns agent-scoped short names', async () => {
    await cache.set('agent3', 'foo', 1);
    await cache.set('agent3', 'bar', 2);
    const k = (await cache.keys('agent3')).sort();
    assert.deepEqual(k, ['bar', 'foo']);
  });

  it('expire updates TTL', async () => {
    await cache.set('agent1', 'renew', 'value', 5000);
    const ok = await cache.expire('agent1', 'renew', 100);
    assert.equal(ok, true);
    await new Promise(r => setTimeout(r, 130));
    assert.equal(await cache.get('agent1', 'renew'), null);
  });

  it('expire returns false for missing key', async () => {
    assert.equal(await cache.expire('agent1', 'nowhere', 1000), false);
  });

  it('mset stores multiple keys', async () => {
    await cache.mset('agentX', { k1: 'v1', k2: 'v2', k3: 'v3' });
    assert.equal(await cache.get('agentX', 'k1'), 'v1');
    assert.equal(await cache.get('agentX', 'k2'), 'v2');
    assert.equal(await cache.get('agentX', 'k3'), 'v3');
  });

  it('ttl returns positive ms', async () => {
    await cache.set('agent1', 'timed', 'x', 2000);
    const t = await cache.ttl('agent1', 'timed');
    assert.ok(t > 1800 && t <= 2000, `ttl=${t}`);
  });

  it('keys from different agents are isolated', async () => {
    await cache.set('agentA', 'shared', 'fromA');
    await cache.set('agentB', 'shared', 'fromB');
    assert.equal(await cache.get('agentA', 'shared'), 'fromA');
    assert.equal(await cache.get('agentB', 'shared'), 'fromB');
  });
});

// ---------------------------------------------------------------------------
// AgentContextCache — Redis mock mode
// ---------------------------------------------------------------------------

describe('AgentContextCache (Redis mock mode)', () => {
  let cache;
  let mockRedis;

  beforeEach(() => {
    mockRedis = makeMockRedis();
    cache = new AgentContextCache({ redisClient: mockRedis, defaultTtlMs: 5000 });
  });

  it('mode is redis', () => {
    assert.equal(cache.mode, 'redis');
  });

  it('set and get via mock Redis', async () => {
    await cache.set('agentR', 'key', { data: 123 });
    assert.deepEqual(await cache.get('agentR', 'key'), { data: 123 });
  });

  it('del removes key from mock Redis', async () => {
    await cache.set('agentR', 'del_me', 'bye');
    await cache.del('agentR', 'del_me');
    assert.equal(await cache.get('agentR', 'del_me'), null);
  });

  it('flush removes all agent keys from mock Redis', async () => {
    await cache.set('agentR', 'x', 1);
    await cache.set('agentR', 'y', 2);
    await cache.set('agentS', 'z', 3);
    const n = await cache.flush('agentR');
    assert.ok(n >= 2);
    assert.equal(await cache.get('agentR', 'x'), null);
    assert.equal(await cache.get('agentS', 'z'), 3);
  });

  it('keys() returns short names via mock Redis', async () => {
    await cache.set('agentR', 'foo', 'a');
    await cache.set('agentR', 'bar', 'b');
    const k = (await cache.keys('agentR')).sort();
    assert.deepEqual(k, ['bar', 'foo']);
  });

  it('ttl returns remaining ms via mock Redis', async () => {
    await cache.set('agentR', 'ttlkey', 'v', 3000);
    const t = await cache.ttl('agentR', 'ttlkey');
    assert.ok(t > 2800 && t <= 3000, `ttl=${t}`);
  });

  it('mset populates multiple keys via mock Redis', async () => {
    await cache.mset('agentR', { p: 1, q: 2 }, 5000);
    assert.equal(await cache.get('agentR', 'p'), 1);
    assert.equal(await cache.get('agentR', 'q'), 2);
  });
});

// ---------------------------------------------------------------------------
// createCache factory
// ---------------------------------------------------------------------------

describe('createCache factory', () => {
  it('returns LRU cache when forceLru=true', async () => {
    const c = await createCache({ forceLru: true });
    assert.equal(c.mode, 'lru');
    await c.close();
  });

  it('LRU cache from factory works end-to-end', async () => {
    const c = await createCache({ forceLru: true, defaultTtlMs: 1000 });
    await c.set('factoryAgent', 'hello', 'world');
    assert.equal(await c.get('factoryAgent', 'hello'), 'world');
    await c.close();
  });
});

// ---------------------------------------------------------------------------
// Constants
// ---------------------------------------------------------------------------

describe('Module constants', () => {
  it('DEFAULT_TTL_MS is 30 minutes', () => {
    assert.equal(DEFAULT_TTL_MS, 30 * 60 * 1000);
  });

  it('REDIS_PREFIX is oc:ctx:', () => {
    assert.equal(REDIS_PREFIX, 'oc:ctx:');
  });

  it('LRU_MAX_SIZE is positive', () => {
    assert.ok(LRU_MAX_SIZE > 0);
  });
});
