# RESEARCH_BUNDLE.md — Email Triage System
**Generated:** 2026-03-13  
**Status:** Research complete, ready for PLAN execution

---

## 1. Gmail API — Labeling, Moving, Core Mechanics

### Required OAuth2 Scopes

| Scope | Capabilities | Notes |
|-------|-------------|-------|
| `gmail.readonly` | Read all messages and metadata | No write ops |
| `gmail.labels` | Create/read/update/delete labels | Label management only |
| `gmail.modify` | Read + label + move + mark read/unread | **Minimum required for triage** — no delete, no compose, no send [S: https://stackoverflow.com/questions/19102557/google-oauth-scope-for-sending-mail] |
| `gmail.metadata` | Headers only, no message bodies | Useful for privacy-preserving pre-filtering |

**Recommendation:** Request `gmail.modify` + `gmail.metadata` for triage. Do NOT request `gmail.compose`, `gmail.send`, or `mail.google.com` (full access). The principle of least privilege is critical here. [S: https://developers.google.com/workspace/gmail/api/auth/scopes]

### Core API Operations for Triage

```
# List messages
GET /gmail/v1/users/{userId}/messages?q=is:unread&labelIds=INBOX

# Get message metadata (headers only — fast, cheap)
GET /gmail/v1/users/{userId}/messages/{id}?format=metadata&metadataHeaders=From,Subject,Date

# Get full message (body parsing required)
GET /gmail/v1/users/{userId}/messages/{id}?format=full

# Add/remove labels (includes "move")
POST /gmail/v1/users/{userId}/messages/{id}/modify
{ "addLabelIds": ["Label_123"], "removeLabelIds": ["INBOX"] }

# Create label
POST /gmail/v1/users/{userId}/labels
{ "name": "Triage/Urgent", "messageListVisibility": "show" }
```

### Efficient Sync Pattern

- **Initial sync:** `messages.list` with `q=is:unread` + paginate to get all unread IDs
- **Incremental sync:** `history.list` with `startHistoryId` — returns only changes since last check; filters by `messagesAdded`, `labelsAdded`, etc. [S: https://developers.google.com/gmail/api/reference/rest/v1/users.history/list]
- **Push notifications (preferred for real-time):** `users.watch` → Google Cloud Pub/Sub → webhook fires on any inbox change. Watch must be renewed every 7 days. [S: https://developers.google.com/workspace/gmail/api/guides/push]

### "Moving" Emails in Gmail

Gmail has no folders — "moving" = adding destination label + removing source label (e.g., remove `INBOX`, add `CATEGORY_UPDATES`). All moves are label operations. [S: https://github.com/jeremyephron/simplegmail]

---

## 2. Historical Behavior Modeling

### What to Model

Gmail itself switched to relevance-based sorting in March 2025, using:
- **Engagement signals**: past open/reply/click behavior per sender
- **Sender frequency**: how often user corresponds with a given sender
- **Semantic context**: topic similarity to frequently read threads
[S: https://www.getmailbird.com/gmail-ai-inbox-categorization-guide/]

For a custom triage system, replicate and extend this:

| Signal | Source | Implementation |
|--------|--------|---------------|
| `sender_reply_rate` | `history.list` + `messages.list` | % of emails from sender where user replied |
| `sender_open_rate` | Message read status over time | % opened (not just received) |
| `time_to_read` | `internalDate` vs `messages.get` call | Days between receipt and first read |
| `thread_depth` | Thread message count | Long threads = user-engaged |
| `unsubscribe_rate` | Presence of List-Unsubscribe header | Never-opened newsletter senders |
| `reply_latency` | Compare reply timestamp to receipt | Fast responders = high priority senders |

### Feature Vector per Email

```python
features = {
    "sender_domain": str,                # gmail.com, acme.com etc
    "is_known_sender": bool,             # in address book / past 90d correspondence
    "sender_reply_rate_90d": float,      # 0-1
    "sender_last_interaction_days": int, # days since last sent/replied
    "subject_keywords": list[str],       # extracted nouns/verbs
    "has_action_words": bool,            # "urgent", "invoice", "deadline", "please confirm"
    "thread_message_count": int,         
    "is_newsletter": bool,               # List-Unsubscribe header present
    "is_automated": bool,                # noreply/no-reply sender
    "hour_of_day": int,                  # sent during business hours?
    "email_age_hours": float,            # how old is it
    "body_length": int,                  # short = likely personal
}
```

---

## 3. Abnormal Period Detection

The problem: user doesn't read email for weeks/months (travel, health, crisis). The triage system must detect this and handle gracefully.

### Detection Approach

1. **Rolling read-rate baseline**: compute 7-day and 30-day moving average of emails opened per day
2. **Gap detection**: flag if 0 opens for `N` consecutive days where `N > baseline_gap_threshold`
   - Normal threshold: 3 days (weekends + 1 day)
   - Alert threshold: 7+ days of zero reads
   - Critical threshold: 30+ days
3. **Backlog estimation**: on return, count unread messages and classify backlog severity (small/medium/large/overwhelming)

### Abnormal Period Modes

| Mode | Trigger | Behavior |
|------|---------|---------|
| `normal` | Active reading | Standard triage; label and move per rules |
| `short_absence` | 3-7 days no activity | Continue triage; surface high-priority on return |
| `long_absence` | 7-30 days | Pause aggressive labeling; queue for bulk review |
| `return_from_absence` | First read after gap > 7d | Run "catch-up" mode: prioritize urgent/personal, collapse newsletters |

### Catch-Up Mode UX

- Show summary: "You have 847 unread emails from the past 3 weeks. Here's what matters:"
- Surface: (a) direct personal messages, (b) time-sensitive items still relevant, (c) everything else collapsed
- Offer bulk archive of newsletters + automated emails from absence period
- Human confirms before any bulk action

---

## 4. LLM Classification Architecture

### Classification Tiers

```
Tier 1 — Rules Engine (fast, zero cost):
  - Sender in allowlist → label "VIP" + keep in INBOX
  - noreply/newsletter header → label "Newsletter"
  - has "unsubscribe" link + is_automated → label "Automated"
  - Size > 5MB attachment → label "Has Attachments"

Tier 2 — LLM Classification (medium cost, for ambiguous cases):
  - Prompt: subject + sender + first 500 chars of body
  - Output: category, urgency (1-5), action_required (bool), summary (1 sentence)
  - Model options:
    • GPT-4o-mini: ~$0.15/1M input tokens; fast; good classification
    • Claude Haiku 3.5: ~$0.80/1M input; slightly better reasoning
    • Ollama (local): Qwen2.5:7B or Llama3.1:8B — zero cost at marginal GPU

Tier 3 — Human Review Queue:
  - High-urgency flagged by Tier 2
  - Ambiguous cases (LLM confidence < threshold)
  - Anything from allowlist senders that Tier 2 marks "action required"
```

### Reference Implementation: MailSentinel

- **GitHub:** https://github.com/copyleftdev/mailsentinel
- Built Aug 2025 in ~4 hours; 25+ real Gmail emails processed with 100% success
- Uses local Ollama (qwen2.5:7b), Gmail API, YAML classification profiles
- Supports dry-run mode (`-dry-run` flag — reads but does not write)
- Cryptographic audit trail built in
[S: https://github.com/copyleftdev/mailsentinel]

### n8n Workflow Alternative

- n8n template: Gmail + GPT-4o-mini + Notion for batch classification
- Visual workflow, no-code setup, easy to iterate
- Good for prototyping; less good for behavioral modeling at scale
[S: https://n8n.io/workflows/7276-automate-email-classification-and-summary-with-gmail-gpt-4o-mini-and-notion/]

---

## 5. Human Approval UX

### Principles

1. **No delete, no send without explicit approval** — system is read-only + label-only until human confirms
2. **Bulk approve by category** — "Archive all 47 newsletters from the past 3 weeks?" → one-click
3. **Individual review for high-priority** — show summary card; user clicks Keep/Archive/Snooze
4. **Undo support** — all actions reversible within 30 days (Gmail archive ≠ delete)

### UX Patterns

```
Triage Dashboard (Web/Telegram bot):
  ┌─────────────────────────────────────────┐
  │ 📨 47 emails need review                │
  │                                         │
  │ 🔴 URGENT (3)    → [Review Now]        │
  │ 👤 Personal (8)  → [Review Now]        │
  │ 📰 Newsletters (23) → [Archive All?]   │
  │ 🤖 Automated (13)   → [Archive All?]   │
  │                                         │
  │ [Approve All Suggestions] [Review Each] │
  └─────────────────────────────────────────┘
```

- Telegram bot is a natural fit (already available in this stack)
- Can send digest with inline buttons: "Mark all newsletters as read: [Yes] [No, show me]"
- Per-email review: show sender + subject + 1-line LLM summary + action buttons

### Allowlists

```yaml
allowlist:
  senders:
    - boss@company.com
    - mom@gmail.com
  domains:
    - mybank.com
  keywords_in_subject:
    - "invoice"
    - "your order"
    - "2FA"
    - "verification code"
```

Allowlisted emails:
- Always kept in INBOX
- Never auto-labeled without human confirmation
- Always surfaced in digest

---

## 6. Safety Constraints

| Constraint | Implementation |
|-----------|---------------|
| No delete | Never call `messages.trash` or `messages.delete`; only label ops via `messages.modify` |
| No send | No `gmail.compose` or `gmail.send` scope requested |
| No draft creation | No `gmail.compose` scope |
| Dry-run mode | Flag that reads + classifies but issues no Gmail API write calls |
| Audit log | Persist every action: `{timestamp, message_id, from, subject, action, trigger_rule, llm_confidence}` |
| Undo | Store pre-action label state; expose `/undo/{action_id}` endpoint |
| Human gate for bulk | Any batch action affecting >10 messages requires explicit approval |
| Scope minimization | Request `gmail.modify` + optionally `gmail.metadata` only; no full access |

---

## 7. Key Citations

| Topic | URL |
|-------|-----|
| Gmail API scopes reference | https://developers.google.com/workspace/gmail/api/auth/scopes |
| Scope list (modify, readonly, labels etc.) | https://stackoverflow.com/questions/19102557/google-oauth-scope-for-sending-mail |
| History API for incremental sync | https://developers.google.com/gmail/api/reference/rest/v1/users.history/list |
| Gmail push via Pub/Sub | https://developers.google.com/workspace/gmail/api/guides/push |
| Watch renewal every 7 days | https://medium.com/@eagnir/understanding-gmails-push-notifications-via-google-cloud-pub-sub-3a002f9350ef |
| Gmail AI inbox categorization (engagement signals) | https://www.getmailbird.com/gmail-ai-inbox-categorization-guide/ |
| n8n Gmail + GPT-4o-mini workflow template | https://n8n.io/workflows/7276-automate-email-classification-and-summary-with-gmail-gpt-4o-mini-and-notion/ |
| MailSentinel OSS (Ollama + Gmail) | https://github.com/copyleftdev/mailsentinel |
| simplegmail Python library | https://github.com/jeremyephron/simplegmail |
| Gmail Pub/Sub push (Torq guide) | https://kb.torq.io/en/articles/9138324-receive-gmail-push-notifications-using-google-cloud-pub-sub |
| Gmail watch API | https://developers.google.com/workspace/gmail/api/reference/rest/v1/users/watch |
| SmythOS Pub/Sub pipeline | https://smythos.com/developers/agent-integrations/building-a-real-time-gmail-processing-pipeline-with-pub-sub-webhooks/ |
| NewMail AI engagement signals | https://www.newmail.ai/blog/gmail-ai-smart-sorting-organization |
