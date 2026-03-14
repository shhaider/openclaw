# GLOBAL_LEARNINGS.md
# Read by: ALL teams (injected into every team worker prompt) + Claude main session
# Updated by: Claude orchestrator after each merge cycle based on observed patterns

## Purpose
Lessons that apply across ALL teams and ALL projects — not specific to one team's scope.
When something is learned that would help everyone, it goes here.
Team-specific lessons stay in bridge/teams/softspot-N/LEARNINGS.md.

---

## Architecture & Merge Safety

**GL-1: phase_handlers.js is the most dangerous file**
It's modified by ALL teams. Merge conflicts here are guaranteed. Always:
- Never merge two teams' phase_handlers.js changes simultaneously
- After merge: run `node -c skills/newsroom/content_v2/phase_handlers.js` immediately
- Check that ALL handler registrations at bottom of file are preserved

**GL-2: Handler registration is the most common merge casualty**
When merging, check the `handlers = { ... }` export object at the bottom of phase_handlers.js.
Every handler that was registered before the merge must still be registered after.

**GL-3: Post-merge syntax check is mandatory before declaring done**
Run all three: `node -c phase_handlers.js && node -c server.js && node -c app.js`
A syntax error in any of these silently breaks everything.

---

## Testing

**GL-4: Computer-command testing is not the same as human testing**
Running `node --test` tells you if functions work. It does NOT tell you if the GUI is broken.
After any change that touches app.js, style.css, index.html, or server.js:
→ Open the GUI in a browser and click through every affected area like a human would.
→ Visual bugs (overlap, truncation, broken icons) will not appear in any test output.

**GL-5: Test what you changed, plus one level up**
If you changed quote injection: test the quote injection AND run a full pipeline to see the output.
Isolated unit tests pass while integration is broken. Don't stop at unit tests.

---

## Pipeline Architecture

**GL-6: Stage timeouts need to be generous**
research stage: 600s minimum. reasoning_check: 600s minimum. draft: 480s minimum.
LLMs are slow. Timeouts that seem generous will still occasionally trip.

**GL-7: VoiceVault (voice_rag) and KG are now enabled**
voice_rag.enabled = true, kg.enabled = true as of 2026-03-13.
Don't add code that assumes they're disabled.

**GL-8: The pipeline has 36 stages; 33 have working handlers**
Stages without handlers silently skip. If a stage you expected to run didn't: check if it has a handler registered.

---

## Workflow

**GL-9: Don't wait for a long-running process to complete before continuing work**
If your task depends on a long process (KG ingestion, XML parsing, etc.), start the process in background,
note the dependency in your commit message, and continue with everything else.
The orchestrator will re-dispatch work when the background process completes.

**GL-10: Commit early, commit atomically**
Don't accumulate a giant uncommitted diff. Commit each logical change separately.
The orchestrator can only review and merge committed work.

**GL-11: Branch stays in sync with dev-orchestrator**
After each orchestrator merge cycle, your branch is synced to dev-orchestrator.
If you see conflicts: it means you diverged. Always `git merge dev-orchestrator` at the start of each task.

---

## What Claude (Orchestrator) Handles — Don't Duplicate

**GL-12: Worker health is Claude's job**
Claude's health watchdog cron handles: killing duplicate workers, restarting downed workers.
DO NOT add worker health checks or restart logic to your own tasks.

**GL-13: Dispatch and backlog management is Claude's job**
Claude reads MASTER_BACKLOG.md and dispatches next tasks.
DO NOT try to manage other teams' tasks or the master backlog.

**GL-14: Review and merge is Claude's job**
Claude reviews diffs and merges to dev-orchestrator.
DO NOT merge to dev-orchestrator yourself. Push to your branch; Claude handles the rest.

---

## Last Updated
2026-03-13 by Claude Orchestrator (initial population)
