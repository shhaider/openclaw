# PLAN: WKG Phase 1 — Core Data Layer

## Milestones

### M1: Database Schema
- Create `config/schema.sql` with all tables, indexes, FTS5
- Create `lib/init_db.js` that runs schema and returns db handle
- Tables: positions, authorities, arguments, evidence, edges, topics_fts
- Verify: database file created, all tables exist

### M2: CRUD Operations
- `lib/positions.js` — upsert, get, list, search
- `lib/authorities.js` — upsert, get, list, findByDomain
- `lib/arguments.js` — upsert, get, listForPosition
- `lib/evidence.js` — upsert, get, listForArgument
- `lib/edges.js` — create, listFrom, listTo, delete
- All use prepared statements, idempotent upserts
- Verify: round-trip create/read for each entity

### M3: Query API + Hot Layer
- `lib/query.js` — topicQuery(topic) returns structured graph slice
- FTS5 search across positions + arguments + evidence
- Hot layer generator: compress query results into ~500 token summary
- Format: { positions: [...], key_tensions: [...], evidence_quality: {...} }
- Verify: query returns correct subgraph, hot layer fits token budget

### M4: Unit Tests
- `tests/test_wkg_core.js` using node:test
- Test each CRUD module independently
- Test query API with seeded data
- Test hot layer token budget constraint
- Verify: all tests pass

## Tools
- better-sqlite3 for database
- node:test for testing
- node:crypto for UUIDs

## Verification
- `node -c` syntax check on all files
- `node --test tests/test_wkg_core.js` — all pass
- Database file exists and has correct tables
- Hot layer output < 500 tokens (estimated via word count / 0.75)

## Rollback
- Delete `worldview_kg/data/worldview.db` and all lib/*.js files
- No other modules depend on WKG yet
