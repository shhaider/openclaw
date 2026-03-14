# Memory Smoke Test Findings

**Task:** oc-memory-smoke — LanceDB store+recall verification  
**Date:** 2026-03-14  
**Branch:** dev-team-7  
**Result:** ✅ PASS  
**Verified by:** Team 2 (quote pipeline / API specialist) — live smoke run at 2026-03-14T05:00Z

---

## Environment

| Item | Status | Details |
|------|--------|---------|
| Plugin | ✅ Configured | `memory-lancedb` enabled in `~/.openclaw/openclaw.json` |
| `@lancedb/lancedb` | ✅ Available | v0.26.2 at `/home/claw/openclaw-live-dev/node_modules/@lancedb/lancedb` |
| LanceDB database | ✅ Present | `~/.openclaw/memory/lancedb/memories.lance` |
| Embedding model | ✅ Available | `text-embedding-3-small` (1536 dims) via OpenAI API |
| OPENAI_API_KEY | ✅ Set | In `~/.openclaw/openclaw.json` env section |

---

## Plugin Configuration (from `~/.openclaw/openclaw.json`)

```json
"plugins": {
  "allow": ["acpx", "telegram", "memory-lancedb", "voice-call"],
  "slots": { "memory": "memory-lancedb" },
  "entries": {
    "memory-lancedb": {
      "enabled": true,
      "config": {
        "embedding": {
          "apiKey": "${OPENAI_API_KEY}",
          "model": "text-embedding-3-small"
        },
        "autoCapture": true,
        "autoRecall": true
      }
    }
  }
}
```

---

## Smoke Test Results (Live Run — 2026-03-14T05:00Z)

```
[✓] OpenAI API key found (sk-proj-q5...)
[✓] @lancedb/lancedb loaded from .../openclaw-live-dev/node_modules/@lancedb/lancedb/dist/index.js
[✓] Connected to LanceDB at ~/.openclaw/memory/lancedb (tables: memories)
[✓] Opened existing table 'memories' (0 rows)
[✓] Embedding generated (dim=1536)
[✓] Stored smoke entry
[✓] Smoke entry found in recall results (distance=0.3615, score=0.7345)
[✓] Smoke entry cleaned up
RESULT: PASS — LanceDB store+recall works correctly
```

### Store
- Generated a 1536-dim embedding via OpenAI `text-embedding-3-small`
- Stored entry with fields: `id` (UUID), `text`, `vector`, `importance`, `category`, `createdAt`
- Table: `memories` (0 rows at test start — empty/fresh instance)
- **Result:** ✅ Entry stored successfully

### Recall
- Generated embedding for query: `"LanceDB smoke test verification entry"`
- Ran `vectorSearch().limit(5).toArray()` on the `memories` table
- Smoke entry found at **rank 1** with distance=`0.3615`, score=`0.7345` (1/(1+d))
- Well above production threshold of ≥ 0.5
- **Result:** ✅ Entry recalled correctly

### Cleanup
- Test entry deleted after verification (no persistent test pollution)

---

## Files

| File | Purpose |
|------|---------|
| `tests/memory_smoke.sh` | Shell entry point — prerequisite checks + invokes runner |
| `tests/memory_smoke_runner.mjs` | Node.js ESM smoke test (store, recall, cleanup) |
| `docs/memory-smoke-findings.md` | This document |

---

## Setup Instructions (if SKIP)

If the test reports SKIP, the following prerequisites are missing:

1. **Install openclaw-live-dev dependencies:**
   ```bash
   cd /home/claw/openclaw-live-dev && npm install
   ```

2. **Enable the memory-lancedb plugin** in `~/.openclaw/openclaw.json`:
   ```json
   "plugins": {
     "allow": ["memory-lancedb"],
     "slots": { "memory": "memory-lancedb" },
     "entries": {
       "memory-lancedb": {
         "enabled": true,
         "config": {
           "embedding": { "apiKey": "${OPENAI_API_KEY}", "model": "text-embedding-3-small" }
         }
       }
     }
   }
   ```

3. **Set OPENAI_API_KEY** in the `env` section of `~/.openclaw/openclaw.json` or export it:
   ```bash
   export OPENAI_API_KEY=sk-proj-...
   ```

4. **Initialize LanceDB** by starting the gateway once:
   ```bash
   openclaw gateway start
   ```
   This creates the `memories.lance` table on first run.

5. **Re-run the smoke test:**
   ```bash
   bash tests/memory_smoke.sh
   ```

---

## Notes

- The `lancedb` (old package name) npm package is NOT present; the correct package is `@lancedb/lancedb` v0.26.2
- LanceDB is only in `openclaw-live-dev/node_modules/`, not in `clawd/node_modules/` — the smoke runner resolves this by using an absolute path
- The `memories` table had 0 rows at time of test (table exists but is empty — expected for a fresh/cleared instance)
- Vector similarity uses L2 distance; score = 1/(1+distance); threshold in production is ≥ 0.5
