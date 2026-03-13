# TASKSPEC: Orchestrator Cycle

## Objective
Run one full orchestration cycle:

1. Check teams 1-5 for completed work in their outboxes
2. For each completed task:
   a. Read the task's artifacts and logs
   b. Review the git diff of their branch vs dev-orchestrator
   c. If acceptable: merge into dev-orchestrator
   d. If issues found: create a fix task and put it back in their inbox
3. After all merges: sync each team's branch to match dev-orchestrator
4. Check master backlog for next tasks to dispatch
5. Report status to /home/claw/clawd/bridge/ORCHESTRATOR_LOG.md

## Team Branches
- Team 1: softspot-1-bugs (Scribblios)
- Team 2: softspot-2-quotes (Scribblios)
- Team 3: softspot-3-worldview (Scribblios)
- Team 4: softspot-4-structural (Scribblios)
- Team 5: softspot-claw-dev (OpenClaw at /home/claw/openclaw-dev)
- Staging: dev-orchestrator (main dev branch)

## Post-Merge Verification
After each merge:
- `node -c skills/newsroom/gui/public/app.js` (syntax check)
- `node -c skills/newsroom/gui/server.js` (syntax check)
- `node -c skills/newsroom/content_v2/phase_handlers.js` (syntax check)
