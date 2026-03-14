/**
 * memory_hybrid_retrieval.test.js
 * Tests for scripts/memory/hybrid_retrieval.js
 *
 * Uses node:test (Node 18+). No live LanceDB — vector search is mocked.
 * Run: node --test tests/memory_hybrid_retrieval.test.js
 */

'use strict';

const { test, describe } = require('node:test');
const assert = require('node:assert/strict');

const {
  tokenise,
  buildBM25Index,
  bm25Score,
  minMaxNorm,
  HybridRetriever,
  BM25_DEFAULTS,
} = require('../scripts/memory/hybrid_retrieval');

// ---------------------------------------------------------------------------
// Fixtures
// ---------------------------------------------------------------------------

const DOCS = [
  { id: 'doc1', text: 'The cat sat on the mat' },
  { id: 'doc2', text: 'Dogs are loyal and friendly animals' },
  { id: 'doc3', text: 'The cat chased the mouse across the room' },
  { id: 'doc4', text: 'Quantum computing uses qubits for computation' },
  { id: 'doc5', text: 'Machine learning models require large datasets' },
];

/** Mock vector search: returns fixed results for any query */
function mockVectorSearch(results) {
  return async (_query, _topK) => results;
}

// ---------------------------------------------------------------------------
// tokenise
// ---------------------------------------------------------------------------

describe('tokenise', () => {
  test('lowercases all tokens', () => {
    const tokens = tokenise('Hello World');
    assert.deepEqual(tokens, ['hello', 'world']);
  });

  test('strips punctuation', () => {
    const tokens = tokenise('cats, dogs! and... more.');
    assert.ok(tokens.every(t => /^\w+$/.test(t)));
  });

  test('handles empty string', () => {
    assert.deepEqual(tokenise(''), []);
  });

  test('handles null / undefined gracefully', () => {
    assert.deepEqual(tokenise(null), []);
    assert.deepEqual(tokenise(undefined), []);
  });

  test('splits on multiple spaces', () => {
    const tokens = tokenise('hello   world');
    assert.deepEqual(tokens, ['hello', 'world']);
  });

  test('returns single-token array for single word', () => {
    assert.deepEqual(tokenise('OpenClaw'), ['openclaw']);
  });
});

// ---------------------------------------------------------------------------
// buildBM25Index
// ---------------------------------------------------------------------------

describe('buildBM25Index', () => {
  test('builds index for non-empty docs', () => {
    const idx = buildBM25Index(DOCS);
    assert.equal(idx.docs.length, DOCS.length);
    assert.ok(idx.idf instanceof Map);
    assert.ok(idx.tf.length === DOCS.length);
    assert.ok(typeof idx.avgdl === 'number');
  });

  test('uses default k1 and b when not provided', () => {
    const idx = buildBM25Index(DOCS);
    assert.equal(idx.k1, BM25_DEFAULTS.k1);
    assert.equal(idx.b,  BM25_DEFAULTS.b);
  });

  test('accepts custom k1 and b', () => {
    const idx = buildBM25Index(DOCS, { k1: 2.0, b: 0.5 });
    assert.equal(idx.k1, 2.0);
    assert.equal(idx.b,  0.5);
  });

  test('handles empty docs array gracefully', () => {
    const idx = buildBM25Index([]);
    assert.equal(idx.docs.length, 0);
    assert.equal(idx.avgdl, 0);
  });

  test('IDF is non-negative for all terms', () => {
    const idx = buildBM25Index(DOCS);
    for (const val of idx.idf.values()) {
      assert.ok(val >= 0, `IDF should be non-negative, got ${val}`);
    }
  });

  test('avgdl is positive for non-empty docs', () => {
    const idx = buildBM25Index(DOCS);
    assert.ok(idx.avgdl > 0);
  });

  test('docs with no text field do not throw', () => {
    const docs = [{ id: 'x', text: '' }, { id: 'y', text: 'hello' }];
    assert.doesNotThrow(() => buildBM25Index(docs));
  });
});

// ---------------------------------------------------------------------------
// bm25Score
// ---------------------------------------------------------------------------

describe('bm25Score', () => {
  test('returns one entry per document', () => {
    const idx    = buildBM25Index(DOCS);
    const scores = bm25Score(idx, 'cat');
    assert.equal(scores.length, DOCS.length);
  });

  test('docs containing the query term score higher', () => {
    const idx    = buildBM25Index(DOCS);
    const scores = bm25Score(idx, 'cat');
    const catScores  = [scores[0].score, scores[2].score]; // doc1, doc3 mention "cat"
    const otherScore = scores[1].score; // doc2 — dogs
    assert.ok(catScores.every(s => s > otherScore),
      'cat docs should outscore non-cat doc');
  });

  test('unique term in one doc gives that doc highest score', () => {
    const idx    = buildBM25Index(DOCS);
    const scores = bm25Score(idx, 'qubits');
    const sorted = [...scores].sort((a, b) => b.score - a.score);
    assert.equal(sorted[0].docIndex, 3); // doc4 is index 3
  });

  test('returns all zeros for empty query', () => {
    const idx    = buildBM25Index(DOCS);
    const scores = bm25Score(idx, '');
    assert.ok(scores.every(s => s.score === 0));
  });

  test('returns all zeros for empty docs', () => {
    const idx    = buildBM25Index([]);
    const scores = bm25Score(idx, 'hello');
    assert.deepEqual(scores, []);
  });

  test('score is non-negative for all docs', () => {
    const idx    = buildBM25Index(DOCS);
    const scores = bm25Score(idx, 'cat machine dataset');
    assert.ok(scores.every(s => s.score >= 0));
  });

  test('docIndex values cover 0..N-1', () => {
    const idx    = buildBM25Index(DOCS);
    const scores = bm25Score(idx, 'cat');
    const indices = scores.map(s => s.docIndex).sort((a, b) => a - b);
    assert.deepEqual(indices, [0, 1, 2, 3, 4]);
  });
});

// ---------------------------------------------------------------------------
// minMaxNorm
// ---------------------------------------------------------------------------

describe('minMaxNorm', () => {
  test('normalises to [0,1] range', () => {
    const items = [
      { id: 'a', score: 10 },
      { id: 'b', score: 20 },
      { id: 'c', score: 30 },
    ];
    const norm = minMaxNorm(items);
    assert.equal(norm.find(x => x.id === 'a').score, 0);
    assert.equal(norm.find(x => x.id === 'c').score, 1);
    assert.ok(norm.find(x => x.id === 'b').score > 0);
    assert.ok(norm.find(x => x.id === 'b').score < 1);
  });

  test('all zeros when all scores are equal', () => {
    const items = [{ id: 'a', score: 5 }, { id: 'b', score: 5 }];
    const norm = minMaxNorm(items);
    assert.ok(norm.every(x => x.score === 0));
  });

  test('handles empty array', () => {
    assert.deepEqual(minMaxNorm([]), []);
  });

  test('single item normalises to 0 (min=max)', () => {
    const norm = minMaxNorm([{ id: 'x', score: 42 }]);
    assert.equal(norm[0].score, 0);
  });

  test('preserves id field', () => {
    const items = [{ id: 'foo', score: 1 }, { id: 'bar', score: 2 }];
    const norm = minMaxNorm(items);
    assert.ok(norm.some(x => x.id === 'foo'));
    assert.ok(norm.some(x => x.id === 'bar'));
  });
});

// ---------------------------------------------------------------------------
// HybridRetriever — constructor
// ---------------------------------------------------------------------------

describe('HybridRetriever constructor', () => {
  test('constructs with defaults', () => {
    const hr = new HybridRetriever(DOCS);
    assert.equal(hr.alpha, 0.5);
    assert.equal(hr.topK, 10);
  });

  test('accepts custom alpha and topK', () => {
    const hr = new HybridRetriever(DOCS, { alpha: 0.3, topK: 5 });
    assert.equal(hr.alpha, 0.3);
    assert.equal(hr.topK, 5);
  });

  test('throws on alpha out of range', () => {
    assert.throws(() => new HybridRetriever(DOCS, { alpha: 1.5 }), RangeError);
    assert.throws(() => new HybridRetriever(DOCS, { alpha: -0.1 }), RangeError);
  });

  test('throws on non-positive topK', () => {
    assert.throws(() => new HybridRetriever(DOCS, { topK: 0 }), RangeError);
    assert.throws(() => new HybridRetriever(DOCS, { topK: -1 }), RangeError);
  });

  test('exposes docs and index', () => {
    const hr = new HybridRetriever(DOCS);
    assert.equal(hr.docs.length, DOCS.length);
    assert.ok(hr.index.idf instanceof Map);
  });
});

// ---------------------------------------------------------------------------
// HybridRetriever — updateDocs
// ---------------------------------------------------------------------------

describe('HybridRetriever.updateDocs', () => {
  test('replaces docs and rebuilds index', () => {
    const hr  = new HybridRetriever(DOCS);
    const newDocs = [{ id: 'n1', text: 'brand new document' }];
    hr.updateDocs(newDocs);
    assert.equal(hr.docs.length, 1);
    assert.ok(hr.index.idf.has('brand'));
  });
});

// ---------------------------------------------------------------------------
// HybridRetriever — query (with mocked vector search)
// ---------------------------------------------------------------------------

describe('HybridRetriever.query', () => {
  test('returns up to topK results', async () => {
    const hr  = new HybridRetriever(DOCS, { topK: 3 });
    const vecMock = mockVectorSearch([
      { id: 'doc1', score: 0.9 },
      { id: 'doc3', score: 0.7 },
      { id: 'doc2', score: 0.3 },
    ]);
    const results = await hr.query('cat mat', vecMock);
    assert.ok(results.length <= 3);
  });

  test('results contain required fields', async () => {
    const hr  = new HybridRetriever(DOCS, { topK: 5 });
    const vecMock = mockVectorSearch([{ id: 'doc1', score: 0.8 }]);
    const results = await hr.query('cat', vecMock);
    assert.ok(results.length > 0);
    const first = results[0];
    assert.ok('id'            in first);
    assert.ok('text'          in first);
    assert.ok('hybridScore'   in first);
    assert.ok('bm25Score'     in first);
    assert.ok('semanticScore' in first);
    assert.ok('doc'           in first);
  });

  test('results are sorted descending by hybridScore', async () => {
    const hr  = new HybridRetriever(DOCS, { topK: 10 });
    const vecMock = mockVectorSearch([
      { id: 'doc1', score: 0.9 },
      { id: 'doc2', score: 0.5 },
    ]);
    const results = await hr.query('cat loyal', vecMock);
    for (let i = 1; i < results.length; i++) {
      assert.ok(results[i - 1].hybridScore >= results[i].hybridScore,
        'results must be sorted descending');
    }
  });

  test('hybridScores are in [0,1]', async () => {
    const hr  = new HybridRetriever(DOCS, { topK: 10 });
    const vecMock = mockVectorSearch([
      { id: 'doc1', score: 0.9 },
      { id: 'doc3', score: 0.6 },
    ]);
    const results = await hr.query('cat', vecMock);
    for (const r of results) {
      assert.ok(r.hybridScore >= 0 && r.hybridScore <= 1,
        `hybridScore ${r.hybridScore} out of [0,1]`);
    }
  });

  test('alpha=1 (BM25 only) ignores semantic scores', async () => {
    const hr  = new HybridRetriever(DOCS, { alpha: 1, topK: 5 });
    const vecMock = mockVectorSearch([
      { id: 'doc2', score: 100 }, // should be ignored
    ]);
    const results = await hr.query('cat', vecMock);
    // doc1 and doc3 contain "cat", should rank above doc2
    const topIds = results.slice(0, 2).map(r => r.id);
    assert.ok(topIds.includes('doc1') || topIds.includes('doc3'));
  });

  test('alpha=0 (semantic only) ignores BM25 scores', async () => {
    const hr  = new HybridRetriever(DOCS, { alpha: 0, topK: 3 });
    // doc4 doesn't match query lexically but has highest semantic score
    const vecMock = mockVectorSearch([
      { id: 'doc4', score: 0.99 },
      { id: 'doc5', score: 0.8 },
    ]);
    const results = await hr.query('cat', vecMock);
    assert.equal(results[0].id, 'doc4',
      'alpha=0 should rank by semantic score only');
  });

  test('merges ids from both BM25 and vector legs', async () => {
    const hr  = new HybridRetriever(DOCS, { topK: 10 });
    // Return doc not in BM25 top results via vector
    const vecMock = mockVectorSearch([
      { id: 'doc4', score: 0.95 }, // not lexically relevant to query
    ]);
    const results = await hr.query('cat', vecMock);
    const ids = results.map(r => r.id);
    // doc4 must appear (came from vector), doc1/doc3 from BM25
    assert.ok(ids.includes('doc4'), 'vector-only result must appear in merged output');
  });

  test('throws TypeError for non-string query', async () => {
    const hr  = new HybridRetriever(DOCS);
    await assert.rejects(() => hr.query(null, mockVectorSearch([])), TypeError);
  });

  test('throws TypeError if vectorSearchFn is not a function', async () => {
    const hr  = new HybridRetriever(DOCS);
    await assert.rejects(() => hr.query('cat', 'not-a-fn'), TypeError);
  });

  test('handles empty docs corpus gracefully', async () => {
    const hr  = new HybridRetriever([], { topK: 5 });
    const vecMock = mockVectorSearch([{ id: 'ext1', score: 0.8 }]);
    // Should not throw; vector-only results surfaced
    const results = await hr.query('hello', vecMock);
    assert.ok(Array.isArray(results));
  });

  test('handles vector search returning empty array', async () => {
    const hr  = new HybridRetriever(DOCS, { topK: 5 });
    const vecMock = mockVectorSearch([]);
    const results = await hr.query('cat', vecMock);
    // BM25-only results should still appear
    assert.ok(results.length > 0);
  });

  test('semanticScore=0 for docs not in vector results', async () => {
    const hr  = new HybridRetriever(DOCS, { topK: 10 });
    // Only return doc1 from vector
    const vecMock = mockVectorSearch([{ id: 'doc1', score: 0.9 }]);
    const results = await hr.query('cat', vecMock);
    const doc2result = results.find(r => r.id === 'doc2');
    if (doc2result) {
      assert.equal(doc2result.semanticScore, 0);
    }
  });

  test('bm25Score=0 for ids not in the corpus', async () => {
    const hr  = new HybridRetriever(DOCS, { topK: 10 });
    // Return an id not in DOCS corpus
    const vecMock = mockVectorSearch([{ id: 'ghost-id', score: 0.9 }]);
    const results = await hr.query('cat', vecMock);
    const ghostResult = results.find(r => r.id === 'ghost-id');
    if (ghostResult) {
      assert.equal(ghostResult.bm25Score, 0);
    }
  });

  test('async vectorSearchFn that resolves after delay works', async () => {
    const hr = new HybridRetriever(DOCS, { topK: 3 });
    const slowVec = async () => {
      await new Promise(r => setTimeout(r, 10));
      return [{ id: 'doc1', score: 0.8 }];
    };
    const results = await hr.query('cat', slowVec);
    assert.ok(Array.isArray(results));
  });
});

// ---------------------------------------------------------------------------
// Edge cases / integration-style
// ---------------------------------------------------------------------------

describe('Integration edge cases', () => {
  test('single-doc corpus returns that doc for any query', async () => {
    const docs = [{ id: 'only', text: 'hello world' }];
    const hr   = new HybridRetriever(docs, { topK: 5 });
    const vecMock = mockVectorSearch([{ id: 'only', score: 0.9 }]);
    const results = await hr.query('hello', vecMock);
    assert.equal(results.length, 1);
    assert.equal(results[0].id, 'only');
  });

  test('identical docs with different ids are both returned', async () => {
    const docs = [
      { id: 'a', text: 'the quick brown fox' },
      { id: 'b', text: 'the quick brown fox' },
    ];
    const hr  = new HybridRetriever(docs, { topK: 5 });
    const vecMock = mockVectorSearch([
      { id: 'a', score: 0.9 },
      { id: 'b', score: 0.9 },
    ]);
    const results = await hr.query('quick fox', vecMock);
    assert.equal(results.length, 2);
  });

  test('topK larger than corpus returns all docs', async () => {
    const hr  = new HybridRetriever(DOCS, { topK: 100 });
    const vecMock = mockVectorSearch(
      DOCS.map(d => ({ id: d.id, score: 0.5 }))
    );
    const results = await hr.query('cat dog quantum', vecMock);
    // Should not exceed actual number of unique ids
    assert.ok(results.length <= DOCS.length + 1); // +1 for possible ghost
  });

  test('query with no matching terms still returns vector results', async () => {
    const hr  = new HybridRetriever(DOCS, { topK: 5 });
    const vecMock = mockVectorSearch([{ id: 'doc4', score: 0.95 }]);
    const results = await hr.query('xyzzy frobnicator', vecMock);
    assert.ok(results.some(r => r.id === 'doc4'));
  });

  test('updateDocs then query works correctly', async () => {
    const hr = new HybridRetriever(DOCS, { topK: 5 });
    hr.updateDocs([{ id: 'new1', text: 'fresh content about rockets' }]);
    const vecMock = mockVectorSearch([{ id: 'new1', score: 0.9 }]);
    const results = await hr.query('rockets', vecMock);
    assert.ok(results.some(r => r.id === 'new1'));
  });
});
