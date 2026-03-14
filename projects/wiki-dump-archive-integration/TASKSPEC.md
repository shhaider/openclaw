# TASKSPEC

## Objective
- Verify and improve Scribblios use of local wiki dumps/KG data, define an update policy for those dumps, and restore archive ingestion for workspace files, gog, and the YouTube source @Dr.SyedHaider.

## Deliverables
- Policy for wiki dump refresh/retention.
- Code or config changes that make local wiki/KG usage explicit and testable in Scribblios research.
- Restarted or resumed archive ingestion for workspace/gog/YouTube if safe.
- Verification artifacts proving research path and ingestion path work.

## Constraints
- Keep production changes minimal and reversible.
- Do not print secrets.
- Preserve existing user changes in dirty repos.

## Assumptions
- Attached drive is now healthy and should be the default location for large archives/dumps.
- gog access is restored.
- YouTube ingest should target @Dr.SyedHaider.

## Risk Class
- Two-way / One-way: Mixed
- Notes: Local code/service changes are reversible; live ingestion start touches production data paths but is operator-requested.

## Source Task (if applicable)
- Source Task: yes
- Source Family: local archives + production code + service logs
- Preferred Path: /home/claw/clawcodex and /home/claw/clawd plus attached-data stores
- Fallback Path: host journals and existing reports
- Provenance Artifact: RESEARCH_BUNDLE.md

## Acceptance Checks
- Local wiki/KG integration path is documented and tested.
- A dump refresh policy exists in repo docs/config.
- At least one ingest path for workspace/gog/youtube is confirmed runnable again.

## Rollback Plan
- Revert touched repo files.
- Stop any newly started ingest service/job.
