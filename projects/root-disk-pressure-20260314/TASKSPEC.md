# TASKSPEC

## Objective
- Safely mitigate renewed root filesystem pressure on `/` by relocating heavy, reversible host-user artifacts from root-backed paths onto the attached drive while leaving live production data untouched.

## Deliverables
- Current health snapshot for `/` and `/mnt/HC_Volume_104749342`
- Safe relocation of selected heavy artifacts with original paths preserved via symlink
- Updated incident note with exact actions, remaining blockers, and next action
- Verification evidence showing post-repair disk state

## Constraints
- Never print or exfiltrate secrets
- Prefer relocation over deletion for caches, archives, logs, virtualenvs, benchmarks, and temporary data
- Do not modify production application data blindly
- Work only on local host state and user-level services
- If repair remains unsafe, leave a concrete incident note instead of forcing it

## Assumptions
- Moving repository metadata (`.git`) behind the same original path via symlink is reversible and low-risk for running user services
- The attached drive at `/mnt/HC_Volume_104749342` remains writable throughout the repair
- Live KG databases and WAL files remain unsafe to relocate without maintenance coordination

## Risk Class
- Two-way / One-way:
- Two-way
- Notes: path relocation plus symlink replacement is reversible by removing the symlink and moving the target back to root-backed storage

## Required Capabilities
- capability_group:
- availability_check:
- local shell, filesystem move, disk inspection, user service inspection
- verified via `df`, `du`, `ps`, `systemctl --user`, and access to the attached drive

## Source Task (if applicable)
- Source Task: no
- Source Family:
- Preferred Path:
- Fallback Path:
- Provenance Artifact:

## Modules / Work Graph
- module_id:
  - owner: main
  - inputs: incident file, live disk usage, prior remediation notes
  - outputs: relocation plan and execution
  - verifier: `df -h`, `readlink -f`, `du -sh`
- module_id: remaining-blockers
  - owner: main
  - inputs: post-repair disk health, live process inspection
  - outputs: incident follow-up note
  - verifier: incident file updated with next action

## Acceptance Checks
- check_1:
- check_2:
- `df -h / /mnt/HC_Volume_104749342` shows root usage below the incident warn threshold or clearly documents why not
- Every relocated path resolves to the attached-drive target and remains present at its original location as a symlink

## Rollback Plan
- rollback_step_1:
- rollback_step_2:
- Remove each replacement symlink and move the attached-drive target back to its original root-backed path
- Re-run `df -h /` and `readlink -f <path>` after rollback to confirm restoration

## Open Questions / Blockers
- Whether live KG files under `clawcodex/skills/newsroom/wikimedia_kg/data/` still need a coordinated maintenance window after root pressure is mitigated

## Optional Writing Fields
- Audience:
- Style/Tone:
- Output Format:
