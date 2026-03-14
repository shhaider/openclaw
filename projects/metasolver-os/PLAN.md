# PLAN — MetaSolver OS / MetaOS (Phase 0: Core ledger + protocol)

## Step 1 — Normalize docs into canonical project structure (today)
- Treat `import/metaos_project/*` as the authoritative spec bundle.
- Mirror key docs into this project root as we operationalize them.

## Step 2 — Define storage + IDs
- Choose default: file-based records (JSON/MD) under a single root (git-friendly, auditable).
- Define ID scheme for incidents/promises/lessons/releases.

## Step 3 — Create ledger templates + validators
- Implement templates (start by copying from bundle templates).
- Implement a validator script (schema + referential checks).

## Step 4 — Implement protocol runner (thin)
- CLI-ish runner to create an incident folder and walk phases.
- Output artifacts at each phase.

## Step 5 — Seed 3 system cards
- OpenClaw
- Scribblios
- Software-dev engine

## Step 6 — Run one real incident through end-to-end
- Pick a recent real issue (e.g., “Wikipedia KG ingest stalls/corruption”) and drive the lifecycle to produce a full artifact trail.

## Verification
- Run validator
- Confirm artifacts exist for each phase

## Rollback
- Delete the new MetaOS records directory and revert changes.
