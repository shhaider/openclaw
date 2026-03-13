# TASKSPEC: Fix Tab Bar Layout Overlap Bug

## Priority: CRITICAL
## Complexity: L2
## Component: GUI Frontend (style.css, index.html, app.js)

## Problem Description
When multiple tabs are open in the Scribblios GUI, the toolbar layout control buttons (split view, all panes, left+center, center+right) visually overlap with tab labels in the tab-bar. The user sees broken-looking icons sitting on top of tab text like "Archives".

## Root Cause Analysis
1. The `toolbar-strip` div (containing layout controls) sits directly above `tab-bar` in the DOM
2. The `tab-bar` uses `overflow-x: auto` with `flex: 1 1 60px` on `.tab` elements
3. When many tabs open, tabs compress but the layout buttons from toolbar-strip appear to overlap
4. The `.tab` CSS has `max-width: 200px` and `flex: 1 1 60px` — when space is constrained, tabs shrink below readability
5. The nav-controls (back/forward) and layout-controls compete for the same horizontal space

## Files to Modify
- `/home/claw/clawcodex/skills/newsroom/gui/public/style.css` (lines 175-260 tab-bar, lines 1160-1164 nav-controls, lines 1187+ toolbar-strip)
- `/home/claw/clawcodex/skills/newsroom/gui/public/index.html` (lines 102-131 toolbar-strip, line 180 tab-bar)
- `/home/claw/clawcodex/skills/newsroom/gui/public/app.js` (renderTabs function around line 362)

## Required Fix
1. Ensure toolbar-strip layout buttons NEVER visually overlap tab-bar content
2. Tab-bar should scroll horizontally when tabs exceed available width (currently has overflow-x:auto but tabs flex-shrink prevents scrolling)
3. Change `.tab` from `flex: 1 1 60px` to `flex: 0 0 auto` with a reasonable min-width so tabs don't compress into each other
4. Add proper width constraint to tab-bar area: it should NOT extend under the toolbar buttons
5. Consider moving layout controls to a fixed-position area that doesn't compete with tabs

## Acceptance Criteria
- [ ] Open 6+ tabs simultaneously — no visual overlap
- [ ] Tab labels remain readable when many tabs are open
- [ ] Tab bar scrolls horizontally when tabs exceed space
- [ ] Close (×) buttons on tabs work and don't overlap other tab content
- [ ] Layout control buttons (split/all/left-center/center-right) always visible and separate from tabs
- [ ] Back/forward nav buttons always visible and properly positioned
- [ ] Works at browser widths from 900px to 1920px

## Testing
1. Open Home, Settings, 3 articles, Archives, New Article — total 7+ tabs
2. Verify no visual overlap at any browser width
3. Verify tab scrolling works
4. Verify clicking tabs switches content properly
5. Verify close buttons work
6. Screenshot at 1400px and 1000px widths for proof
