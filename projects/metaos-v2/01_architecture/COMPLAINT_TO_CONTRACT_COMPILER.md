# Complaint-to-Contract Compiler

**Status**: thread-derived  
**Source**: Raw Thread 2, Section 20  
**Purpose**: Convert complaints into violated promises/contracts to solve whole families of disappointments

---

## The Problem

Raw Thread 2's critique identified this as **the biggest missing artifact**:

> "A complaint-to-contract compiler. Every complaint should be converted into: what happened, what the user thought was promised, what contract was actually violated, whether that contract is user-local/tenant-level/product-level/strategic, what minimum restoration looks like, what stronger future guarantee might look like. That compiler is what lets one complaint solve a whole family of similar disappointments instead of just one bug."

Without this:
- Complaints become one-off bug fixes
- Same class of disappointment repeats
- System treats symptoms, not root causes
- No translation from "user experience" to "architectural invariant"

---

## The Compiler

### Input: Raw Complaint

User says something like:
- "You forgot"
- "You dropped things"
- "You're behaving weirdly"
- "This keeps happening"
- "You're not reliable"

### Step 1: Referent Resolution Quiz

System should NOT assume one instance. Run referent-resolution pass over:
- Recent conversation history
- Recent incidents
- Recent silent incidents/alerts
- Recent deployments
- Recent degraded-mode periods
- Recent failed repairs
- Recent unresolved promises to that user

Build candidate list:
- Candidate A: timeout/retry silence from yesterday (85% confidence)
- Candidate B: dropped delegated subtasks from two days ago (60% confidence)
- Candidate C: repeated UI status mismatch after refresh (40% confidence)
- Candidate D: broader "trust" complaint spanning all three (30% confidence)

Ask short confirmation quiz:

> "I think you may be referring to one or more of these:
> 1. I stopped replying after long tasks
> 2. I forgot delegated work status
> 3. My status messages didn't match what was really happening
> 4. Something broader than those
> 
> Which is closest?"

### Step 2: Contract Classification

Classify complaint into one or more categories:

| Category | Definition | Response Pattern |
|----------|------------|------------------|
| `runtime_defect` | Something failed technically | Mitigation → Fix → Regression test |
| `state_continuity_defect` | System lost track of what it was doing | Restore state model → Fix tracking → Verification |
| `communication_trust_defect` | System gave wrong impression, hid uncertainty | Better truth signaling → Better status behavior |
| `capability_gap` | User expected feature/workflow that doesn't exist | Local workaround OR Escalate as expansion candidate |
| `scope_expansion_candidate` | Outside current product boundary, but strategically valuable | Human product decision |
| `architecture_mismatch` | Current underlying system no longer right foundation | Strategic alternatives investigation |

### Step 3: Contract Translation

For each classified complaint, extract:

```json
{
  "complaint_id": "INC-2026-03-14-001",
  "raw_complaint": "You forgot my last request",
  "concrete_symptom": "Delegated subtask status not preserved across 3+ hour gaps",
  "violated_invariant": "system_must_preserve_delegated_task_state_across_session_gaps",
  "violated_promise": {
    "type": "user_promise",
    "statement": "I promised to remember and report on delegated work status",
    "scope": "user-scoped",
    "expectation": "User expects continuous visibility into delegated work"
  },
  "contract_level": "user-local",
  "minimum_restoration": {
    "description": "Add timeout-ledger to track delegated tasks with timestamps",
    "files_changed": [".openclaw/workspace/runtime/control_state.json"],
    "behavior_change": "Status messages include last-seen timestamp for active tasks"
  },
  "stronger_future_guarantee": {
    "description": "Full state model for all delegated work with durability across restarts",
    "architectural_change": "Move from in-memory to SQLite-backed task registry",
    "invariants_added": [
      "task_state_durability",
      "status_trustworthiness",
      "recovery_completeness"
    ]
  },
  "similar_failures_solved": [
    "timeout_replay_silence",
    "session_growth_state_loss",
    "provider_failover_state_drift"
  ]
}
```

### Step 4: Family Generalization

Ask: "What entire family of similar problems does this solve?"

Example:
- Single bug: "Forgot delegated task after timeout"
- Family solved: "All state loss across session boundaries"
- Broader invariant: "All critical state must have authoritative ledger"
- Pattern: "Any multi-step async work needs state persistence"

This lets one complaint fix:
- Timeout-induced state loss
- Session growth state loss
- Provider failover state drift
- Restart-induced state loss
- Cron contamination state loss

---

## Output Artifacts

### 1. Incident Record with Contract Data

Every incident includes contract translation:

```json
{
  "incident_id": "INC-2026-03-14-001",
  "contract_translation": { /* from Step 3 */ },
  "family_generalization": { /* from Step 4 */ },
  "similar_incidents_addressed": ["INC-2026-03-10-003", "INC-2026-03-12-007"],
  "invariant_added": "system_must_preserve_delegated_task_state_across_session_gaps"
}
```

### 2. Lesson with Decay

Store pattern in lesson store:

```json
{
  "lesson_id": "LESSON-2026-03-14-001",
  "pattern": "complaints_about_forgotten_work_typically_indicate_missing_state_ledger",
  "confidence": 0.85,
  "recency": 1.0,
  "applicability": ["openclaw", "scribblios", "software_engine"],
  "decay_rate": 0.1,
  "trigger_condition": "user_complaint_mentions_forgotten_dropped_ignored",
  "response_template": "run_referent_resolution_quiz → classify_contract → extract_invariant",
  "examples": [
    "timeout_replay_silence",
    "session_growth_state_loss"
  ]
}
```

### 3. Invariant Registry Update

Add new invariant to registry:

```json
{
  "invariant_id": "INV-2026-03-14-001",
  "name": "system_must_preserve_delegated_task_state_across_session_gaps",
  "category": "state_durability",
  "scope": "user-local",
  "enforcement": "SQLite-backed task registry with heartbeat",
  "violations_tracked": true,
  "related_invariants": [
    "control_state_trustworthiness",
    "status_message_backend_truth"
  ]
}
```

---

## Implementation Requirements

### Tools Needed

1. **Referent-resolution engine**
   - Search conversation history
   - Search incident ledger
   - Search promise ledger
   - Score candidate matches by confidence

2. **Contract classifier**
   - Decision tree for complaint categories
   - Thresholds for automatic classification
   - Human escalation triggers

3. **Contract compiler**
   - Prompt template for LLM analysis
   - Output schema for contract data
   - Validation of translated contracts

4. **Family generalizer**
   - Pattern extraction from specific cases
   - Similar incident matching
   - Invariant proposal generation

### Files to Create

- `openclaw/src/complaint_grounding/referent_resolver.py`
- `openclaw/src/complaint_grounding/contract_classifier.py`
- `openclaw/src/complaint_grounding/contract_compiler.py`
- `openclaw/src/complaint_grounding/family_generalizer.py`
- `shared_core/ledgers/invariant_registry.json`
- `shared_core/ledgers/lesson_store.jsonl`

---

## Integration Points

### With Promise Ledger

Every complaint translation must create/update promise ledger entry:

```json
{
  "promise_id": "PRM-2026-03-14-001",
  "made_to": "user:6313999288",
  "what_promise": "I will remember and report on delegated work status",
  "broken_when": "INC-2026-03-14-001",
  "scope": "user-local",
  "status": "being_investigated",
  "update_owed": true,
  "fulfillment_path": "ADD_TIMEOUT_LEDGER → TEST → VALIDATE → CLOSE"
}
```

### With Judge Suite

Contract translation feeds into judges:

**Blind Founder-Judge** sees:
- Raw complaint
- Contract classification
- Invariant added
- Family generalized

**Technical Verifier** sees:
- Full contract translation
- Invariant details
- Similar incidents addressed
- Implementation plan

### With Escalation Engine

Contract scope determines escalation path:

```json
{
  "escalation_path": "user_local_fix",
  "authority": "autonomous_system",
  "human_review_required": false,
  "reason": "Invariant is user-local, fix is bounded"
}
```

For `architecture_mismatch` or `scope_expansion_candidate`:

```json
{
  "escalation_path": "human_architecture_decision",
  "authority": "human_operator",
  "human_review_required": true,
  "reason": "Current architecture may no longer be right foundation",
  "decision_brief": {
    "complaint": "You're dropping things",
    "root_cause": "Architecture optimized for short sessions, not long async work",
    "options": [
      "Add state ledger (current path)",
      "Narrow OpenClaw scope to short conversations",
      "Replace with different runtime substrate"
    ],
    "recommendation": "Option 1 for now, reconsider in 3 months"
  }
}
```

---

## Example: Full Complaint-to-Contract Flow

### User Complaint

> "You're dropping my requests again"

### Step 1: Referent Resolution

System retrieves:
- Incident INC-2026-03-14-001: 2 delegated tasks not reported after 4-hour gap
- Incident INC-2026-03-12-007: Same symptom, timeout after 2 hours
- Promise PRM-2026-03-10-003: "I'll track your delegated work" (unfulfilled)

Quiz:
> "I think you're referring to:
> 1. Delegated tasks disappearing after long gaps (INC-2026-03-14-001, INC-2026-03-12-007)
> 2. Something else
> 
> Is that right?"

User: "Yes, option 1"

### Step 2: Contract Classification

- `state_continuity_defect` - System lost track of delegated work
- `communication_trust_defect` - User feels system is unreliable
- Scope: `user-local` (specific to this user's delegated work pattern)

### Step 3: Contract Translation

```json
{
  "complaint_id": "INC-2026-03-14-001",
  "raw_complaint": "You're dropping my requests",
  "concrete_symptom": "Delegated task state not persisted across session gaps > 2 hours",
  "violated_invariant": "delegated_task_state_durability",
  "violated_promise": {
    "type": "user_promise",
    "statement": "I promised to track and report on delegated work",
    "scope": "user-local",
    "expectation": "Continuous visibility into delegated work regardless of time gaps"
  },
  "minimum_restoration": "Add SQLite-backed task ledger with heartbeat",
  "stronger_future_guarantee": "Full state model for all async work with durability across restarts/restarts/reboots"
}
```

### Step 4: Family Generalization

- Single bug: "Forgot delegated task after timeout"
- Family solved: "All state loss across async boundaries"
- Invariant: "All async work state must have authoritative ledger"
- Applies to: timeout recovery, session growth, provider failover, restarts, cron contamination

---

## Why This Matters

Raw Thread 2's critique emphasized:

> "That compiler is what lets one complaint solve a whole family of similar disappointments instead of just one bug."

Without complaint-to-contract translation:
- Same class of bug repeats infinitely
- System treats symptoms, not root causes
- Repair debt accumulates silently
- User trust erodes from "broken promise" pattern

With complaint-to-contract compiler:
- One complaint → multiple similar bugs prevented
- System learns architectural invariants
- Repair debt actively managed
- User trust preserved through pattern solving

---

## Next Steps

1. **Implement referent resolution** - Search and score candidates
2. **Build contract classifier** - Decision tree for categories
3. **Create compiler prompt** - LLM template for translation
4. **Add family generalizer** - Pattern extraction engine
5. **Integrate with promise ledger** - Create/update promises automatically
6. **Feed into judge suite** - Provide contract data to reviewers
7. **Update invariant registry** - Add new invariants from complaints

**Critical**: This must exist BEFORE hardening OpenClaw supervisor spec. It's not optional - it's the core mechanism for turning complaints into architectural improvement.

---

*Status: thread-derived. Requires repo audit before implementation. Identified as critical missing piece in Raw Thread 2's critique of original metaos-system folder.*
