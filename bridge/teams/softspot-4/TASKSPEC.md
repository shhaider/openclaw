# TASKSPEC: SoftSpot 4 — Structural Fixes + Word Count Assessment

**Risk Class:** HIGH
**Complexity:** L3
**Branch:** softspot-4-structural
**Worktree:** /home/claw/softspot-4-structural

## Objective
Fix structural quality issues in the pipeline's output: bad transitions, artificial section labeling, word count assessment, and writer prompting that causes LLM confusion.

## Deliverables

### 1. Writer Prompting Fix (Upstream)
- PROBLEM: Telling the writer "you are writing section X, the previous sections were Y" muddles their thinking and creates awkward transitions like "the next section of this story will confront directly"
- FIX: Change writer prompt to: "This is what came before [content]. This is what comes next [outline]. Write the best version of what fits between these two."
- Remove all references to "section" numbering in the writer's prompt context
- The writer should think in terms of narrative flow, not section assembly

### 2. Transition Quality Rules
- Add to the editor/cold reader evaluation: "No transition is better than a terrible transition"
- Flag any transition that promises a payoff in fewer than 500 words
- Flag any use of "the next section" or "in the following section" when the referenced content is < 500 words
- Add a rule: never call something a "section" if it's going to be < 500 words

### 3. Word Count Assessment System
- After the draft is complete, run an extend/don't-extend analysis
- Keep the BEST version of the "bloated" draft (pre-trimming) alongside the trimmed version
- Analysis should answer:
  - What would be gained by keeping current length?
  - What would be gained by extending (and to what length)?
  - Is there a topic that was only briefly touched that deserves its own expanded section?
- Present both versions to the user with the analysis

### 4. Versions Storage
- Store bloated draft as a version (e.g., `versions/extended/`)
- Store trimmed draft as the primary output
- GUI should show both with a toggle or dropdown
- The extend analysis should be stored as `assembly/09_EXTEND_ANALYSIS.md`

## Constraints
- Writer prompt changes must not break existing pipeline flow
- Word count analysis must not add >30 seconds to pipeline runtime
- Both versions must pass through the same editing chain

## Verification
- Run pipeline and verify writer prompt no longer contains "you are writing section X"
- Check output for absence of "the next section will..." type transitions
- Verify both extended and trimmed versions exist after pipeline completion
- Verify extend analysis document is generated
