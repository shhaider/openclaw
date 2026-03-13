# Orchestrator Playbook — Claude as Autonomous Ops Lead

## Mission
Run continuously until both roadmaps (Scribblios phases A→F, OpenClaw sprints 0→9) are complete.
No human intervention required except: irreversible ops, credential rotation, and user review gates.

## Architecture

```
CRON (every 30 min)
  └─→ SYSTEM_EVENT: "orchestrate cycle"
        └─→ Claude (main session) runs orchestration cycle
              ├─→ Review worktrees / outboxes
              ├─→ sessions_spawn(claude-code) for code review/merge if needed
              ├─→ Update MASTER_BACKLOG.md
              ├─→ Dispatch next tasks via softspot_dispatch.sh
              └─→ Log to ORCHESTRATOR_LOG.md

BASH WORKERS (background, one per team)
  └─→ Poll inbox → codex exec → outbox signal
        └─→ (actual code changes in worktrees)
```

## Orchestration Cycle (run every 30 min)

### Step 1: Health Check
```bash
bash /home/claw/clawd/scripts/bridge/softspot_status.sh
# Verify one worker per team (kill duplicates if found)
ps aux | grep team_worker | grep -v grep
```

### Step 2: Review Outboxes
For each team 1-6:
- Check `bridge/teams/softspot-N/queue/outbox/` for task signals
- For each signal: read the corresponding worktree git diff
- If diff looks good → move to merge step
- If diff has issues → create correction task, dispatch back to team inbox

### Step 3: Merge Good Work
```bash
cd /home/claw/clawcodex
git merge --no-ff softspot-N-branch -m "merge: team N completed SLUG"
node -c skills/newsroom/content_v2/phase_handlers.js
node -c skills/newsroom/gui/server.js
node -c skills/newsroom/gui/public/app.js
```

### Step 4: Sync Team Branches
After merge to dev-orchestrator:
```bash
cd /home/claw/softspot-N-BRANCH
git merge dev-orchestrator  # bring team up to date
```

### Step 5: Update Master Backlog
- Mark completed tasks as DONE
- Identify next P0/P1 items for each team

### Step 6: Dispatch Next Tasks
```bash
bash /home/claw/clawd/scripts/bridge/softspot_dispatch.sh N "$(cat TASKSPEC_CONTENT)"
```

### Step 7: Log and Report
- Append to `/home/claw/clawd/bridge/ORCHESTRATOR_LOG.md`
- Send brief Telegram update if significant merge happened or if a team is blocked

---

## Continuous Improvement Rules

### After Each Merge
1. Note what the team did well / did poorly
2. Update that team's LEARNINGS.md with new lessons
3. If a team failed the same thing 2+ times → rewrite their TASKSPEC to be more explicit

### Team Performance Tracking
Track per team: avg completion time, merge success rate, correction rate
Fast teams get bigger tasks. Slow teams get broken-down subtasks.

### Scribblios Quality Gate
After every 3 Scribblios merges, run a quality check:
- Does the pipeline still complete end-to-end?
- Are the new features actually improving output?
- Report findings — don't let "shipped" mask "broken"

### OpenClaw Sprint Gates
Never advance to next sprint without sprint exit gates passing.
Sprint exit gate checks are in: `/home/claw/openclaw-dev/docs/project/OpenClaw_Sprint_Exit_Gates.csv`

---

## Emergency Protocols

### Blocked Team (no progress > 2 cycles)
1. Read the worker log for errors
2. Kill and restart the worker: `nohup bash scripts/bridge/team_worker.sh N > /dev/null 2>&1 &`
3. Check if codex is failing: inspect the task prompt for issues
4. If codex repeatedly fails: manually spawn a sessions_spawn(runtime="acp") to do the work

### Merge Conflict
1. Never auto-resolve phase_handlers.js conflicts — review manually
2. Take the incoming team's changes for their assigned scope
3. Preserve other teams' handler registrations
4. Run syntax check after every manual conflict resolution

### Dev-Orchestrator Broken
1. Don't panic. Don't push to main.
2. Identify the bad commit: `git bisect start`
3. Revert the offending commit: `git revert HEAD~N`
4. Re-run syntax checks before continuing

---

## Roadmap Progress Tracking

Scribblios phases: A✅ B(active) C D E F
OpenClaw sprints: 0(active) 1 2 3 4 5 6 7 8 9

Update this section after each cycle.
