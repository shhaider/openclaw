# Dev Team Memory Upgrade — Research Bundle

**Project:** devteam-memory-upgrade  
**Date:** 2026-03-13  
**Status:** Research Complete  
**Scope:** Memory architecture for SoftSpot Codex worker teams (1–6)

---

## Executive Summary

Workers currently have zero memory between tasks. The only persistent knowledge is `LEARNINGS.md` — static, manually maintained, injected verbatim into every prompt. This causes repeated mistakes, no domain accumulation, and no learning from successes.

**Recommended architecture (two tiers):**

1. **P1 / Sprint 1 (MVP):** Redis rolling context cache — last N task summaries per team, injected into prompt prefix. **~2–3 days of work.** No new infrastructure; Redis is already running on this host.

2. **P2 / Sprint 2 (Full):** Redis (short-term) + LanceDB (semantic long-term) + SQLite task ledger (structured). Gives workers semantic recall of past work patterns. **~1 week additional.**

---

## 1. mem0 Deep Dive

### What Is mem0?

mem0 ("mem-zero") is an open-source intelligent memory layer for AI agents. It extracts, stores, updates, and retrieves memories from conversations/interactions. Key characteristics:

- **Hybrid storage:** combines vector search (semantic similarity) with optional knowledge-graph relationships
- **Auto-inference:** given a conversation or message, mem0 uses an LLM to distill key facts into discrete "memories" rather than storing raw transcripts
- **SDKs:** Python (`pip install mem0ai`) and **Node.js (`npm install mem0ai`)** — relevant since our workers are Node.js bash wrappers
- **License:** Apache 2.0
- **Benchmarks (from their published research):** +26% accuracy vs OpenAI Memory on LOCOMO benchmark, 91% faster than full-context approaches, 90% lower token usage [S: https://github.com/mem0ai/mem0]

### Core API (self-hosted Python / Node.js SDK)

```python
from mem0 import Memory

m = Memory()

# Add memories from a conversation
m.add(messages=[
    {"role": "user", "content": "task: fix tab overflow"},
    {"role": "assistant", "content": "used flex: 0 0 auto, tested at 6 tabs"}
], user_id="team-1")

# Search relevant memories for a new task
results = m.search("tab bar overflow", user_id="team-1", limit=5)
# Returns: [{"memory": "fixed tab overflow with flex: 0 0 auto...", "score": 0.87}, ...]

# Update a memory
m.update(memory_id="...", data="updated approach text")
```

Node.js equivalent (using the `mem0ai` npm package):
```js
const { MemoryClient } = require('mem0ai');
const client = new MemoryClient({ apiKey: 'your-api-key' }); // or use self-hosted config
await client.add([{ role: "user", content: "..." }], { user_id: "team-1" });
const results = await client.search("tab overflow", { user_id: "team-1", limit: 5 });
```

### Integration Path with `codex exec` Workers

The workers are shell scripts (`team_worker.sh`) that:
1. Pick up a task from inbox
2. Load `LEARNINGS.md` text
3. Build `FULL_PROMPT="${LEARNINGS_CONTENT}${task_prompt}"`
4. Call `codex exec --cd <staging_root> --sandbox <sandbox> "$FULL_PROMPT"`

The injection point is step 3. We can add a memory retrieval step before building `FULL_PROMPT`:

```bash
# New step: retrieve semantic memories for this task
MEMORY_CONTEXT=""
if command -v node >/dev/null && [ -f "$BRIDGE_SCRIPT_DIR/memory_retrieve.js" ]; then
  MEMORY_CONTEXT=$(node "$BRIDGE_SCRIPT_DIR/memory_retrieve.js" "$TEAM_ID" "$task_prompt" 2>/dev/null || echo "")
fi

FULL_PROMPT="${LEARNINGS_CONTENT}${MEMORY_CONTEXT}${task_prompt}"
```

After task completion, a separate `memory_store.js` script saves the task summary into mem0.

### Backend Options for Self-Hosted Ubuntu

| Backend | Notes | Ubuntu Self-Hosted Fit |
|---------|-------|----------------------|
| **LanceDB** | Embedded, no server needed, works inside the process | ✅ **Best fit** — zero infra overhead, file-based |
| **Qdrant** | Separate server (Docker), excellent performance, gRPC API | 🟡 Good for scale, overhead of running another service |
| **Chroma** | Python server, simple, good for prototyping | 🟡 Python-only, separate process |
| **Pinecone** | Managed cloud, not self-hosted | ❌ External dependency, cost |

**Recommendation:** LanceDB for self-hosted. It runs embedded (no server), stores data as files on disk (e.g., `/home/claw/clawd/memory/lancedb/`), and is accessible from both Python and Node.js. However, mem0's Python SDK would be the interface — calling it from bash via a small Python helper script.

### Cost and Overhead

- **Self-hosted mem0 with LanceDB:** essentially zero — just disk I/O and a small LLM call to distill memories on write. With `infer=false` (store as-is), no LLM call needed.
- **Managed mem0 API:** paid per operation — not needed here, self-hosted is viable
- **Embedding model for search:** OpenAI `text-embedding-3-small` is $0.00002/1K tokens — negligible for task summaries. Or use a local model (sentence-transformers) for zero cost.
- **Latency:** search adds ~50–200ms per task; negligible compared to `codex exec` runtime (minutes)

---

## 2. Redis for Agent Context

### Current State: Redis Already Running

Redis is available and running on this host:
- `redis-cli ping` → `PONG` [S: verified via exec in this session]
- Version: 7.4.7 [S: `redis-cli info server` in this session]
- Port: 6379
- Uptime: 11+ days
- No password configured (loopback-only — safe for internal use)

No new infrastructure needed for the Redis path.

### Pattern: Rolling Context Cache

```
Worker starts
  → LRANGE team:softspot-1:context 0 19  (last 20 task summaries)
  → Inject into prompt as "Recent Team History:"
  
Worker completes task
  → LPUSH team:softspot-1:context <summary_json>
  → LTRIM team:softspot-1:context 0 49   (keep last 50, inject last 20)
```

Each entry is a JSON string:
```json
{
  "task_id": "abc123",
  "timestamp": "2026-03-13T20:00:00Z",
  "task_summary": "Fixed tab overflow in app.js using flex: 0 0 auto",
  "outcome": "success",
  "key_learnings": ["flex: 0 0 auto prevents tab compression", "tested at 6+ tabs"],
  "files_changed": ["gui/public/style.css"],
  "duration_seconds": 234
}
```

### Redis Data Structure Comparison

| Approach | Pros | Cons | Verdict |
|----------|------|------|---------|
| **Simple key-value (LPUSH/LRANGE)** | Simple, fast, easy to implement | No filtering, linear scan | ✅ **Best for MVP** |
| **Redis JSON (RedisJSON module)** | JSON path queries, rich filtering | Requires RedisJSON module (may not be installed) | 🟡 Better but adds dependency |
| **Redis Streams** | Ordered, consumer groups, replay | Overkill for simple context injection | ❌ Too complex for this use case |

**Recommendation for MVP:** Simple list per team (`LPUSH`/`LRANGE`). No modules needed, pure Redis 7 commands.

### Key Schema

```
team:{team_id}:context          → LIST of JSON strings (recent task summaries), max 50
team:{team_id}:task:{task_id}   → HASH (task metadata, status, learnings)
team:{team_id}:stats            → HASH (total_tasks, successes, failures, last_task_at)
global:learnings                → LIST of globally-applicable learnings
```

TTL: set 30-day expiry on task hashes; context lists are self-trimming via LTRIM.

### Installation Note

Redis server is NOT installed via apt — it's running but from an unknown source (no config file path in `redis-cli info`). To install permanently:
```bash
sudo apt-get install redis-server
sudo systemctl enable redis-server
```
Since it's already running, just use it.

---

## 3. LanceDB Integration

### Current State

- **LanceDB Python package:** Not installed (`pip3 show lancedb` → not found) [S: exec in this session]
- **OpenClaw memory:** Uses SQLite files at `/home/claw/.openclaw/memory/*.sqlite` — these are OpenClaw's internal memory, NOT LanceDB
- **LanceDB skill explored previously:** `/home/claw/.localclaw/extensions/.openclaw-skills-temp.to-delete/skills/pntrivedy/lancedb-memory/` — suggests this was evaluated but not deployed [S: found via file search in this session]

**Bottom line:** We do NOT currently have a running LanceDB instance to reuse. We would need to install and initialize one.

### Installing LanceDB for Worker Memory

```bash
pip3 install lancedb sentence-transformers
# or via npm for Node.js integration:
npm install vectordb  # (LanceDB's Node.js client)
```

Proposed path: `/home/claw/clawd/memory/lancedb/` as the database root.

### Table-Per-Team Schema

```python
import lancedb
import pyarrow as pa

db = lancedb.connect("/home/claw/clawd/memory/lancedb")

schema = pa.schema([
    pa.field("team_id", pa.string()),          # "softspot-1", "softspot-2", etc.
    pa.field("task_id", pa.string()),
    pa.field("timestamp", pa.timestamp("ms")),
    pa.field("content", pa.string()),           # summary text to embed
    pa.field("category", pa.string()),          # "error_pattern", "success_pattern", "architecture"
    pa.field("outcome", pa.string()),           # "success" | "failure"
    pa.field("files_changed", pa.list_(pa.string())),
    pa.field("tags", pa.list_(pa.string())),
    pa.field("vector", pa.list_(pa.float32(), 384)),  # sentence-transformers dimension
])

table = db.create_table("worker_memories", schema=schema)
```

### Cross-Worker Memory Sharing

Single table with `team_id` field allows cross-team search:

```python
# Team 2 searching Team 1's memories
results = table.search(query_vector).where("team_id = 'softspot-1'").limit(5).to_list()

# Or search ALL teams
results = table.search(query_vector).limit(10).to_list()
```

This enables Team 6 (orchestrator) to surface relevant learnings from any team when composing new tasks.

### Practical Consideration

Since LanceDB is embedded (no server), the database files at `/home/claw/clawd/memory/lancedb/` are accessed directly. Multiple workers accessing simultaneously could cause write conflicts — mitigation:
- Use a write queue (Redis-based) to serialize memory writes
- Or use append-only writes (LanceDB supports concurrent reads, serialized writes are fine at our scale)

---

## 4. Full Architecture Proposal

### Three-Layer Memory Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    CODEX WORKER PROMPT                       │
│  [System/Role] + [LEARNINGS.md] + [Redis Context] +         │
│  [LanceDB Semantic] + [Task Prompt]                         │
└─────────────────────────────────────────────────────────────┘
         ↑                    ↑                ↑
         │                    │                │
┌────────────────┐  ┌─────────────────┐  ┌──────────────────┐
│  Layer 1       │  │  Layer 2         │  │  Layer 3          │
│  STATIC        │  │  SHORT-TERM      │  │  LONG-TERM        │
│  LEARNINGS.md  │  │  Redis Cache     │  │  LanceDB Vectors  │
│                │  │                  │  │                    │
│  • Manual edits│  │  • Last 20 tasks │  │  • Semantic search │
│  • 17+ lessons │  │  • Per-team list │  │  • Error patterns  │
│  • Injected    │  │  • JSON summaries│  │  • Success recipes │
│    verbatim    │  │  • 30-day TTL    │  │  • Cross-team KB   │
└────────────────┘  └─────────────────┘  └──────────────────┘
                             │                      │
                    ┌──────────────────────────────────┐
                    │  Layer 4 (Structured)             │
                    │  SQLite Task Ledger               │
                    │  • Task success/failure history   │
                    │  • Approach fingerprints          │
                    │  • Per-team performance metrics   │
                    └──────────────────────────────────┘
```

### Prompt Injection Strategy (Avoiding Context Blowout)

The Codex context window is limited. Strategy for staying under limit:

```
[SYSTEM] ~200 tokens — team identity, sandbox rules
[LEARNINGS.md] ~2000 tokens — static (existing, keep as-is)
[RECENT CONTEXT] ~500 tokens — last 5 task one-liners from Redis (not full summaries)
[SEMANTIC MEMORIES] ~300 tokens — top 3 relevant memories from LanceDB (just the key finding)
[TASK PROMPT] ~1000-3000 tokens — the actual task

Total: ~4000-6000 tokens — well within Codex limits
```

**Truncation rules:**
- Redis context: inject last 5 as one-liners (task_id + outcome + key_learning), not full JSON
- LanceDB: inject only the `content` field of top 3 matches (50-100 chars each)
- Never inject embeddings or raw diffs

### Memory Write Flow (Post-Task)

After `codex exec` completes, the worker should extract a summary and store it:

```bash
# In team_worker.sh, after codex exec:
if [ -n "$MEMORY_WRITE_SCRIPT" ] && [ -f "$MEMORY_WRITE_SCRIPT" ]; then
  # Read outbox result, extract summary, push to Redis + LanceDB
  node "$MEMORY_WRITE_SCRIPT" \
    --team "$TEAM_ID" \
    --task "$task_id" \
    --outcome "success" \
    --summary "$(jq -r '.last_action_summary // empty' "$outbox_file" 2>/dev/null)" \
    --learnings "$(jq -r '.discovery_findings // [] | join("; ")' "$outbox_file" 2>/dev/null)" \
    2>/dev/null || true  # Never fail the worker due to memory errors
fi
```

**Critical:** memory operations must never block or fail the worker. Always wrap in `|| true`.

### Prompt Template

```
## Team Context (Auto-Generated — Do Not Edit)

### Recent Task History (last 5):
- [2026-03-13] TASK-abc123 ✅ Fixed tab overflow — used flex: 0 0 auto in .tab-item
- [2026-03-12] TASK-def456 ✅ Added pipeline stage retry — set maxRetries=2 in config
- [2026-03-11] TASK-ghi789 ❌ FAILED — do NOT use git checkout --theirs on phase_handlers.js
- [2026-03-10] TASK-jkl012 ✅ Fixed cold reader timeout — increased to 600s in manifest.js
- [2026-03-09] TASK-mno345 ✅ Fixed server startup — missing route registration in server.js

### Relevant Memory Matches (semantic):
- "phase_handlers.js must never be blindly overwritten — always manual merge review" (team-1, 2026-03-08)
- "After editing app.js, verify all DOMContentLoaded setup — silent failures common" (team-2, 2026-03-07)

---
## Mandatory Learnings
[LEARNINGS.md content as before]

---
## Task
[actual task prompt]
```

---

## 5. Implementation Complexity

### Files That Need to Change

#### Core Bridge Scripts

| File | Change | Effort |
|------|--------|--------|
| `scripts/bridge/team_worker.sh` | Add pre-task memory retrieval + post-task memory write | **Medium** — add 2 node script calls around codex exec |
| `scripts/bridge/bridge_lib.sh` | Add memory utility functions (optional) | **Small** |

#### New Files to Create

| File | Purpose | Effort |
|------|---------|--------|
| `scripts/bridge/memory_retrieve.sh` or `.js` | Query Redis + LanceDB, return formatted prompt section | **Medium** |
| `scripts/bridge/memory_write.sh` or `.js` | After task, parse outbox result, push to Redis/LanceDB | **Medium** |
| `scripts/bridge/memory_init.sh` | One-time setup: create Redis keys, init LanceDB tables | **Small** |
| `bridge/memory/schema.json` | Canonical memory entry schema | **Small** |

#### Team Config Files (bridge/teams/softspot-*/config.env)

Add to each config:
```bash
MEMORY_ENABLED=true
MEMORY_REDIS_PREFIX="team:softspot-1"
MEMORY_LANCEDB_PATH="/home/claw/clawd/memory/lancedb"
MEMORY_REDIS_CONTEXT_SIZE=20      # entries to retrieve
MEMORY_SEMANTIC_RESULTS=3         # LanceDB matches to inject
```

### MVP vs Full Implementation

#### MVP: Redis-Only Cache (P1 — Sprint 1, ~2-3 days)

**Scope:**
1. Write `scripts/bridge/memory_retrieve.js` — reads last 20 entries from `LRANGE team:{id}:context 0 19`, formats as bullet list
2. Write `scripts/bridge/memory_write.js` — after task, `LPUSH team:{id}:context <summary>` + `LTRIM to 50`
3. Modify `team_worker.sh` — call retrieve before prompt build, call write after codex exec
4. Initialize Redis keys via `memory_init.sh`

**What you get:** Workers see last 20 task outcomes for their team. No ML, no embeddings. Pure Redis list operations.

**Risk:** Low. Redis already running. Scripts are additive (don't change existing flow). Memory failures do not block task execution.

**Acceptance criteria:**
- Worker prompt includes "Recent Task History" section with last 5 one-liners
- After each task, a JSON summary is pushed to Redis
- `redis-cli LRANGE team:softspot-1:context 0 4` shows recent tasks
- Worker execution time increases by <1 second

#### Full: Redis + LanceDB Semantic (P2 — Sprint 2, ~5-7 days additional)

**Additional scope:**
1. Install `pip3 install lancedb sentence-transformers` (or use OpenAI embeddings)
2. Write `scripts/bridge/memory_embed.py` — creates embeddings, upserts to LanceDB
3. Write `scripts/bridge/memory_search.py` — semantic search by task description
4. Update `memory_retrieve.js` to also call memory_search.py and inject semantic section
5. Create LanceDB table schema at `/home/claw/clawd/memory/lancedb/`
6. Create `scripts/bridge/memory_admin.sh` — cross-team search, stats, pruning

**What you additionally get:** Semantic memory ("what did we learn about tab overflow last month?"), cross-team knowledge sharing, error pattern recognition.

**Risk:** Medium. Python dependency management, embedding model choice (local vs API), LanceDB concurrent write safety.

### Estimated Effort Summary

| Tier | Components | Effort | P-Level |
|------|-----------|--------|---------|
| MVP | Redis rolling cache | 2–3 days | **P1** |
| Full | + LanceDB semantic + SQLite ledger | +5–7 days | **P2** |
| mem0 integration | Replace custom scripts with mem0 SDK | +2 days over Full | **P2+** |

### Why Not mem0 as the Primary Approach?

mem0 is excellent but adds complexity:
- Requires Python runtime callable from bash workers
- Needs an LLM call on write (for inference mode) or embeddings for search
- Adds another abstraction layer over Redis/LanceDB

**Recommendation:** Build the MVP Redis cache directly (simpler, faster, no dependencies). For P2, evaluate whether mem0's auto-inference adds enough value over hand-crafted summaries extracted from the outbox JSON. Our outbox results already contain structured `last_action_summary`, `discovery_findings`, `tests_passed`, `tests_failed` fields — these are already distilled; we don't need mem0's LLM inference step.

---

## 6. Key Findings Summary

| Finding | Implication |
|---------|-------------|
| Redis already running (v7.4.7, port 6379) [S: exec] | MVP Redis cache has zero new infra cost |
| LanceDB NOT currently installed [S: exec] | P2 needs install + setup |
| `team_worker.sh` already has a clean injection point (`FULL_PROMPT=...`) [S: workspace:scripts/bridge/team_worker.sh] | Memory injection is a 5-line change |
| Outbox JSON has structured result fields (`last_action_summary`, `discovery_findings`) [S: workspace:bridge/README.md] | Memory write can extract facts without LLM inference |
| LEARNINGS.md is manually maintained and has 17+ lessons [S: workspace:bridge/teams/softspot-1/LEARNINGS.md] | Memory system complements (not replaces) LEARNINGS.md |
| Workers never fail the team when `codex` isn't found (simulate mode) [S: workspace:scripts/bridge/team_worker.sh] | Memory scripts must follow same pattern — always `|| true` |

---

## 7. Sources

- mem0 GitHub README + npm package info: https://github.com/mem0ai/mem0 [S: web_fetch 2026-03-13]
- mem0 Add Memories API reference: https://docs.mem0.ai/api-reference/memory/add-memories [S: web_fetch 2026-03-13]
- Redis version/status: `redis-cli info server` [S: exec 2026-03-13]
- Bridge scripts reviewed: `team_worker.sh`, `bridge_dispatch.sh`, `bridge_lib.sh` [S: workspace]
- LanceDB memory skill explored: `/home/claw/.localclaw/extensions/.openclaw-skills-temp.to-delete/skills/pntrivedy/lancedb-memory/` [S: exec find 2026-03-13]
- OpenClaw memory store: SQLite at `/home/claw/.openclaw/memory/` (NOT LanceDB) [S: exec 2026-03-13]
- Team config and LEARNINGS.md: `bridge/teams/softspot-1/` [S: workspace]
