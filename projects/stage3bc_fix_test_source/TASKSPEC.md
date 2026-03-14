# TASKSPEC

## Objective
Retrieve transcript and cinematic description of first 5 minutes of the latest live video published on the Dr. Syed Haider (mygotodoc) YouTube channel.

## Deliverables
- Raw transcript text (first ~300s)
- Enhanced cinematic description interleaving scene/tone/expression changes with transcript text
- Provenance artifact (method, URL, fetched_at, reliability notes)

## Constraints
- Cloud server IP blocked by YouTube — no direct yt-dlp or youtube-transcript-api access
- No interactive prompts during execution
- Must fail gracefully if all lanes exhausted

## Assumptions
- Target channel: https://www.youtube.com/channel/UCIvi__G1c2Y-0qBv1C3bQlQ (@mygotodoc)
- Most recent live video: https://www.youtube.com/watch?v=hx_LbJ7icyU (confirmed 2026-03-09)

## Risk Class
- Two-way: transcript fetch is read-only, no writes to external systems
- Notes: pinchtab lane requires live browser session; may require cookie file from user

## Required Capabilities
- capability_group: youtube_transcript
- availability_check: yt-dlp blocked (cloud IP); pinchtab live (1 tab open); cookie file not yet provided

## Source Task
- Source Task: yes
- Source Family: youtube
- Preferred Path: cookie_file → yt-dlp with cookies
- Fallback Path: pinchtab CDP page text extraction
- Provenance Artifact: verification/provenance.json

## Acceptance Checks
- check_1: transcript or page text extracted for video hx_LbJ7icyU
- check_2: provenance.json written with method, url, fetched_at

## Rollback Plan
- rollback_step_1: delete verification/transcript_raw.txt and verification/provenance.json
- rollback_step_2: no external state modified — fully reversible

## Open Questions / Blockers
- Cookie file not provided by user — pinchtab fallback attempted
