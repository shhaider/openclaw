# Message #3828 — Organized Todos
## Source: Syed, 2026-03-13 17:15 UTC

---

## ANSWER NOW (in this reply)
- [ ] Clarify tier 4/5 design: immediate answer + background diff-check, only post if substantially different
- [ ] Explain dev-orchestrator rounds status: why aren't subsequent rounds merged?
- [ ] Explain current task/project system and whether it's robust
- [ ] Explain how to prevent missing items in long messages (and implement the todo-parse pattern he just described)

## DO NOW (this session)
- [ ] Unblock Team 1: dispatch new tasks immediately, don't wait for wiki KG
- [ ] Check Kanban board: find it, add new teams, verify it works
- [ ] Reconcile Scribblios phases vs what's actually done already
- [ ] Reassign Team 6 to roadmap tasks (not orchestrator)
- [ ] Update tier 4/5 implementation to match correct design

## BUILD / DESIGN (spawn or schedule)
- [ ] Wiki KG background automation: shell process + monitor cron + re-inject to Team 1 backlog when done
- [ ] Blocker review protocol: auto-solve or escalate to user for brainstorm
- [ ] Comprehensive GUI testing suite: human-style click-through of ENTIRE app per round
- [ ] 12-phase testing pipeline: synthesized real inputs, calls every API once, reads final output
- [ ] Automated merge gate: test→dev (passes testing) → test again → prod gate (human only, for now)
- [ ] Message → todo parse system: force-organize long messages into todos before acting

## ROADMAP UPDATES
- [ ] OpenClaw: add early memory upgrade sprint (before Sprint 3, not after)
- [ ] Scribblios: update MASTER_BACKLOG.md to reflect what's actually done vs planned
- [ ] Add Team 6 (now freed) to other backlog items
- [ ] Update Kanban board with all teams and current status

## PROCESS CHANGE (implement today)
- [ ] Add to AGENTS.md: "For any message with 5+ distinct topics, parse into numbered todo list and write to projects/msg-MSGID-todos.md BEFORE replying. Reference the list in the reply."
