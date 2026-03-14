# PLAN

## Milestones
- [x] M1: Read incident context and current root + attached-drive health
- [x] M2: Identify safe heavy root-backed artifacts still on `/home/claw`
- [x] M3: Relocate selected artifacts to attached storage with symlinks
- [x] M4: Verify disk health and document remaining blockers

## Task Graph
- task_id:
  - owner: main
  - depends_on: M1
  - output: live usage snapshot and relocation candidates
- task_id: relocate-git-metadata
  - owner: main
  - depends_on: M2
  - output: attached-drive relocation roots plus replacement symlinks
- task_id: verify-and-report
  - owner: main
  - depends_on: relocate-git-metadata
  - output: verified disk state and incident report update

## Verification Commands
- VERIFY_CMD: df -h / /mnt/HC_Volume_104749342
- VERIFY_CMD: readlink -f /home/claw/clawcodex/.git /home/claw/openclaw-live-dev/.git /home/claw/openclaw-dev/.git
- VERIFY_CMD: du -sh /mnt/HC_Volume_104749342/openclaw-data/host-relocated/home-claw/relocated-20260314T050300Z_root-disk-pressure/repo-metadata/*/.git
- VERIFY_CMD: for repo in /home/claw/clawcodex /home/claw/openclaw-live-dev /home/claw/openclaw-dev; do printf '%s -> ' \"$repo\"; git -C \"$repo\" rev-parse --git-dir; done
- VERIFY_CMD: systemctl --user --no-pager --no-legend --plain --type=service --state=running | rg 'clawcodex|openclaw|litellm|gui|dashboard|newsroom'
- VERIFY_CMD: ls -lh /home/claw/kg_tmp_stash.db && lsof /home/claw/kg_tmp_stash.db | sed -n '1,20p'

## Rollback Commands
- ROLLBACK_CMD: rm /home/claw/<repo>/.git && mv <attached-target> /home/claw/<repo>/.git
