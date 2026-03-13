# TASKSPEC: Pipeline Auto-Recovery System

## Priority: CRITICAL
## Complexity: L3

## Problem
When a pipeline stage fails (timeout, error, crash), the entire pipeline stops and requires manual restart. The user has asked for this fix REPEATEDLY — it must auto-recover.

## Requirements
1. When any pipeline stage fails, the system should:
   a. Log the failure with full details (stage name, error message, duration, attempt number)
   b. Automatically retry the failed stage up to 2 times with exponential backoff
   c. If still failing after retries, skip that stage and continue to the next stage (if possible)
   d. If the stage is critical (cannot be skipped), pause and notify the user via the GUI chat
   e. NEVER leave the pipeline in a stuck state — always either retry, skip, or notify

2. The retry logic should be configurable:
   - Max retries per stage (default: 2)
   - Backoff multiplier (default: 1.5x)
   - Base timeout for each stage type
   - List of critical/non-skippable stages

3. Add a "Pipeline Health" indicator in the GUI that shows:
   - Current stage and progress
   - Any retries in progress
   - Failures that were auto-recovered

## Files to Modify
- /home/claw/clawcodex/skills/newsroom/content_v2/pipeline_runner.js (or equivalent orchestrator)
- /home/claw/clawcodex/skills/newsroom/content_v2/phase_handlers.js (error handling per stage)
- /home/claw/clawcodex/skills/newsroom/gui/server.js (health endpoint)

## Acceptance Criteria
- [ ] Pipeline auto-retries on failure (verified with test)
- [ ] Exponential backoff between retries
- [ ] Non-critical stages can be skipped after max retries
- [ ] Critical stages pause and notify user
- [ ] Pipeline never gets stuck in unrecoverable state
- [ ] Recovery events logged for debugging
