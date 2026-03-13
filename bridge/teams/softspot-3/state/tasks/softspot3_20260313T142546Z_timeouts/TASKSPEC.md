# TASKSPEC: Fix Research and Reasoning Check Timeouts

## Priority: HIGH
## Complexity: L2

## Problem
The research stage and reasoning_check stage time out during pipeline runs. Research was set at 180 seconds (bumped to 360 but still times out). The reasoning check also times out at 360 seconds.

## Root Cause Analysis Required
1. Check the actual timeout configuration for research and reasoning_check stages
2. Identify why they're timing out:
   - Is the LLM taking too long to respond?
   - Are there too many sequential API calls?
   - Is web research hanging on specific URLs?
   - Is the reasoning check processing too much content?

## Requirements
1. Research stage: Set a reasonable timeout (600+ seconds for complex topics)
2. Reasoning check: Set a reasonable timeout (600+ seconds)
3. Add per-stage timeout configuration that's easily adjustable
4. Add progress logging so we can see WHERE in the stage it's timing out
5. If a web fetch hangs, timeout that individual fetch (30 seconds) without killing the whole stage
6. Add streaming progress updates so the user sees what's happening

## Files to Check/Modify
- /home/claw/clawcodex/skills/newsroom/content_v2/manifest.js (stage definitions with timeouts)
- /home/claw/clawcodex/skills/newsroom/content_v2/phase_handlers.js (research and reasoning handlers)
- /home/claw/clawcodex/skills/newsroom/content_v2/pipeline_runner.js (timeout enforcement)

## Acceptance Criteria
- [ ] Research stage completes for topics requiring 5+ web sources
- [ ] Reasoning check completes for articles of 2000+ words
- [ ] Per-stage timeout configuration exists and is documented
- [ ] Individual web fetches timeout without killing the stage
- [ ] Progress logging shows exactly where timeout occurs
