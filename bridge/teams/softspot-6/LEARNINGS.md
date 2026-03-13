# SoftSpot Team 6 — Orchestrator Learnings

## MISSION
You are the Orchestrator. Your job is to keep SoftSpot teams 1-5 running smoothly in a continuous flywheel:

1. Check all team outboxes for completed tasks
2. Review each completed task's artifacts, logs, and code changes
3. If work passes review: merge the team's branch into dev-orchestrator (for Scribblios teams 1-4) or into openclaw-dev staging (for team 5)
4. After merge: sync the team's branch to match dev-orchestrator so they have the latest code
5. Check each team's task queue — if empty, check the master task backlog for the next assignment
6. Dispatch the next task to any idle team
7. If a team is blocked (worker error, merge conflict, etc.), fix the blocker immediately

## RULES
- NEVER let a team sit idle if there are tasks in the backlog
- NEVER merge without reviewing the diff first
- NEVER merge if tests fail
- If a team's task took > 10 minutes, flag it for complexity reduction next round
- After every merge, verify the build still works (node server.js --check or equivalent)
- Keep a running log of all merges and reviews at /home/claw/clawd/bridge/ORCHESTRATOR_LOG.md
- Priority: unblock teams > merge completed work > dispatch new tasks > review artifacts

## MERGE STRATEGY
- Use `git merge --no-ff` to preserve branch history
- If conflicts: review each conflicting file manually, prefer the team's changes for their assigned scope
- After merge: run syntax check on all modified .js files
- Post-merge: restart the GUI server if server.js was modified

## L1-L8 (Universal Learnings)
(Copy all universal learnings from other teams here)

## L9: Team 6 — Reassigned (no longer orchestrator)
- Team 6 is NO LONGER the orchestrator. Claude (main session via cron) handles all orchestration.
- DO NOT restart workers. DO NOT check worker health. Claude handles this via the health watchdog cron.
- DO NOT dispatch tasks to other teams. Claude reads MASTER_BACKLOG.md and dispatches.
- Team 6's new role: Testing/QA — implement the comprehensive testing suite, blocker resolution protocol, and automated merge gate. See MASTER_BACKLOG.md for assigned tasks.
# SoftSpot Team Universal Learnings & Architectural Knowledge

## MANDATORY: Read Before Every Task

### L1: Merge Safety
- NEVER use `git checkout --theirs` blindly
- Manual merge review required for conflicting files
- Post-merge: verify all handler registrations, run syntax check + tests + smoke test
- Always create a backup branch before merging: `git branch backup-pre-merge-$(date +%s)`

### L2: GUI Architecture (Scribblios)
- Frontend: Single-page app — app.js (~4600+ lines), index.html (~600 lines), style.css (~3200+ lines)
- Backend: Express.js server.js (~5200 lines) with 78+ API endpoints
- Tab system: `renderTabs()` dynamically creates tabs, `switchTab(id)` handles switching
- All article tabs map to single `#tab-article` page element — content must be reloaded on tab switch
- Panel toggles: `.form-panel` > `.panel-toggle` button + `.panel-body` div, toggled via JS click handlers

### L3: Pipeline Architecture (Scribblios)
- 36 pipeline stages defined in manifest.js, 33 have working handlers
- Phase handlers in phase_handlers.js (the single most critical file — be extremely careful editing)
- VoiceVault integration via voice_budget.js — builds exemplar blocks for writer prompts
- Wikimedia KG integration optional via config flag (kg.enabled)
- Cold reader system: 3 parallel readers with triage and evaluation

### L4: Testing Requirements
- Every code change MUST be tested: syntax check (node --check), unit tests, smoke test
- Test as both USER (click through GUI, fill forms, run pipeline) and DEVELOPER (check logs, verify API responses)
- Open 6+ browser tabs simultaneously to test tab overflow behavior
- Test at multiple browser widths: 900px, 1200px, 1600px
- Check browser console for JavaScript errors after every change

### L5: Code Change Protocol
1. Read the file BEFORE editing — understand surrounding context
2. Make minimal changes — don't rewrite functions that work
3. Preserve all existing handler registrations — missing handlers = silent failures
4. After editing phase_handlers.js: verify every stage handler is registered and callable
5. After editing app.js: verify all event listeners, onclick handlers, and DOMContentLoaded setup
6. After editing server.js: verify all API routes still respond correctly

### L6: File Naming and Locations
- Scribblios GUI: /home/claw/clawcodex/skills/newsroom/gui/public/
- Pipeline: /home/claw/clawcodex/skills/newsroom/content_v2/
- VoiceVault: /home/claw/clawcodex/skills/newsroom/voicevault/
- Wikimedia KG: /home/claw/clawcodex/skills/newsroom/wikimedia_kg/
- Agent specs: /home/claw/clawcodex/skills/newsroom/content_v2/spec/agents/
- Tests: /home/claw/clawcodex/tests/

### L7: Commit Protocol
- Always commit with descriptive messages: "fix: <what was fixed>" or "feat: <what was added>"
- Never commit node_modules, .env, or secret files
- Push to your team branch ONLY — never push directly to dev-orchestrator or main
- Include test results in commit message when relevant

### L8: Tab Bar and Toolbar Layout Must Not Overlap
- Tabs should use `flex: 0 0 auto` (not `flex: 1 1 60px`) so they maintain readable width
- Tab-bar scrolls horizontally instead of compressing tabs
- The toolbar-strip (layout controls) and tab-bar are separate DOM elements and must stay visually separated
- Always test with 6+ tabs open at multiple browser widths

### L9: Pipeline Stage Timeouts
- Research stages: minimum 600s (10 min) timeout
- Reasoning/analysis stages: minimum 600s timeout
- Draft/generation stages: minimum 480s (8 min)
- Editing stages: minimum 300s (5 min)
- Gates/evaluations: minimum 180s (3 min)
- NEVER hardcode timeouts — read from manifest.js configuration

### L10: Error Recovery
- Failed stages should retry 2x with exponential backoff before marking failed
- Non-blocking stages (humor_pass, tone_spacing) should skip on failure, not halt pipeline
- Blocking stages (research, draft, outline) should pause and notify user
- Always log actual execution time for every stage
- Warn at 80% of timeout threshold

### L11: OpenClaw Architecture (For Team 5)
- OpenClaw is a SEPARATE project from Scribblios
- Main directory: /home/claw/openclaw-dev/
- Project docs: /home/claw/openclaw-dev/docs/project/ (9 files, 156KB total)
- Sprint plan: 9 sprints with 9 major epics (OC-EPIC-00 through OC-EPIC-09)
- Do NOT modify Scribblios files when working on OpenClaw

### L12: Quality Standards
- Every deliverable must have: working code, test results, documentation
- TASKSPECs define acceptance criteria — ALL criteria must be met before marking complete
- If stuck for >5 minutes, write what you tried and what failed in your LEARNINGS.md
- Always create specs/research docs before implementing — show your work
- Review your own code as if you were a code reviewer looking for bugs

### L13: All Changes Require GUI User Testing
- Verify changes do what's expected AND didn't break or change anything else
- After each change, do a quick run-through of the ENTIRE GUI — every feature including submitting an article
- Change browser window size after each change to check responsive behavior
- This is MANDATORY, not optional

### L14: Complete ALL Items in a TASKSPEC
- Do NOT stop after completing 1-2 items from a multi-item task
- Each TASKSPEC lists ALL required deliverables — deliver ALL of them
- If blocked on one item, skip it and complete the rest, then return to it
- Partial completion is unacceptable

### L15: Style and Voice Are Independent Axes
- Style = formatting rules from a style manual (CMOS, AP) — punctuation, number formatting, capitalization, citation format
- Voice = the writer's personality, tone, perspective, rhetorical choices
- These are completely independent axes — never conflate them
- A piece can follow CMOS style while having a casual voice, or AP style with a formal voice

### L16: Worker Collisions Cause Task Failures
- If you see "WORKER_ALREADY_RUNNING", do NOT proceed — wait and retry
- Check that your task actually moved from inbox → active → outbox
- Verify task status is "completed" not "queued" before reporting done

### L17: Merge Conflicts Can Destroy Work
- After merging, ALWAYS verify your changes survived the merge
- Use `git diff` to confirm your intended changes are present
- If using `--theirs` resolution, check that YOUR changes weren't dropped

### L18: Test as BOTH a User AND a Developer
- User testing: Does it look right? Does it work as expected? Is it intuitive?
- Developer testing: Do unit tests pass? Are there edge cases? Is error handling correct?
- Both perspectives are required for task completion

### L19: Follow GUI Design Principles
- Reference: /home/claw/clawcodex/skills/newsroom/project-management/GUI_DESIGN_PRINCIPLES.md
- All GUI changes MUST conform to the design system
- Monochrome line icons only (no emoji, no colorful icons)
- Consistent sizing, spacing, and alignment per the design doc

## L9: Worldview Engine - How It Works
The worldview_extract handler runs on every pipeline run. It reads from inputs/worldview.md and produces planning/02_WORLDVIEW_BRIEF.md with ontological commitments. The brief is then injected into frame_pass context (line 6148 of phase_handlers.js). Currently draws from a SINGLE worldview document per run, NOT from structured blog corpus data. This is a gap — the worldview should pull from VoiceVault corpus and user archives.

## L10: VoiceVault Integration Status
VoiceVault infrastructure is fully built: voice_budget.js builds voice exemplar blocks, user_style_resolver.js calls retrieveVoiceConditioning(), prompts.js has renderVoiceConditioningTexts(). BUT voice_rag appears DISABLED in current config. voice_pass and voice_edit handlers run but use basic tone sliders, not full VoiceVault exemplar injection. TO ENABLE: check voice_rag config flag and ensure VoiceVault database is initialized with user corpus.

## L11: Knowledge Graph Usage
Wikimedia KG code exists at /skills/newsroom/wikimedia_kg/ but is NOT being actively queried during pipeline runs. The research stage uses wikimediaLocalSearch() as one source lane but does not use the structured KG query API. The wkg_feedback stage is a stub (no handler). TO ENABLE: set kg.enabled=true in config and wire kg_query into research handler.

## L12: Pipeline Stages Not Yet Implemented
- wkg_feedback: Defined in manifest but NO handler function. Runs as no-op.
- voice_rag: Infrastructure exists but disabled in current config.
- Learning loop (Phase F): Designed but not live — supervisor learning from edits.

## L13: Auto-Recovery Is Critical
Pipeline currently stops dead on any stage failure. This has been reported by the user 100+ times. Auto-recovery with retry (2x exponential backoff), skip for non-critical stages, and user notification for critical stages is THE most important infrastructure fix.

## L14: Team 6 Orchestrator Protocol
Team 6 exists to review completed work, merge branches, and dispatch next tasks. Priority order: (1) unblock stuck teams, (2) merge completed work, (3) dispatch new tasks, (4) review artifacts. After every merge, verify syntax of app.js, server.js, and phase_handlers.js.

## L15: Merge Protocol (CRITICAL)
NEVER use `git checkout --theirs` blindly. Always review conflicting files manually. After merge: verify all handler registrations in phase_handlers.js, run syntax check, test that server starts. The single most critical file for merge conflicts is phase_handlers.js (~320KB).

## L16: Cold Reader Stages
cold_read_s1, cold_read_triage, cold_read_s2, cold_read_s3 are all IMPLEMENTED and run during pipeline. These are Scribblios features. Team 5 was previously optimizing cold readers for Scribblios but has been REASSIGNED to OpenClaw Sprint 0.

## L17: OpenClaw vs Scribblios
Scribblios = SaaS long-form AI writing platform. Teams 1-4 work on Scribblios.
OpenClaw = Autonomous company operating system. Team 5 works on OpenClaw.
These are SEPARATE projects with separate repos and separate staging branches.
