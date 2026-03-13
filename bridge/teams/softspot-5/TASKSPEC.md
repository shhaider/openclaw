# TASKSPEC: SoftSpot 5 — Cold Reader Optimization + Evaluation System

**Risk Class:** MEDIUM
**Complexity:** L3
**Branch:** softspot-5-coldreader
**Worktree:** /home/claw/softspot-5-coldreader

## Objective
Analyze whether the 3 cold reader variants are necessary, create gender-skewed synthetic tests, and build the standardized evaluation pipeline.

## Deliverables

### 1. Cold Reader Data Analysis
- Review all existing cold reader outputs across completed projects
- For each project: compare the 3 cold reader versions' feedback
- Determine: are specific cold reader avatars better for specific article types?
- Document findings in a structured report

### 2. Gender-Skewed Synthetic Tests
- Create synthetic test articles that are skewed in how a woman or man would perceive them
- Run all 3 cold reader variants on these test articles
- Compare how cold reader feedback differs
- Analyze how each variant affects the final draft differently
- Consider: how does this depend on what the user is trying to accomplish?

### 3. Cold Reader Feedback Integration
- Currently: are we combining 3 readers' feedback into one final edit? If so, document the mechanism
- If we have 3 separate finalish edits from each reader: expose those in the GUI
- Allow the user to see which cold reader made which suggestion

### 4. Standardized Evaluation Pipeline
- Integrate the DRAFT_EVALUATION_TEMPLATE.md into the pipeline as an automated scoring step
- Run after the final edit, before packaging
- Score across all 7 categories (Structural, Worldview, Quotes, Technical, Style, Word Count, Pipeline Bugs)
- Store evaluation as `assembly/10_EVALUATION_SCORECARD.json`
- Display scores in the GUI draft chain viewer

## Constraints
- Cold reader analysis must use EXISTING data — don't run new pipelines just for analysis
- Synthetic tests should be minimal (2-3 articles max) to conserve API credits
- Evaluation scoring must not block pipeline completion (informational only)

## Verification
- Cold reader analysis report exists with clear recommendations
- At least 2 synthetic gender-skewed test articles created and analyzed
- Evaluation scorecard appears in draft chain viewer for completed projects
- All 7 scoring categories produce meaningful scores (not all 5s or all 3s)
