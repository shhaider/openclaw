# TASKSPEC

## Objective
- Inspect the `2026-03-12T14:53:18Z` memory-pressure incident, verify current root and attached-drive health, and apply the smallest safe host-local remediation that brings swap pressure back below the incident threshold.

## Deliverables
- Verified snapshot of `/`, `/mnt/HC_Volume_104749342`, RAM, swap, and dominant user-level memory consumers.
- Reversible remediation steps executed on local host state and user-level services only.
- Incident notes capturing what changed, what moved to the attached drive, residual risk, and rollback.

## Constraints
- Never print or exfiltrate secrets.
- Prefer moving caches, archives, logs, virtualenvs, benchmarks, and temp data to the attached drive over deleting them.
- Do not modify production application data blindly.
- Work only on local host state and user-level services.
- If repair is unsafe or requires storage expansion, leave a clear incident note instead of forcing a risky change.

## Assumptions
- The attached drive remains healthy and writable but is not the direct cause of this incident because both `/` and the attached volume are below warning thresholds.
- The incident is a two-way door if handled through service restarts and a controlled swap reset because both are reversible local operations.
- Restarting an idle user-level web service is acceptable when no active client connections are present.

## Risk Class
- Two-way / One-way:
- Two-way
- Notes: Planned actions are limited to restarting idle user services and, if needed, refreshing `/swapfile` with passwordless local `sudo`.

## Required Capabilities
- capability_group:
- host inspection, user-level systemd control, attached-volume inspection, optional passwordless local sudo
- availability_check: attached drive mounted and writable; `systemctl --user`, `free`, `df`, `swapon`, `ss`, and `sudo -n` available

## Source Task (if applicable)
- Source Task: no
- Source Family:
- Preferred Path:
- Fallback Path:
- Provenance Artifact:

## Modules / Work Graph
- module_id:
  - owner: main
  - inputs: incident file, live host metrics, service state
  - outputs: current incident assessment, repair decision, report artifacts
  - verifier: post-change memory/swap and service checks
- module_id: live-health
  - owner: main
  - inputs: `free -m`, `df -h`, `vmstat`, `systemctl --user show`, `ss`
  - outputs: root/attached-drive status and dominant pressure sources
  - verifier: consistent metrics across commands
- module_id: heavy-home-scan
  - owner: delegated explorer
  - inputs: `/home/claw` size scan
  - outputs: relocation candidates and production-data exclusions
  - verifier: `du` evidence
- module_id: remediation
  - owner: main
  - inputs: service idle check, swap capability check
  - outputs: targeted service restart and optional swap refresh
  - verifier: incident thresholds rechecked after stabilization

## Acceptance Checks
- check_1:
- `/` remains below the incident warning threshold and attached drive remains healthy.
- Swap usage falls below the incident warning line, or the report states clearly why a full repair was unsafe.
- check_2:
- Every local change has a concrete rollback step.

## Rollback Plan
- rollback_step_1:
- Restart any intentionally restarted user service again if it fails to recover cleanly.
- rollback_step_2:
- Re-enable `/swapfile` with `sudo swapon /swapfile` if a swap refresh partially fails; if necessary, reboot during a maintenance window to restore the prior state.

## Open Questions / Blockers
- Whether the current Ollama runner unloads on its own quickly enough to avoid an explicit swap refresh.
- Whether user-service restarts alone materially reduce swap, or if stale swapped pages require `swapoff/swapon`.

## Optional Writing Fields
- Audience:
- Host operator
- Style/Tone: concise, operational
- Output Format: remediation summary with exact changes, moved-path summary, residual risk, and rollback
