# DECISIONS

| Date | Decision | Reason | Impact | Rollback |
|------|----------|--------|--------|----------|
| 2026-03-13 | Relocate only leaf user-level cache/dependency/model paths, not whole application trees | Reduces risk to running services while still reclaiming several GiB | Root usage dropped below threshold without touching production app data | Remove symlink, move target back |
| 2026-03-13 | Do not move `/home/claw/kg_tmp_stash.db` during this turn | File is open by a live Node process from `clawcodex/skills/newsroom/gui`; cross-filesystem relocation would be unsafe without service coordination | Incident is mitigated but not fully root-cause-eliminated | Redirect its storage path to attached drive during maintenance, then move/recreate safely |
