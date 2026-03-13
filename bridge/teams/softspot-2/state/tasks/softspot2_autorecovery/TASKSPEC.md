# TASKSPEC: Pipeline Auto-Recovery System

## Priority: CRITICAL
## Complexity: L3

## Problem
When a pipeline stage fails (timeout, API error, LLM failure), the entire pipeline stops and requires manual restart. The user has requested auto-recovery repeatedly over many sessions.

## Required Implementation

### 1. Stage-Level Retry
In `/home/claw/clawcodex/skills/newsroom/content_v2/phase_handlers.js`:
- Wrap each stage handler execution in a try/catch with configurable retry logic
- Default: 2 retries with exponential backoff (5s, 15s)  
- On final failure: mark stage as failed, log error, but continue to next stage if possible
- Store retry attempts in the run's state so GUI can show retry count

### 2. Pipeline-Level Recovery
In the pipeline runner (find the main orchestrator that calls stages sequentially):
- After a stage fails all retries, check if the stage is "blocking" or "non-blocking"
- Blocking stages (research, draft, outline): pause and notify user via WebSocket
- Non-blocking stages (humor_pass, tone_spacing_review): skip and continue, mark as skipped
- Add a "resume from failed stage" API endpoint: POST /api/projects/:id/resume

### 3. Timeout Configuration
- Current research timeout is 180-360 seconds which is too low for real research
- Increase default timeout to 600 seconds for research stages
- Add per-stage timeout configuration in manifest.js
- Add a watchdog timer that checks if a stage has been running longer than 2x its expected time

### 4. GUI Integration  
- Show retry indicator in pipeline progress bar
- Show "Stage failed - retrying (2/3)" in real-time
- Add "Resume Pipeline" button when pipeline is paused on blocking failure
- Show which stages were skipped vs completed vs failed

### Files to Modify
- skills/newsroom/content_v2/phase_handlers.js (retry logic)
- skills/newsroom/content_v2/manifest.js (timeout config per stage)
- skills/newsroom/gui/server.js (resume endpoint)
- skills/newsroom/gui/public/app.js (retry UI)

### Acceptance Criteria
- [ ] Research stage timeout increased to 600s
- [ ] Failed stages retry 2x before marking failed
- [ ] Non-blocking stages skip on failure, pipeline continues
- [ ] Blocking stages pause pipeline and notify user
- [ ] POST /api/projects/:id/resume works
- [ ] GUI shows retry/skip/failed indicators
- [ ] Pipeline completes even when 1-2 non-blocking stages fail

### Testing
1. Simulate a timeout in research stage - verify retry then recovery
2. Simulate failure in humor_pass - verify skip and continue
3. Verify resume endpoint works after blocking failure
4. Run full pipeline and verify no regressions
