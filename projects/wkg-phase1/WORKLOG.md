# WORKLOG: WKG Phase 1

## 2026-03-12T05:00Z — Schema + Init
- Created `config/schema.sql` (137 lines): 9 tables + FTS5 + 9 indexes
- Created `lib/init_db.js`: schema initialization, WAL mode, foreign keys
- Verified: 13 tables created (8 core + 5 FTS internal)

## 2026-03-12T05:05Z — CRUD Modules
- Created `lib/positions.js`: upsert, get, list, search (FTS5), remove, count
- Created `lib/authorities.js`: upsert, get, list, findByDomain, remove, count
- Created `lib/arguments.js`: upsert, get, listForPosition, search, remove, count
- Created `lib/evidence.js`: upsert, get, listForArgument, search, remove, count
- Created `lib/edges.js`: create, get, listFrom, listTo, listBetween, remove, removeAllFor, count
- All use prepared statements, idempotent upserts, JSON hydration for array fields
- All 6 files pass syntax check

## 2026-03-12T05:10Z — Query API + Hot Layer
- Created `lib/query.js`: topicQuery(), generateHotLayer(), hot layer CRUD
- topicQuery: FTS search + domain matching + argument/evidence expansion + tension detection
- Hot layer: curated items by category (worldview_prior, epistemic_principle, presentation_principle)
- Auto-generation fallback from high-confidence positions when no curated items exist
- Created `lib/index.js`: clean barrel export of all modules

## 2026-03-12T05:15Z — FTS5 Fix
- Initial FTS5 used contentless mode (`content=\'\'`), which broke column retrieval
- Fixed: switched to regular FTS5 with UNINDEXED on entity_id/entity_type
- Fixed search functions: safe query construction (OR-joined quoted words)
- Deleted and recreated DB with corrected schema

## 2026-03-12T05:20Z — Tests
- Created `tests/test_wkg_core.js` (390 lines, 34 tests across 8 suites)
- All 34 WKG tests pass
- All 103 existing project tests still pass
