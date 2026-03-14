# WORKLOG

<!-- Append-only log. Do not rewrite history. -->

- timestamp: 2026-03-13T19:29:00Z
- actor: main session
- action: Read required operator context files, memory notes, and incident file; checked live `df` and `df -i`
- artifact: workspace policy files + `/mnt/HC_Volume_104749342/openclaw-data/host-admin-codex/incidents/20260313T192829Z_root-disk-pressure.md`
- result: incident trigger confirmed; live root usage already down from 97% at trigger to 92%, attached drive healthy

- timestamp: 2026-03-13T19:34:00Z
- actor: main session
- action: Sized `/home/claw` and selected safe heavy relocation candidates
- artifact: `du` output for `/home/claw`, `/home/claw/.npm-global/lib`, `/home/claw/.cache/uv`, `/home/claw/.node-llama-cpp`, `/home/claw/wav2vec2_checkpoints`
- result: chose ~5.59 GiB of reversible user-level artifacts for relocation

- timestamp: 2026-03-13T19:35:00Z
- actor: main session
- action: Moved selected artifacts to attached drive and replaced each original path with a symlink
- artifact: `/mnt/HC_Volume_104749342/openclaw-data/host-relocated/home-claw/relocated-20260313T194500Z_root-disk-pressure/`
- result: four relocation targets completed successfully

- timestamp: 2026-03-13T19:36:20Z
- actor: main session
- action: Verified post-change disk health and captured remaining unsafe item
- artifact: `df`, `du`, `readlink`, `ps`, `readlink /proc/4171109/cwd`
- result: root usage reduced to 85%; live `kg_tmp_stash.db` remains on root and requires controlled follow-up

- timestamp: 2026-03-13T22:04:44Z
- actor: main session
- action: Read new root-pressure incident, re-checked live disk health, and sized current root consumers
- artifact: `/mnt/HC_Volume_104749342/openclaw-data/host-admin-codex/incidents/20260313T220440Z_root-disk-pressure.md`, `df`, `du`, `lsof`, `ps`
- result: root was back at 94%; dominant safe move candidates were user-level extension/dependency/log/session artifacts, while `kg_tmp_stash.db` and `kg.db-wal` were confirmed live

- timestamp: 2026-03-13T22:10:00Z
- actor: main session
- action: Relocated heavy user-level artifacts to attached storage and restored original paths as symlinks
- artifact: `/mnt/HC_Volume_104749342/openclaw-data/host-relocated/home-claw/relocated-20260313T220858Z_root-disk-pressure/`
- result: moved `~/.localclaw/extensions`, `~/.local/share/uv`, `~/.tmux/logs`, and inactive `~/.codex/sessions` archives off root

- timestamp: 2026-03-13T22:12:00Z
- actor: main session
- action: Performed emergency pressure relief on root without touching application data
- artifact: `apt-get clean`, `journalctl --vacuum-size=1G`, `journalctl --vacuum-size=700M`
- result: package cache cleared; retained journals reduced to `582.2M`; root dropped below the warn threshold

- timestamp: 2026-03-13T22:13:00Z
- actor: main session
- action: Repaired first-pass relocation defect and quarantined duplicate attached-drive scaffold
- artifact: `/mnt/HC_Volume_104749342/openclaw-data/host-relocated/home-claw/quarantine-relocated-20260313T220440Z_root-disk-pressure-partial`
- result: self-referential symlinks inside relocated `extensions` were corrected; real subtree data was consolidated into the final relocation root; quarantine residue reduced to `32K`

- timestamp: 2026-03-13T22:14:53Z
- actor: main session
- action: Verified final state and recorded residual live-data blocker
- artifact: `df`, `journalctl --disk-usage`, `readlink -f`, `du`, `lsof`, `ps`
- result: root stabilized at `87%` with `9.5G` free; attached drive at `40%`; live `kg_tmp_stash.db` (`7.6G`) and `kg.db-wal` (`7.8G`) still require controlled maintenance
