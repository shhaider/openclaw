/**
 * scribblios_repo_connector.test.js
 * Tests for scripts/connectors/scribblios_repo_connector.js
 *
 * All tests use a mock fetch — no live Scribblios instance required.
 * Auth error paths, happy paths, validation guards, and config resolution are covered.
 */

'use strict';

const { describe, it, beforeEach, afterEach } = require('node:test');
const assert = require('node:assert/strict');

const {
  ScribbliosConnector,
  createConnector,
  resolveConfig,
  isAuthError,
  authHeaders,
  DEFAULT_BASE_URL,
  DEFAULT_AGENT_ID,
  DEFAULT_TIMEOUT_MS,
} = require('../scripts/connectors/scribblios_repo_connector.js');

// ---------------------------------------------------------------------------
// Fetch mock infrastructure
// ---------------------------------------------------------------------------

let _mockFetch = null;

function installMockFetch(handler) {
  _mockFetch = handler;
  globalThis.fetch = async (url, options) => _mockFetch(url, options);
}

function removeMockFetch() {
  _mockFetch = null;
  delete globalThis.fetch;
}

/**
 * Build a mock response object that mimics the Fetch API Response.
 */
function mockResponse({ status = 200, body = {}, contentType = 'application/json' } = {}) {
  return {
    ok: status >= 200 && status < 300,
    status,
    headers: { get: (h) => (h === 'content-type' ? contentType : null) },
    json: async () => body,
    text: async () => (typeof body === 'string' ? body : JSON.stringify(body)),
  };
}

// ---------------------------------------------------------------------------
// Test 1: resolveConfig — applies defaults and env/override precedence
// ---------------------------------------------------------------------------

describe('resolveConfig', () => {
  it('returns defaults when no overrides and no env vars', () => {
    // Ensure env vars are not set
    const saved = {
      SCRIBBLIOS_BASE_URL: process.env.SCRIBBLIOS_BASE_URL,
      SCRIBBLIOS_API_KEY: process.env.SCRIBBLIOS_API_KEY,
      SCRIBBLIOS_AGENT_ID: process.env.SCRIBBLIOS_AGENT_ID,
      SCRIBBLIOS_TIMEOUT_MS: process.env.SCRIBBLIOS_TIMEOUT_MS,
    };
    delete process.env.SCRIBBLIOS_BASE_URL;
    delete process.env.SCRIBBLIOS_API_KEY;
    delete process.env.SCRIBBLIOS_AGENT_ID;
    delete process.env.SCRIBBLIOS_TIMEOUT_MS;

    const cfg = resolveConfig();

    assert.equal(cfg.baseUrl, DEFAULT_BASE_URL);
    assert.equal(cfg.agentId, DEFAULT_AGENT_ID);
    assert.equal(cfg.apiKey, '');
    assert.equal(cfg.timeoutMs, DEFAULT_TIMEOUT_MS);

    // restore
    for (const [k, v] of Object.entries(saved)) {
      if (v !== undefined) process.env[k] = v;
    }
  });

  it('overrides take precedence over env vars', () => {
    process.env.SCRIBBLIOS_BASE_URL = 'http://from-env:9000';
    process.env.SCRIBBLIOS_API_KEY = 'env-key';

    const cfg = resolveConfig({ baseUrl: 'http://override:1234', apiKey: 'override-key' });

    assert.equal(cfg.baseUrl, 'http://override:1234');
    assert.equal(cfg.apiKey, 'override-key');

    delete process.env.SCRIBBLIOS_BASE_URL;
    delete process.env.SCRIBBLIOS_API_KEY;
  });

  it('env vars are picked up when no overrides', () => {
    process.env.SCRIBBLIOS_BASE_URL = 'http://env-host:7701';
    process.env.SCRIBBLIOS_API_KEY = 'my-secret-key';
    process.env.SCRIBBLIOS_AGENT_ID = 'env-scrib';
    process.env.SCRIBBLIOS_TIMEOUT_MS = '5000';

    const cfg = resolveConfig();
    assert.equal(cfg.baseUrl, 'http://env-host:7701');
    assert.equal(cfg.apiKey, 'my-secret-key');
    assert.equal(cfg.agentId, 'env-scrib');
    assert.equal(cfg.timeoutMs, 5000);

    delete process.env.SCRIBBLIOS_BASE_URL;
    delete process.env.SCRIBBLIOS_API_KEY;
    delete process.env.SCRIBBLIOS_AGENT_ID;
    delete process.env.SCRIBBLIOS_TIMEOUT_MS;
  });
});

// ---------------------------------------------------------------------------
// Test 2: authHeaders and isAuthError helpers
// ---------------------------------------------------------------------------

describe('authHeaders', () => {
  it('returns empty object when apiKey is empty', () => {
    assert.deepEqual(authHeaders(''), {});
    assert.deepEqual(authHeaders(null), {});
    assert.deepEqual(authHeaders(undefined), {});
  });

  it('returns Authorization header when apiKey is set', () => {
    const h = authHeaders('tok-abc123');
    assert.equal(h.Authorization, 'Bearer tok-abc123');
  });
});

describe('isAuthError', () => {
  it('returns true for 401', () => {
    assert.equal(isAuthError({ ok: false, status: 401 }), true);
  });

  it('returns true for 403', () => {
    assert.equal(isAuthError({ ok: false, status: 403 }), true);
  });

  it('returns false for other status codes', () => {
    assert.equal(isAuthError({ ok: false, status: 500 }), false);
    assert.equal(isAuthError({ ok: false, status: 404 }), false);
    assert.equal(isAuthError({ ok: true, status: 200 }), false);
  });
});

// ---------------------------------------------------------------------------
// Test 3: authenticate() — missing API key returns graceful error
// ---------------------------------------------------------------------------

describe('ScribbliosConnector#authenticate', () => {
  it('returns AUTH_MISSING_API_KEY when no apiKey configured', async () => {
    const connector = createConnector({ apiKey: '' });
    const result = await connector.authenticate();
    assert.equal(result.ok, false);
    assert.match(result.error, /AUTH_MISSING_API_KEY/);
  });

  it('returns AUTH_REJECTED on 401 from server', async () => {
    installMockFetch(async () => mockResponse({ status: 401 }));
    const connector = createConnector({ apiKey: 'bad-key', baseUrl: 'http://mock:7700' });
    const result = await connector.authenticate();
    assert.equal(result.ok, false);
    assert.match(result.error, /AUTH_REJECTED/);
    removeMockFetch();
  });

  it('returns AUTH_REJECTED on 403 from server', async () => {
    installMockFetch(async () => mockResponse({ status: 403 }));
    const connector = createConnector({ apiKey: 'forbidden-key', baseUrl: 'http://mock:7700' });
    const result = await connector.authenticate();
    assert.equal(result.ok, false);
    assert.match(result.error, /AUTH_REJECTED/);
    removeMockFetch();
  });

  it('succeeds and returns agentId + version on 200', async () => {
    installMockFetch(async () => mockResponse({ status: 200, body: { agentId: 'scribblios', version: '1.2.3' } }));
    const connector = createConnector({ apiKey: 'valid-key', baseUrl: 'http://mock:7700' });
    const result = await connector.authenticate();
    assert.equal(result.ok, true);
    assert.equal(result.agentId, 'scribblios');
    assert.equal(result.version, '1.2.3');
    removeMockFetch();
  });

  it('returns FETCH_ERROR on network failure', async () => {
    installMockFetch(async () => { throw new Error('ECONNREFUSED'); });
    const connector = createConnector({ apiKey: 'valid-key', baseUrl: 'http://mock:7700' });
    const result = await connector.authenticate();
    assert.equal(result.ok, false);
    assert.match(result.error, /FETCH_ERROR/);
    removeMockFetch();
  });
});

// ---------------------------------------------------------------------------
// Test 4: attachRepoRefs() — validation and happy path
// ---------------------------------------------------------------------------

describe('ScribbliosConnector#attachRepoRefs', () => {
  it('returns MISSING_SESSION_ID when sessionId is not provided', async () => {
    const connector = createConnector({ apiKey: 'key', baseUrl: 'http://mock:7700' });
    const result = await connector.attachRepoRefs('', [{ type: 'repo', uri: '/tmp/repo' }]);
    assert.equal(result.ok, false);
    assert.match(result.error, /MISSING_SESSION_ID/);
  });

  it('returns MISSING_REFS when refs is empty', async () => {
    const connector = createConnector({ apiKey: 'key', baseUrl: 'http://mock:7700' });
    const result = await connector.attachRepoRefs('sess-1', []);
    assert.equal(result.ok, false);
    assert.match(result.error, /MISSING_REFS/);
  });

  it('propagates auth failure when api key is missing', async () => {
    const connector = createConnector({ apiKey: '', baseUrl: 'http://mock:7700' });
    const result = await connector.attachRepoRefs('sess-1', [{ type: 'file', uri: '/home/claw/clawd/README.md' }]);
    assert.equal(result.ok, false);
    assert.match(result.error, /AUTH_MISSING_API_KEY/);
  });

  it('returns accepted/rejected arrays on success', async () => {
    let callCount = 0;
    installMockFetch(async (url) => {
      callCount++;
      if (url.includes('/ping')) return mockResponse({ status: 200, body: { agentId: 'scribblios' } });
      // POST /refs
      return mockResponse({
        status: 200,
        body: { accepted: ['/home/claw/clawd/README.md'], rejected: [] },
      });
    });

    const connector = createConnector({ apiKey: 'valid-key', baseUrl: 'http://mock:7700' });
    const result = await connector.attachRepoRefs('sess-abc', [{ type: 'file', uri: '/home/claw/clawd/README.md' }]);

    assert.equal(result.ok, true);
    assert.deepEqual(result.accepted, ['/home/claw/clawd/README.md']);
    assert.deepEqual(result.rejected, []);
    assert.ok(callCount >= 2, 'expected ping + POST calls');
    removeMockFetch();
  });

  it('returns AUTH_REJECTED when POST /refs returns 403', async () => {
    installMockFetch(async (url) => {
      if (url.includes('/ping')) return mockResponse({ status: 200, body: { agentId: 'scribblios' } });
      return mockResponse({ status: 403 });
    });

    const connector = createConnector({ apiKey: 'revoked-key', baseUrl: 'http://mock:7700' });
    const result = await connector.attachRepoRefs('sess-abc', [{ type: 'repo', uri: 'git+ssh://github.com/org/repo' }]);
    assert.equal(result.ok, false);
    assert.match(result.error, /AUTH_REJECTED/);
    removeMockFetch();
  });
});

// ---------------------------------------------------------------------------
// Test 5: attachLocalFiles() — delegates to attachRepoRefs with type='file'
// ---------------------------------------------------------------------------

describe('ScribbliosConnector#attachLocalFiles', () => {
  it('returns MISSING_FILE_PATHS for empty array', async () => {
    const connector = createConnector({ apiKey: 'key' });
    const result = await connector.attachLocalFiles('sess-1', []);
    assert.equal(result.ok, false);
    assert.match(result.error, /MISSING_FILE_PATHS/);
  });

  it('passes file paths as type=file refs', async () => {
    const captured = [];
    installMockFetch(async (url, opts) => {
      if (url.includes('/ping')) return mockResponse({ status: 200, body: { agentId: 'scribblios' } });
      const body = JSON.parse(opts.body);
      captured.push(...body.refs);
      return mockResponse({ status: 200, body: { accepted: body.refs.map((r) => r.uri), rejected: [] } });
    });

    const connector = createConnector({ apiKey: 'valid-key', baseUrl: 'http://mock:7700' });
    const paths = ['/home/claw/clawd/STATE.md', '/home/claw/clawd/AGENTS.md'];
    const result = await connector.attachLocalFiles('sess-xyz', paths);

    assert.equal(result.ok, true);
    assert.equal(captured.length, 2);
    assert.ok(captured.every((r) => r.type === 'file'));
    assert.deepEqual(captured.map((r) => r.uri), paths);
    removeMockFetch();
  });
});

// ---------------------------------------------------------------------------
// Test 6: createSession() — validation and happy path
// ---------------------------------------------------------------------------

describe('ScribbliosConnector#createSession', () => {
  it('returns MISSING_TOPIC when topic is not provided', async () => {
    const connector = createConnector({ apiKey: 'key', baseUrl: 'http://mock:7700' });
    const result = await connector.createSession({});
    assert.equal(result.ok, false);
    assert.match(result.error, /MISSING_TOPIC/);
  });

  it('returns sessionId on successful creation', async () => {
    installMockFetch(async (url) => {
      if (url.includes('/ping')) return mockResponse({ status: 200, body: { agentId: 'scribblios' } });
      return mockResponse({ status: 200, body: { sessionId: 'sess-newly-created-42' } });
    });

    const connector = createConnector({ apiKey: 'valid-key', baseUrl: 'http://mock:7700' });
    const result = await connector.createSession({ topic: 'OpenClaw architecture review' });

    assert.equal(result.ok, true);
    assert.equal(result.sessionId, 'sess-newly-created-42');
    removeMockFetch();
  });

  it('propagates auth error from authenticate()', async () => {
    const connector = createConnector({ apiKey: '', baseUrl: 'http://mock:7700' });
    const result = await connector.createSession({ topic: 'some research' });
    assert.equal(result.ok, false);
    assert.match(result.error, /AUTH_MISSING_API_KEY/);
  });
});

// ---------------------------------------------------------------------------
// Test 7: createConnector factory
// ---------------------------------------------------------------------------

describe('createConnector', () => {
  it('returns a ScribbliosConnector instance', () => {
    const c = createConnector({ apiKey: 'x', baseUrl: 'http://localhost:7700' });
    assert.ok(c instanceof ScribbliosConnector);
  });
});
