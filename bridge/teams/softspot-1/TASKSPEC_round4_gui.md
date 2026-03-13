# TASKSPEC: GUI Visual Bug Fixes — COMPLETE ALL 6 ITEMS

**Priority:** CRITICAL
**Complexity:** L3
**Team:** SoftSpot 1
**Round:** 4

## MANDATORY PRE-READING
Before starting ANY work, read these files:
1. /home/claw/clawcodex/skills/newsroom/project-management/GUI_DESIGN_PRINCIPLES.md
2. /home/claw/clawcodex/skills/newsroom/project-management/GUI_DESIGN_REFERENCE.md
3. /home/claw/clawd/bridge/teams/softspot-1/LEARNINGS.md

## FILES TO MODIFY
- `/home/claw/clawcodex/skills/newsroom/gui/public/app.js`
- `/home/claw/clawcodex/skills/newsroom/gui/public/index.html`
- `/home/claw/clawcodex/skills/newsroom/gui/public/style.css`

## BUG LIST — COMPLETE ALL 6

### Bug 1: Tab Icons Must Be Monochrome Line Icons
**Current:** Colorful emoji icons (house emoji, pencil emoji, gear emoji, etc.)
**Required:** Monochrome SVG line icons in the same style as all other toolbar buttons
**Acceptance criteria:**
- Replace ALL tab icons with SVG line icons (Lucide icon set or similar)
- Single color matching the UI palette (#cbd5e0 default, lighter on active)
- Icons should be 16x16px or 18x18px, consistent with toolbar buttons
- NO emoji characters anywhere in tab labels
- Test: All tabs display monochrome icons that match the toolbar button style

### Bug 2: Back/Forward Navigation Buttons Too Small
**Current:** Tiny back/forward arrows next to the moon/theme toggle, no visible borders
**Required:** Same size and style as all other toolbar buttons
**Acceptance criteria:**
- Back and forward buttons in bordered containers (matching other toolbar buttons)
- Icon size 18x18px (matching other toolbar icons)
- Both buttons visible (back button currently hidden behind moon icon)
- Proper spacing between buttons and moon/theme toggle
- Test: Nav buttons are visually same size/style as other toolbar buttons

### Bug 3: Right Sidebar Buttons Misaligned
**Current:** Chat, Artifacts, Pipeline, Files buttons not flush with top toolbar
**Required:** Flush with all other buttons at the top of the screen
**Acceptance criteria:**
- Right sidebar toggle buttons (chat, artifacts, pipeline, files) aligned with top toolbar row
- Same vertical position as left-side buttons
- Consistent padding and margins
- Test: All top-row buttons form a single horizontal line

### Bug 4: Tab Names Truncated on Narrow Screens
**Current:** When screen is narrow, tabs show incomplete names (e.g., "Home", "Edi...")
**Required:** On narrow screens, tabs show ONLY icons, no text
**Acceptance criteria:**
- Add CSS media query: below 1200px width, tabs show icon-only mode
- Tab text hidden, only SVG icon visible
- Tab width reduced to icon + padding only
- Tooltip on hover shows full tab name
- Test: Resize browser to 1024px — tabs show only icons, no truncated text

### Bug 5: Sidebar Top Not Flush with Main Panel
**Current:** Right sidebar top edge not aligned with the white content area
**Required:** Sidebar top edge flush with main panel content area
**Acceptance criteria:**
- Right sidebar `.sidebar-panel` top edge aligns with `.main-content` top edge
- No gap or offset between sidebar and main content area
- Consistent across all screen widths
- Test: Visual alignment verified at 1920px, 1366px, and 1024px widths

### Bug 6: Sidebar Collapse Button Overlap
**Current:** "Start Scribbling" button area overlaps with the left sidebar collapse button
**Required:** No overlap, proper spacing between all elements
**Acceptance criteria:**
- Left sidebar collapse/expand button has clear spacing from other elements
- "Start Scribbling" button does not overlap any other buttons
- All buttons clickable without accidentally triggering adjacent buttons
- Test: Click each button individually — no unintended triggers

## TESTING REQUIREMENTS
After ALL 6 bugs are fixed:
1. Load the GUI in a browser at http://localhost:3100
2. Verify each bug fix visually at 1920px width
3. Verify each bug fix visually at 1366px width
4. Verify each bug fix visually at 1024px width
5. Check that no existing functionality is broken
6. Run any existing unit tests
7. Commit all changes with descriptive commit message

## DO NOT STOP AFTER ONE BUG
You must fix ALL 6 bugs in this single task execution. Do not mark complete until all 6 are verified.
