# WORKLOG

- 2026-03-12: Initialized task scaffold. Auditing wiki dump usage and archive ingest paths in parallel.
- 2026-03-12: Confirmed `content_v2` did not use local Wikimedia KG at all; research fan-out was live web/scholar lanes only.
- 2026-03-12: Found KG path mismatch: previous ingest wrote to attached-drive DB, but app defaults still pointed at tiny repo-local `skills/newsroom/wikimedia_kg/data/kg.db`.
- 2026-03-12: Added `wikimedia_local` source lane, attached-drive KG defaults, source-ledger classification, archive roots, and refresh/archiving scripts.
- 2026-03-12: First light refresh exposed a duplicate-title bug in `kg_ingest_wikiquote.js`; patched ingest to tolerate repeated wikiquote titles and reran.
- 2026-03-12: YouTube channel archive wrapper now runs structurally against `@Dr.SyedHaider`, but transcript extraction is still failing on the host for the sampled video.
- 2026-03-12: Google Workspace auth now works interactively, but noninteractive archive runs still need the correct file-keyring env; archive automation was updated to fail honestly when that env is missing.
- 2026-03-12: Added user-level timers for weekly KG refresh and twice-daily source-archive maintenance on the attached drive.
- 2026-03-12: Populated `/home/claw/.config/gogcli/env`, fixed PATH handling for service runs, and confirmed noninteractive Google Workspace archive exports can write docs to `source_archives/google_workspace/recent/text`.
- 2026-03-12: Upgraded the YouTube archive lane to export proxy env into `yt-dlp` and run a real browser-backed fallback helper; the residential `yt-dlp` path still fails with Webshare `407`, but Hyperbrowser fallback now produces attached-drive transcript-like artifacts.
- 2026-03-12: Added tests covering noninteractive Google archive env sourcing plus YouTube proxy/browser fallback wiring.
- 2026-03-12: Confirmed the main `content_v2` article-research path still was not querying Reddit, X, podcasts, Anna's Archive, local KG, or local archives despite adjacent connectors existing elsewhere in the repo.
- 2026-03-12: Added `reddit_search`, `x_search`, `podcast_search`, and `annas_archive` source lanes plus query-mode `searchYoutubeTranscripts`, and wired them into `content_v2` source-lane exports, the phase handler, and the parallel runner.
- 2026-03-12: Fixed a silent fan-out bug in `parallel_runner.js` where only the first eight enabled lanes were ever executed; the full enabled lane set now runs with bounded concurrency instead of bounded total-lane count.
- 2026-03-12: Added Anna's Archive member credentials to the shared source-archive env and updated the production `clawcodex-gui.service` to source both `/home/claw/.openclaw/.env` and `/home/claw/.config/source-archives.env`.
- 2026-03-12: Increased archive-maintenance batch defaults to 100 Google items and 50 YouTube videos per run, restarted the live GUI, and kicked off a fresh source-archive maintenance run manually.
