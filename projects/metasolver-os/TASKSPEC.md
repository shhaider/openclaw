# TASKSPEC — MetaSolver OS / MetaOS (Cross-domain ledger + protocol layer)

## Objective
Build the **shared MetaOS core** that sits above and inside the three domains (OpenClaw, Scribblios, Software-dev engine) by implementing:
1) a **universal lifecycle protocol** for incidents/complaints/fixes, and
2) a **structured ledger/data model** (system cards, incidents, promises, lessons w/ decay, repair debt, releases, experiments, alternatives).

This phase explicitly assumes the OpenClaw baseline/stability work is already good enough to proceed, and focuses on the **cross-domain control plane**, not another round of OpenClaw firefighting. [S: workspace:/home/claw/clawd/projects/metasolver-os/import/metaos_project/05_SHARED_PROTOCOL.md] [S: workspace:/home/claw/clawd/projects/metasolver-os/import/metaos_project/06_SHARED_DATA_MODEL.md]

## Deliverables (Phase 0: MetaOS Core)
### D1 — Canonical directory + storage format
- Create a canonical on-disk home for MetaOS records (default: file-based JSON/MD under workspace so it is inspectable + git-friendly).
- Define naming + IDs.

### D2 — Ledger schemas + templates
Implement the minimum viable ledger set (schemas + examples):
- System cards (3 initial: OpenClaw, Scribblios, Software-dev) [template]
- Incident record
- Promise ledger
- Lesson store with decay
- Constraint registry
- Repair debt ledger
- Release record
- Experiments registry
- Alternatives registry

### D3 — Protocol runner (thin)
A small “protocol runner” that can:
- open an incident from a complaint/signal
- drive it through: observe → ground → classify → scope → mitigate → repair → verify → escalate → learn → reconsider
- emit the required artifacts for each phase (even if some steps are manual initially)

### D4 — Judge/review packet generator
- Generate a review packet per incident for technical verifier / AI-error reviewer / sanity judge / repair-debt auditor / test architect. [S: workspace:/home/claw/clawd/projects/metasolver-os/import/metaos_project/07_JUDGES_REVIEW_AND_TESTING.md]

### D5 — Verification
- A small test harness that:
  - validates schema conformity
  - checks referential integrity between incident/promise/lesson/release records
  - ensures lessons include expiry/decay

## Constraints
- Keep the first implementation file-based and auditable (no new DB required) unless forced.
- No destructive actions without an explicit rollback plan.
- Keep artifacts small and verifiable to avoid context bloat. [S: workspace:/home/claw/clawd/projects/metasolver-os/import/metaos_project/14_SESSION_WORKFLOW.md]

## Acceptance criteria
- We can create a new incident end-to-end and produce: incident record, broken-contract classification, scope decision, mitigation record, repair plan stub, review packet, test plan stub, lesson w/ expiry.
- We have three system cards drafted (even if partially filled).

## Rollback
- Everything is additive in a new directory; rollback = delete the MetaOS directory + revert git changes.
