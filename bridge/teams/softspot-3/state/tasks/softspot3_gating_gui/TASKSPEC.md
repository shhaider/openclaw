# TASKSPEC: User Gating GUI Interface + Full Auto Mode Toggle

## Priority: HIGH
## Complexity: L3

## Problem:
User can't control pipeline gating from the GUI. Gate behavior is config-only.
Also need a Full Auto Mode toggle that:
1. Trend system proposes topics
2. Pipeline runs automatically
3. Publishing goes to draft (never auto-publish)
4. User reviews drafts at their leisure

## Requirements:
1. Add per-stage pause/approval controls in GUI Settings page
2. When pipeline hits a paused gate, show approval dialog in GUI with:
   - Stage name and current output preview
   - Approve/Reject/Edit buttons
   - Notes field
3. Add "Auto Mode" toggle in Settings that:
   - Enables trend watching
   - Auto-starts pipeline on approved topics
   - Stops at gate_5 for human review before publishing
4. Show approval queue in sidebar or Home page

## Files:
- gui/server.js: Add approval API endpoints
- gui/public/app.js: Add gating UI components
- gui/public/index.html: Add settings controls
- content_v2/pipeline_runner.js: Add pause/resume logic
- gui/server.js lines 1012+: Gate behavior config

## Acceptance Criteria:
- [ ] User can toggle per-stage pausing in GUI Settings
- [ ] When pipeline pauses, GUI shows approval dialog
- [ ] User can approve/reject/edit at any gate
- [ ] Auto Mode toggle exists in Settings
- [ ] Auto Mode uses trend system for topic selection
- [ ] Auto Mode stops at gate_5 for human review
