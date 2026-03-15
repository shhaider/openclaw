# PLAN — google-workspace-kg

This plan assumes **read-only by default**, with explicit gating for sensitive content.

## 1) Inventory + source-of-truth sync strategy

### 1.1 Drive
**Goal:** authoritative inventory + incremental updates.

**Preferred approach (robust): Drive Changes API** [~model]
- Initial full crawl:
  - Use `files.list` with pagination (pageToken) to enumerate all non-trashed items.
  - Record for each file: `id`, `name`, `mimeType`, `parents[]`, `modifiedTime`, `createdTime`, `size` (if present), `owners`, `lastModifyingUser`, `permissions`, `md5Checksum` (for binaries).
- Incremental sync:
  - Store `startPageToken` from `changes.getStartPageToken`.
  - Poll `changes.list(pageToken=...)` to fetch deltas.
  - Update local store; advance page token checkpoint.

**What we can do with `gog` immediately (bounded):**
- Use `gog drive search` for targeted discovery queries (mimeType- and name-based), but it caps at 1000 results/query, so it’s not a stable full-sync mechanism. [S: workspace:/home/claw/clawd/.sandbox/gwkg_discovery/drive_type_docs_max1000.json]

### 1.2 Gmail
**Goal:** message/thread corpus with incremental updates.

**Preferred approach: Gmail History API (historyId)** [~model]
- Initial backfill:
  - Use `users.messages.list` with pagination; store message IDs.
  - Fetch each message via `users.messages.get(format=full)` and extract headers/body/attachments metadata.
- Incremental:
  - Maintain last `historyId` checkpoint.
  - Poll `users.history.list(startHistoryId=...)` to fetch new/changed messages.

**What `gog` supports today:**
- Thread search (`gog gmail search`) and message search (`gog gmail messages search`) returning bounded samples. [S: workspace:/home/claw/clawd/.sandbox/gwkg_discovery/gmail_messages_newer_than_30d_max50.json]

### 1.3 Docs / Sheets content extraction
- Docs:
  - Export to `txt` (or `html/pdf/docx` as needed) using `gog docs export`. [S: workspace:/home/claw/clawd/.sandbox/gwkg_discovery/sample_doc_epharmacy_dosing.txt]
- Sheets:
  - Capture metadata (`sheets.metadata`) + selectively pull ranges for tabs needed by downstream use-cases (avoid full-sheet dumps when sensitive). [S: workspace:/home/claw/clawd/.sandbox/gwkg_discovery/sample_sheet_pharmacy_finder_metadata.json]

## 2) Proposed ingestion schema (metadata + content + KG)

### 2.1 Storage layers
1) **Raw object store** (immutable-ish)
- Drive binaries + exports (docs txt/html/pdf), email MIME bodies, attachments.
- Path: prefer `/mnt/HC_Volume_104749342/google-workspace-kg/raw/...` [~model]

2) **Normalized metadata store** (SQL: sqlite/postgres)
- Tables keyed by stable IDs (Drive fileId, Gmail messageId/threadId).

3) **Index layer**
- Hybrid search: keyword index + embeddings over selected content.

4) **Knowledge Graph layer**
- Entity/relationship projection from metadata + NLP extraction.

### 2.2 Core entities
- `Account` (one per Google account)
- `DriveItem` (file or folder)
  - subtypes: `Folder`, `Doc`, `Sheet`, `Slide`, `PDF`, `Image`, `Video`, `Audio`, `Archive`
- `GmailThread`
- `GmailMessage`
- `Person` (from email addresses + Drive ownership + mentions)
- `Organization`
- `Project` (inferred from folder structure + doc naming)
- `Interview` / `Transcript` (from folder/name conventions + doc/video associations)

### 2.3 Core relationships
- Drive:
  - `DriveItem CONTAINED_IN Folder` (parents)
  - `DriveItem OWNED_BY Person`
  - `DriveItem MODIFIED_BY Person`
- Gmail:
  - `GmailMessage IN_THREAD GmailThread`
  - `GmailMessage FROM/TO/CC/BCC Person`
  - `GmailMessage REPLY_TO GmailMessage` (when threading headers allow)
  - `GmailMessage HAS_ATTACHMENT DriveItem` (if attachment stored separately)
- Content-derived:
  - `Document MENTIONS Person/Organization/Project`

### 2.4 Minimal required fields (practical)
- DriveItem: `id`, `name`, `mimeType/type`, `modifiedTime`, `createdTime`, `size`, `parents[]`, `webViewLink`, `md5Checksum` (binaries), `owners[]`, `permissions[]`, `trashed`, `version` (if available) [~model]
- GmailMessage: `id`, `threadId`, `internalDate`, `labelIds`, `snippet`, headers (`From/To/Subject/Date/Message-Id`), body parts, attachment metadata, `historyId` [~model]

## 3) Privacy / safety plan (HR + personnel + interviews)

### 3.1 Classification + gating
**Default:** ingest metadata for everything; ingest *content* only when allowed.

Two-tier policy:
- **Tier A (allowed by default):** marketing assets, public-facing docs, SOPs without PII.
- **Tier B (sensitive / restricted):** anything likely to contain HR/personnel/ID docs, payroll, patient lists, contracts, interview transcripts/videos.

Signals to route to Tier B:
- Filename keywords: `HR`, `payroll`, `resume`, `CV`, `ID`, `passport`, `selfie`, `employee`, `patient`.
- Folder keywords: `HR`, `Interview`, `Transcripts`, `Personnel`.
- MIME types: PDFs/images/videos are higher risk for IDs/faces; transcripts can contain personal data.

Evidence these signals exist in this Drive:
- `HR Dashboards.pdf`, resume PDFs, payroll letters, and many interview/transcript artifacts. [S: workspace:/home/claw/clawd/.sandbox/gwkg_discovery/drive_search_name_contains_HR_and_trashed_false_max200.json]

### 3.2 Handling rules
- **No content export** for Tier B items until an explicit allowlist exists.
- If Tier B content must be processed:
  - Export to encrypted-at-rest storage location.
  - Run redaction for emails/transcripts (names, emails, phone numbers) before embedding.
  - Store only *derived* embeddings + minimal snippets in the search index; keep full raw only in restricted store.
- Logs: never log raw content; log only IDs + counts.

### 3.3 Interview workflow artifacts
- Treat transcripts/videos as sensitive by default.
- Maintain mapping: `Interview` entity ↔ associated `DriveItems` (video, transcript doc, guest brief, release form).
- If releases/consent docs exist, link them to the Interview entity and use as a gating flag for downstream reuse. [~model]

## 4) Concrete next steps (execution order)

1. **Full-inventory mechanism decision**
   - Implement Drive Changes + Gmail History based sync (recommended). [~model]
2. **Create a “sensitivity policy” file** in the project (allowlist/denylist patterns + folder IDs).
3. **Build a small local metadata DB** (Drive items + Gmail message headers only).
4. **Pilot content export on a safe subset**
   - Example: a single “Research Archives” folder or a known marketing folder, excluding HR/interviews.
5. **Add incremental sync checkpoints**
   - `drive_startPageToken`, `gmail_historyId`.
6. **Add KG projection**
   - Start with deterministic edges: folder containment, ownership, email participants.
7. **Only then** run entity extraction (mentions, topics) with strict safety gates.

## 5) Verification checklist
- Can we re-run inventory and reproduce counts/IDs deterministically? (Requires paginated API; `gog` caps prevent this.) [S: tool:exec max cap]
- Do we have an enforced denylist/allowlist before embedding/export? (Must be yes.)
- Are raw exports stored off root disk? (Prefer attached volume.) [~model]
