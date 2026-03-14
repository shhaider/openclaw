# book-cold-read — STATE.md

status: DONE
commit: 28c504097bdcc2c37be4b7500937cf25ff3be0e6
branch: softspot-2-quotes
repo: /home/claw/softspot-2-quotes

## Summary

Implemented hybrid book Cold Read for the SoftSpot newsroom pipeline.

### Files created
- `skills/newsroom/content_v2/book_cold_read.js` — main module
- `tests/newsroom.book_cold_read.test.js` — 33 Jest tests (all passing)

### Key design decisions
- `runBookColdRead({ chapters, worldviewPack, cfg, dryRun })` is the main entry point
- Chapters > 10 → compressed mode (one-sentence + word-count per chapter before LLM call)
- Chapters ≤ 10 → full text in LLM prompt
- Local flagging (no LLM): short chapter (<500 words), voice inconsistency (mixed 1st/3rd person heuristic), missing premise (checks first 300 words for thesis signals)
- Config flag: `pipeline.book_cold_read_enabled` (default `false`)
- `dryRun: true` skips LLM entirely; returns fixture with heuristic flags
- `ColdReadReport` schema validated by `validateColdReadReport(report)`

### Test coverage
33 tests across:
1. Schema validation (10 tests)
2. dryRun mode (4 tests)
3. Compression threshold (4 tests)
4. Short-chapter flagging (3 tests)
5. Voice consistency (2 tests)
6. Premise check (2 tests)
7. LLM-enabled path (5 tests)
8. parseLLMResponse edge cases (3 tests)

completed: 2026-03-14T02:30:00Z
