# PLAN

## Milestones
- [x] M1: Read incident context and current root + attached-drive health
- [x] M2: Identify safe relocation candidates under `/home/claw`
- [x] M3: Relocate heavy reversible artifacts to attached drive with symlinks
- [x] M4: Verify post-change filesystem health and record residual risks

## Task Graph
- task_id:
  - owner: main session
  - depends_on: incident note + live disk metrics
  - output: relocation plan + execution
- task_id: verify
  - owner: main session
  - depends_on: relocation complete
  - output: post-change `df`, `du`, `readlink`, incident update

## Verification Commands
- `df -h / /mnt/HC_Volume_104749342`
- `df -i / /mnt/HC_Volume_104749342`
- `du -sx <relocated_targets...>`
- `readlink -f /home/claw/.npm-global/lib /home/claw/.cache/uv /home/claw/.node-llama-cpp /home/claw/wav2vec2_checkpoints`

## Rollback Commands
- `rm /home/claw/.npm-global/lib && mv <attached>/.../.npm-global/lib /home/claw/.npm-global/lib`
- `rm /home/claw/.cache/uv && mv <attached>/.../.cache/uv /home/claw/.cache/uv`
- `rm /home/claw/.node-llama-cpp && mv <attached>/.../.node-llama-cpp /home/claw/.node-llama-cpp`
- `rm /home/claw/wav2vec2_checkpoints && mv <attached>/.../wav2vec2_checkpoints /home/claw/wav2vec2_checkpoints`
