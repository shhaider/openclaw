# PLAN

## Milestones
- [x] M1: Reproduce and diagnose the production outline failure from logs and manifest state.
- [ ] M2: Patch timeout defaults/config and verify with automated test.
- [ ] M3: Restart production service and validate the real failed run resumes correctly.

## Task Graph
- task_id:
  - owner:
  - depends_on:
  - output:

## Verification Commands
- VERIFY_CMD:
- `cd /home/claw/clawcodex && node --test tests/newsroom.content_v2_config_timeouts.test.js`
- `journalctl --user -u clawcodex-gui.service -n 200 --no-pager`

## Rollback Commands
- ROLLBACK_CMD:
- `git -C /home/claw/clawcodex checkout -- skills/newsroom/content_v2/config.js skills/newsroom/content_v2/config.yaml skills/newsroom/gui/server.js tests/newsroom.content_v2_config_timeouts.test.js`
- `systemctl --user restart clawcodex-gui.service`
