# State

- Root disk pressure identified as home-directory bulk plus temp/log buildup.
- Legacy `server-admin-autopilot.service` points at missing `.openclaw/workspace/tools/server_admin_autopilot.sh`.
- Replacement will live in `scripts/host_admin/` and persist runtime under the attached drive.
- Root pressure is now reduced after relocating large caches/venvs to the attached drive.
- Repaired host autopilot timer/service is active and writing reports under the attached drive.
