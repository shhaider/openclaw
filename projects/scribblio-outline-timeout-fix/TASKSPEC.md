# TASKSPEC

## Objective
- Fix the production Scribblios content engine bug where generation stalls and fails at the `outline` phase.

## Deliverables
- Production timeout fix for the `architect`/outline phase.
- Regression test proving missing config values still yield sane outline timeouts.
- Validation against the real failed production run.

## Constraints
- Keep changes minimal and surgical in the live repo.
- Do not expose secrets from `.env` or gateway config.
- Preserve existing unrelated dirty worktree changes.

## Assumptions
- The repeated outline failure is caused by timeout configuration, not invalid pipeline state.
- Restarting `clawcodex-gui.service` is acceptable because the user requested a production fix.

## Risk Class
- Two-way / One-way:
- Notes:
- Two-way door.
- Service restart is reversible and pipeline state is stored on disk.

## Required Capabilities
- capability_group:
- availability_check:
- Local repo edit/test/restart.
- Production journal inspection and targeted pipeline resume.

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

## Acceptance Checks
- check_1:
- check_2:
- The config loader returns `architect_seconds=420` when omitted.
- The real failed run can resume past the prior 180s timeout boundary without outline abort.

## Rollback Plan
- rollback_step_1:
- rollback_step_2:
- Revert the modified files.
- Restart `clawcodex-gui.service` to reload previous behavior.

## Open Questions / Blockers
- None at current scope.

## Optional Writing Fields
- Audience:
- Style/Tone:
- Output Format:
