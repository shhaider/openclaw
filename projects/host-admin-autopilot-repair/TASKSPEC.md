# TaskSpec

## Objective
Repair and replace the broken host-level server admin autopilot so it can monitor root disk and attached-drive health, perform safe remediation, wake Codex for bounded host repair work, and send Telegram alerts when user action such as disk expansion is needed.

## Deliverables
- Host admin scripts under `scripts/host_admin/`
- Repaired `server-admin-autopilot.service` and `.timer`
- Attached-drive-aware Codex wake prompt path
- Telegram alert path through the live OpenClaw CLI
- Smoke tests proving remediation, Codex wake, and Telegram invocation logic

## Constraints
- Never print secrets.
- Keep runtime logs/state on the attached drive.
- Prefer moving caches, archives, and large artifacts to the attached drive over deleting them.
- Do not rely on dead legacy `.openclaw/workspace/tools/*` paths.

## Assumptions
- User-level systemd services are the correct control plane here.
- `codex exec` and `openclaw message send` are the live wake/alert entrypoints.

## Risk Class
Two-way door for file moves with symlinks and user-level systemd changes.

## Verification
- Shell smoke test with stub `codex` and `openclaw`
- Real `codex exec` smoke
- Real `openclaw message send` smoke
- `systemctl --user` status for repaired timer/service

## Rollback
- Restore original `server-admin-autopilot.service` / `.timer`
- Remove `scripts/host_admin/`
- Remove symlinks and move relocated paths back if needed
