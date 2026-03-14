# DECISIONS

| Date | Decision | Reason | Impact | Rollback |
|------|----------|--------|--------|----------|
| 2026-03-14 | Prefer relocating large `.git` directories instead of active runtime data | `clawcodex/.git` dominates remaining root usage and is safer to move than live databases or node runtime paths | Reclaims large root capacity with low service risk while preserving repository behavior via symlink | Remove symlink and move `.git` directory back to the original repo |
| 2026-03-14 | Leave live KG database and WAL files untouched during this repair | Prior incident notes and current service state indicate they are owned by running Node processes | Incident can be mitigated without risking active application data; follow-up still needed if they keep growing | Coordinate maintenance, stop owner, then checkpoint/relocate safely |
