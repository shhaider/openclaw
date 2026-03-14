# PROJECT CHARTER

## Goal
- Restore safe root-disk headroom using reversible attached-drive relocation while keeping host services online.

## Scope In
- Read the incident and current host disk state
- Relocate safe root-backed artifacts to `/mnt/HC_Volume_104749342/openclaw-data/host-relocated/home-claw`
- Verify symlinks and post-repair capacity
- Leave an incident note with any remaining storage blockers

## Scope Out
- Permanent deletion of user data
- Blind modification of live application databases or WAL files
- Production deploys or application reconfiguration unrelated to disk pressure

## Constraints
- Preserve original paths for relocated artifacts
- Favor low-risk leaf data over whole active application trees
- Record exact rollback steps and remaining risks

## Success Definition
- Root filesystem drops below the warn threshold or the remaining blocker is explicitly identified as unsafe to remediate online
- All moved artifacts are on the attached drive and accessible from their original paths
- The incident file documents what changed and what still needs attention

## Risks
- Cross-filesystem moves can fail mid-copy if interrupted
- Active services may be sensitive to relocation of runtime-write directories
- Root pressure can return if live KG temp/WAL files continue to grow on root
