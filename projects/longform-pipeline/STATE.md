# longform-pipeline — STATE.md

**Phase:** D (P2) — complete  
**Branch:** `softspot-4-structural`  
**Worktree:** `/home/claw/softspot-4-structural`  
**Commit:** `e98cb8dac` — "feat: longform pipeline - parts, compression, cross-part passes"  
**Status:** ✅ DONE — 15/15 tests pass

---

## Deliverables

| # | Deliverable | Status | Notes |
|---|-------------|--------|-------|
| 1 | Audit `pipeline_runner.js` | ✅ | Thin re-export of `router + runTonePreviewSection`. Existing `longform_pipeline.js` has planParts/merge/dedup. New file is additive. |
| 2 | `longform_runner.js` created | ✅ | `skills/newsroom/content_v2/longform_runner.js` |
| 3 | `splitIntoParts(draft, maxWordsPerPart=4000)` | ✅ | Splits sections at word boundaries; never splits a section mid-content |
| 4 | `compressPartContext(part, maxTokens=800)` | ✅ | Uses `callGatewayLLM` (codebase LLM wrapper); graceful fallback to truncation |
| 5 | `runCrossPartPass(parts, worldviewPack)` | ✅ | One LLM call per adjacent part pair; checks arc continuity, voice consistency, transition quality |
| 6 | Config flag `pipeline.longform_enabled` | ✅ | Added to `config.yaml`, defaults to `false` |
| 7 | Test file | ✅ | `tests/newsroom.longform.test.js` (also mirrored to `skills/newsroom/tests/`) |
| 8 | Commit | ✅ | Branch `softspot-4-structural`, commit `e98cb8dac` |

---

## Key Design Decisions

- **New file, not replacing**: `longform_runner.js` is a fresh module. The pre-existing `longform_pipeline.js` (planParts, runPartPipeline, mergeParts etc.) was left intact — it covers different concerns (directory-based part orchestration). Both can coexist.
- **LLM wrapper**: `compressPartContext` and `runCrossPartPass` both call `callGatewayLLM` from `../lib/util`, matching the codebase pattern in `agent_runner.js`.
- **Opt-in guard**: `isLongformEnabled(cfg)` exported as a helper for callers to check `cfg.pipeline.longform_enabled` before invoking anything.
- **Test placement**: Jest `testMatch` is `tests/**/*.test.js` at repo root, so the canonical test lives at `tests/newsroom.longform.test.js`; a copy also resides at `skills/newsroom/tests/` per the task spec.

---

## Verification

```
cd /home/claw/softspot-4-structural
node_modules/.bin/jest newsroom.longform --no-coverage
# → 15 passed, 0 failed
```

---

*Written by T4 (SoftSpot structural team), 2026-03-14*
