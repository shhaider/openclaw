# TASKSPEC: Dev Team Memory Upgrade — Team 7 Deliverables

**Project:** devteam-memory-upgrade  
**Date:** 2026-03-13  
**Assignee:** Team 7 (new team, or any available team)  
**Priority:** P1 (MVP Redis cache) → P2 (LanceDB semantic)  
**Staging Root:** `/home/claw/clawd/` (bridge scripts, not a product codebase)

---

## Objective

Give SoftSpot dev workers (Teams 1–6) memory between tasks so they stop repeating mistakes and start accumulating domain knowledge.

**MVP Definition:** After this sprint, when a worker picks up a new task, it automatically sees the last 5 task outcomes for its team in its prompt. After completing a task, the outcome is saved to Redis.

---

## Background

Current system:
- Workers start fresh each task — no context from prior work
- `LEARNINGS.md` is manually maintained with 17+ universal lessons
- Workers are bash scripts (`team_worker.sh`) calling `codex exec`
- Redis is already running (v7.4.7, port 6379, loopback-only)
- The injection point already exists: `FULL_PROMPT="${LEARNINGS_CONTENT}${task_prompt}"`

See full research: `/home/claw/clawd/projects/devteam-memory-upgrade/RESEARCH_BUNDLE.md`

---

## P1 Deliverables (MVP — Sprint 1)

### D1: `scripts/bridge/memory_retrieve.js`

A Node.js script that:
- Takes args: `<team_id> <task_prompt_text>`
- Connects to Redis at `localhost:6379` (no auth)
- Reads `LRANGE team:{team_id}:context 0 19` (last 20 entries)
- Returns a formatted string for prompt injection:

```
## Recent Task History (team: softspot-1)
- [2026-03-13T20:00Z] TASK-abc123 ✅ Fixed tab overflow — used flex: 0 0 auto in style.css
- [2026-03-12T18:30Z] TASK-def456 ❌ FAILED — do NOT use checkout --theirs on phase_handlers.js
- [2026-03-11T14:00Z] TASK-ghi789 ✅ Added retry logic — maxRetries=2 in manifest.js
(showing 3 of 20 stored)

```

- If Redis unreachable or list empty: returns empty string (never throws)
- Cap output at ~500 tokens (~400 words) — truncate oldest entries first
- Use `ioredis` or `redis` npm package

**Acceptance criteria:**
- `node scripts/bridge/memory_retrieve.js softspot-1 "fix tab bug"` outputs formatted history or empty string
- Script exits 0 regardless of Redis availability
- Output is under 500 tokens for 20 entries

---

### D2: `scripts/bridge/memory_write.js`

A Node.js script that:
- Takes args: `--team <id> --task <task_id> --outcome <success|failure|unknown> --summary <text> [--learnings <text>]`
- Creates a JSON summary object:

```json
{
  "task_id": "abc123",
  "timestamp": "2026-03-13T20:00:00.000Z",
  "outcome": "success",
  "summary": "Fixed tab overflow in app.js using flex: 0 0 auto",
  "key_learnings": "tested at 6+ tabs; do NOT use flex: 1 1 60px"
}
```

- `LPUSH team:{team_id}:context <JSON string>`
- `LTRIM team:{team_id}:context 0 49` (keep last 50)
- `HINCRBY team:{team_id}:stats total_tasks 1`
- `HINCRBY team:{team_id}:stats <outcome>_count 1`
- `HSET team:{team_id}:stats last_task_at <timestamp>`

**Acceptance criteria:**
- `node scripts/bridge/memory_write.js --team softspot-1 --task test-001 --outcome success --summary "test entry"` pushes to Redis
- `redis-cli LRANGE team:softspot-1:context 0 0` shows the entry
- Script exits 0 even if Redis is unavailable

---

### D3: Modify `scripts/bridge/team_worker.sh`

Add memory retrieval before prompt build and memory write after task execution.

**Changes (show exact diff):**

Before prompt construction (`FULL_PROMPT=...` line), add:
```bash
# Inject team memory context
MEMORY_CONTEXT=""
if [ "${MEMORY_ENABLED:-false}" = "true" ] && command -v node >/dev/null 2>&1; then
  MEMORY_CONTEXT=$(node "$BRIDGE_SCRIPT_DIR/memory_retrieve.js" "$TEAM_ID" "$task_prompt" 2>/dev/null || echo "")
fi
FULL_PROMPT="${LEARNINGS_CONTENT}${MEMORY_CONTEXT}${task_prompt}"
```

After task completion (after `rm -f "$active_marker"`), add:
```bash
# Save task outcome to memory
if [ "${MEMORY_ENABLED:-false}" = "true" ] && command -v node >/dev/null 2>&1; then
  task_summary=$(jq -r '.last_action_summary // "no summary"' \
    "$BRIDGE_QUEUE_DIR/outbox/${task_id}" 2>/dev/null || echo "completed")
  task_outcome="success"  # Default; could parse from result file
  node "$BRIDGE_SCRIPT_DIR/memory_write.js" \
    --team "$TEAM_ID" \
    --task "$task_id" \
    --outcome "$task_outcome" \
    --summary "$task_summary" \
    2>/dev/null || true  # NEVER block the worker
fi
```

**Acceptance criteria:**
- When `MEMORY_ENABLED=true` in config.env, prompt includes memory context
- When `MEMORY_ENABLED=false` (default), worker behaves identically to current
- Worker never fails due to memory script errors

---

### D4: Update `bridge/teams/softspot-*/config.env` (All 6 Teams)

Add to each team's config.env:
```bash
# Memory configuration
MEMORY_ENABLED=true
MEMORY_REDIS_HOST=localhost
MEMORY_REDIS_PORT=6379
MEMORY_CONTEXT_SIZE=20
```

**Acceptance criteria:**
- All 6 team config files have the memory block
- Teams can independently set `MEMORY_ENABLED=false` to opt out

---

### D5: `scripts/bridge/memory_init.sh`

One-time initialization script:
- Creates initial Redis structures for all teams
- Checks Redis connectivity and prints status
- Optionally seeds one test entry per team

```bash
#!/usr/bin/env bash
# Initialize memory for all teams
for team in softspot-1 softspot-2 softspot-3 softspot-4 softspot-5 softspot-6; do
  redis-cli HSET "team:$team:stats" total_tasks 0 success_count 0 failure_count 0 initialized_at "$(date -u +%Y-%m-%dT%H:%M:%SZ)" > /dev/null
  echo "Initialized memory for $team"
done
echo "Memory init complete."
```

---

### D6: `scripts/bridge/memory_status.sh`

Admin/debug tool:
- Shows Redis stats for each team (task counts, last 3 entries)
- Usage: `./memory_status.sh [team_id]`

---

## P2 Deliverables (Full — Sprint 2)

> These are defined here for planning; implementation is a separate sprint.

### P2-D1: LanceDB Setup and Schema

- Install: `pip3 install lancedb sentence-transformers`
- Initialize: `/home/claw/clawd/memory/lancedb/` with `worker_memories` table
- Schema: team_id, task_id, timestamp, content, category, outcome, files_changed, tags, vector (384-dim)

### P2-D2: `scripts/bridge/memory_embed.py`

- Given a task summary string + team_id, generates embedding and upserts to LanceDB
- Callable from bash: `python3 memory_embed.py --team softspot-1 --content "..."`

### P2-D3: `scripts/bridge/memory_search.py`

- Given a query string, returns top-N semantic matches from LanceDB
- Supports `--team` filter or cross-team search
- Output: formatted text block for prompt injection

### P2-D4: Update `memory_retrieve.js` for Two-Layer Retrieval

- Call both Redis (recent context) and `memory_search.py` (semantic)
- Merge into a single formatted block with two sections

### P2-D5: `scripts/bridge/memory_admin.sh`

- Cross-team memory search: `./memory_admin.sh search "tab overflow"` returns matches from all teams
- Prune old memories by date or team
- Import LEARNINGS.md entries as seed memories

---

## Constraints and Rules

1. **Memory failures must never break task execution.** Every memory call must be wrapped in `|| true` or equivalent. Silent degradation is correct behavior.

2. **Never inject more than ~500 tokens of memory context.** Context windows are limited. Enforce truncation in `memory_retrieve.js`.

3. **Default to disabled.** `MEMORY_ENABLED=false` is the safe default until explicitly enabled per-team. This allows incremental rollout.

4. **Don't replace LEARNINGS.md.** Memory context supplements LEARNINGS.md — it does not replace it. Both are injected.

5. **Don't modify task files.** Memory is metadata. The canonical task/result files in `bridge/state/tasks/` and the outbox remain unchanged.

6. **Use `ioredis` or `redis` npm package.** Do not shell out to `redis-cli` from Node.js — use the native client for reliability.

7. **Test with MEMORY_ENABLED=false first.** Verify existing behavior is unchanged before enabling memory.

---

## Acceptance Criteria (P1 Complete)

- [ ] `scripts/bridge/memory_retrieve.js` exists and passes basic test (see D1)
- [ ] `scripts/bridge/memory_write.js` exists and writes to Redis (see D2)
- [ ] `team_worker.sh` modified with memory injection, guarded by `MEMORY_ENABLED` flag
- [ ] All 6 team config.env files updated with memory config block
- [ ] `memory_init.sh` runs cleanly: all 6 teams initialized in Redis
- [ ] `memory_status.sh` shows stats for all teams
- [ ] End-to-end test: run a test task through team_worker.sh, verify entry appears in Redis context
- [ ] `MEMORY_ENABLED=false` produces identical behavior to pre-change (regression test)
- [ ] No worker test runs fail due to memory changes

---

## Suggested Test Sequence

```bash
# 1. Run init
./scripts/bridge/memory_init.sh

# 2. Check status (empty)
./scripts/bridge/memory_status.sh

# 3. Write a test entry
node scripts/bridge/memory_write.js --team softspot-1 --task test-001 --outcome success --summary "Test memory entry"

# 4. Retrieve it
node scripts/bridge/memory_retrieve.js softspot-1 "test task"
# Should show: "## Recent Task History..." with the test entry

# 5. Run a full worker cycle with MEMORY_ENABLED=true
# Submit a test task via cowork_submit.sh, verify prompt includes memory section

# 6. Verify Redis state
redis-cli LRANGE team:softspot-1:context 0 4
redis-cli HGETALL team:softspot-1:stats
```

---

## File Locations

- New scripts: `scripts/bridge/memory_retrieve.js`, `memory_write.js`, `memory_init.sh`, `memory_status.sh`
- Modified: `scripts/bridge/team_worker.sh`, `bridge/teams/softspot-{1-6}/config.env`
- Memory data: `redis://localhost:6379` (keys: `team:softspot-*:context`, `team:softspot-*:stats`)
- Research reference: `/home/claw/clawd/projects/devteam-memory-upgrade/RESEARCH_BUNDLE.md`
