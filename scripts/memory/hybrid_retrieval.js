/**
 * hybrid_retrieval.js
 * OpenClaw Memory — Hybrid BM25 + Semantic Retrieval
 *
 * Combines lexical BM25 scoring with LanceDB vector search for
 * robust memory recall. Both scores are normalized to [0,1] and
 * blended via a configurable alpha weight.
 *
 *   hybrid_score = alpha * bm25_norm + (1 - alpha) * semantic_norm
 *
 * Usage (standalone):
 *   const hr = new HybridRetriever(docs, { alpha: 0.5, topK: 10 });
 *   const results = await hr.query('my query text', vectorSearchFn);
 */

'use strict';

// ---------------------------------------------------------------------------
// Tokeniser
// ---------------------------------------------------------------------------

/**
 * Tokenise text into lowercase word tokens.
 * Strips punctuation, splits on whitespace.
 * @param {string} text
 * @returns {string[]}
 */
function tokenise(text) {
  if (!text || typeof text !== 'string') return [];
  return text
    .toLowerCase()
    .replace(/[^\w\s]/g, ' ')
    .split(/\s+/)
    .filter(Boolean);
}

// ---------------------------------------------------------------------------
// BM25 core
// ---------------------------------------------------------------------------

const BM25_DEFAULTS = {
  k1: 1.5, // term-frequency saturation
  b: 0.75, // length normalisation factor
};

/**
 * Build an inverted index from an array of document objects.
 * Each document must expose a `.text` field (the string to index).
 *
 * @param {Array<{id: string, text: string, [key: string]: any}>} docs
 * @param {{k1?: number, b?: number}} opts
 * @returns {BM25Index}
 */
function buildBM25Index(docs, opts = {}) {
  const k1 = opts.k1 ?? BM25_DEFAULTS.k1;
  const b  = opts.b  ?? BM25_DEFAULTS.b;

  const N = docs.length;
  if (N === 0) {
    return { docs: [], k1, b, avgdl: 0, idf: new Map(), tf: [] };
  }

  // Per-document token counts
  const tf = docs.map(doc => {
    const tokens = tokenise(doc.text || '');
    const freq = new Map();
    for (const t of tokens) freq.set(t, (freq.get(t) || 0) + 1);
    return { tokens, freq, len: tokens.length };
  });

  const avgdl = tf.reduce((s, d) => s + d.len, 0) / N;

  // Document frequency per term
  const df = new Map();
  for (const { freq } of tf) {
    for (const term of freq.keys()) {
      df.set(term, (df.get(term) || 0) + 1);
    }
  }

  // IDF — Robertson-Sparck Jones variant (no negative)
  const idf = new Map();
  for (const [term, docFreq] of df) {
    idf.set(term, Math.log(1 + (N - docFreq + 0.5) / (docFreq + 0.5)));
  }

  return { docs, k1, b, avgdl, idf, tf };
}

/**
 * Score all documents in an existing BM25 index for a query string.
 *
 * @param {BM25Index} index
 * @param {string} query
 * @returns {Array<{docIndex: number, score: number}>}  raw BM25 scores
 */
function bm25Score(index, query) {
  const { docs, k1, b, avgdl, idf, tf } = index;
  const queryTerms = tokenise(query);

  if (!docs.length || !queryTerms.length) {
    return docs.map((_, i) => ({ docIndex: i, score: 0 }));
  }

  return docs.map((_, i) => {
    const { freq, len } = tf[i];
    let score = 0;
    for (const term of queryTerms) {
      const termIdf = idf.get(term) ?? 0;
      const termFreq = freq.get(term) ?? 0;
      const numerator   = termFreq * (k1 + 1);
      const denominator = termFreq + k1 * (1 - b + b * (len / avgdl));
      score += termIdf * (numerator / denominator);
    }
    return { docIndex: i, score };
  });
}

// ---------------------------------------------------------------------------
// Score normalisation
// ---------------------------------------------------------------------------

/**
 * Min-max normalise an array of {id, score} objects to [0,1].
 * Returns same array length; all zeros if max === min.
 *
 * @param {Array<{id: string, score: number}>} items
 * @returns {Array<{id: string, score: number}>}
 */
function minMaxNorm(items) {
  if (!items.length) return items;
  const scores = items.map(x => x.score);
  const min = Math.min(...scores);
  const max = Math.max(...scores);
  if (max === min) return items.map(x => ({ ...x, score: 0 }));
  return items.map(x => ({ ...x, score: (x.score - min) / (max - min) }));
}

// ---------------------------------------------------------------------------
// HybridRetriever
// ---------------------------------------------------------------------------

/**
 * @typedef {{
 *   id: string,
 *   text: string,
 *   category?: string,
 *   importance?: number,
 *   [key: string]: any
 * }} MemoryDoc
 */

/**
 * @typedef {{
 *   alpha?: number,   // BM25 weight (0–1); semantic weight = 1-alpha
 *   topK?: number,    // number of results to return
 *   k1?: number,      // BM25 k1 parameter
 *   b?: number,       // BM25 b parameter
 * }} HybridOptions
 */

/**
 * Hybrid BM25 + semantic retriever.
 *
 * `vectorSearchFn` signature (injected by caller so this module stays
 * dependency-free and fully testable without a live LanceDB connection):
 *
 *   async (query: string, topK: number) => Array<{id: string, score: number}>
 *
 * The `score` returned by the vector function should be a similarity value
 * (higher = more similar); it will be normalised internally.
 */
class HybridRetriever {
  /**
   * @param {MemoryDoc[]} docs
   * @param {HybridOptions} opts
   */
  constructor(docs, opts = {}) {
    this.alpha = opts.alpha ?? 0.5;
    this.topK  = opts.topK  ?? 10;
    this._validateOptions();

    const bm25Opts = { k1: opts.k1, b: opts.b };
    this._docs  = docs;
    this._index = buildBM25Index(docs, bm25Opts);
  }

  _validateOptions() {
    if (this.alpha < 0 || this.alpha > 1) {
      throw new RangeError(`alpha must be between 0 and 1, got ${this.alpha}`);
    }
    if (!Number.isInteger(this.topK) || this.topK < 1) {
      throw new RangeError(`topK must be a positive integer, got ${this.topK}`);
    }
  }

  /**
   * Update the document corpus and rebuild the BM25 index.
   * @param {MemoryDoc[]} docs
   */
  updateDocs(docs) {
    this._docs  = docs;
    this._index = buildBM25Index(docs, {
      k1: this._index.k1,
      b:  this._index.b,
    });
  }

  /**
   * Run a hybrid query.
   *
   * @param {string} query
   * @param {Function} vectorSearchFn  async (query, topK) => [{id, score}]
   * @returns {Promise<Array<{id: string, text: string, hybridScore: number, bm25Score: number, semanticScore: number, doc: MemoryDoc}>>}
   */
  async query(query, vectorSearchFn) {
    if (!query || typeof query !== 'string') {
      throw new TypeError('query must be a non-empty string');
    }
    if (typeof vectorSearchFn !== 'function') {
      throw new TypeError('vectorSearchFn must be a function');
    }

    const K = this.topK;

    // --- BM25 leg ---
    const rawBm25 = bm25Score(this._index, query);
    const bm25Items = rawBm25.map(({ docIndex, score }) => ({
      id: this._docs[docIndex].id,
      score,
      docIndex,
    }));
    const normBm25 = minMaxNorm(bm25Items); // [{id, score, docIndex}]

    // --- Semantic leg (injected) ---
    const vectorResults = await vectorSearchFn(query, K * 2); // fetch more for merge
    const normSemantic  = minMaxNorm(
      vectorResults.map(r => ({ id: r.id, score: r.score }))
    );

    // --- Merge by id ---
    // Build lookup maps
    const bm25Map  = new Map(normBm25.map(x     => [x.id, x]));
    const vecMap   = new Map(normSemantic.map(x  => [x.id, x]));

    const allIds = new Set([...bm25Map.keys(), ...vecMap.keys()]);

    const merged = [];
    for (const id of allIds) {
      const b = bm25Map.get(id);
      const s = vecMap.get(id);

      const bScore = b ? b.score : 0;
      const sScore = s ? s.score : 0;
      const hybrid = this.alpha * bScore + (1 - this.alpha) * sScore;

      // Look up original doc (prefer BM25 index which has all docs)
      const doc = b
        ? this._docs[b.docIndex]
        : this._docs.find(d => d.id === id) ?? { id, text: '' };

      merged.push({
        id,
        text:          doc.text,
        hybridScore:   hybrid,
        bm25Score:     bScore,
        semanticScore: sScore,
        doc,
      });
    }

    // Sort descending by hybrid score, return top-K
    merged.sort((a, b) => b.hybridScore - a.hybridScore);
    return merged.slice(0, K);
  }

  // Expose internals for testing / diagnostics
  get index()    { return this._index; }
  get docs()     { return this._docs;  }
}

// ---------------------------------------------------------------------------
// LanceDB adapter factory
// ---------------------------------------------------------------------------

/**
 * Build a vectorSearchFn backed by a live LanceDB table.
 *
 * This is the "production" adapter. Tests inject their own mock instead.
 *
 * @param {{
 *   lancedbModule: any,  // the @lancedb/lancedb module
 *   dbPath: string,
 *   tableName: string,
 *   embeddingFn: (text: string) => Promise<number[]>,
 * }} opts
 * @returns {(query: string, topK: number) => Promise<Array<{id: string, score: number}>>}
 */
function makeLanceDBSearchFn(opts) {
  const { lancedbModule, dbPath, tableName, embeddingFn } = opts;
  return async function lanceDBSearch(query, topK) {
    const db    = await lancedbModule.connect(dbPath);
    const table = await db.openTable(tableName);
    const vec   = await embeddingFn(query);
    const rows  = await table
      .vectorSearch(vec)
      .limit(topK)
      .toArray();

    return rows.map(r => ({
      id:    r.id,
      score: r._distance != null ? 1 / (1 + r._distance) : (r.score ?? 0),
    }));
  };
}

// ---------------------------------------------------------------------------
// Exports
// ---------------------------------------------------------------------------

module.exports = {
  // Core primitives (exported for advanced usage + testing)
  tokenise,
  buildBM25Index,
  bm25Score,
  minMaxNorm,

  // Main class
  HybridRetriever,

  // Production LanceDB adapter
  makeLanceDBSearchFn,

  // Constants
  BM25_DEFAULTS,
};
