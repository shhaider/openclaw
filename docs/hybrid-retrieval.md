# Hybrid Retrieval — Design Doc & Tuning Guide

**Module:** `scripts/memory/hybrid_retrieval.js`  
**Status:** Production-ready (v1.0)  
**Tests:** 50 passing (pure JS, no live LanceDB required)

---

## 1. Overview

OpenClaw memory recall uses a two-leg hybrid retrieval strategy:

| Leg | Method | Strength |
|-----|--------|----------|
| **Lexical** | BM25 (Okapi BM25) | Exact keyword match; fast; no embeddings |
| **Semantic** | LanceDB vector search | Concept similarity; handles synonyms, paraphrase |

Both legs produce ranked lists of memory IDs with raw scores. Scores from each leg are independently min-max normalised to `[0,1]`, then blended:

```
hybrid_score = α × bm25_norm + (1 − α) × semantic_norm
```

Results from both legs are merged by document ID, sorted descending by `hybrid_score`, and the top-K are returned.

---

## 2. Architecture

```
Query string
    │
    ├─── BM25 scorer ────────────────────────────────► [docId, raw_bm25]
    │    (in-memory inverted index, pure JS)            │
    │                                                   ▼ min-max norm
    │                                              [docId, bm25_norm ∈ [0,1]]
    │                                                   │
    └─── vectorSearchFn(query, topK×2) ─────────────► [docId, raw_semantic]   (injected)
         (LanceDB via makeLanceDBSearchFn adapter)      │
                                                        ▼ min-max norm
                                                   [docId, semantic_norm ∈ [0,1]]
                                                        │
                                    ┌───────────────────┘
                                    ▼
                              Merge by docId
                              hybrid = α×bm25 + (1−α)×semantic
                                    │
                                    ▼
                              sort ↓ hybrid_score
                                    │
                                    ▼
                              top-K results [{id, text, hybridScore, bm25Score, semanticScore, doc}]
```

### Key design decisions

1. **Dependency-free BM25.** No npm packages. The tokeniser, inverted index, and scorer are ~80 lines of pure JS. This keeps the module fast and always available.

2. **Injected vector search.** `HybridRetriever.query(query, vectorSearchFn)` accepts a function rather than a hard-coded LanceDB dependency. This makes the module fully testable without any live database and lets callers swap backends (LanceDB, pgvector, Chroma, etc.).

3. **Normalise independently.** BM25 scores have no theoretical upper bound; vector similarity scores vary by metric (cosine, dot-product, L2). Normalising each leg independently before blending prevents one leg from dominating simply due to scale.

4. **Fetch 2×K from vector.** The semantic leg fetches `topK × 2` results to improve recall before merging with the BM25 leg (which scores all docs in the corpus). This compensates for vector ANN approximation.

---

## 3. API Reference

### `new HybridRetriever(docs, opts?)`

```js
const { HybridRetriever } = require('./scripts/memory/hybrid_retrieval');

const hr = new HybridRetriever(docs, {
  alpha: 0.5,  // BM25 weight (0=semantic only, 1=BM25 only)
  topK:  10,   // results to return
  k1:    1.5,  // BM25 term-frequency saturation
  b:     0.75, // BM25 length normalisation
});
```

| Option | Default | Description |
|--------|---------|-------------|
| `alpha` | `0.5` | Weight for BM25 leg. `1 − alpha` goes to semantic. |
| `topK`  | `10`  | Number of results to return. |
| `k1`    | `1.5` | BM25 k1 — controls TF saturation. Higher = more weight to repeated terms. |
| `b`     | `0.75`| BM25 b — controls length normalisation. `0` = no length penalty. |

### `hr.query(queryText, vectorSearchFn) → Promise<Result[]>`

```js
const results = await hr.query('my search query', async (query, topK) => {
  // return [{id: string, score: number}, ...]
  return lanceDBTable.vectorSearch(embedding).limit(topK).toArray();
});
```

**Result object:**

```ts
{
  id:            string,   // document id
  text:          string,   // original text
  hybridScore:   number,   // combined score ∈ [0,1]
  bm25Score:     number,   // normalised BM25 score ∈ [0,1]
  semanticScore: number,   // normalised semantic score ∈ [0,1]
  doc:           object,   // full original document
}
```

### `hr.updateDocs(docs)`

Replace the corpus and rebuild the BM25 index. Call this when new memories are stored.

### `makeLanceDBSearchFn(opts)` — Production adapter

```js
const { makeLanceDBSearchFn } = require('./scripts/memory/hybrid_retrieval');

const vectorSearchFn = makeLanceDBSearchFn({
  lancedbModule: require('@lancedb/lancedb'),
  dbPath:        `${homedir()}/.openclaw/memory/lancedb`,
  tableName:     'memories',
  embeddingFn:   async (text) => getOpenAIEmbedding(text), // your embedding fn
});
```

### Primitives (for advanced use)

```js
const { tokenise, buildBM25Index, bm25Score, minMaxNorm } = require('...');
```

---

## 4. Integration Example (with live LanceDB)

```js
const { HybridRetriever, makeLanceDBSearchFn } = require('./scripts/memory/hybrid_retrieval');
const lancedb = require('/path/to/@lancedb/lancedb');
const { homedir } = require('os');

// Load all memories from your store (or a filtered subset)
const docs = await loadMemoriesFromLanceDB(); // [{id, text, ...}]

const hr = new HybridRetriever(docs, { alpha: 0.5, topK: 10 });

const vectorSearchFn = makeLanceDBSearchFn({
  lancedbModule: lancedb,
  dbPath:        `${homedir()}/.openclaw/memory/lancedb`,
  tableName:     'memories',
  embeddingFn:   getOpenAIEmbedding,
});

const results = await hr.query('how do I deploy the gateway?', vectorSearchFn);
console.log(results.map(r => `[${r.hybridScore.toFixed(3)}] ${r.text}`));
```

---

## 5. Tuning Guide

### Alpha (BM25 / semantic balance)

| Alpha | Behaviour | When to use |
|-------|-----------|-------------|
| `1.0` | Pure BM25 (lexical only) | Exact keyword recall; no embeddings available |
| `0.7` | BM25-dominant | Queries with precise technical terms, IDs, names |
| `0.5` | Balanced (default) | General-purpose; good recall + precision |
| `0.3` | Semantic-dominant | Fuzzy, conceptual, or paraphrased queries |
| `0.0` | Pure semantic | Concept search; ignore exact wording |

### BM25 k1 (term frequency saturation)

- **k1 = 1.2–1.5** (default 1.5): Moderate saturation. A term appearing 5× vs 1× gives ~3× score boost.
- **k1 < 1.0**: Nearly binary — a term either appears or not.
- **k1 > 2.0**: Strongly rewards repeated terms; useful for long-form memory text.

### BM25 b (length normalisation)

- **b = 0.75** (default): Documents shorter than average are lightly penalised.
- **b = 0.0**: No length normalisation. Short memories score the same as long ones.
- **b = 1.0**: Full normalisation. Useful when memories vary greatly in length.

### topK

- Default 10 is good for conversational recall.
- For RAG (retrieval-augmented generation), consider `topK: 5` to reduce context window usage.
- For audit/search UIs, `topK: 20–50` with threshold filtering on `hybridScore > 0.3`.

### Score threshold filtering

Apply a minimum hybrid score to filter noise:

```js
const results = (await hr.query(query, vecFn)).filter(r => r.hybridScore > 0.25);
```

---

## 6. Performance Characteristics

| Metric | Notes |
|--------|-------|
| **BM25 build time** | O(N × L) — linear in corpus size × avg doc length. Negligible for <100k docs. |
| **BM25 score time** | O(N × Q) — N docs, Q query terms. ~1–5ms for 10k docs. |
| **Semantic search** | Depends on LanceDB/ANN config. Typically 10–50ms for 100k vectors. |
| **Memory (BM25 index)** | ~500 bytes per document (rough estimate). 10k docs ≈ 5 MB. |
| **Rebuild on update** | `updateDocs()` rebuilds full BM25 index. For write-heavy workloads, batch updates and rebuild periodically. |

---

## 7. Related Components

- `scripts/memory/memory_categories.js` — Categorises memories as episodic/semantic/procedural/entity
- `tests/memory_smoke_runner.mjs` — Live LanceDB store+recall smoke test (requires OpenAI key)
- `docs/memory-categories.md` — Category definitions and classification rules
- `docs/memory-smoke-findings.md` — Smoke test results (recall score = 0.73 on LanceDB alone)

---

## 8. Branch & Commit History

| Commit | Task | Description |
|--------|------|-------------|
| `5eed02a` | oc-memory-smoke | LanceDB vector search verified (recall=0.73) |
| `7491de3` | oc-memory-categories | Episodic/semantic/procedural/entity categorisation |
| *(this PR)* | oc-memory-hybrid | BM25+semantic hybrid retrieval |

---

*Last updated: 2026-03-14 by Team 3 (worldview/voice specialist)*

<!-- v1.0.0 committed 2026-03-14T05:19:04Z -->
