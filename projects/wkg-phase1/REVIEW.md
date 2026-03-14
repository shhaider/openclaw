# REVIEW: WKG Phase 1 — Core Data Layer

## Deliverables Check
- [x] `lib/init_db.js` — schema init + WAL + FK
- [x] `lib/positions.js` — full CRUD + FTS search
- [x] `lib/authorities.js` — full CRUD + findByDomain
- [x] `lib/arguments.js` — full CRUD + FTS search + position linkage
- [x] `lib/evidence.js` — full CRUD + FTS search + argument linkage
- [x] `lib/edges.js` — full CRUD + bidirectional query + type validation
- [x] `lib/query.js` — topicQuery + hot layer generation + hot layer CRUD
- [x] `lib/index.js` — barrel export
- [x] `config/schema.sql` — 9 tables, FTS5, 9 indexes
- [x] `tests/test_wkg_core.js` — 34 tests, all passing
- [x] `data/worldview.db` — initialized empty database

## Quality Assessment
- **Syntax:** All 8 JS files pass `node -c`
- **Tests:** 34/34 pass (WKG), 103/103 pass (existing project)
- **Idempotency:** All upserts use ON CONFLICT DO UPDATE
- **FTS5:** Working with UNINDEXED metadata columns, safe query construction
- **Hot layer:** Token budget verified (<500 tokens for typical output)

## Risk Assessment: LOW
- No production code modified (greenfield module)
- Database is disposable (can drop and recreate)
- No integration points wired yet (Phase 2 work)

## Known Limitations
- Twitter signals table exists but no ingestion pipeline yet (Phase 3+)
- Evolution log table exists but no automatic tracking yet
- Hot layer auto-generation is simplistic (just top-confidence positions)
- No LLM-powered hot layer regeneration yet (requires Phase 2 integration)

## Rollback
- Delete `worldview_kg/data/worldview.db`
- Delete all `worldview_kg/lib/*.js` files
- No other modules depend on WKG
