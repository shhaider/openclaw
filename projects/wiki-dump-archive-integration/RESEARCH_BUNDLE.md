# RESEARCH BUNDLE

## Scope
- Scribblios local wiki dump / KG usage
- Archive ingestion for workspace files, gog, and YouTube @Dr.SyedHaider

## Findings
- `content_v2` research currently fans out only to live web/scholar lanes and URL scraping; there was no local Wikimedia KG lane.
- The attached-drive KG DB at `/home/claw/attached-data/newsroom_kg/data/kg.db` contains `kg_pages` and `kg_people`, but the query-critical tables (`kg_entity_map`, `kg_edges`, `kg_fts`) were empty before this fix.
- The repo-local KG DB under `skills/newsroom/wikimedia_kg/data/kg.db` is tiny and effectively empty, which is why the product behaved as if no local KG existed.
- `gog` is installed and can enumerate the configured account, but Drive reads still fail with `decryption operation failed`, so Google Workspace archiving remains blocked pending keyring repair.
- The YouTube channel wrapper can enumerate videos for `@Dr.SyedHaider`, but the host currently fails transcript extraction for the sampled video across `youtube_transcript_api`, `yt-dlp` subtitle, and `yt-dlp` audio rungs.
