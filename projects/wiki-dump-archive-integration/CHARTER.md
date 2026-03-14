# PROJECT CHARTER

## Goal
- Make Scribblios use the local Wikimedia dump/KG as a first-class research lane, define a repeatable refresh policy on the attached drive, and restart archive ingestion paths that feed local research memory.

## Scope In
- `skills/newsroom/content_v2` source-lane wiring and source-ledger classification
- `skills/newsroom/wikimedia_kg` default paths, refresh policy, and refresh runner
- Attached-drive archive roots for Google Workspace and YouTube channel material
- Verification against the real attached-drive KG and archive output paths

## Scope Out
- Full redesign of the newsroom research planner
- Re-authing Google Workspace from scratch if the local `gog` keyring is still broken
- Full Wikidata reingest during this turn

## Constraints
- Keep production changes minimal and reversible.
- Attached drive should be the default home for dumps, archive artifacts, and large derived data.
- Do not leak secrets while checking Google Workspace auth state.

## Success Definition
- `content_v2` can return a distinct `wikimedia_local` lane.
- KG defaults point at the attached-drive DB instead of the empty repo-local placeholder.
- A written refresh policy and a runnable refresh script exist.
- Archive roots for Google Workspace and YouTube exist on the attached drive, and at least one ingest path is exercised honestly.

## Risks
- Existing branch is dirty; avoid stomping unrelated changes.
- Local `gog` auth may still be half-configured and block Drive export even if the binary exists.
- Existing KG ingest scripts may fail on duplicate or stale data.
