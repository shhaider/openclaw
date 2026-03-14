# DECISIONS

| Date | Decision | Reason | Impact | Rollback |
|------|----------|--------|--------|----------|
| 2026-03-12 | Treat the incident as memory/swap pressure, not storage pressure | `/` was at `61%` and the attached drive at `36%`, both well below incident disk thresholds | Avoided unnecessary filesystem moves | None needed |
| 2026-03-12 | Restart only service-managed user processes first | Service restarts are reversible and avoid touching active operator sessions | Reduced swap without interrupting `codex`, `claude`, tmux, or ssh sessions | Restart the same services again if needed |
| 2026-03-12 | Do not relocate `/home/claw` data during this incident | The problem was not disk pressure, and several heavy paths look like live application or operator data | No risk added from path moves or symlink changes | None needed |
