# TASKSPEC

## Objective
- Inspect the host incident at `/mnt/HC_Volume_104749342/openclaw-data/host-admin-codex/incidents/20260312T145314Z_memory-pressure.md`.
- Confirm current root filesystem and attached-drive health.
- Safely remediate the memory-pressure condition using only local host state and user-level services.
- If any portion remains unsafe to repair automatically, leave a concrete incident note with next action.

## Deliverables
- Verified health snapshot for `/` and `/mnt/HC_Volume_104749342`.
- Safe remediation steps actually applied on this host.
- Exact list of what was moved to the attached drive, if anything.
- Incident note covering remaining risks, follow-up, and rollback.

## Constraints
- Never print or exfiltrate secrets.
- Prefer moving caches, archives, logs, virtualenvs, benchmarks, and temp data over deleting them.
- Do not modify production application data blindly.
- Work only on local host state and user-level services.

## Assumptions
- Restarting local user-facing dev/UI services is a reversible two-way-door action.
- Active interactive sessions (`codex`, `claude`, tmux-attached shells) should not be interrupted automatically.
- The attached drive is healthy but does not need to be used unless storage pressure is part of the incident.

## Risk Class
- Two-way door.

## Tools / Capabilities Needed
- Linux host inspection commands: `free`, `swapon`, `vmstat`, `df`, `ps`, `systemctl --user`, `loginctl`, `du`.
- Workspace task artifacts under `/home/claw/clawd/projects/host-memory-pressure-20260312`.

## Plan
- Review the incident file and capture a baseline for memory, swap, root usage, and attached-drive usage.
- Identify the largest swap consumers and separate service-managed processes from active interactive sessions.
- Restart only safe user services holding stale swap or memory.
- Re-measure host health and write the incident record.

## Verification
- `free -m`
- `swapon --show`
- `vmstat 1 3`
- `df -h / /mnt/HC_Volume_104749342`
- `systemctl --user show <unit> -p MemoryCurrent -p MemorySwapCurrent`

## Rollback Plan
- Restart any recycled user service again if a fresh process needs to be re-established.
- Review `systemctl --user status` for the touched units and revert to the pre-change service set if required.
