# TASKSPEC

## Objective
Complete a full public-site archive of `thetibb.com`, normalize Shabaz-related materials into a dedicated local corpus, and wire that corpus for archive-aware research plus Shabaz-specific VoiceVault/worldview/mindmap labeling.

## Deliverables
- Public TheTIBB downloader/extractor for articles, testimonials, and core pages.
- Canonical Shabaz archive import for TheTIBB materials and existing Mac-side transcripts.
- Shabaz-specific VoiceVault import/recluster/build flow using a distinct authority ID.
- Shabaz-labeled worldview/mindmap seed artifacts from the imported corpus.
- Verification evidence and spot-check outputs.

## Constraints
- Do not duplicate the other Codex thread’s Google Workspace / YouTube / KG work.
- Keep Shabaz materials clearly separate from the main user voice/worldview.
- Prefer reuse of existing archive roots under `/home/claw/Downloads/health_optimization_archive`.
- Keep local archive ingestion compatible with existing `clawcodex` search behavior.

## Assumptions
- Public TheTIBB pages remain reachable without auth.
- The mirror repo is the right place to add new scripts before later merge.
- The main `clawcodex` local archive lane will see new files once they land under the configured archive root.

## Risk Class
Medium. Network scraping is low risk; the main risk is mislabeling Shabaz materials into the wrong VoiceVault/user namespace.
