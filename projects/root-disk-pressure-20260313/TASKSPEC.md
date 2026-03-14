# TASKSPEC

## Objective
- Safely mitigate root filesystem pressure on `/` by relocating heavy, reversible user-level artifacts from `/home/claw` to the attached drive while avoiding production application data.

## Deliverables
- Current disk health assessment for `/` and `/mnt/HC_Volume_104749342`
- Safe relocation of selected heavy artifacts with symlinks preserved at original paths
- Updated incident note with actions, residual risk, and next action
- Verification evidence and rollback steps

## Constraints
- Never print or exfiltrate secrets
- Prefer relocation over deletion for caches, archives, logs, virtualenvs, benchmarks, and temp data
- Do not modify production application data blindly
- Work only on local host state and user-level services
- If a repair is unsafe, leave a concrete incident note instead

## Assumptions
- The attached drive is writable and has sufficient free space
- Symlinking relocated cache/dependency paths back to their original locations is an acceptable reversible repair for user-level workloads
- Active production data stores should remain on root unless a controlled maintenance window is available

## Risk Class
- Two-way / One-way:
- Two-way
- Notes: relocation + symlink changes are reversible by moving the targets back to their original paths

## Required Capabilities
- capability_group:
- local shell, filesystem move, disk inspection
- availability_check: `df`, `du`, `findmnt`, `lsof`, and writable attached volume confirmed

## Source Task (if applicable)
- Source Task: no
- Source Family:
- Preferred Path:
- Fallback Path:
- Provenance Artifact:

## Modules / Work Graph
- module_id:
  - owner: main session
  - inputs: incident file, live disk metrics, candidate artifact sizes, process usage checks
  - outputs: relocated artifacts, updated incident note, verification evidence
  - verifier: `df`, `du`, `readlink`, `systemctl --user --failed`

## Acceptance Checks
- `df -h / /mnt/HC_Volume_104749342` shows root usage back under incident thresholds
- Relocated paths resolve to attached-drive targets via `readlink -f`
- Incident note records the exact change set and remaining unsafe items

## Rollback Plan
- Remove each replacement symlink and move the attached-drive target back to its original path
- Re-run `df -h /` and spot-check the original paths after rollback

## Open Questions / Blockers
- Live file `/home/claw/kg_tmp_stash.db` remains on root because it is open by a running Node process and requires a controlled redirect/restart to move safely

## Optional Writing Fields
- Audience:
- Host admin/operator
- Style/Tone: concise, operational
- Output Format: incident summary with exact paths and rollback
