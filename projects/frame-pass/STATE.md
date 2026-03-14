# Frame Pass — Phase 6b STATE

status: DONE
commit: 23b36703d
branch: softspot-3-worldview
repo: /home/claw/softspot-3-worldview (worktree of /home/claw/clawcodex)

## What was implemented

### Enhanced `runFramePass` in `skills/newsroom/content_v2/phase_handlers.js`

**Phase 6b additions:**

1. **Contrarian Guard** — programmatic pre-LLM scan via `scanContrarianGuard()` + `runContrarianGuard()`:
   - Detects over-confident language: `always`, `never`, `definitely`, `absolutely`, `obviously`, `clearly`, `undeniably`, `unquestionably`, etc.
   - Flags sections with `the only way/solution/answer`, `must be`, `can only be`, `there is no other`, etc.
   - Findings injected into LLM context so the agent can soften/qualify flagged claims

2. **Voice Profile input** — reads `inputs/voice_profile.md` (if present); instructs the LLM to reframe sections contradicting the writer's stated voice

3. **frame_changes_log** — written to `state/frame_changes_log.json` after each run:
   - `phase`, `generated_at`, `changes_count`, `flagged_sections[]`, `total_contrarian_flags`, `sections_scanned`, `fallback_used`, `voice_profile_applied`

4. **Tier2 model config** — respects `cfg.models.frame_passer.{model, mode}` (tier2, standard)

5. **Return value** now includes `frame_changes_log` alongside `revised` + `sections_adjusted`

### New test file: `tests/unit/frame_pass.test.js`
- 17 tests, all passing
- Covers: pipeline registration, error conditions, dry-run, contrarian guard detection, voice profile, worldview, output artifacts, result shape
