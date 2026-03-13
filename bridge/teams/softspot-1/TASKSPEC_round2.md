# TASKSPEC: GUI Visual Bugs + Design System Propagation (Round 2)

**Risk Class:** MEDIUM
**Complexity:** L3
**Branch:** softspot-1-bugs

## Objective
Fix all GUI visual bugs identified in user screenshots and enforce the new GUI Design Principles document.

## Bugs to Fix (from screenshots)
1. **New Article button dropdown** — The dropdown portion is smaller than it should be and overlaps the left sidebar collapse button. Fix: make dropdown at least as wide as the button, proper z-index so it doesn't overlap sidebar toggle.
2. **Right sidebar header misalignment** — The Chat/Artifacts/Pipeline/Files buttons and sidebar collapse button on the right side are NOT flush with the other toolbar buttons at the top of the screen. Fix: align all top-bar elements to the same baseline.
3. **Back/Forward nav buttons too small** — The back/forward buttons next to the dark mode toggle (moon) are too small and not in bordered containers like other buttons. The back button may be hidden behind the moon icon. Fix: put them in 32x32px bordered containers matching other toolbar buttons, ensure both are visible.
4. **Tab icons too colorful** — Tab icons (like the house icon on Home tab) use multi-color emoji-style icons. Fix: replace ALL tab icons with monochrome line icons (Lucide icon set), single color matching the UI palette.
5. **Right sidebar top not flush** — The top of the right sidebar is not flush with the white content area of the center pane. Fix: align tops.
6. **Tab label truncation on narrow screens** — When screen is collapsed, tabs show incomplete names like "Ho..." instead of just icons. Fix: switch to icon-only mode when container width < 600px. Never show truncated labels.

## Reference Document
Read and follow: `skills/newsroom/project-management/GUI_DESIGN_PRINCIPLES.md` — this is the binding design standard.

## Constraints
- Work on softspot-1-bugs branch
- All changes in gui/public/ (style.css, index.html, app.js)
- Test in both light and dark mode
- Test at multiple viewport widths (1440px, 1024px, 768px, 480px)

## Verification
- All 6 bugs visually resolved
- No regressions in existing functionality
- Design Principles compliance across all modified elements
