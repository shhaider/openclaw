# TASKSPEC: SoftSpot 3 — Worldview Integration + Synthetic User Cold Reader

**Risk Class:** HIGH
**Complexity:** L3
**Branch:** softspot-3-worldview
**Worktree:** /home/claw/softspot-3-worldview

## Objective
Make the user's worldview explicitly influence how articles evaluate evidence, and create a synthetic version of the user as one of the cold readers.

## Deliverables

### 1. Worldview-to-Architect Pipeline
- Load the user's worldview document (from `reference/worldview_brief.md` or profile)
- Extract the most relevant dimensions for the current article's topic
- Pass these to the Architect agent with explicit instructions: "The user's worldview should color the EVALUATION of evidence, not the fair portrayal of facts"
- Architect tells the Writer WHEN and WHERE to apply worldview dimensions
- Include the user's synthetic answers (from worldview interview) as examples of their thinking style

### 2. Synthetic User Cold Reader
- Create a new cold reader persona: "Synthetic Author" 
- Inject the most relevant parts of the user's worldview into this reader's prompt
- Ask: "If YOU were writing this article with this brief (topic, word count, form, audience, sources), how would you change it?"
- This reader should evaluate from the user's perspective, not a generic reader's
- Their feedback should carry higher weight in the final edit

### 3. Evidence Ladder Integration
- The pipeline should follow an evidence ladder / investigative reveal stages approach
- After presenting evidence fairly, the worldview should inform the critique/evaluation
- Make this explicit in the architect's planning phase

## Constraints
- Worldview must NEVER color the fair portrayal of facts — only the evaluation
- Synthetic user cold reader is IN ADDITION to existing cold readers, not a replacement
- Must work even if user has no worldview document (graceful fallback)

## Verification
- Run pipeline with worldview integration on a test article
- Compare output with/without worldview — evaluation sections should differ
- Synthetic user cold reader feedback should reflect the user's documented thinking style
- Verify fair portrayal of facts is maintained (no bias in reporting sections)
