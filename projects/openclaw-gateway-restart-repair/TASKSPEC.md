# TASKSPEC

## Objective
- Diagnose the March 13, 2026 OpenClaw gateway crash/restart complaint, fix the restart path, and leave a durable report for OpenClaw operators.

## Deliverables
- Root-cause summary with timestamps.
- Reversible fix that hardens `openclaw-gateway.service` restart behavior.
- Verification evidence after a clean restart.
- Operator-facing incident report in the OpenClaw workspace.

## Constraints
- Do not expose secrets.
- Treat host/service changes as two-way-door operations with rollback steps.
- Do not disturb unrelated services.

## Assumptions
- The user wants the host-fixed state now, not just analysis.
- A systemd drop-in is safer than rewriting the generated unit file.

## Risk Class
- Two-way / One-way:
- Two-way
- Notes:
  - User-service restart and unit override are reversible local changes.

## Required Capabilities
- capability_group:
- `systemd --user`, local journal access, local filesystem edits
- availability_check:
  - Confirmed via `systemctl --user`, `journalctl --user`, and writable user unit directory.

## Source Task (if applicable)
- Source Task: no
- Source Family:
- Preferred Path:
- Fallback Path:
- Provenance Artifact:

## Modules / Work Graph
- module_id:
  - `diagnosis`
  - owner:
    - main
  - inputs:
    - `journalctl --user -u openclaw-gateway.service`
    - `systemctl --user cat/status/show openclaw-gateway.service`
  - outputs:
    - restart-cause summary
  - verifier:
    - restart timeline is consistent with logs
- module_id:
  - `repair`
  - owner:
    - main
  - inputs:
    - current user unit
  - outputs:
    - override file forcing cgroup-wide shutdown
  - verifier:
    - `systemctl --user cat openclaw-gateway.service`
- module_id:
  - `report`
  - owner:
    - main
  - inputs:
    - diagnosis and verification results
  - outputs:
    - incident report in OpenClaw workspace
  - verifier:
    - report file exists and matches final state

## Acceptance Checks
- check_1:
- `openclaw-gateway.service` restarts cleanly and is active after the fix.
- check_2:
  - No new `Found left-over process ... while starting unit` messages appear on the verification restart.

## Rollback Plan
- rollback_step_1:
- Remove `/home/claw/.config/systemd/user/openclaw-gateway.service.d/override.conf`.
- rollback_step_2:
  - Run `systemctl --user daemon-reload && systemctl --user restart openclaw-gateway.service`.

## Open Questions / Blockers
- None.

## Optional Writing Fields
- Audience:
- OpenClaw operator
- Style/Tone:
  - concise incident report
- Output Format:
  - markdown
