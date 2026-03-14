# PLAN

## Milestones
- [ ] M1: Audit wiki dump/KG integration in Scribblios and decide what to change.
- [ ] M2: Audit archive ingestion jobs for workspace/gog/YouTube and resume the right ones.
- [ ] M3: Implement policy/docs/tests and verify end-to-end.

## Verification Commands
- `rg -n "worldview_kg|wikipedia|wiki|gog|youtube|archive" /home/claw/clawcodex /home/claw/clawd`
- Targeted node tests for changed modules
- Service/job status checks after resume

## Rollback Commands
- `git -C <repo> checkout -- <files>`
- `systemctl --user stop <service>` or stop the launched ingest command
