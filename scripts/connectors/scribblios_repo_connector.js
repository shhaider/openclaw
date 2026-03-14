/**
 * scribblios_repo_connector.js
 * OpenClaw-side connector for the Scribblios research agent.
 *
 * Responsibilities:
 *   - Authenticate to the Scribblios agent (API key or bearer token)
 *   - Pass file/repo references for inclusion in Scribblios research sessions
 *   - Route requests through OpenClaw's agent bridge
 *   - Handle auth errors, network failures, and config mismatches gracefully
 *
 * Config is read from the `scribblios_connector` key in openclaw config
 * (or from environment variables as fallback).
 *
 * Environment variable overrides:
 *   SCRIBBLIOS_BASE_URL   — base URL of the Scribblios agent API
 *   SCRIBBLIOS_API_KEY    — API key for authentication
 *   SCRIBBLIOS_TIMEOUT_MS — request timeout in milliseconds (default: 15000)
 *   SCRIBBLIOS_AGENT_ID   — target Scribblios agent identifier
 */

'use strict';

const DEFAULT_TIMEOUT_MS = 15_000;
const DEFAULT_BASE_URL   = 'http://localhost:7700';
const DEFAULT_AGENT_ID   = 'scribblios';

// ---------------------------------------------------------------------------
// Config resolution
// ---------------------------------------------------------------------------

/**
 * Resolve connector config from an explicit options object, env vars, or defaults.
 *
 * @param {object} [overrides={}]
 * @returns {ScribbliosConfig}
 *
 * @typedef {object} ScribbliosConfig
 * @property {string} baseUrl
 * @property {string} apiKey
 * @property {string} agentId
 * @property {number} timeoutMs
 */
function resolveConfig(overrides = {}) {
  return {
    baseUrl:   overrides.baseUrl   ?? process.env.SCRIBBLIOS_BASE_URL   ?? DEFAULT_BASE_URL,
    apiKey:    overrides.apiKey    ?? process.env.SCRIBBLIOS_API_KEY     ?? '',
    agentId:   overrides.agentId   ?? process.env.SCRIBBLIOS_AGENT_ID   ?? DEFAULT_AGENT_ID,
    timeoutMs: overrides.timeoutMs ?? parseInt(process.env.SCRIBBLIOS_TIMEOUT_MS ?? String(DEFAULT_TIMEOUT_MS), 10),
  };
}

// ---------------------------------------------------------------------------
// HTTP helper
// ---------------------------------------------------------------------------

/**
 * Minimal fetch wrapper with timeout and structured error return.
 *
 * @param {string} url
 * @param {RequestInit & { timeoutMs?: number }} options
 * @returns {Promise<{ ok: boolean, status?: number, data?: any, error?: string }>}
 */
async function apiFetch(url, options = {}) {
  const { timeoutMs = DEFAULT_TIMEOUT_MS, ...fetchOptions } = options;
  const ctrl = new AbortController();
  const timer = setTimeout(() => ctrl.abort(), timeoutMs);
  try {
    const resp = await globalThis.fetch(url, { ...fetchOptions, signal: ctrl.signal });
    if (!resp.ok) {
      return { ok: false, status: resp.status, error: `HTTP_${resp.status}` };
    }
    const contentType = resp.headers.get('content-type') || '';
    const data = contentType.includes('application/json') ? await resp.json() : await resp.text();
    return { ok: true, status: resp.status, data };
  } catch (err) {
    if (err.name === 'AbortError') {
      return { ok: false, error: `TIMEOUT_AFTER_${timeoutMs}ms` };
    }
    return { ok: false, error: `FETCH_ERROR: ${err.message}` };
  } finally {
    clearTimeout(timer);
  }
}

// ---------------------------------------------------------------------------
// Auth helpers
// ---------------------------------------------------------------------------

/**
 * Build Authorization header. Returns null if no apiKey configured.
 *
 * @param {string} apiKey
 * @returns {Record<string,string>}
 */
function authHeaders(apiKey) {
  if (!apiKey) return {};
  return { Authorization: `Bearer ${apiKey}` };
}

/**
 * Check whether a result represents an authentication failure.
 *
 * @param {{ ok: boolean, status?: number, error?: string }} result
 * @returns {boolean}
 */
function isAuthError(result) {
  return !result.ok && (result.status === 401 || result.status === 403);
}

// ---------------------------------------------------------------------------
// ScribbliosConnector class
// ---------------------------------------------------------------------------

class ScribbliosConnector {
  /**
   * @param {Partial<ScribbliosConfig>} [config={}]
   */
  constructor(config = {}) {
    this._config = resolveConfig(config);
  }

  // ── Auth verification ──────────────────────────────────────────────────────

  /**
   * Ping the Scribblios agent to verify connectivity and authentication.
   *
   * @returns {Promise<{ ok: boolean, agentId?: string, version?: string, error?: string }>}
   */
  async authenticate() {
    const { baseUrl, apiKey, agentId, timeoutMs } = this._config;

    if (!apiKey) {
      return { ok: false, error: 'AUTH_MISSING_API_KEY: set SCRIBBLIOS_API_KEY or scribblios_connector.apiKey in config' };
    }

    const url = `${baseUrl}/api/agents/${encodeURIComponent(agentId)}/ping`;
    const result = await apiFetch(url, {
      method: 'GET',
      headers: { 'Content-Type': 'application/json', ...authHeaders(apiKey) },
      timeoutMs,
    });

    if (isAuthError(result)) {
      return { ok: false, error: `AUTH_REJECTED: Scribblios returned ${result.status}` };
    }
    if (!result.ok) {
      return { ok: false, error: result.error };
    }

    return {
      ok: true,
      agentId: result.data?.agentId ?? agentId,
      version: result.data?.version ?? null,
    };
  }

  // ── Repo reference injection ───────────────────────────────────────────────

  /**
   * Pass one or more repository references to Scribblios for inclusion in a research session.
   *
   * @param {string} sessionId - Scribblios research session to attach refs to
   * @param {RepoRef[]} refs   - Array of repo references
   * @returns {Promise<{ ok: boolean, accepted?: string[], rejected?: string[], error?: string }>}
   *
   * @typedef {object} RepoRef
   * @property {'repo'|'file'|'dir'} type
   * @property {string} uri  - local path or remote URL (e.g. git+ssh://...)
   * @property {string} [branch]
   * @property {string} [ref]  - git ref / commit hash
   * @property {string[]} [paths] - optional sub-paths to include
   */
  async attachRepoRefs(sessionId, refs) {
    if (!sessionId) return { ok: false, error: 'MISSING_SESSION_ID' };
    if (!Array.isArray(refs) || refs.length === 0) return { ok: false, error: 'MISSING_REFS: refs must be a non-empty array' };

    const authCheck = await this.authenticate();
    if (!authCheck.ok) return authCheck;

    const { baseUrl, apiKey, agentId, timeoutMs } = this._config;
    const url = `${baseUrl}/api/agents/${encodeURIComponent(agentId)}/sessions/${encodeURIComponent(sessionId)}/refs`;

    const result = await apiFetch(url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', ...authHeaders(apiKey) },
      body: JSON.stringify({ refs }),
      timeoutMs,
    });

    if (isAuthError(result)) {
      return { ok: false, error: `AUTH_REJECTED: Scribblios returned ${result.status}` };
    }
    if (!result.ok) {
      return { ok: false, error: result.error };
    }

    return {
      ok: true,
      accepted: result.data?.accepted ?? [],
      rejected: result.data?.rejected ?? [],
    };
  }

  // ── Local file injection ───────────────────────────────────────────────────

  /**
   * Attach local server file paths to a Scribblios research session.
   *
   * @param {string} sessionId
   * @param {string[]} filePaths  - absolute or workspace-relative paths
   * @returns {Promise<{ ok: boolean, accepted?: string[], error?: string }>}
   */
  async attachLocalFiles(sessionId, filePaths) {
    if (!sessionId) return { ok: false, error: 'MISSING_SESSION_ID' };
    if (!Array.isArray(filePaths) || filePaths.length === 0) {
      return { ok: false, error: 'MISSING_FILE_PATHS: filePaths must be a non-empty array' };
    }

    const refs = filePaths.map((p) => ({ type: 'file', uri: p }));
    return this.attachRepoRefs(sessionId, refs);
  }

  // ── Session creation ───────────────────────────────────────────────────────

  /**
   * Create a new Scribblios research session and optionally seed it with refs.
   *
   * @param {object} params
   * @param {string} params.topic - research topic / query
   * @param {RepoRef[]} [params.refs=[]] - optional initial refs
   * @param {object} [params.metadata={}] - arbitrary metadata passed through
   * @returns {Promise<{ ok: boolean, sessionId?: string, error?: string }>}
   */
  async createSession({ topic, refs = [], metadata = {} } = {}) {
    if (!topic) return { ok: false, error: 'MISSING_TOPIC' };

    const authCheck = await this.authenticate();
    if (!authCheck.ok) return authCheck;

    const { baseUrl, apiKey, agentId, timeoutMs } = this._config;
    const url = `${baseUrl}/api/agents/${encodeURIComponent(agentId)}/sessions`;

    const result = await apiFetch(url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', ...authHeaders(apiKey) },
      body: JSON.stringify({ topic, refs, metadata }),
      timeoutMs,
    });

    if (isAuthError(result)) {
      return { ok: false, error: `AUTH_REJECTED: Scribblios returned ${result.status}` };
    }
    if (!result.ok) {
      return { ok: false, error: result.error };
    }

    return {
      ok: true,
      sessionId: result.data?.sessionId ?? result.data?.id ?? null,
    };
  }
}

// ---------------------------------------------------------------------------
// Factory / module exports
// ---------------------------------------------------------------------------

/**
 * Create a ScribbliosConnector with the given config overrides.
 *
 * @param {Partial<ScribbliosConfig>} [config={}]
 * @returns {ScribbliosConnector}
 */
function createConnector(config = {}) {
  return new ScribbliosConnector(config);
}

module.exports = {
  ScribbliosConnector,
  createConnector,
  resolveConfig,
  isAuthError,
  authHeaders,
  // constants
  DEFAULT_BASE_URL,
  DEFAULT_AGENT_ID,
  DEFAULT_TIMEOUT_MS,
};
