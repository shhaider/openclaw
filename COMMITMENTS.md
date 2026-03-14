# COMMITMENTS.md — Promises With Delivery Mechanisms

Rule: no future promise is valid unless it is recorded here **with a wake mechanism** (cron/job id) and a verification check-in.

## Check Ladder
Default follow-up ladder (resets to start on failure):
`5m → 15m → 30m → 60m → 3h → 6h → 13h → 24h → 36h → weekly`

- `ladder_step=0` corresponds to 5 minutes.
- On success: advance to next step.
- On failure: notify Syed + reset to step 0.

## Commitments Table

| created_utc | commitment | status | next_check_utc | ladder_step | verification | wake_mechanism | owner | notes |
|---|---|---|---|---:|---|---|---|---|
| 2026-03-13T18:39Z | Weekly review: Tier 4/5 verifier usefulness + token cost | ACTIVE | 2026-03-17T12:00Z | 9 | cron_exists:weekly-tier45-review | cron: weekly-tier45-review (7ca20566-c6ef-4f05-b918-095eec81897c) | Claude | Monday 12:00 UTC |
| 2026-03-13T18:39Z | Ensure project markdown never becomes orphaned (auto-fix INDEX) | ACTIVE | 2026-03-21T00:09Z | 9 | script_exit0:/home/claw/clawd/scripts/ops/md_reference_watchdog.sh | cron: md-reference-watchdog (6fc4c060-68e9-472c-9a5d-64dead0fe0dc) | Claude | Every 6 hours; PASS@00:09UTC: script_exit0 OK; ladder stays @9 (7d) |
| 2026-03-13T18:39Z | Promise/Directive delivery enforcement | ACTIVE | 2026-03-21T00:24Z | 9 | cron_exists:commitments-watchdog | cron: commitments-watchdog (57201288-00d1-47c1-a26b-b931bb74909b) | Claude | Every 6 hours; PASS@00:24UTC: cron_exists OK; ladder stays @9 (7d) |
| 2026-03-13T18:55Z | Video avatar pipeline: start research + spec | ACTIVE | 2026-03-14T19:01Z | 6 | file_exists:/home/claw/clawd/projects/video-avatar-pipeline/RESEARCH_BUNDLE.md | (LLM watchdog) | Claude | PASS@06:01UTC: RESEARCH_BUNDLE.md confirmed; ladder→6 (13h) |
| 2026-03-13T18:55Z | Email triage system: start research + spec | ACTIVE | 2026-03-14T19:01Z | 6 | file_exists:/home/claw/clawd/projects/email-triage-system/RESEARCH_BUNDLE.md | (LLM watchdog) | Claude | PASS@06:01UTC: RESEARCH_BUNDLE.md confirmed; ladder→6 (13h) |
| 2026-03-13T18:55Z | OpenClaw memory upgrades: quick wins + research plan | ACTIVE | 2026-03-14T19:01Z | 6 | file_exists:/home/claw/clawd/projects/openclaw-memory-upgrades/TASKSPEC.md | (LLM watchdog) | Claude | PASS@06:01UTC: TASKSPEC.md confirmed; ladder→6 (13h) |
| 2026-03-13T19:42Z | Google Workspace KG: start inventory + produce Scribblios-grade research bundle | ACTIVE | 2026-03-14T20:21Z | 6 | file_exists:/home/claw/clawd/projects/google-workspace-kg/RESEARCH_BUNDLE.md | commitments-llm-watchdog | Claude | PASS@01:09UTC: 599-line bundle confirmed; ladder→5 (6h); PASS@07:21UTC: file_exists OK; ladder→6 (13h) |
| 2026-03-13T19:42Z | Scribblios stability watch: monitor for crashes on project research runs | ACTIVE | 2026-03-14T14:54Z | 6 | (manual_review):scribe_reports | commitments-llm-watchdog | Claude | PASS@01:54Z: no crash reports in relay; KG restore blocked on relocated disk (separate issue, not a crash); ladder→6 (13h) |
| 2026-03-14T06:30Z | GitHub publish tasks: create/push SoftSpot repo; publish sanitized OpenClaw config; push merged prod clawcodex to shhaider/clawcodex (after merge) | ACTIVE | 2026-03-14T09:30Z | 4 | (manual_review):operator_confirmation_and_push_complete | cron: github-publish-followup (5803ed9a-766e-4cb9-b6f4-34cb45376317) | Claude | Blocked on operator confirmation (repo visibility/name, auth method, sanitized vs raw config). Follow-up job will run capability discovery first (gh auth/ssh) then report blockers to relay. |
