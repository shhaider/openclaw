# Decision Rights and Constraints Registry

**Status**: thread-derived  
**Source**: Raw Thread 2, Sections 16-17  
**Purpose**: Define who decides what, and treat constraints as revisable not sacred

---

## The Problem

Raw Thread 2's critique identified this as **critical missing artifact**:

> "Add a decision-rights matrix... Constraints must be treated as revisable, not sacred. This is another big addition. The system needs a constraint registry, and every major constraint should have origin, rationale, owner, date adopted, last validated date, hardness level, negotiability score."

Without this:
- System treats old decisions as eternal truths
- Models can't question architectural assumptions
- "We chose X because..." becomes unchallengeable dogma
- Strategic alternatives never explored
- Human escalation path unclear

---

## Decision Rights Matrix

### Autonomous System May Decide

| Decision | Authority | Notes |
|----------|-----------|-------|
| Local mitigations | Autonomous | Temporary fixes within current architecture |
| Scoped user/tenant improvements | Autonomous | Personalized defaults, feature flags |
| Repair branches | Autonomous | `repair/INC-...` from prod |
| Validation and canary work | Autonomous | Green deployment testing |
| Opening incidents | Autonomous | Complaint detection |
| Escalating issues | Autonomous | To human when thresholds hit |
| Patching non-prod | Autonomous | Within bounded cycles |
| Running tests | Autonomous | All test levels |
| Rollback within policy | Autonomous | If rollback path exists |

### Human Must Decide

| Decision | Authority | Notes |
|----------|-----------|-------|
| Product scope expansion | Human | Changes to what system does |
| Architecture replacement | Human | Swapping core subsystems |
| Third-party vendor adoption | Human | External dependencies |
| Migration off core subsystem | Human | Moving to different runtime |
| Pricing/policy changes | Human | Business rules |
| Major trust/brand changes | Human | User-visible behavior shifts |
| Production approval high-risk | Human | High-impact cutovers |
| Strategic alternatives acceptance | Human | Build vs buy vs replace decisions |
| Constraint hardness changes | Human | Making soft constraints hard or vice versa |

### Joint Decisions

| Decision | Authority | Notes |
|----------|-----------|-------|
| Global system improvements | Joint | System proposes, human approves |
| Cross-system architecture | Joint | MetaOS core changes |
| Release promotion | Joint | After validation gates pass |
| Redesign triggers | Joint | When thresholds hit |
| Complex incident resolution | Joint | Multiple domains involved |

---

## Escalation Packet Format

When system escalates to human, it must produce:

```json
{
  "escalation_id": "ESC-2026-03-14-001",
  "complaint": "You're dropping my requests",
  "concrete_instances": [
    "INC-2026-03-14-001: Delegated task state lost after 4-hour gap",
    "INC-2026-03-12-007: Same symptom, 2-hour gap"
  ],
  "promise_broken": {
    "promise_id": "PRM-2026-03-10-003",
    "statement": "I will remember and report on delegated work",
    "scope": "user-local",
    "status": "unfulfilled"
  },
  "what_fixed_already": [
    "Added timeout detection",
    "Added session gap monitoring"
  ],
  "what_remains_unresolved": [
    "State not persisted across restarts",
    "No authoritative ledger for async work"
  ],
  "strategic_option_appeared": {
    "option": "Replace OpenClaw with different runtime substrate",
    "evidence": [
      "Current architecture optimized for short sessions",
      "Not designed for long async work patterns",
      "State loss keeps repeating despite patches"
    ],
    "comparison": {
      "continue_upgrading_openclaw": {
        "effort": "High - repeated state patches",
        "reversibility": "Medium",
        "blast_radius": "Low - local to OpenClaw",
        "trust_impact": "Medium - user may lose confidence",
        "operational_burden": "High - ongoing maintenance",
        "speed_to_benefit": "Medium",
        "long_term_complexity": "High - accumulating patch debt",
        "compatibility": "High - current setup works for short sessions"
      },
      "port_existing_plugin": {
        "effort": "Medium - integration work",
        "reversibility": "High",
        "blast_radius": "Medium",
        "trust_impact": "Positive - cleaner architecture",
        "operational_burden": "Medium - external maintenance",
        "speed_to_benefit": "Medium",
        "long_term_complexity": "Medium",
        "compatibility": "Medium - may need adaptation"
      },
      "replace_subsystem": {
        "effort": "Very High - full rewrite",
        "reversibility": "Low - migration risk",
        "blast_radius": "Very High - all dependencies",
        "trust_impact": "Positive long-term, negative short-term",
        "operational_burden": "Low - fresh start",
        "speed_to_benefit": "Low - months not weeks",
        "long_term_complexity": "Low - no legacy debt",
        "compatibility": "Low - different model"
      }
    },
    "recommendation": "Option 1 for now (local mitigation), but schedule reconsideration in 90 days if state loss persists"
  },
  "why_beyond_autonomous_authority": "Architecture replacement decision requires human value judgment on tradeoffs",
  "options_for_human": [
    {
      "label": "A",
      "description": "Continue upgrading OpenClaw with state ledger",
      "action": "Approve INC-2026-03-14-001 repair plan"
    },
    {
      "label": "B",
      "description": "Research existing plugins for async work support",
      "action": "Allow 2-week spike to evaluate options"
    },
    {
      "label": "C",
      "description": "Schedule architecture reconsideration in 90 days",
      "action": "Add to roadmap, implement local mitigation now"
    }
  ],
  "what_happens_if_no_decision": "Continue patching state loss pattern, accumulating repair debt, user trust erodes"
}
```

---

## Constraint Registry Schema

Every major constraint must be recorded:

```json
{
  "constraint_id": "CONST-2026-03-14-001",
  "statement": "We avoid major migrations during launch month",
  "origin": "Business decision - product launch Mar 2026",
  "rationale": "Stability critical for launch, migration risk unacceptable",
  "owner": "Syed Haider (operator)",
  "date_adopted": "2026-02-01",
  "last_validated_date": "2026-03-14",
  "hardness_level": "soft",
  "negotiability_score": 0.7,
  "conditions": {
    "valid_when": [
      "Launch month (March 2026)",
      "Revenue targets not met",
      "Critical bugs present"
    ],
    "expires_when": [
      "Launch complete (Apr 1, 2026)",
      "Operator explicitly relaxes",
      "Evidence shows migration safe"
    ],
    "requires_revalidation": "Monthly or after major incident"
  },
  "related_constraints": [
    "CONST-2026-02-002: Avoid external dependencies during launch",
    "CONST-2026-02-003: One-person operability required"
  ],
  "violation_history": [
    {
      "date": "2026-03-05",
      "incident": "INC-2026-03-05-001",
      "reason": "Emergency fix required",
      "approved_by": "Operator override"
    }
  ]
}
```

---

## Hardness Levels

### `hard` - Non-negotiable
- Examples: Security boundaries, data privacy, legal compliance
- Cannot be violated without explicit operator approval
- System must refuse to proceed

### `soft` - Negotiable with justification
- Examples: "Avoid migrations during launch", "Use only local models"
- Can be violated if evidence strong and risks understood
- Requires human approval or operator override

### `historical` - Time-bound legacy decisions
- Examples: "We chose OpenClaw because it was already deployed"
- Should be revalidated periodically
- Often become negotiable over time

### `temporary` - Explicitly short-term
- Examples: "Until Q2 2026", "During beta testing"
- Have explicit expiry dates
- System should flag approaching expiry

---

## Negotiability Score

0.0 = Absolutely not negotiable  
1.0 = Fully negotiable, just show me the evidence

Examples:
- "Must not expose user data" → 0.0 (hard)
- "Prefer local models" → 0.8 (soft/historical)
- "Avoid migrations during launch" → 0.7 (soft/temporary)
- "Use Telegram as primary channel" → 0.6 (historical/soft)
- "One-person operability" → 0.5 (business constraint)

---

## Constraint Revisability Flow

### Step 1: Constraint Query

When system encounters constraint:

```json
{
  "question": "Can we migrate OpenClaw state to SQLite?",
  "constraint_checked": "CONST-2026-02-001: We avoid major migrations during launch month",
  "current_status": "soft, expires 2026-04-01",
  "negotiability": 0.7,
  "requires_approval": true,
  "approval_path": "operator_override"
}
```

### Step 2: Evidence Collection

System gathers:
- Current constraint state
- Why constraint exists
- Current validity conditions
- Related constraints
- Violation history

### Step 3: Proposal

System proposes:

> "Constraint 'avoid migrations during launch' is soft and expires Apr 1. 
> 
> Evidence for relaxation:
> - Launch completed Mar 15 (1 day ago)
> - No critical bugs present
> - State loss pattern repeating despite patches
> - Migration effort: Medium (2 weeks)
> - Reversibility: High (backup exists)
> - Blast radius: Low (local to OpenClaw)
> 
> Recommendation: Relax constraint for 14-day migration window, then revalidate."

### Step 4: Human Decision

Human decides:
- Approve relaxation
- Deny relaxation
- Modify conditions
- Schedule revisit

### Step 5: Constraint Update

```json
{
  "constraint_id": "CONST-2026-02-001",
  "action": "relaxed",
  "relaxation": {
    "allowed_when": "Post-launch (after Mar 15), with backup",
    "max_duration": "14 days",
    "requires_approval": "Operator signature",
    "rollback_required": true
  },
  "expires": "2026-03-29",
  "updated_by": "Operator override"
}
```

---

## Integration Points

### With Complaint-to-Contract Compiler

Contract translation must check constraints:

```json
{
  "complaint_id": "INC-2026-03-14-001",
  "proposed_fix": "Migrate to SQLite-backed task ledger",
  "constraints_affected": [
    {
      "constraint_id": "CONST-2026-02-001",
      "type": "avoid_migrations_during_launch",
      "action_required": "relaxation"
    }
  ],
  "escalation_required": true,
  "reason": "Proposed fix violates soft constraint requiring relaxation"
}
```

### With Escalation Engine

Constraints determine escalation path:

```json
{
  "escalation": {
    "type": "constraint_relaxation",
    "constraint_id": "CONST-2026-02-001",
    "proposed_relaxation": "Allow 14-day migration window",
    "justification": "Launch complete, state loss pattern repeating",
    "approval_required": "operator"
  }
}
```

### With Promise Ledger

Constraints affect promise fulfillment:

```json
{
  "promise_id": "PRM-2026-03-10-003",
  "fulfillment_blocked_by": {
    "constraint_id": "CONST-2026-02-001",
    "type": "soft",
    "relaxation_needed": true
  },
  "mitigation_available": "Local in-memory ledger (temporary)",
  "permanent_fix_blocked_until": "Constraint relaxed"
}
```

---

## Why This Matters

Raw Thread 2's critique emphasized:

> "A lot of bad system behavior comes from models treating old decisions as sacred commandments instead of time-bound tradeoffs. So the rule should be: respect current constraints operationally, but do not mistake them for permanent strategy."

Without constraint registry:
- Old decisions become dogma
- System can't question architectural assumptions
- Strategic alternatives never explored
- Same mistakes repeated ("we can't do X because we chose Y")
- Human escalation blocked by false constraints

With constraint registry:
- Constraints are explicit, time-bound, negotiable
- System can propose constraint relaxation with evidence
- Strategic alternatives properly explored
- Human decisions informed by constraint context
- Evolution of architecture tracked and justified

---

## Implementation Requirements

### Files to Create

- `shared_core/registry/constraint_registry.json`
- `shared_core/registry/decision_rights.json`
- `openclaw/src/constraint_checker.py`
- `openclaw/src/escalation/constraint_relaxation.py`
- `scripts/validate_constraints.sh`

### Tools Needed

1. **Constraint checker**
   - Look up active constraints
   - Evaluate validity conditions
   - Check expiry dates
   - Calculate negotiability

2. **Constraint manager**
   - Update constraint hardness
   - Record violations
   - Track relaxations
   - Schedule revalidation

3. **Escalation router**
   - Determine if constraint blocks action
   - Build relaxation proposal
   - Route to appropriate human

---

## Example: Full Constraint Flow

### Scenario: System wants to add state ledger

**Step 1: Encounter constraint**

> "Proposed: Add SQLite-backed task ledger to fix state loss"
>
> Constraint check:
> - `CONST-2026-02-001: Avoid major migrations during launch month`
> - Status: soft, expires 2026-04-01
> - Negotiability: 0.7
> - Requires approval: Yes

**Step 2: Gather evidence**

- Launch completed Mar 15 (1 day ago)
- Current constraint still technically valid (expires Apr 1)
- But rationale ("stability critical for launch") no longer applies
- State loss pattern repeating despite patches
- Migration effort: 2 weeks, reversible

**Step 3: Propose relaxation**

> "Constraint 'avoid migrations during launch' is soft and expires in 18 days.
> 
> Launch completed 1 day ago. Rationale no longer applies.
> 
> Proposed relaxation: Allow 14-day migration window starting Mar 16, 2026.
> 
> Conditions:
> - Backup existing state before migration
> - Rollback path tested
> - Operator signature required
> - Revalidate Apr 1, 2026
> 
> Recommendation: Approve relaxation for this migration only."

**Step 4: Human decision**

> "Approved. Migration window Mar 16-29, 2026. Revalidate Apr 1."

**Step 5: Update constraint**

> `CONST-2026-02-001` updated with relaxation:
> - Allowed: Migration Mar 16-29, 2026
> - Conditions: Backup + rollback tested + operator signature
> - Expires: 2026-03-29

**Step 6: Proceed with migration**

> State ledger migration begins, tracked against relaxed constraint.

---

*Status: thread-derived. Requires repo audit before implementation. Identified as critical missing piece in Raw Thread 2's critique.*
