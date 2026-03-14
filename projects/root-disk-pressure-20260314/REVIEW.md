# REVIEW

## Proposed Outputs (not final)
- Safe attached-drive relocation of selected repository metadata directories
- Updated incident note with verification evidence and remaining blocker status

## Evaluation Plan
- VERIFY_CMD: df -h / /mnt/HC_Volume_104749342
- VERIFY_CMD: readlink -f /home/claw/clawcodex/.git /home/claw/openclaw-live-dev/.git /home/claw/openclaw-dev/.git
- VERIFY_CMD: du -sh /mnt/HC_Volume_104749342/openclaw-data/host-relocated/home-claw/relocated-20260314T050300Z_root-disk-pressure/repo-metadata/*/.git

## Verification Evidence
- `df -h / /mnt/HC_Volume_104749342` after repair: root `74%` used / `19G` free; attached drive `41%` used / `560G` free
- `readlink -f` confirms all three original `.git` paths now resolve into `.../relocated-20260314T050300Z_root-disk-pressure/repo-metadata/`
- `du -sh` confirms relocated sizes of `8.3G`, `664M`, and `485M`
- `git -C /home/claw/{clawcodex,openclaw-live-dev,openclaw-dev} rev-parse --git-dir` succeeds
- `systemctl --user --state=running` confirms relevant services stayed active
- `ls -lh` plus `lsof` confirm live `/home/claw/kg_tmp_stash.db` remains open at `7.6G`

## Failure Analysis
- assumption_recheck:
- materially_different_retry:
- blocker_if_any:
- `.git` relocation was sufficient for this incident. The remaining blocker is not immediate capacity, but future growth of the live KG temp DB on root.

## Final Status
- verified:
- partially_verified:
- unverified:
- verified: root pressure mitigated through attached-drive relocation of repository metadata
- partially_verified: long-term prevention still needs a maintenance-window decision for `/home/claw/kg_tmp_stash.db`
- unverified: whether the Newsroom GUI can be reconfigured to place future temp DB growth directly on the attached drive without service impact
