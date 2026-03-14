# PLAN

## Milestones
- [x] M1: Load required workspace and Team 7 context
- [x] M2: Inspect `clawcodex` Playwright/UI state and current sandbox capabilities
- [x] M3: Scaffold the task project under `/home/claw/clawd/projects/devteam-playwright-codex`
- [x] M4: Attempt direct `clawcodex` install and write operations
- [x] M5: Produce a reusable patch bundle and setup report in the writable workspace
- [ ] M6: Apply the patch bundle in a write-capable session and rerun smoke verification

## Task Graph
- task_id:
  - owner:
  - depends_on:
  - output:
- task_id: inspect
  - owner: main
  - depends_on:
  - output: repo state plus sandbox blocker evidence
- task_id: install-attempt
  - owner: main
  - depends_on: inspect
  - output: install result or timeout evidence
- task_id: patch-bundle
  - owner: main
  - depends_on: inspect
  - output: `clawcodex-playwright.patch`
- task_id: report
  - owner: main
  - depends_on: install-attempt, patch-bundle
  - output: `SETUP_REPORT.md`

## Verification Commands
- VERIFY_CMD:
- VERIFY_CMD: `test -f /home/claw/clawd/projects/devteam-playwright-codex/clawcodex-playwright.patch`
- VERIFY_CMD: `test -f /home/claw/clawd/projects/devteam-playwright-codex/SETUP_REPORT.md`
- VERIFY_CMD: `sed -n '1,240p' /home/claw/clawd/projects/devteam-playwright-codex/SETUP_REPORT.md`

## Rollback Commands
- ROLLBACK_CMD:
- ROLLBACK_CMD: `rm -rf /home/claw/clawd/projects/devteam-playwright-codex`
- ROLLBACK_CMD: edit `projects/INDEX.md` to remove the project reference
