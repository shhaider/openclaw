# Parallelization — Phase D, P2

**status**: DONE
**commit**: cca927253
**branch**: softspot-1-bugs
**repo**: /home/claw/softspot-1-bugs
**completed**: 2026-03-14

---

## Summary

Implemented parallel research + section-level passes in the Scribblios pipeline.
All changes are opt-in behind config flags; existing serial behaviour is the default.

### Config flags added (default: false)
| Flag | Default | Purpose |
|------|---------|---------|
| `pipeline.parallel_sections_enabled` | `false` | Enables parallel section-level edit passes (batch of max 4) |
| `pipeline.parallel_sections_batch_size` | `4` | Concurrency cap for section batches |
| `pipeline.parallel_research_enabled` | `false` | Enables parallel character/gap searches in research phase |

### Files changed
| File | Change |
|------|--------|
| `skills/newsroom/content_v2/config.yaml` | Added `pipeline` section with all 3 flags |
| `skills/newsroom/content_v2/config.js` | Added `pipeline` defaults to merged config |
| `skills/newsroom/content_v2/parallel_runner.js` | Added `runBatchedSections()` and `runParallelResearchLookups()` |
| `skills/newsroom/content_v2/phase_handlers.js` | Refactored `runReasoningCheck()` and `runResearch()` with parallel paths |
| `tests/newsroom.parallelization.test.js` | 14 new tests (all pass) |

### Key implementation details
- **`runBatchedSections(items, processFn, { batchSize, onBatchDone })`**: Processes items in batches of `batchSize` using `Promise.allSettled`. Failed items produce `{ status: 'rejected', error }` result objects — they do NOT abort remaining batches.
- **`runParallelResearchLookups(lookups, { batchSize, timeoutMs })`**: Parallel wrapper for research sub-calls with per-lookup timeout. Returns `{ rows, failures }`.
- **`runReasoningCheck()`**: Section logic-check loop now has an `_processSectionContext` helper extracted from the loop body. When `pipeline.parallel_sections_enabled=true`, sections are run via `runBatchedSections` with graceful degradation on failure. Serial path is identical to before.
- **`runResearch()`**: Character searches and gap searches now have conditional parallel paths behind `pipeline.parallel_research_enabled`. Serial paths are identical to before.

### Test coverage (14 tests)
1. Processes all items, preserves original order
2. Respects batchSize concurrency cap
3. Default batchSize=4 works correctly
4. Rejected item in a batch does NOT abort other items
5. Rejected item in batch N does NOT abort batch N+1
6. `onBatchDone` callback invoked once per batch
7. Parallel batch is faster than serial equivalent (timing)
8. `pipeline.parallel_sections_enabled` defaults to false
9. `pipeline.parallel_sections_batch_size` defaults to 4
10. `pipeline.parallel_research_enabled` defaults to false
11. User-provided pipeline values override defaults
12. `runParallelResearchLookups` merges all results
13. Failed lookups are counted, not propagated
14. Per-lookup timeout is enforced

### Tests: 232 total pass, 0 failures
