# TASKSPEC: SoftSpot 1 — Big Bugs & Regressions

**Risk Class:** HIGH
**Complexity:** L3
**Branch:** softspot-1-bugs
**Worktree:** /home/claw/softspot-1-bugs

## Objective
Fix all remaining high-severity bugs that impact pipeline output quality or system stability.

## Deliverables
1. Fix jest runner configuration so all 25 test suites pass via `npx jest` (currently only pass with `node --test`)
2. Fix Wikipedia KG re-ingestion — 510K empty page directories need full XML re-parse of the 25GB dump
3. Fix Wikiquote page titles — repair script loaded generic titles (Page_10594) instead of actual article titles
4. Audit all editing passes in phase_handlers.js for the same chain propagation bug pattern fixed in coherence_edit
5. Fix any remaining scraping 403 errors not caught by the UA rotation fix

## Constraints
- Do NOT modify main branch — work only on softspot-1-bugs
- All fixes must have corresponding tests
- Run full test suite after each fix

## Verification
- `node --test tests/newsroom.*.test.js` — all pass
- `npx jest tests/newsroom --no-coverage` — all pass (this is the new requirement)
- No regressions in existing functionality
