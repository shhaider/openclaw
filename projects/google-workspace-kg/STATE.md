# STATE — google-workspace-kg (discovery)

Date: 2026-03-14 (UTC)

## What changed this turn
- Confirmed `gog` CLI auth is present for `thedoc@mygotodoc.com`. [S: tool:exec `gog auth list`]
- Unblocked `gog` access by using file keyring backend (requires `GOG_KEYRING_PASSWORD` env var; value not recorded here). [S: tool:exec Drive/Gmail calls]
- Captured read-only discovery snapshots for Drive/Gmail/Docs/Sheets under:
  - `/home/claw/clawd/.sandbox/gwkg_discovery/` [S: workspace:/home/claw/clawd/.sandbox/gwkg_discovery]

## Capability discovery (read-only probes)
### Drive
- Able to query Drive via `gog drive search … --json`. [S: workspace:/home/claw/clawd/.sandbox/gwkg_discovery/drive_trashed_false_max1000.json]
- `--max` is capped at 1000 results per query (so counts below are *lower bounds* when they hit 1000). [S: tool:exec error when `--max 5000`]

### Docs
- Able to export a Google Doc to text via `gog docs export`. [S: workspace:/home/claw/clawd/.sandbox/gwkg_discovery/sample_doc_epharmacy_dosing.txt]

### Sheets
- Able to fetch Sheets metadata via `gog sheets metadata --json`.
  - Example: title `Pharmacy Finder`, 8 tabs. [S: workspace:/home/claw/clawd/.sandbox/gwkg_discovery/sample_sheet_pharmacy_finder_metadata.json]

### Gmail
- Able to run Gmail thread/message searches via `gog gmail search` and `gog gmail messages search`. [S: workspace:/home/claw/clawd/.sandbox/gwkg_discovery/gmail_messages_newer_than_30d_max50.json]
- Note: `gog` does not expose total counts / mailbox size directly; we can sample, but for full inventory we’ll likely need direct Gmail API usage (history / pagination) or augment `gog`. [~model]

## Inventory (snapshots + lower bounds)
All inventory numbers are from *bounded queries* (usually max 1000) and should be treated as *samples / lower bounds*.

### Drive: broad sample
- Sample: 1000 non-trashed Drive items returned (hit cap). [S: workspace:/home/claw/clawd/.sandbox/gwkg_discovery/drive_trashed_false_max1000.json]
- Sample type mix (top): folders, generic binaries (`octet-stream`), many mp4 videos, docs, txt. [S: workspace:/home/claw/clawd/.sandbox/gwkg_discovery/drive_trashed_false_max1000.json]
- Sample size total (items with parseable sizes): ~118 GiB across 739 items (folders excluded). [S: derived from workspace:/home/claw/clawd/.sandbox/gwkg_discovery/drive_trashed_false_max1000.json]

### Drive: type-scoped queries (each max=1000)
- Docs: returned 1000 (hit cap), sample size ~209 MiB. [S: workspace:/home/claw/clawd/.sandbox/gwkg_discovery/drive_type_docs_max1000.json]
- PDFs: returned 1000 (hit cap), sample size ~1.6 GiB. [S: workspace:/home/claw/clawd/.sandbox/gwkg_discovery/drive_type_pdf_max1000.json]
- Videos: returned 1000 (hit cap), sample size ~244 GiB. [S: workspace:/home/claw/clawd/.sandbox/gwkg_discovery/drive_type_videos_max1000.json]
- Images: returned 1000 (hit cap), sample size ~1.3 GiB. [S: workspace:/home/claw/clawd/.sandbox/gwkg_discovery/drive_type_images_max1000.json]
- Audio: returned 694, sample size ~4.1 GiB. [S: workspace:/home/claw/clawd/.sandbox/gwkg_discovery/drive_type_audio_max1000.json]
- Archives (zip): returned 184, sample size ~15.2 GiB. [S: workspace:/home/claw/clawd/.sandbox/gwkg_discovery/drive_type_archives_max1000.json]
- Sheets: returned 164, sample size ~44.7 MiB. [S: workspace:/home/claw/clawd/.sandbox/gwkg_discovery/drive_type_sheets_max1000.json]
- Slides: returned 26, sample size ~114 MiB. [S: workspace:/home/claw/clawd/.sandbox/gwkg_discovery/drive_type_slides_max1000.json]
- Folders: returned 1000 (hit cap). [S: workspace:/home/claw/clawd/.sandbox/gwkg_discovery/drive_type_folders_max1000.json]

### Sensitivity signals (examples)
- HR/Personnel-like artifacts present (examples found via filename search):
  - `HR Dashboards.pdf`, resume PDFs, selfie/ID-style PDFs, payroll engagement letters. [S: workspace:/home/claw/clawd/.sandbox/gwkg_discovery/drive_search_name_contains_HR_and_trashed_false_max200.json]
  - `Payroll Services Engagement Letter.pdf` (two copies). [S: workspace:/home/claw/clawd/.sandbox/gwkg_discovery/drive_search_name_contains_Payroll_and_trashed_false_max200.json]
- Interview workflow artifacts present:
  - Many items matching `Interview` and `Transcript`; transcript query hit the 200 cap (so likely many more). [S: workspace:/home/claw/clawd/.sandbox/gwkg_discovery/drive_search_name_contains_Transcript_and_trashed_false_max200.json]

## Risks / blockers
- **Partial inventory**: `gog drive search` is capped at 1000 results per query, so we cannot compute authoritative counts/sizes without a different approach. [S: tool:exec max-range error + 1000-cap hits]
- **Privacy**: Drive contains apparent HR/personnel and potentially sensitive personal data; ingestion must be gated/redacted. [S: workspace:/home/claw/clawd/.sandbox/gwkg_discovery/drive_search_name_contains_HR_and_trashed_false_max200.json]

## Immediate next actions
1. Decide whether full inventory/sync will be built by:
   - (A) extending/working around `gog` (if it supports pagination internally), or
   - (B) using direct Google APIs (Drive Changes + Gmail History) with the existing OAuth client.
   Recommendation: (B) for correctness + incremental sync. [~model]
2. Create a safety-first ingestion allowlist/denylist policy (folders + filename patterns) before any content export at scale.
3. Pick storage layout on the large attached volume (`/mnt/HC_Volume_104749342/`) for raw exports + indexes (avoid root disk pressure). [~model]
