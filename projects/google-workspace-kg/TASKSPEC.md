# TASKSPEC: Google Workspace Ingestion + Company Knowledge Graph

## Objective
Connect to Syed's Google Workspace and build a searchable company corpus (Gmail + Drive + Docs/Sheets/Slides + Meet transcripts + web assets) to power:
- company context + knowledge graph
- marketing content generation
- course creation suggestions
- ops search + retrieval

## Safety
- Read-only by default.
- No sending/deleting without explicit approval.

## Deliverables
- Inventory report (what data exists, volumes, access)
- Ingestion plan + schema (metadata + content)
- Indexing layer (hybrid search + vector)
- KG layer (entities/relationships)
- Cost model + incremental sync design

## Next Actions
- Validate gog access (gmail/drive/docs)
- Create SOURCE_DOSSIER + RESEARCH_BUNDLE via Scribblios research pipeline
