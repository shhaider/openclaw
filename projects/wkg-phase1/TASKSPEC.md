# TASKSPEC: Worldview Knowledge Graph — Phase 1 (Core Data Layer)

## Objective
Build the foundational data layer for the Worldview Knowledge Graph (WKG): SQLite database schema, CRUD operations, FTS topic index, query API, and hot layer generator. This gives the content pipeline a persistent, queryable knowledge graph of positions, authorities, arguments, evidence, and their relationships.

## Complexity: L3
Long-horizon implementation with multiple modules, database design, and verification.

## Deliverables
1. `worldview_kg/lib/init_db.js` — Database schema initialization (tables + FTS + indexes)
2. `worldview_kg/lib/positions.js` — CRUD for position nodes
3. `worldview_kg/lib/authorities.js` — CRUD for authority/voice nodes
4. `worldview_kg/lib/arguments.js` — CRUD for argument nodes
5. `worldview_kg/lib/evidence.js` — CRUD for evidence nodes
6. `worldview_kg/lib/edges.js` — CRUD for relationship edges
7. `worldview_kg/lib/query.js` — Topic-scoped query API + hot layer generator
8. `worldview_kg/config/schema.sql` — Raw SQL schema for reference
9. `worldview_kg/tests/test_wkg_core.js` — Unit tests for all CRUD + query operations
10. `worldview_kg/data/worldview.db` — Initialized empty database

## Constraints
- Use better-sqlite3 (synchronous, already in project deps)
- Database at `worldview_kg/data/worldview.db`
- Hot layer output must fit within ~500 tokens when serialized
- All CRUD functions must be idempotent (upsert semantics)
- FTS5 for topic search across positions, arguments, evidence
- Edge types: SUPPORTS, OPPOSES, QUALIFIES, CITES, VOICES, EXPERIENCE_OF
- Trust levels on authorities: canonical, high, medium-high, medium, contested
- Each position has a stance spectrum: strong_for, lean_for, nuanced, lean_against, strong_against

## Assumptions
- better-sqlite3 is installed (verified in package.json)
- No other modules depend on WKG yet (clean greenfield)
- Schema follows SPEC_worldview_kg_style.md Section 3

## Risk Class: Low
- Two-way door: database can be dropped and rebuilt at any time
- No production data at risk
- Branch-scoped work
