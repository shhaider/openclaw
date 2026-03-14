# STATE.md — researcher-subagents (Phase D, P2)

**Status:** ✅ COMPLETE  
**Branch:** softspot-2-quotes  
**Worktree:** /home/claw/softspot-2-quotes  
**Commit:** 7b8ad3ef2 — "feat: parallel researcher sub-agents for source lanes"

---

## What Was Done

### 1. Audit (phase_handlers.js)
Reviewed `runResearch()` in `skills/newsroom/content_v2/phase_handlers.js`. The existing function already runs 18 low-level source lanes concurrently via `Promise.allSettled`. The new parallel researcher adds a **higher-level conceptual layer** of 4 research lanes (web, KG, quotes, worldview) as a separate module, gated by a config flag.

### 2. New File: parallel_researcher.js
**Path:** `skills/newsroom/content_v2/parallel_researcher.js`

- 4 lane functions (thin wrappers around existing utilities):
  - `webSearchLane` → wraps `source_lanes/web_search`
  - `kgLookupLane` → wraps `wikimedia_kg/lib/kg.lookupEntity`
  - `quoteFetchLane` → wraps `voicevault/lib/store.searchQuotes`
  - `worldviewCheckLane` → reads `spec/reference/worldview.md`
- `RESEARCH_LANES` registry (ordered array, add new lanes here)
- `runParallelResearch({ topic, cfg, dryRun, laneOverrides })` — spawns all 4 concurrently via `Promise.allSettled`; failed lanes log a warning and return `{ lane, error, failed: true }` without aborting others
- `isParallelResearchEnabled(cfg)` — reads `cfg.pipeline.parallel_research_enabled`, defaults `false`

### 3. Config Flag
`pipeline.parallel_research_enabled: false` (default)  
When false, existing serial research path is unaffected. The new orchestrator is only invoked when the flag is explicitly set to true.

### 4. Tests
**Path (jest root):** `tests/newsroom.parallel_researcher.test.js`  
**Path (skill):** `skills/newsroom/tests/newsroom.parallel_researcher.test.js`

12 tests, all passing:
- All 4 lanes called when orchestrator runs
- Concurrent execution verified by timing (4×50ms lanes complete in <125ms)
- One failing lane does not abort others (3 succeed, 1 fails → report reflects both)
- All-fail scenario handled gracefully
- Result keyed by lane name with correct shape
- topic + cfg passed through to each lane
- `isParallelResearchEnabled` flag reads correctly (default false, truthy coercion)
- `RESEARCH_LANES` registry has exactly 4 entries with callable `fn`

### 5. Verification
```
cd /home/claw/softspot-2-quotes && npx jest newsroom.parallel_researcher --no-coverage
```
```
PASS tests/newsroom.parallel_researcher.test.js
  12 passed, 0 failed
  Time: 0.315s
```

---

## Files Changed
| File | Action |
|------|--------|
| `skills/newsroom/content_v2/parallel_researcher.js` | Created |
| `tests/newsroom.parallel_researcher.test.js` | Created |
| `skills/newsroom/tests/newsroom.parallel_researcher.test.js` | Created (copy for reference) |

## Constraints Met
- ✅ Existing serial research path (`runResearch`) untouched
- ✅ `Promise.allSettled` used (not `Promise.all`)
- ✅ Lane functions are thin wrappers; all fetch logic stays in existing utilities
- ✅ Config flag defaults to `false`
- ✅ Committed on `softspot-2-quotes` branch with required message
