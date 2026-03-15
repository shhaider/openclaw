# STATE — Email Triage System
**Last updated:** 2026-03-14 (UTC)

## Current status
- ✅ Gmail discovery run completed for `thedoc@mygotodoc.com` using `gog` (read-only). [S: workspace:/home/claw/clawd/output/email_triage_discovery_2026-03-14_sources.md]
- ✅ Discovery report written: `/home/claw/clawd/output/email_triage_discovery_2026-03-14.md`. [S: workspace:/home/claw/clawd/output/email_triage_discovery_2026-03-14.md]
- ✅ Raw artifacts captured (message id list + JSONL sample) for reproducibility. [S: workspace:/home/claw/clawd/output/email_triage_inbox_sample_200.jsonl]

## Snapshot findings (high-signal)
- Inbox threads: **≥ 500** (tool returned 500; appears capped). [S: workspace:/home/claw/clawd/output/email_triage_discovery_2026-03-14_sources.md]
- Unread inbox threads: **≥ 500** (tool returned 500; appears capped). [S: workspace:/home/claw/clawd/output/email_triage_discovery_2026-03-14_sources.md]
- Sample of 200 inbox messages had ~96% unread (`UNREAD` label present on 192/200). [S: workspace:/home/claw/clawd/output/email_triage_inbox_sample_200.jsonl]
- Dominant sources by volume in the sample: Substack + PushHealth. [S: workspace:/home/claw/clawd/output/email_triage_discovery_2026-03-14_sources.md]

## Constraints / caveats discovered
- Installed `gog` build supports: `gmail search`, `gmail messages search`, `gmail get`.
- It does **not** support listing labels (`gmail labels list`), so label taxonomy must be inferred from `labelIds` on sampled messages unless we upgrade tooling or use a different Gmail client. [S: workspace:/home/claw/clawd/output/email_triage_discovery_2026-03-14.md]

## Next steps (recommended)
1. Define initial triage labels (names) and execution semantics (what gets moved out of INBOX vs just labeled).
2. Build MVP “suggestion queue” pipeline (rules-first, no LLM required) that proposes actions and supports 1-click bulk approval.
3. Add an **undo log** (store pre-change labelIds per message) before any modify operations are enabled.

## Pointers
- Discovery report: `/home/claw/clawd/output/email_triage_discovery_2026-03-14.md`
- Sources log: `/home/claw/clawd/output/email_triage_discovery_2026-03-14_sources.md`
- Sample JSONL: `/home/claw/clawd/output/email_triage_inbox_sample_200.jsonl`
