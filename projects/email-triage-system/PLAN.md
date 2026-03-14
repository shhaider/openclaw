# PLAN.md — Email Triage System
**Generated:** 2026-03-13  
**Status:** Draft; safe to begin Phase 0 immediately

---

## Objective

Build an email triage system that:
1. Reads Gmail via API (read-only + labels/moves only)
2. Classifies emails using LLM + rules + allowlists
3. Models user behavior to improve priority over time
4. Detects abnormal absence periods and adjusts behavior
5. Requires explicit human approval for all actions
6. Never deletes, never sends, never creates drafts without approval

---

## Safety Contract (Non-Negotiable)

```
ALLOWED:
  ✅ gmail.readonly — read messages and threads
  ✅ gmail.modify — add/remove labels, mark read/unread
  ✅ gmail.labels — create/manage label structure

FORBIDDEN:
  ❌ messages.trash / messages.delete — no deletion
  ❌ gmail.compose / gmail.send — no sending
  ❌ Any bulk action affecting >10 emails without explicit human approval
  ❌ Processing email bodies via external LLM without user opt-in
```

---

## Architecture

```
Gmail Inbox
    │
    ▼ (Pub/Sub watch or polling)
[Fetcher Service]
    │  messages.list / history.list
    │
    ▼
[Classifier Pipeline]
    │
    ├─ Tier 1: Rules Engine
    │    - Allowlist check → VIP label
    │    - Newsletter header → Newsletter label
    │    - noreply/automated → Automated label
    │    - Attachment > 5MB → Attachment label
    │
    ├─ Tier 2: LLM Classifier (for ambiguous/unmatched)
    │    - Input: sender + subject + first 500 chars
    │    - Output: category, urgency, action_required, summary
    │    - Model: GPT-4o-mini (cheap) or local Ollama (private)
    │
    └─ Tier 3: Behavior Model (for sorting/priority scoring)
         - sender_reply_rate_90d, sender_last_interaction_days
         - thread_depth, email_age_hours
         - Returns: priority_score (0-100)
    │
    ▼
[Action Queue]
    - Proposed actions: { message_id, action, label, confidence, trigger }
    - No actions executed without human approval
    │
    ▼
[Human Approval UX] ← Telegram bot / Web dashboard
    - Digest: "X urgent, Y newsletters, Z automated"
    - Bulk approve by category
    - Individual review for high-priority / low-confidence
    │
    ▼ (after approval)
[Executor Service]
    - Calls messages.modify with approved label changes
    - Writes audit log entry
    - Supports undo (restore previous label state)
```

---

## Phases

### Phase 0: Auth + Read-Only Foundation (1 week)
- [ ] OAuth2 setup with `gmail.modify` + `gmail.metadata` scopes
- [ ] Fetcher: `messages.list` paginator with `q=is:unread` filter
- [ ] History sync: store `lastHistoryId`; use `history.list` for incremental
- [ ] Message normalizer: extract `(id, threadId, from, subject, date, snippet, labels, hasAttachment)`
- [ ] Dry-run mode: fetch + classify but write NOTHING to Gmail
- [ ] Store in local SQLite: `emails(id, thread_id, from, subject, date, labels_json, processed_at)`

### Phase 1: Rules Engine + Label Structure (1 week)
- [ ] Create Gmail labels: `Triage/Urgent`, `Triage/Personal`, `Triage/Newsletter`, `Triage/Automated`, `Triage/Review`
- [ ] Rules engine (YAML config):
  ```yaml
  rules:
    - name: allowlist_vip
      match: {sender_in: allowlist.senders}
      action: {add_label: "INBOX", priority: 100}
    - name: newsletter
      match: {has_header: "List-Unsubscribe"}
      action: {add_label: "Triage/Newsletter", remove_label: "INBOX"}
    - name: automated
      match: {sender_pattern: "noreply|no-reply|donotreply"}
      action: {add_label: "Triage/Automated"}
  ```
- [ ] Unit tests: 50+ test email fixtures → verify rule matches

### Phase 2: LLM Classifier (2 weeks)
- [ ] Integrate GPT-4o-mini via OpenAI API
- [ ] Prompt template:
  ```
  Classify this email for triage.
  From: {from}
  Subject: {subject}
  Body excerpt: {body[:500]}

  Return JSON:
  { "category": "urgent|personal|work|newsletter|automated|spam",
    "urgency": 1-5,
    "action_required": true|false,
    "summary": "one sentence" }
  ```
- [ ] Alternative: local Ollama (qwen2.5:7b) for privacy-first mode
- [ ] Confidence scoring: if LLM output inconsistent → route to `Triage/Review`
- [ ] Cost tracking: log tokens per classification; target <$0.001/email

### Phase 3: Behavior Model (2 weeks)
- [ ] Build sender interaction DB:
  ```sql
  CREATE TABLE sender_stats (
    email TEXT PRIMARY KEY,
    emails_received INT,
    emails_opened INT,
    emails_replied INT,
    last_sent_by_user TIMESTAMP,
    last_received TIMESTAMP,
    avg_reply_latency_hours FLOAT
  );
  ```
- [ ] Populate from historical `messages.list` scan (last 90 days)
- [ ] Priority score formula:
  ```
  score = (
    0.4 * sender_reply_rate +
    0.3 * (1 - days_since_interaction / 90) +
    0.2 * is_known_sender +
    0.1 * urgency_score_from_llm
  ) * 100
  ```
- [ ] Score feeds into digest ordering and label assignment

### Phase 4: Absence Detection (1 week)
- [ ] Track `daily_reads` table: `(date, emails_read_count)`
- [ ] Absence detector: cron every 6hr; if `sum(reads, last 7 days) == 0` → set mode=`long_absence`
- [ ] Return detection: first read after gap → trigger catch-up mode
- [ ] Catch-up mode:
  - Surface `score > 70` emails first
  - Offer bulk archive for newsletters/automated from absence period
  - Show: "You were away 18 days. 341 emails. Here are the 12 that matter."

### Phase 5: Human Approval UX (2 weeks, overlapping Phase 3-4)
- [ ] Telegram bot integration (existing channel available in this stack)
  - Daily digest at 8am: category breakdown + inline approval buttons
  - On-demand: `/triage` command → show pending actions
  - Per-email: `[✅ Archive] [⭐ Keep] [⏰ Snooze 3d] [🔴 Urgent]`
- [ ] Web dashboard (optional): React table with approve/reject/edit per email
- [ ] Bulk approval: "Archive 47 newsletters? [Yes] [Show me first]"
- [ ] Undo: stored label snapshots; `/undo last` command

### Phase 6: Production Hardening (1 week)
- [ ] Pub/Sub watch setup (replace polling): real-time notification, renew watch every 6 days
- [ ] SQLite → PostgreSQL for multi-user
- [ ] Rate limit handling: respect Gmail 250 quota units/user/s; exponential backoff
- [ ] Monitoring: emails processed/hr, LLM cost/day, actions pending/approved ratio

---

## Tech Stack

| Component | Choice | Why |
|-----------|--------|-----|
| Language | Python 3.12 | Best Gmail API + LLM ecosystem |
| Gmail client | `google-api-python-client` + `simplegmail` | Official + ergonomic wrapper |
| LLM (cloud) | GPT-4o-mini via OpenAI SDK | $0.15/1M tokens; fast; good classification |
| LLM (local/privacy) | Ollama + qwen2.5:7b | Zero external cost; validated by MailSentinel |
| Rules config | YAML | Human-editable; version-controlled |
| Storage | SQLite (dev) → PostgreSQL (prod) | Simple start; scale if needed |
| Scheduler | APScheduler or cron | Hourly poll + daily digest |
| Approval UX | Telegram bot | Already available in this stack |
| Audit log | PostgreSQL table + optional JSONL flat file | Cryptographic per MailSentinel pattern |

---

## Cost Projections

| Scenario | GPT-4o-mini cost | Notes |
|----------|-----------------|-------|
| 100 emails/day classified | ~$0.005/day | Assume 500 tokens avg/email |
| 500 emails/day | ~$0.025/day (~$0.75/mo) | Still trivial |
| 5,000 emails/day (backlog clear) | ~$0.25/day | One-time spike |
| Ollama (local) | $0 marginal | GPU already available |

Gmail API quota: 250 units/user/second; 1B units/day free tier — not a constraint at this scale. [~model]

---

## Risks

| Risk | Mitigation |
|------|-----------|
| gmail.modify scope requires Google security review | Use personal OAuth for MVP; file for verification before production |
| Email body sent to external LLM (privacy) | Offer Ollama local mode as opt-in; subject+sender-only mode as default |
| False positives archiving important email | Human approval gate on all actions; undo; VIP allowlist always wins |
| Watch expiry (7-day limit) | Scheduled job to renew watch every 6 days |
| API rate limits during backlog clear | Batch with exponential backoff; spread over multiple hours |

---

## Open Questions

1. **Single user vs multi-user?** OAuth complexity multiplies with multi-user; start single-user
2. **Local LLM or cloud LLM default?** Privacy trade-off; offer both with config flag
3. **Telegram or web UI first?** Telegram faster to build (already integrated); web for later
4. **Historical backlog depth?** How many months of history to scan for behavior model?
5. **Scope approval:** Has the gmail.modify scope been through Google's OAuth verification for this project's GCP app?
