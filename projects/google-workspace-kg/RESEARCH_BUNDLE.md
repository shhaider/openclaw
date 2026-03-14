# RESEARCH_BUNDLE — Google Workspace KG (Gmail + Drive + Docs)

Date: 2026-03-13 [S: tool:runtime-date]
Project dir: `/home/claw/clawd/projects/google-workspace-kg/` [S: workspace:/home/claw/clawd/projects/google-workspace-kg/]

## 1) Executive summary

We have working, read-capable access (via `gog`) to a Google Workspace/Google Account (`thedoc@mygotodoc.com`) with recent Gmail threads/messages and Drive files including Google Docs (notably “Notes by Gemini” meeting notes) and Google Sheets containing operational data (e.g., “Pharmacy Finder”, “Refund Sheet”, “Summit Pro Tracker”, patient list). [S: tool:exec outputs included in §2]

Recommended approach is an **incremental sync + canonical corpus** that stores:

1) **Raw artifacts** (email headers/body, Drive file metadata, exported text for Docs, tab snapshots for Sheets) and
2) **Derived artifacts** (chunks, embeddings, entity mentions, and graph edges)

…with a **hybrid retrieval layer** (keyword + semantic) and a lightweight **property-graph knowledge layer**.

A practical, durable “mid-tier” stack is:

- **Ingestion**: `gog` for immediate access + a thin Python/Node ingestion wrapper
- **Storage**: Postgres for metadata + graph + full-text + vectors (pgvector), plus filesystem/S3-compatible store for raw exports
- **Search**: Postgres full-text + pgvector; combine rankings with Reciprocal Rank Fusion (RRF) or weighted score fusion [S: https://github.com/pgvector/pgvector]
- **KG**: property-graph tables in Postgres (or Neo4j later if needed); extract edges from email headers deterministically + LLM/NER for semantic relations [S: https://www.llamaindex.ai/blog/introducing-the-property-graph-index-a-powerful-new-way-to-build-knowledge-graphs-with-llms]

This design keeps initial build small, supports incremental sync via Gmail History + Drive Changes, and leaves an upgrade path to a dedicated graph DB or search engine if/when scale requires it. [S: https://developers.google.com/workspace/gmail/api/guides/sync] [S: https://developers.google.com/workspace/drive/api/guides/manage-changes]

---

## 2) Data inventory findings (actual `gog` output)

### 2.1 Auth / account

```text
email                 default
────────────────────  ───────
thedoc@mygotodoc.com  *
```
[S: tool:exec `gog auth list` (2026-03-13)]

### 2.2 Gmail samples

#### Gmail threads (newer_than:30d, max=5)

```json
[
  {
    "id": "19ce8d344a24e98c",
    "subject": "From bottom 10% to top 10% (and she's doing it at scale)",
    "from": "Russ Ruffino <russ@email.russruffino.com>",
    "date": "Fri, 13 Mar 2026 20:11:24 +0000 (UTC)",
    "messages": 1
  },
  {
    "id": "19ce8ced56f625bb",
    "subject": "Your Google Ads account was canceled (Dr. Syed)",
    "from": "Google Ads <ads-account-noreply@google.com>",
    "date": "Fri, 13 Mar 2026 13:06:34 -0700",
    "messages": 1
  },
  {
    "id": "19ce8c930e69fe73",
    "subject": "Pay attention to Syria",
    "from": "Islamic Relief USA <hello@mail.irusa.org>",
    "date": "Fri, 13 Mar 2026 20:00:23 +0000",
    "messages": 1
  },
  {
    "id": "19ce8bb7515b1470",
    "subject": "New: Styles for Video Agent",
    "from": "HeyGen <no_reply@email.heygen.com>",
    "date": "Fri, 13 Mar 2026 19:45:24 +0000",
    "messages": 1
  },
  {
    "id": "19ce8b2ec966983f",
    "subject": "Eckard Energy Completion Report for the Weekend of March 13th, 2026",
    "from": "\"Troy W. Eckard\" <teckard@eckardenterprises.com>",
    "date": "Fri, 13 Mar 2026 19:36:05 -0000",
    "messages": 1
  }
]
```
[S: tool:exec `gog gmail search 'newer_than:30d' --max 5 --json` (2026-03-13)]

#### Gmail messages (newer_than:30d, max=5)

```json
[
  {
    "id": "19ce8d344a24e98c",
    "subject": "From bottom 10% to top 10% (and she's doing it at scale)",
    "from": "Russ Ruffino <russ@email.russruffino.com>",
    "date": "Fri, 13 Mar 2026 20:11:24 +0000 (UTC)",
    "snippet": "How expertise becomes empire Hey Syed, I know a woman named Dr. Becki. She works with kids who have learning differences. When she starts with them, they&#39;re usually in the bottom 10% academically."
  },
  {
    "id": "19ce8ced56f625bb",
    "subject": "Your Google Ads account was canceled (Dr. Syed)",
    "from": "Google Ads <ads-account-noreply@google.com>",
    "date": "Fri, 13 Mar 2026 13:06:34 -0700",
    "snippet": "Your Customer ID: 224-170-6864 Sign in Your Google Ads account was canceled Dear Advertiser, Your Google Ads account, Dr. Syed (224-170-6864), was canceled on 03/13/26. Ads stop showing within 24"
  },
  {
    "id": "19ce8c9c94886010",
    "subject": "Notification: New Message from Patient",
    "from": "Push Health <notification@app.pushhealth.com>",
    "date": "Fri, 13 Mar 2026 20:01:03 +0000",
    "snippet": "A patient sent you a message. Click the button below to log in and view the message. Log In Messaging on your mobile device is better with our app. Download here: iPhone Android Thank you, The Push"
  },
  {
    "id": "19ce8c930e69fe73",
    "subject": "Pay attention to Syria",
    "from": "Islamic Relief USA <hello@mail.irusa.org>",
    "date": "Fri, 13 Mar 2026 20:00:23 +0000",
    "snippet": "This Ramadan Jummah, remember them in your dua&#39;a and donations ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏ ͏"
  },
  {
    "id": "19ce8bb7515b1470",
    "subject": "New: Styles for Video Agent",
    "from": "HeyGen <no_reply@email.heygen.com>",
    "date": "Fri, 13 Mar 2026 19:45:24 +0000",
    "snippet": "Define the full visual identity of your video before you generate. Now live in Video Agent.                 New in Video Agent Introducing Styles. Hi Syed, We just launched something"
  }
]
```
[S: tool:exec `gog gmail messages search 'newer_than:30d' --max 5 --json` (2026-03-13)]

### 2.3 Drive samples

#### Drive list recent (max=5)

```json
[
  {
    "id": "1Sub-uSQZoXMrsb-8zA3d2QkWFzf5iSMA",
    "name": "uni05_53-wf.svg",
    "type": "svg+xml",
    "modified": "1/14/2099",
    "size": "4.4K"
  },
  {
    "id": "1fX4ogH8ojmwMqkZqOgbU0FzsRS26BIDt",
    "name": "uni05_53-wf.svg",
    "type": "svg+xml",
    "modified": "1/14/2099",
    "size": "4.4K"
  },
  {
    "id": "1yf4qVfLDaFzZVOYanWIQj1eHr27XmWUL",
    "name": "uni05_53-wf.eot",
    "type": "octet-stream",
    "modified": "1/14/2099",
    "size": "1.6K"
  },
  {
    "id": "1fSqfQIvm_WPQTuLh_ziCL2vKpU0JYsA5",
    "name": "uni05_53-wf.woff",
    "type": "octet-stream",
    "modified": "1/14/2099",
    "size": "1.8K"
  },
  {
    "id": "1fSogQoliAyDjo0Squrf-S6CrZ4ujg6RW",
    "name": "uni05_53-wf.eot",
    "type": "octet-stream",
    "modified": "1/14/2099",
    "size": "1.6K"
  }
]
```
[S: tool:exec `gog drive list --max 5 --json` (2026-03-13)]

#### Drive search Google Docs (max=5)

```json
[
  {
    "id": "1D1D__Uln9JzXhtdmTqNeFBIGIxNrFVIVbZT9yUfQLTE",
    "name": "e-Pharmacy Dosing",
    "type": "doc",
    "modified": "3/13/2026",
    "size": "19.2K"
  },
  {
    "id": "1ko7DOPtJiFuN2R56cVQVwWocamdRY_p8q4uzabD_ks4",
    "name": "Meeting started 2026/03/11 16:17 GMT+03:00 - Notes by Gemini",
    "type": "doc",
    "modified": "3/11/2026",
    "size": "22.1K"
  },
  {
    "id": "1mHUxzByfho-M9H7S5RHtMZr9cD6n1gZo0s6FZO6VbfU",
    "name": "Dr Haider weekly meetings - 2026/03/10 11:26 PKT - Notes by Gemini",
    "type": "doc",
    "modified": "3/10/2026",
    "size": "9.2K"
  },
  {
    "id": "1qvrF_ChcUurOX3tqq74W2cYFX03yKZyKWbF9cYPNiwU",
    "name": "Untitled document",
    "type": "doc",
    "modified": "3/9/2026",
    "size": "1.0K"
  },
  {
    "id": "1fgtaaQ8VzSKeB46P8lM_m8YH52uDDVZMD4O2X0J9ZV0",
    "name": "The Meaning of Medicine",
    "type": "doc",
    "modified": "3/8/2026",
    "size": "17.9K"
  }
]
```
[S: tool:exec `gog drive search "mimeType='application/vnd.google-apps.document'" --max 5 --json` (2026-03-13)]

#### Drive search Google Sheets (max=5)

```json
[
  {
    "id": "1oiihrVTBdIcEU5qeemp8loiC9jE-B7ClF57rqCd83k8",
    "name": "Pharmacy Finder",
    "type": "sheet",
    "modified": "3/12/2026",
    "size": "540.5K"
  },
  {
    "id": "1xwHLAJDCP9glnODU3Z5_hDiVUGcfUYUUVVDd0KbLt0A",
    "name": "Refund Sheet",
    "type": "sheet",
    "modified": "3/12/2026",
    "size": "39.9K"
  },
  {
    "id": "1Fy-_wwVNGcYJgcK7s_-KSJSLCqXsoKh3vuHfWl4nzkQ",
    "name": "Summit Pro Tracker",
    "type": "sheet",
    "modified": "3/12/2026",
    "size": "122.4K"
  },
  {
    "id": "1teT_ruP7waeJeuR4515JMHVOLQqMSYfRJVOQHtxG7Hk",
    "name": "Dr Shabaz List of Patients",
    "type": "sheet",
    "modified": "3/3/2026",
    "size": "69.0K"
  },
  {
    "id": "1utHZSY8LXvpvpaA1XsBhVTIxKcpejr7jxLGLIF9PixI",
    "name": "mygotostack Blog Resource Document",
    "type": "sheet",
    "modified": "1/26/2026",
    "size": "10.5K"
  }
]
```
[S: tool:exec `gog drive search "mimeType='application/vnd.google-apps.spreadsheet'" --max 5 --json` (2026-03-13)]

### 2.4 Observations that affect design

- There is **operational + possibly sensitive** content (e.g., a patient list spreadsheet). This increases the need for strict access control, redaction workflows, and “no external sending” defaults. [S: tool:exec Drive Sheets sample]
- Drive corpus includes “Notes by Gemini” meeting docs; these are high-value for KG edges (attendees, decisions, action items) if extracted carefully. [S: tool:exec Drive Docs sample]
- Drive `search` uses Drive API query syntax (e.g., MIME type filters). [S: https://developers.google.com/workspace/drive/api/guides/search-files]

---

## 3) Best-practice research: ingestion + incremental sync

### 3.1 Gmail incremental sync

Google’s guidance for synchronizing clients uses Gmail History (store a `historyId`, then call `users.history.list` for incremental changes). [S: https://developers.google.com/workspace/gmail/api/guides/sync] [S: https://developers.google.com/workspace/gmail/api/reference/rest/v1/users.history/list]

**Recommended practice**:
- Initial backfill: query by time windows (`newer_than`, `after/before`) and fetch full message payloads.
- Store the mailbox `historyId` for resuming incremental sync.
- Incremental updates: poll or push (watch) and apply deltas.

### 3.2 Drive incremental sync

Drive supports change tracking with a `startPageToken` and `changes.list`, designed for retrieving future changes efficiently. [S: https://developers.google.com/workspace/drive/api/reference/rest/v3/changes/getStartPageToken] [S: https://developers.google.com/workspace/drive/api/reference/rest/v3/changes/list] [S: https://developers.google.com/workspace/drive/api/guides/manage-changes]

**Recommended practice**:
- Initial crawl: list/search through files (scoped to My Drive + Shared Drives if relevant).
- Store `startPageToken` at the end of initial crawl.
- Incremental: call `changes.list` from the saved token, upsert/delete local records.

### 3.3 Docs export vs Docs API

Two standard approaches to obtain Google Docs content:

1) **Drive export**: `files.export` exports a Workspace doc to a chosen MIME type, returning bytes. It’s subject to an exported content limit (documented limit is 10MB). [S: https://developers.google.com/workspace/drive/api/reference/rest/v3/files/export]
2) **Docs API**: `documents.get` returns the full document structure; you can extract text by walking structural elements. [S: https://developers.google.com/workspace/docs/api/reference/rest/v1/documents/get] [S: https://developers.google.com/workspace/docs/api/samples/extract-text]

For KG + RAG, **Drive export to `text/plain`** is the fastest path initially; later upgrade to Docs API if you need layout fidelity (tables/headings/comments). [S: https://developers.google.com/workspace/drive/api/reference/rest/v3/files/export]

---

## 4) Architecture options (3 tiers)

### Option A — Lightweight (fastest MVP)

**When:** single user, <100k docs/emails, quick prototype.

- Ingestion: `gog` + scripts
- Storage: local disk (JSON/MD) + SQLite for metadata
- Vectors: LanceDB or Chroma locally
- KG: simple edges table (SQLite) + on-demand entity extraction

Pros: minimal infra; fast start.
Cons: hard to scale, weaker access controls, fewer concurrency guarantees.

Hybrid search in LanceDB is supported by combining semantic and full-text results with reranking. [S: https://docs.lancedb.com/search/hybrid-search]

### Option B — Mid-tier (recommended default)

**When:** company corpus, need durability, incremental sync, multi-user later.

- Storage/search: Postgres
  - `tsvector` for lexical retrieval
  - `pgvector` for semantic retrieval [S: https://github.com/pgvector/pgvector]
  - RRF/weighted fusion to combine results [S: https://github.com/pgvector/pgvector]
- Raw exports: filesystem or S3-compatible bucket
- Orchestration: cron + idempotent jobs, or a lightweight queue
- KG: property-graph tables in Postgres; optional Neo4j later

Pros: one database, strong consistency, easy backups.
Cons: some tuning needed at scale; careful indexing required.

### Option C — Full stack (scale + enterprise)

**When:** very large Drive + Gmail, many users, audit/compliance requirements.

- Orchestration: Airflow/Dagster
- Raw lake: object storage + parquet/iceberg
- Search: OpenSearch/Elasticsearch (BM25) + vector index
- KG: Neo4j with GraphRAG package + full-text + vector search [S: https://github.com/neo4j/neo4j-graphrag-python]
- Observability: metrics + tracing

Pros: best performance and scale.
Cons: most engineering + ops overhead.

---

## 5) Recommended stack + rationale

Recommend **Option B (Mid-tier)** initially:

- **Postgres + pgvector** provides a unified store for documents, chunks, embeddings, and a first-class graph representation (nodes/edges as tables). [S: https://github.com/pgvector/pgvector]
- Can implement **hybrid retrieval** in one place (lexical + vector) and combine results with RRF or a reranker. [S: https://github.com/pgvector/pgvector]
- Incremental sync is designed around Gmail History and Drive Changes, reducing daily ingest cost by processing only deltas. [S: https://developers.google.com/workspace/gmail/api/guides/sync] [S: https://developers.google.com/workspace/drive/api/guides/manage-changes]
- Keep **upgrade path**:
  - If you want “graph-native” features, move edges to Neo4j later while keeping Postgres as system of record. [~model]

---

## 6) Ingestion schema design (metadata + content fields)

Goal: normalize every item into a canonical “document” with typed source metadata.

### 6.1 Canonical tables (logical)

#### `source_account`
- `account_id` (pk)
- `email` (unique)
- `provider` (gmail/drive)
- `created_at`

#### `document`
- `doc_id` (pk, UUID)
- `source` enum: `gmail_message | gmail_thread | drive_file | google_doc | google_sheet | meet_transcript | web_asset`
- `source_id` (e.g., Gmail message id, Drive file id)
- `source_account_id`
- `title` / `subject`
- `created_time` / `modified_time`
- `author` (string) + `author_email`
- `participants` (jsonb: to/cc/bcc/attendees)
- `mime_type` / `file_type`
- `labels` (gmail labels) / `parents` (drive folder ids)
- `url` (Drive webViewLink if available) [~model]
- `raw_text` (optional; often store in object store)
- `content_hash` (sha256 of normalized text)
- `acl` (jsonb: visibility rules, domain/user allowlist)
- `sensitivity` enum: `public | internal | confidential | regulated`

#### `document_blob`
- `doc_id`
- `blob_kind`: `raw_email_rfc822 | doc_export_txt | sheet_snapshot_csv | attachment`
- `storage_uri`
- `bytes`
- `content_type`
- `created_at`

#### `chunk`
- `chunk_id` (pk)
- `doc_id` (fk)
- `chunk_index`
- `text`
- `char_start` / `char_end`
- `token_count` (approx)
- `heading_path` (for Docs) [~model]

#### `embedding`
- `chunk_id`
- `model`
- `vector` (pgvector)
- `created_at`

#### `entity_mention`
- `mention_id`
- `doc_id` / `chunk_id`
- `entity_text`
- `entity_type` (Person/Company/Topic/Project/etc.)
- `offsets`
- `confidence`

### 6.2 Gmail extraction specifics

- Prefer message-level ingestion (`gog gmail messages search`) for factual provenance.
- Parse headers into explicit fields:
  - From/To/CC
  - Date
  - Message-Id / In-Reply-To / References (threading)
- Store thread id as a relationship to allow conversation-level summaries.

### 6.3 Drive extraction specifics

- Maintain a **Drive file metadata** record (id, name, mimeType, modifiedTime, parents, owners).
- For Google Docs, export to text (fast MVP) using Drive `files.export`. [S: https://developers.google.com/workspace/drive/api/reference/rest/v3/files/export]
- For Sheets, capture:
  - spreadsheet metadata (tabs) [~model]
  - snapshots of selected ranges/tabs as CSV/JSON (avoid full-sheet for huge sheets)

---

## 7) KG layer design

### 7.1 Core entity types

- `Person` (name, emails, org)
- `Company` (name, domains)
- `Topic` (canonical label, synonyms)
- `Project` (name, status, owners)

(Extend later: `Meeting`, `Task`, `Asset`, `Policy`, `Customer`, `Vendor`.) [~model]

### 7.2 Relationship types (examples)

Deterministic (high precision):
- `Person` **SENT** `EmailMessage`
- `EmailMessage` **TO/CC** `Person`
- `DriveFile` **OWNED_BY** `Person`
- `DriveFile` **IN_FOLDER** `DriveFolder`

Extracted (LLM/NER-assisted):
- `Person` **WORKS_FOR** `Company`
- `Project` **HAS_TOPIC** `Topic`
- `Document` **MENTIONS** `Person|Company|Topic|Project`
- `Project` **HAS_DECISION** `Decision` (from meeting notes) [~model]

### 7.3 Extraction strategy

Use a tiered strategy to control cost and error:

1) **Rule-based + headers first** (email/Drive metadata)
2) **NER + pattern extraction** for people/orgs/URLs
3) **LLM triplet extraction** only on high-value docs (meeting notes, strategy docs)

LlamaIndex’s “property graph index” is an example framework for extracting a property graph from unstructured documents and querying it. [S: https://www.llamaindex.ai/blog/introducing-the-property-graph-index-a-powerful-new-way-to-build-knowledge-graphs-with-llms] [S: https://docs.llamaindex.ai/en/stable/examples/property_graph/property_graph_basic/]

Neo4j positions GraphRAG as a RAG approach that uses a knowledge graph for retrieval and reasoning; this becomes useful once graph depth and traversal queries matter. [S: https://neo4j.com/blog/genai/what-is-graphrag/]

---

## 8) Hybrid search + vector indexing options

### 8.1 Postgres (pgvector) hybrid

- Lexical: Postgres full-text (tsvector)
- Semantic: pgvector similarity
- Fusion: RRF or weighted score fusion; pgvector docs explicitly mention combining with full-text using RRF/cross-encoder reranking. [S: https://github.com/pgvector/pgvector]

### 8.2 LanceDB hybrid

LanceDB documents a hybrid search approach combining semantic and full-text search with reranking. [S: https://docs.lancedb.com/search/hybrid-search]

### 8.3 Chroma metadata + full-text filtering

Chroma supports metadata filtering and a “where_document” full-text filter in queries. [S: https://docs.trychroma.com/docs/querying-collections/metadata-filtering]

Recommendation: use Postgres for the first implementation (Option B). Evaluate LanceDB if you want a very fast local dev loop or if Postgres performance becomes an issue. [~model]

---

## 9) Cost model (incremental sync + enrichment)

Because model/API pricing varies, treat this as a **parametric cost model**.

### 9.1 Work units

Let:
- `E` = number of emails ingested per day (delta)
- `F` = number of Drive files changed per day (delta)
- `T_doc` = average tokens per doc (or per chunked text)
- `C_embed` = cost per 1K tokens for embeddings [~model]
- `C_llm` = cost per 1K tokens for extraction/summarization [~model]

Then daily variable cost is roughly:

- **Embedding cost**: `sum(tokens_chunked) / 1000 * C_embed`
- **LLM extraction cost (optional)**: `sum(tokens_processed_by_llm) / 1000 * C_llm`

### 9.2 How incremental sync reduces cost

- Gmail: use History API deltas instead of re-listing full mailbox. [S: https://developers.google.com/workspace/gmail/api/guides/sync]
- Drive: use Changes API deltas instead of re-crawling all files. [S: https://developers.google.com/workspace/drive/api/guides/manage-changes]

### 9.3 Storage

- Raw exports: text is cheap; attachments and binaries dominate.
- Postgres: metadata rows + chunk text + vector storage.

Key lever: **chunking strategy** (bigger chunks = fewer vectors; smaller chunks = better recall but more cost). [~model]

---

## 10) Implementation phases (with rough estimates)

Assuming one engineer familiar with the stack.

### Phase 0 — Inventory + access hardening (0.5–1 day)
- Confirm account(s), scopes, and keyring setup.
- Capture sample outputs and decide initial source scope (last N months vs all-time).

### Phase 1 — Canonical corpus + raw export (1–3 days)
- Implement Gmail message ingestion + RFC822/raw text storage.
- Implement Drive file metadata ingestion.
- Implement Docs export to text and store artifacts.

### Phase 2 — Incremental sync loop (1–3 days)
- Gmail: store `historyId` and apply deltas. [S: https://developers.google.com/workspace/gmail/api/guides/sync]
- Drive: store `startPageToken` and apply changes. [S: https://developers.google.com/workspace/drive/api/guides/manage-changes]

### Phase 3 — Chunking + embeddings + hybrid retrieval (2–5 days)
- Chunk docs and emails with stable chunk IDs.
- Embed chunks; implement hybrid retrieval + fusion.

### Phase 4 — KG extraction + graph queries (3–7 days)
- Deterministic graph edges from headers and Drive ownership.
- Entity extraction + mention indexing.
- Triplet extraction on high-value docs; store edges with provenance.

### Phase 5 — Productization (ongoing)
- UI / API for search + answer + citations.
- Access control and redaction.
- Monitoring + backfills.

---

## 11) Risks + mitigations

1) **Sensitive data (e.g., patient lists)**
   - Mitigation: sensitivity labels, ACL enforcement, redaction at retrieval time, and keep system read-only. [S: tool:exec Drive Sheets sample]

2) **Export limits for Google Docs**
   - Mitigation: handle `files.export` size limits; fall back to Docs API or split processing. [S: https://developers.google.com/workspace/drive/api/reference/rest/v3/files/export]

3) **Rate limits / quotas**
   - Mitigation: incremental sync, batching, exponential backoff, store checkpoints (`historyId`, page tokens). [S: https://developers.google.com/workspace/gmail/api/guides/sync] [S: https://developers.google.com/workspace/drive/api/guides/manage-changes]

4) **Entity/linking errors (hallucinated graph edges)**
   - Mitigation: provenance for every edge (doc_id + offsets + extraction method), confidence thresholds, human review for critical edges. [~model]

5) **Staleness / drift**
   - Mitigation: schedule sync intervals (e.g., 15–60 min), maintain last_successful_sync timestamps, alert on failures. [~model]

---

## 12) Sources

Google Workspace / APIs:
- Gmail Sync Guide: https://developers.google.com/workspace/gmail/api/guides/sync [S]
- Gmail `users.history.list`: https://developers.google.com/workspace/gmail/api/reference/rest/v1/users.history/list [S]
- Drive search files guide (query syntax): https://developers.google.com/workspace/drive/api/guides/search-files [S]
- Drive manage changes guide: https://developers.google.com/workspace/drive/api/guides/manage-changes [S]
- Drive `changes.getStartPageToken`: https://developers.google.com/workspace/drive/api/reference/rest/v3/changes/getStartPageToken [S]
- Drive `changes.list`: https://developers.google.com/workspace/drive/api/reference/rest/v3/changes/list [S]
- Drive `files.export`: https://developers.google.com/workspace/drive/api/reference/rest/v3/files/export [S]
- Docs `documents.get`: https://developers.google.com/workspace/docs/api/reference/rest/v1/documents/get [S]
- Docs API sample (extract text): https://developers.google.com/workspace/docs/api/samples/extract-text [S]

Hybrid retrieval / vector stores:
- pgvector README (hybrid + RRF mention): https://github.com/pgvector/pgvector [S]
- LanceDB hybrid search docs: https://docs.lancedb.com/search/hybrid-search [S]
- Chroma metadata filtering docs: https://docs.trychroma.com/docs/querying-collections/metadata-filtering [S]

Knowledge graph / GraphRAG:
- LlamaIndex Property Graph Index: https://www.llamaindex.ai/blog/introducing-the-property-graph-index-a-powerful-new-way-to-build-knowledge-graphs-with-llms [S]
- LlamaIndex property graph basic example: https://docs.llamaindex.ai/en/stable/examples/property_graph/property_graph_basic/ [S]
- Neo4j GraphRAG explainer: https://neo4j.com/blog/genai/what-is-graphrag/ [S]
- Neo4j GraphRAG Python package: https://github.com/neo4j/neo4j-graphrag-python [S]
