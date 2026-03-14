# TASKSPEC: Advanced Email Triage + Inbox Zero (Read/Move/Label Only)

## Objective
Build an advanced email management system that learns operator behavior over years, detects abnormal periods (operator not reading email), and auto-triages to achieve inbox-zero by moving mail to review folders.

## Hard Safety Rules
- Read-only + move/label only by default.
- No sending and no deletion without explicit approval.

## Deliverables
- Behavior model: historical open/reply patterns by sender/domain
- Classification: urgent / standard / unsure / spam
- Bulk move: inbox → manual review (keeping inbox empty)
- Learning loop from operator feedback (mark spam / not spam / important)
- Optional rule: if operator *never* opened a sender over months+ → default spam (with override)

## Open Questions
- Gmail-only or multi-provider?
- What counts as "urgent" (VIP list, calendar keywords, invoices, legal)?
