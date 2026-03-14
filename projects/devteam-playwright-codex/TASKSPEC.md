# TASKSPEC

## Objective
- Set up a root-level Playwright smoke and visual test entrypoint for Codex worker GUI checks, and document the exact environment outcome for this session.

## Deliverables
- Attempted `npm install --save-dev @playwright/test` in `/home/claw/clawcodex`
- Proposed root-level `playwright.config.js` for `/home/claw/clawcodex`
- Proposed root-level smoke test at `/home/claw/clawcodex/scripts/test/playwright_smoke.js`
- Setup report at `/home/claw/clawd/projects/devteam-playwright-codex/SETUP_REPORT.md`
- Reusable patch bundle stored in the writable workspace

## Constraints
- Work from `/home/claw/clawd` workspace
- Keep bridge-related behavior backward compatible
- Test changes on Team 5 first when bridge infrastructure is involved
- Do not touch Teams 1-4 bridge scripts
- Use branch `dev-team-7`
- Current sandbox allows writes in `/home/claw/clawd` and denies writes in `/home/claw/clawcodex`
- Current sandbox denies socket connects to `127.0.0.1:*`

## Assumptions
- The requested smoke test should try `http://127.0.0.1:3000` first
- Existing UI routes like `/login`, `/items`, and `/kanban.html` are reasonable follow-up probes
- A generated patch bundle is the correct fallback when direct repo edits are blocked

## Risk Class
- Two-way / One-way:
- Notes:

## Required Capabilities
- capability_group:
- availability_check:
- capability_group: local_repo_read
- availability_check: confirmed for `/home/claw/clawcodex`
- capability_group: local_repo_write
- availability_check: denied by sandbox for `/home/claw/clawcodex`
- capability_group: npm
- availability_check: `npm 10.9.4` present; install attempt timed out
- capability_group: listener_probe
- availability_check: `ss -tlnp` works; socket connect returns `EPERM`

## Source Task (if applicable)
- Source Task: no
- Source Family:
- Preferred Path:
- Fallback Path:
- Provenance Artifact:

## Modules / Work Graph
- module_id:
  - owner:
  - inputs:
  - outputs:
  - verifier:
- module_id: environment_inspection
  - owner: main
  - inputs: workspace bootstrap files, Team 7 learnings, `clawcodex` repo
  - outputs: feasibility and blocker evidence
  - verifier: command outputs recorded in report
- module_id: patch_bundle
  - owner: main
  - inputs: root package.json plus existing Playwright usage under `skills/newsroom/ui`
  - outputs: reusable patch bundle for `clawcodex`
  - verifier: patch file exists and contains expected file additions
- module_id: reporting
  - owner: main
  - inputs: command evidence and patch bundle
  - outputs: `SETUP_REPORT.md`
  - verifier: report includes install attempt, write blocker, and rollback

## Acceptance Checks
- check_1:
- check_2:
- check_1: `SETUP_REPORT.md` exists and records the exact install/write/runtime outcomes
- check_2: A patch bundle exists for the requested `clawcodex` files

## Rollback Plan
- rollback_step_1:
- rollback_step_2:
- rollback_step_1: remove `/home/claw/clawd/projects/devteam-playwright-codex/`
- rollback_step_2: remove the `/home/claw/clawd/projects/devteam-playwright-codex/` reference from `projects/INDEX.md`

## Open Questions / Blockers
- Sandbox denied writes to `/home/claw/clawcodex`
- Sandbox denied runtime connects to local ports during verification

## Optional Writing Fields
- Audience:
- Style/Tone:
- Output Format:
