# SOURCE_DOSSIER.md — Email Triage System
**Generated:** 2026-03-13  
**Purpose:** Provenance record for all sources cited in RESEARCH_BUNDLE.md

---

## Primary Sources Retrieved This Session

### Gmail API & Scopes

| # | Source | URL | Type | Retrieval date | Key claim |
|---|--------|-----|------|----------------|-----------|
| G1 | Google Developers — Gmail API scopes | https://developers.google.com/workspace/gmail/api/auth/scopes | Web search result | 2026-03-13 | Authoritative scope documentation |
| G2 | Stack Overflow — Gmail OAuth scopes | https://stackoverflow.com/questions/19102557/google-oauth-scope-for-sending-mail | Web search result | 2026-03-13 | Definitive scope list: readonly, compose, send, insert, labels, modify, metadata |
| G3 | Google Developers — history.list | https://developers.google.com/gmail/api/reference/rest/v1/users.history/list | Web search result | 2026-03-13 | Lists all changes chronologically; supports historyId delta sync |
| G4 | Google Developers — push notifications | https://developers.google.com/workspace/gmail/api/guides/push | Web search result | 2026-03-13 | Pub/Sub watch setup; gmail-api-push@system.gserviceaccount.com as publisher |
| G5 | Google Developers — users.watch | https://developers.google.com/workspace/gmail/api/reference/rest/v1/users/watch | Web search result | 2026-03-13 | POST endpoint for setting up mailbox watch |
| G6 | Medium — Pub/Sub push notifications | https://medium.com/@eagnir/understanding-gmails-push-notifications-via-google-cloud-pub-sub-3a002f9350ef | Web search result | 2026-03-13 | Watch must be renewed every 7 days |
| G7 | Torq KB — Gmail Pub/Sub setup | https://kb.torq.io/en/articles/9138324-receive-gmail-push-notifications-using-google-cloud-pub-sub | Web search result | 2026-03-13 | Step-by-step setup guide |
| G8 | SmythOS — Real-time Gmail + Pub/Sub | https://smythos.com/developers/agent-integrations/building-a-real-time-gmail-processing-pipeline-with-pub-sub-webhooks/ | Web search result | 2026-03-13 | Sep 2025; webhook fires on new email via watch |
| G9 | simplegmail GitHub | https://github.com/jeremyephron/simplegmail | Web search result | 2026-03-13 | Python library; add_label, modify_labels API shown |
| G10 | Stack Overflow — efficient new messages | https://stackoverflow.com/questions/28257399/most-efficient-way-to-get-new-messages | Web search result | 2026-03-13 | history.list with startHistoryId is recommended efficient pattern |

### LLM Classification & Email Triage

| # | Source | URL | Type | Retrieval date | Key claim |
|---|--------|-----|------|----------------|-----------|
| L1 | MailSentinel GitHub | https://github.com/copyleftdev/mailsentinel | Web search result | 2026-03-13 | Aug 2025; Go + Ollama qwen2.5:7b; 25+ emails 100% success; dry-run mode; YAML profiles |
| L2 | MailSentinel landing page | https://mailsentinal.vercel.app/ | Web search result | 2026-03-13 | Quick install; supports -dry-run -query -max-emails flags |
| L3 | n8n Gmail + GPT-4o-mini workflow | https://n8n.io/workflows/7276-automate-email-classification-and-summary-with-gmail-gpt-4o-mini-and-notion/ | Web search result | 2026-03-13 | Prompt-engineered LLM chain; classification + summary; batch reports |
| L4 | Kirill-markin n8n + LLM email | https://kirill-markin.com/articles/how-to-automate-email-categorization-with-n8n-and-llm/ | Web search result | 2026-03-13 | Sep 2025; step-by-step tutorial |
| L5 | email-classifier GitHub (Barclays) | https://github.com/shxntanu/email-classifier | Web search result | 2026-03-13 | LLM + distributed task queues; Barclays Hack-O-Hire 2024 winner |
| L6 | outrightcrm Gmail automation guide | https://www.outrightcrm.com/blog/gmail-api-automation-guide/ | Web search result | 2026-03-13 | Dec 2025; label-by-sender/subject/content pattern |

### Behavioral Modeling & Prioritization

| # | Source | URL | Type | Retrieval date | Key claim |
|---|--------|-----|------|----------------|-----------|
| B1 | GetMailbird — Gmail AI categorization | https://www.getmailbird.com/gmail-ai-inbox-categorization-guide/ | Web search result | 2026-03-13 | May 2025; Gmail switched to engagement signals + sender frequency + semantic context in Mar 2025 |
| B2 | NewMail AI — Gmail relevance sorting | https://www.newmail.ai/blog/gmail-ai-smart-sorting-organization | Web search result | 2026-03-13 | Confirms engagement signals, sender frequency, semantic context |
| B3 | Google OAuth scopes list | https://developers.google.com/identity/protocols/oauth2/scopes | Web search result | 2026-03-13 | Full scopes list for all Google APIs |

---

## Source Quality Assessment

- **High confidence (Google official docs):** G1, G3, G4, G5, G10 — primary source, authoritative
- **High confidence (GitHub OSS):** L1, L2, G9, L5 — inspectable code, concrete claims
- **Medium confidence (reputable secondary):** B1, B2, L3, L6 — recent articles with concrete details
- **Lower confidence (community):** Stack Overflow answers (G2, G10) — useful but crowdsourced; verify edge cases against official docs

---

## Gaps / Items Requiring Verification

1. **gmail.modify scope Google review requirement** — restricted scopes require Google security review for OAuth consent screen; verify current review timelines at https://support.google.com/cloud/answer/9110914
2. **Pub/Sub costs** — watch + history.list pattern incurs Google Cloud Pub/Sub costs; estimate based on message volume
3. **Ollama model quality for classification** — MailSentinel uses qwen2.5:7b; verify classification accuracy for personal email categorization vs GPT-4o-mini at scale
4. **Gmail API rate limits** — default 250 quota units/user/second; verify for high-volume scenarios
5. **GDPR compliance** — if email bodies are sent to external LLM (GPT-4o-mini), user data leaves Google's infrastructure; legal review required

---

## Analogous Systems / Art of the Possible

| System | What it does | Relevance |
|--------|-------------|-----------|
| MailSentinel | Ollama + Gmail triage; dry-run; YAML profiles | Direct template |
| n8n + GPT-4o-mini | No-code email classify + Notion | Prototyping template |
| Gmail Priority Inbox | Google's own relevance scoring | Feature inspiration |
| Superhuman | Commercial AI email triage with human approval UX | UX reference |
| SaneBox | Rules-based + ML email sorting | Business model reference |
