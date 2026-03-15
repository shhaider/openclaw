# Complaint-to-Contract and Trust Engine

**Status:** canonical operational grammar
**Provenance:** strongly source-grounded

## Core principle

The system should not jump straight from complaint to bugfix.
It must first determine:
- what past events the user is likely referring to
- what contract or promise the user believes was broken
- how wide the issue really is
- whether the answer is local repair, local adaptation, global improvement, or strategic escalation

## Required flow

1. **Detect complaint or abnormal signal**
2. **Retrieve candidate referents** from:
   - recent conversation history
   - recent incidents
   - recent unresolved promises
   - recent deployments
   - recent degraded periods
   - recent silent alerts
3. **Build candidate list and confidence**
4. **Ask short clarifying quiz** if ambiguity matters
5. **Compile complaint to contract**
6. **Classify issue type**
7. **Route by impact scope**
8. **Open incident + promise entry**
9. **Apply mitigation if safe**
10. **Run repair lane**
11. **Run strategic alternatives lane in parallel when warranted**
12. **Communicate truthful status to the user**
13. **Validate fix or mitigation**
14. **Close promise loop**
15. **Store lesson with decay**
16. **Cluster complaint into broader signals**

## Referent coverage rule

The system should aim for **referent coverage**, not just early confident guessing.
If the user says “you forgot” or “this keeps happening,” the engine should retrieve all plausible recent referents before asking the user to confirm.

## Complaint-to-contract compilation

Every complaint should be converted into:
- what happened
- what the user believed was promised
- what contract was actually violated
- whether the contract is user-local, tenant-level, product-level, or strategic
- what minimum restoration looks like
- what stronger future guarantee might look like

## Issue classes

Each complaint may map to one or more classes:
- runtime defect
- state/continuity defect
- communication/trust defect
- capability gap
- workflow weakness
- architecture mismatch
- scope/expansion candidate
- outside-software-scope request

## Promise ledger

If the system says any of the following, it must open or update a promise record:
- “I’m looking into this”
- “I’ll report back”
- “this is under review”
- “a deeper fix is being validated”
- “I’ve escalated this”

Promise fields should include:
- `promise_id`
- `target_user_or_group`
- `promise_text`
- `incident_ref`
- `scope_level`
- `status`
- `update_due_at`
- `latest_update_summary`
- `closure_rule`

## Trust continuity rules

The user-facing language must be:
- truthful
- compact
- calm
- status-accurate
- confidence-graded

### Required visible states
- normal
- investigating
- mitigated
- degraded-safe
- candidate-fixed
- resolved-observing
- quarantined
- rollback-active

### Trust continuity details that must exist
- update cadence rules
- silence thresholds
- promise refresh rules
- mapping from internal incident phase to user-visible status
- language rules for repeated partial failures
- explicit rule for what happens if the user does not return during long validation

## Parallel lanes

### Lane A — repair now
Mitigate or repair within current authority.

### Lane B — escalate / research broader alternative
If the issue suggests architecture replacement, plugin adoption, subsystem narrowing, pricing/policy change, or scope expansion, escalate or research that **without blocking** current safe mitigation if possible.

## Abuse gating

For SaaS or public-facing products, complaint handling must separate:
- local user or tenant improvements
- global product changes

One user complaint may justify local improvement without justifying product-wide architectural change.
