# TASKSPEC: Fix Stage Timeout Configuration

## Priority: HIGH  
## Complexity: L2

## Problem
The reasoning_check stage times out at 360 seconds. Research stages time out at 180 seconds. These are too low for real LLM-powered analysis. User has reported this issue repeatedly.

## Required Fix

### 1. Audit All Stage Timeouts
In manifest.js, check every stage's timeout configuration. Set reasonable defaults:
- research: 600s (10 min) - needs time for multi-API calls
- reasoning_check: 600s (10 min) - complex LLM reasoning
- draft: 480s (8 min) - long-form generation
- All editing stages: 300s (5 min)
- Gates/evaluations: 180s (3 min)
- cold_read stages: 300s (5 min)

### 2. Add Timeout Configuration
If manifest.js doesn't have per-stage timeout config, add it:
```javascript
{ id: 'research', timeout: 600000, ... }
{ id: 'reasoning_check', timeout: 600000, ... }
```

### 3. Fix the Timeout Handler
Find where timeouts are enforced in phase_handlers.js or the pipeline runner.
- Ensure timeout is read from manifest config, not hardcoded
- Add logging when a stage approaches 80% of its timeout
- Log actual execution time for every stage

### Files to Modify
- skills/newsroom/content_v2/manifest.js
- skills/newsroom/content_v2/phase_handlers.js

### Acceptance Criteria
- [ ] No stage has a timeout below 180s
- [ ] Research and reasoning_check have 600s timeout
- [ ] Timeouts are configurable per-stage in manifest
- [ ] Execution time logged for every stage
- [ ] Warning logged at 80% timeout threshold

### Testing
1. Run a full pipeline and verify no timeouts on normal articles
2. Check logs show execution times for all stages
3. Verify timeout config is read from manifest, not hardcoded
