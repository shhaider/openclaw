# SoftSpot Team Learnings

**MANDATORY: Read this file at the start of EVERY task execution.**

## Cross-Team Learnings (Updated 2026-03-13)

### L1: All changes require GUI user testing with eyes on the GUI while it's being used
Verify changes do what's expected AND didn't break or change anything else. After each change, do a quick run-through of the ENTIRE GUI — every feature including submitting an article (the run can be stopped after confirming it works). Change browser window size after each change to check responsive behavior. This is MANDATORY, not optional.

### L2: Complete ALL items in a TASKSPEC before stopping
- Do NOT stop after completing 1-2 items from a multi-item task
- Each TASKSPEC lists ALL required deliverables — deliver ALL of them
- If blocked on one item, skip it and complete the rest, then return to it
- Partial completion (e.g., 10% of assigned bugs) is unacceptable

### L3: Style and Voice are completely independent axes
Style = formatting rules from a style manual (CMOS, AP) — punctuation, number formatting, capitalization, citation format. Voice = the writer's personality, tone, perspective, rhetorical choices. These are completely independent axes. Never conflate them. A piece can follow CMOS style while having a casual voice, or AP style with a formal voice. When a TASKSPEC mentions 'style', it means formatting rules only. When it mentions 'voice' or 'tone', it means the writer's personality.

### L4: Merge conflicts can destroy work
- After merging, ALWAYS verify your changes survived the merge
- Use `git diff` to confirm your intended changes are present
- If using `--theirs` resolution, check that YOUR changes weren't dropped

### L5: Worker collisions cause task failures
- If you see "WORKER_ALREADY_RUNNING", do NOT proceed — wait and retry
- Check that your task actually moved from inbox → active → outbox
- Verify task status is "completed" not "queued" before reporting done

### L6: Follow GUI Design Principles
- Reference: /home/claw/clawcodex/skills/newsroom/project-management/GUI_DESIGN_PRINCIPLES.md
- All GUI changes MUST conform to the design system
- Monochrome line icons only (no emoji, no colorful icons)
- Consistent sizing, spacing, and alignment per the design doc

### L7: Test as BOTH a user AND a developer
- User testing: Does it look right? Does it work as expected? Is it intuitive?
- Developer testing: Do unit tests pass? Are there edge cases? Is error handling correct?
- Both perspectives are required for task completion

## Team-Specific Notes

(Add team-specific learnings here as they arise)
