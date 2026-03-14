# WORKLOG

<!-- Append-only log. Do not rewrite history. -->

## Entry Template
- timestamp:
- actor:
- action:
- artifact:
- result:

- timestamp: 2026-03-14T04:54:00Z
- actor: Codex
- action: Read workspace policy files, incident file, and current live disk state
- artifact: `MODE.md`, `OPERATOR.md`, `SOUL.md`, `USER.md`, `STATE.md`, `MEMORY.md`, `GLOBAL_LEARNINGS.md`, `projects/INDEX.md`, `COMMITMENTS.md`, `memory/2026-03-13.md`, incident file, `df`, `free`, `swapon`
- result: root confirmed at `88%` used with attached drive healthy at `40%`

- timestamp: 2026-03-14T04:59:00Z
- actor: Codex
- action: Sized major root-backed directories and reviewed prior root-pressure remediation history
- artifact: `du` on `/home/claw`, `/var`, repo subtrees, running user services, prior project `root-disk-pressure-20260313`
- result: identified `clawcodex/.git` (`8.3G`) plus other repo metadata as the safest high-yield relocation targets; confirmed prior blocker remains the live KG database/WAL paths

- timestamp: 2026-03-14T05:04:00Z
- actor: Codex
- action: Relocated large repository metadata directories to attached storage and restored original paths as symlinks
- artifact: `/mnt/HC_Volume_104749342/openclaw-data/host-relocated/home-claw/relocated-20260314T050300Z_root-disk-pressure/repo-metadata/`
- result: moved `/home/claw/clawcodex/.git` (`8.3G`), `/home/claw/openclaw-live-dev/.git` (`664M`), and `/home/claw/openclaw-dev/.git` (`485M`) off root, reclaiming about `9.4G`

- timestamp: 2026-03-14T05:07:00Z
- actor: Codex
- action: Verified post-repair disk state, symlink integrity, repo accessibility, service health, and remaining live-file blocker
- artifact: `df`, `readlink -f`, `du -sh`, `git -C <repo> rev-parse --git-dir`, `systemctl --user`, `ls -lh /home/claw/kg_tmp_stash.db`, `lsof /home/claw/kg_tmp_stash.db`
- result: root dropped to `74%` used with `19G` free; attached drive rose to `41%`; services remained running; live `/home/claw/kg_tmp_stash.db` (`7.6G`) is still open by PID `4171109` and requires coordinated follow-up if future growth becomes problematic
