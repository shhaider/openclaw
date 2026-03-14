# TASKSPEC: openclaw-memory-upgrades

**Created:** 2026-03-13  
**Priority:** P1 — early priority for Team 5  
**Owner:** Team 5 (OpenClaw)

## Objective
Upgrade OpenClaw's memory system from basic file-based memory to world-class hybrid memory with semantic search, vector embeddings, and structured knowledge graph capabilities.

## Current State
- `memory-lancedb` plugin is now ENABLED (basic LanceDB with OpenAI text-embedding-3-small)
- autoCapture and autoRecall are on
- No structured KG layer yet
- No mem0/Redis layer for session-level agent memory

## Deliverables

### Quick Wins (Sprint 1 — can start immediately)
- [ ] Verify LanceDB plugin is indexing correctly (run a smoke test: store + recall a known fact)
- [ ] Implement memory categories: episodic (events), semantic (facts), procedural (how-to), entity (people/projects)
- [ ] Add memory deduplication (LLM-based merge of near-duplicate entries)
- [ ] Expose `/memory search <query>` slash command for manual lookups

### Medium Term (Sprint 2)
- [ ] Integrate mem0 (https://github.com/mem0ai/mem0) as a session-level agent memory layer
  - mem0 supports OpenAI embeddings + vector store backends
  - Provides structured add/search/update/delete memory API
  - Works well with LanceDB as the backend store
- [ ] Redis-backed short-term context cache (last N turns per agent session)
- [ ] Hybrid retrieval: BM25 keyword search + semantic vector search combined scoring

### Long Term (Sprint 3+)  
- [ ] Knowledge Graph layer (entity → relationship → entity)
  - Technology options: Kuzu (embedded), Neo4j (server), or custom SQLite-based
  - Prime use case: link conversations to projects, people, decisions, artifacts
- [ ] Cross-session memory federation (main + subagents share a memory namespace)
- [ ] Memory provenance: every stored fact has source session + timestamp + confidence

## Constraints
- Must work with existing `memory-lancedb` plugin architecture
- No external cloud memory services (keep on-server)
- All memory retrieval must complete in < 500ms for inline use

## Research References
- LanceDB docs: https://lancedb.github.io/lancedb/
- LanceDB Pro/Cloud vs open source: LanceDB is Apache-2.0 open source; LanceDB Cloud is the hosted managed version (not needed — we self-host)
- mem0: https://github.com/mem0ai/mem0 — pip install mem0ai
- Kuzu (embedded KG): https://kuzudb.com

## Acceptance Criteria
- Memory smoke test passes: store fact → 24h later → recall with semantic query
- mem0 integration demo running in staging
- Team 5 delivers implementation plan with file-level change scope before writing any code
