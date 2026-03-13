# TASKSPEC: Primary Form + Subform Selection (Round 2)

**Risk Class:** MEDIUM  
**Complexity:** L3
**Branch:** softspot-4-structural

## Objective
Add the ability to choose a primary form PLUS a subform in the article creation workflow.

## Current State
The article creation form (Home page) has a single dropdown "Form 1: Investigative Narrative" for article form selection.

## Required Changes
1. **Primary Form dropdown** — Keep the existing form dropdown but label it "Primary Form"
2. **Subform dropdown** — Add a second dropdown below it labeled "Subform (optional)" that shows complementary subforms based on the primary form selected
3. **Form definitions** — Create/extend the form definition system to support parent-child form relationships. Each primary form should define which subforms are compatible.
4. **Pipeline integration** — The selected primary form + subform must flow into the pipeline config so the architect and writer agents know both the main structure and the subform characteristics
5. **Subform examples:** If primary = "Investigative Narrative", subforms might include: "Profile Focus", "Timeline-Driven", "Issue Analysis", etc.

## Reference
- Read `skills/newsroom/project-management/GUI_DESIGN_PRINCIPLES.md` for UI standards
- Check existing form handling in server.js and app.js

## Constraints
- Work on softspot-4-structural branch
- Must be backward compatible (articles without subform still work)
- Subform is optional, not required
