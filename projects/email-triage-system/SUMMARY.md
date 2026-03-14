# SUMMARY.md — Email Triage System
**Generated:** 2026-03-13 | **For:** LLM watchdog verification

---

## 10 Key Research Findings

1. **Minimum required Gmail scope:** `gmail.modify` allows read + label + move (add/remove labels); never need `gmail.compose` or `gmail.send` for a read/label-only triage system. [S: developers.google.com/workspace/gmail/api/auth/scopes]

2. **"Moving" = label operations:** Gmail has no folders; "moving to a label" means `addLabelIds` + `removeLabelIds` in `messages.modify`. [S: github.com/jeremyephron/simplegmail]

3. **Efficient sync pattern:** `history.list` with `startHistoryId` is the recommended incremental sync approach — returns only changes since last check, not full inbox re-scan. [S: developers.google.com/gmail/api/reference/rest/v1/users.history/list]

4. **Real-time via Pub/Sub:** `users.watch` → Google Cloud Pub/Sub → webhook for real-time new-email events; watch must be renewed every 7 days. [S: developers.google.com/workspace/gmail/api/guides/push]

5. **Gmail's own AI uses engagement signals:** Since March 2025, Gmail sorts by sender frequency, open/reply history, and semantic context — not just recency. A custom system should model the same signals. [S: getmailbird.com/gmail-ai-inbox-categorization-guide/]

6. **MailSentinel is a validated OSS reference:** Go + Ollama (qwen2.5:7b) + Gmail API; dry-run mode; YAML profiles; cryptographic audit trail; built in 4 hours; 100% success on 25 real emails (Aug 2025). [S: github.com/copyleftdev/mailsentinel]

7. **LLM cost is negligible:** GPT-4o-mini at ~$0.15/1M input tokens; 100 emails/day ≈ $0.005/day; local Ollama = $0 marginal. Classification at scale is cheap. [~model; verify at openai.com/pricing]

8. **Abnormal absence handling is a distinct design requirement:** A rolling read-rate baseline detects gaps; "catch-up mode" on return should surface high-priority emails and offer bulk archive of newsletters from absence period.

9. **Safety contract must be explicit in code:** Hard constraints — no `messages.trash`, no `messages.delete`, no compose/send scopes — enforced at the executor level, not just in documentation.

10. **Human approval UX via Telegram is fastest to build:** Telegram inline buttons for bulk approve-by-category + individual per-email review fits the existing stack; any bulk action affecting >10 emails requires explicit confirmation.

---

## Files in this project directory

- `RESEARCH_BUNDLE.md` — Full technical research: API patterns, behavioral modeling, LLM classification, safety constraints
- `SOURCE_DOSSIER.md` — Provenance record, source quality ratings, gaps to verify
- `PLAN.md` — 6-phase build plan with architecture diagram, tech stack, cost projections, risk table
- `SUMMARY.md` — This file
