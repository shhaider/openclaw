# book-planning STATE

status: DONE
commit: 83bda651a
branch: softspot-4-structural
repo: /home/claw/softspot-4-structural

## Summary

Implemented Book Plan generation for the SoftSpot newsroom pipeline (Phase E, P3).

### Deliverables

**`skills/newsroom/content_v2/book_planner.js`**
- `generateBookPlan({ topic, thesis, worldviewPack, cfg, dryRun })` — calls `util.callGatewayLLM` with a structured prompt; returns a validated BookPlan
- `BookPlan` schema: `{ title, logline, acts: [{ name, chapters: [{ num, title, premise, keyPoints[] }] }] }`
- `validateBookPlan(plan)` — validates all required fields and keyPoints count (3-5 per chapter)
- Config flag `pipeline.book_mode_enabled` (default false) — must be true for live LLM calls; dryRun bypasses it
- 3-act structure by default (Setup / Confrontation / Resolution); configurable via `cfg.pipeline.book_acts`
- dryRun mode returns a frozen-then-cloned fixture plan without any LLM call

**`tests/newsroom.book_planner.test.js`**
- 37 tests, all passing
- Coverage: validateBookPlan (valid + 10 invalid cases), dryRun fixture, clone safety, book_mode_enabled gate, topic validation, buildActNames (2/3/5 acts), DEFAULT_ACT_COUNT, chapter structure invariants (sequential nums, 3-5 keyPoints, non-empty premises), buildPrompt content, extractJsonFromResponse (raw/fenced/invalid), LLM call shape (messages array + opts), act count config propagation

### Test run
Tests: 37 passed, 37 total
Time: ~0.24s
