# MetaOS Core Specification

**Status**: draft (pending implementation)  
**Source**: RAW THREAD FULL + RAW THREAD 2 CRITIQUE + All Three Repo Audits  
**Date**: 2026-03-14  
**Purpose**: Universal problem-solving primitives shared across OpenClaw, Scribblios, and SoftSpot

---

## Overview

The MetaOS Core is the **universal layer** that sits above all three domain supervisors (OpenClaw, Scribblios, SoftSpot) and provides:
- Universal stores (incident ledger, promise ledger, lesson store, etc.)
- Universal engines (complaint grounding, contract classification, scope routing, etc.)
- Shared protocols (issue lifecycle, state machine, etc.)
- Shared judges/reviewers (technical verifier, founder-judge, repair-debt auditor, etc.)

**Key insight**: All three systems are the same kind of machine (take goals, operate under constraints, use agents, have memory, produce outputs, can disappoint users, can drift, can improve, can accumulate repair debt, can become wrong architecture). Therefore, they can share the same problem-solving primitives.

---

## Architecture

### Layered Model

```
User Complaint / Bug Report / Feedback
    ↓
Domain Supervisor (OpenClaw/Scribblios/SoftSpot)
    ↓
MetaOS Core (Universal Layer)
    ↓
Domain Runtime (OpenClaw/Scribblios/SoftSpot)
```

**Components**:
1. **Universal Stores** - Incident ledger, promise ledger, lesson store, etc.
2. **Universal Engines** - Complaint grounding, contract classification, scope routing, etc.
3. **Shared Protocols** - Issue lifecycle, state machine, etc.
4. **Shared Judges/Reviewers** - Technical verifier, founder-judge, repair-debt auditor, etc.

---

## Universal Stores

### 1. Incident Ledger

**Purpose**: Central storage for all incidents across all three systems

**Storage**: SQLite database (`~/.openclaw/ledgers/metaos_incidents.db`)

**Schema**:
```sql
CREATE TABLE incidents (
    id TEXT PRIMARY KEY,
    system TEXT,  -- openclaw, scribblios, softspot
    complaint_id TEXT,
    status TEXT,  -- open, investigating, fixed, resolved, closed
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    resolved_at TIMESTAMP,
    severity TEXT,  -- low, medium, high, critical
    category TEXT,  -- runtime, state, trust, capability, scope, architecture
    scope_level TEXT,  -- user, tenant, cohort, global, vendor
    user_id TEXT,
    channel TEXT,
    description TEXT,
    root_cause TEXT,
    fix_summary TEXT,
    rollback_steps TEXT,
    artifacts TEXT,  -- JSON array of artifact paths
    promises TEXT,  -- JSON array of promise IDs
    lessons TEXT,  -- JSON array of lesson IDs
    complexity_score TEXT,  -- JSON complexity scorecard
    escalated BOOLEAN,
    escalated_to TEXT,
    escalated_at TIMESTAMP,
    closed_at TIMESTAMP,
    closed_reason TEXT
);

CREATE INDEX idx_incidents_system ON incidents(system);
CREATE INDEX idx_incidents_status ON incidents(status);
CREATE INDEX idx_incidents_created_at ON incidents(created_at);
CREATE INDEX idx_incidents_user_id ON incidents(user_id);
CREATE INDEX idx_incidents_category ON incidents(category);
```

**Operations**:
- `create_incident(system, complaint_id, severity, category, scope, description)`
- `update_incident(id, status, fix_summary, root_cause)`
- `resolve_incident(id, resolved_at, fix_summary)`
- `close_incident(id, closed_at, closed_reason)`
- `get_incidents_by_system(system)`
- `get_incidents_by_status(status)`
- `get_incidents_by_user(user_id)`
- `get_incidents_by_category(category)`
- `get_recent_incidents(days)`

**Integration**:
- Must work across all three systems
- Must link to promise ledger
- Must link to lesson store
- Must support cross-system queries

---

### 2. Promise Ledger

**Purpose**: Track all promises made to users across all three systems

**Storage**: SQLite database (`~/.openclaw/ledgers/metaos_promises.db`)

**Schema**:
```sql
CREATE TABLE promises (
    id TEXT PRIMARY KEY,
    system TEXT,  -- openclaw, scribblios, softspot
    user_id TEXT,
    channel TEXT,
    scope_level TEXT,  -- user, tenant, cohort, global
    promise_text TEXT,
    promise_type TEXT,  -- task, feature, fix, commitment, SLA
    status TEXT,  -- pending, fulfilled, broken, expired, overridden
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    expected_completion TIMESTAMP,
    actual_completion TIMESTAMP,
    fulfilled_at TIMESTAMP,
    broken_at TIMESTAMP,
    expired_at TIMESTAMP,
    overridden_at TIMESTAMP,
    severity TEXT,  -- low, medium, high, critical
    incident_id TEXT,
    description TEXT,
    context TEXT,  -- JSON context
    artifacts TEXT,  -- JSON array of artifact paths
    update_owed BOOLEAN,
    update_message TEXT,
    closed_at TIMESTAMP,
    closed_reason TEXT
);

CREATE INDEX idx_promises_system ON promises(system);
CREATE INDEX idx_promises_status ON promises(status);
CREATE INDEX idx_promises_created_at ON promises(created_at);
CREATE INDEX idx_promises_user_id ON promises(user_id);
CREATE INDEX idx_promises_expected_completion ON promises(expected_completion);
CREATE INDEX idx_promises_update_owed ON promises(update_owed);
```

**Operations**:
- `create_promise(system, user_id, channel, scope, text, type, expected_completion)`
- `fulfill_promise(id, actual_completion)`
- `break_promise(id, reason)`
- `check_overdue_promises()`
- `get_pending_promises(user_id, system)`
- `update_promise(id, update_text)`
- `close_promise(id, closed_at, closed_reason)`

**Integration**:
- Must work across all three systems
- Must link to incident ledger
- Must support cross-system queries
- Must support user-specific queries

---

### 3. Lesson Store with Decay

**Purpose**: Learn from incidents across all three systems

**Storage**: SQLite database (`~/.openclaw/ledgers/metaos_lessons.db`)

**Schema**:
```sql
CREATE TABLE lessons (
    id TEXT PRIMARY KEY,
    system TEXT,  -- openclaw, scribblios, softspot (or "shared" for cross-system)
    lesson_type TEXT,  -- bug_pattern, architecture_pattern, workflow_pattern, content_pattern
    confidence REAL,  -- 0-1 confidence level
    recency_weight REAL,  -- 0-1 recency weight
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    expires_at TIMESTAMP,
    decay_rate REAL,  -- decay rate per day
    category TEXT,  -- runtime, state, trust, capability, scope, architecture
    pattern TEXT,  -- JSON pattern
    solution TEXT,  -- JSON solution
    effectiveness_score REAL,  -- 0-1 effectiveness
    conflict_with TEXT,  -- conflicting lesson ID
    conflict_resolved BOOLEAN,
    artifacts TEXT,  -- JSON array of artifact paths
    related_incidents TEXT,  -- JSON array of incident IDs
    related_promises TEXT,  -- JSON array of promise IDs
    user_id TEXT,
    scope_level TEXT
);

CREATE INDEX idx_lessons_system ON lessons(system);
CREATE INDEX idx_lessons_type ON lessons(lesson_type);
CREATE INDEX idx_lessons_confidence ON lessons(confidence);
CREATE INDEX idx_lessons_created_at ON lessons(created_at);
CREATE INDEX idx_lessons_expires_at ON lessons(expires_at);
```

**Decay Mechanism**:
```
recency_weight = exp(-decay_rate * days_since_created)
confidence = confidence * recency_weight
if (confidence < threshold) {
  expire_lesson(id)
}
```

**Operations**:
- `create_lesson(system, type, confidence, pattern, solution)`
- `update_lesson(id, effectiveness_score, confidence)`
- `decay_lessons()` - Update recency weights
- `expire_lessons()` - Remove expired lessons
- `get_lessons_by_type(type)`
- `get_lessons_by_category(category)`
- `get_lessons_by_system(system)`
- `find_similar_lessons(pattern)`
- `check_conflicts(lesson_id)`

**Integration**:
- Must work across all three systems
- Must handle different lesson types (bug patterns, architecture patterns, content patterns)
- Must support cross-system queries
- Must support decay and expiry

---

### 4. Constraint Registry

**Purpose**: Track all constraints (hard, soft, historical, temporary)

**Storage**: SQLite database (`~/.openclaw/ledgers/metaos_constraints.db`)

**Schema**:
```sql
CREATE TABLE constraints (
    id TEXT PRIMARY KEY,
    system TEXT,  -- openclaw, scribblios, softspot (or "shared")
    constraint_type TEXT,  -- hard, soft, historical, temporary
    constraint_text TEXT,
    origin TEXT,  -- user_request, system_requirement, policy, legacy
    rationale TEXT,
    owner TEXT,  -- who owns this constraint
    negotiability_score REAL,  -- 0-1 (0 = non-negotiable, 1 = fully negotiable)
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    expires_at TIMESTAMP,
    revalidation_date TIMESTAMP,
    status TEXT,  -- active, expired, overridden, deprecated
    artifacts TEXT,  -- JSON array of artifact paths
    related_incidents TEXT,  -- JSON array of incident IDs
    related_promises TEXT,  -- JSON array of promise IDs
    related_lessons TEXT  -- JSON array of lesson IDs
);

CREATE INDEX idx_constraints_system ON constraints(system);
CREATE INDEX idx_constraints_type ON constraints(constraint_type);
CREATE INDEX idx_constraints_status ON constraints(status);
CREATE INDEX idx_constraints_expires_at ON constraints(expires_at);
CREATE INDEX idx_constraints_revalidation_date ON constraints(revalidation_date);
```

**Operations**:
- `create_constraint(system, type, text, origin, rationale, owner, negotiability)`
- `update_constraint(id, text, negotiability, revalidation_date)`
- `expire_constraint(id, expires_at)`
- `override_constraint(id, override_reason)`
- `deprecate_constraint(id, deprecation_reason)`
- `get_active_constraints(system)`
- `get_constraints_by_type(type)`
- `get_constraints_by_owner(owner)`
- `check_revalidation_due()`

**Integration**:
- Must work across all three systems
- Must support constraint revisability
- Must track negotiability
- Must support expiry and revalidation

---

### 5. Decision Rights Matrix

**Purpose**: Define who decides what (autonomous vs human boundaries)

**Storage**: JSON file (`~/.openclaw/ledgers/metaos_decision_rights.json`)

**Schema**:
```json
{
  "autonomous_decisions": [
    {
      "decision_type": "local_mitigation",
      "description": "Apply local mitigation for incident",
      "scope": ["user", "tenant"],
      "systems": ["openclaw", "scribblios", "softspot"],
      "conditions": ["severity <= medium", "rollback_available"]
    },
    {
      "decision_type": "scoped_user_improvement",
      "description": "Make user-specific improvement",
      "scope": ["user"],
      "systems": ["openclaw", "scribblios", "softspot"],
      "conditions": ["no_cross_user_impact", "reversible"]
    },
    {
      "decision_type": "repair_branch",
      "description": "Create repair branch for fix",
      "scope": ["user", "tenant", "cohort"],
      "systems": ["openclaw", "scribblios", "softspot"],
      "conditions": ["tests_pass", "review_approved"]
    },
    {
      "decision_type": "validation_and_canary",
      "description": "Run validation and canary deployment",
      "scope": ["user", "tenant", "cohort"],
      "systems": ["openclaw", "scribblios", "softspot"],
      "conditions": ["tests_pass", "canary_metrics_ok"]
    },
    {
      "decision_type": "open_incident",
      "description": "Open incident for complaint",
      "scope": ["user", "tenant", "cohort", "global"],
      "systems": ["openclaw", "scribblios", "softspot"],
      "conditions": []
    },
    {
      "decision_type": "escalate_issue",
      "description": "Escalate issue to human",
      "scope": ["user", "tenant", "cohort", "global"],
      "systems": ["openclaw", "scribblios", "softspot"],
      "conditions": ["severity >= high"]
    }
  ],
  "human_decisions": [
    {
      "decision_type": "product_scope_expansion",
      "description": "Expand product scope",
      "scope": ["global"],
      "systems": ["openclaw", "scribblios", "softspot"],
      "reason": "Product direction decision"
    },
    {
      "decision_type": "architecture_replacement",
      "description": "Replace system architecture",
      "scope": ["global"],
      "systems": ["openclaw", "scribblios", "softspot"],
      "reason": "High-risk architectural change"
    },
    {
      "decision_type": "third_party_vendor_adoption",
      "description": "Adopt third-party vendor",
      "scope": ["global"],
      "systems": ["openclaw", "scribblios", "softspot"],
      "reason": "Vendor selection decision"
    },
    {
      "decision_type": "migration_off_core_subsystem",
      "description": "Migrate off core subsystem",
      "scope": ["global"],
      "systems": ["openclaw", "scribblios", "softspot"],
      "reason": "High-risk migration"
    },
    {
      "decision_type": "pricing_policy_change",
      "description": "Change pricing policy",
      "scope": ["global"],
      "systems": ["openclaw", "scribblios", "softspot"],
      "reason": "Business decision"
    },
    {
      "decision_type": "major_trust_brand_change",
      "description": "Major trust/brand change",
      "scope": ["global"],
      "systems": ["openclaw", "scribblios", "softspot"],
      "reason": "Trust/brand impact"
    },
    {
      "decision_type": "production_approval_high_risk",
      "description": "Approve high-risk production change",
      "scope": ["global"],
      "systems": ["openclaw", "scribblios", "softspot"],
      "reason": "High-risk production change"
    }
  ]
}
```

**Operations**:
- `can_make_autonomous_decision(decision_type, scope, system)`
- `requires_human_approval(decision_type, scope, system)`
- `get_autonomous_decisions(system)`
- `get_human_decisions(system)`
- `update_decision_rights(decision_type, scope, system, new_rules)`

**Integration**:
- Must work across all three systems
- Must enforce autonomous vs human boundaries
- Must support scope-based decisions
- Must support system-specific rules

---

### 6. Repair Debt Ledger

**Purpose**: Track architectural debt across all three systems

**Storage**: SQLite database (`~/.openclaw/ledgers/metaos_repair_debt.db`)

**Schema**:
```sql
CREATE TABLE repair_debt (
    id TEXT PRIMARY KEY,
    system TEXT,  -- openclaw, scribblios, softspot
    debt_type TEXT,  -- complexity, technical_debt, patch_spaghetti, architecture_debt
    description TEXT,
    severity TEXT,  -- low, medium, high, critical
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    resolved_at TIMESTAMP,
    complexity_score TEXT,  -- JSON complexity scorecard
    related_incidents TEXT,  -- JSON array of incident IDs
    related_lessons TEXT,  -- JSON array of lesson IDs
    consolidation_required BOOLEAN,
    consolidation_deadline TIMESTAMP,
    consolidation_status TEXT,  -- pending, in_progress, completed, overdue
    artifacts TEXT,  -- JSON array of artifact paths
    user_id TEXT,
    scope_level TEXT
);

CREATE INDEX idx_repair_debt_system ON repair_debt(system);
CREATE INDEX idx_repair_debt_type ON repair_debt(debt_type);
CREATE INDEX idx_repair_debt_severity ON repair_debt(severity);
CREATE INDEX idx_repair_debt_consolidation_required ON repair_debt(consolidation_required);
CREATE INDEX idx_repair_debt_consolidation_deadline ON repair_debt(consolidation_deadline);
CREATE INDEX idx_repair_debt_consolidation_status ON repair_debt(consolidation_status);
```

**Operations**:
- `create_repair_debt(system, type, description, severity, complexity_score)`
- `update_repair_debt(id, consolidation_status, resolved_at)`
- `check_consolidation_due()` - Check for overdue consolidation
- `get_repair_debt_by_system(system)`
- `get_repair_debt_by_type(type)`
- `get_overdue_consolidation()`

**Integration**:
- Must work across all three systems
- Must track complexity scores
- Must trigger consolidation when due
- Must support cross-system queries

---

## Universal Engines

### 1. Complaint Grounding Engine

**Purpose**: Find what user is referring to (referent resolution)

**Input**: User complaint (natural language)

**Output**: Resolved referent with confidence

**Process**:
1. Search recent context (last 7 days)
2. Generate candidate list (3-4 options)
3. Ask confirmation quiz
4. User selects or clarifies
5. Return resolved referent

**Integration**:
- Must work across all three systems
- Must respect system-specific context formats
- Must support cross-system queries

### 2. Contract Classifier

**Purpose**: Classify complaint into broken contract categories

**Input**: Resolved complaint

**Output**: Broken contract with category

**Categories**:
- Runtime (liveness, performance, timeout)
- State (memory loss, data corruption)
- Trust (false promise, broken commitment)
- Capability (missing feature, wrong behavior)
- Scope (wrong user/tenant, cross-user contamination)
- Architecture (wrong design, scalability issue)

**Integration**:
- Must work across all three systems
- Must support system-specific categories
- Must support cross-system queries

### 3. Scope Router

**Purpose**: Route by impact scope

**Input**: Broken contract

**Output**: Scope level and repair lane

**Scope Levels**:
- User (user-specific)
- Tenant (tenant-specific)
- Cohort (group of users)
- Global (all users)
- Vendor (third-party)

**Repair Lanes**:
- Local fix (user-specific)
- Global fix (system-wide)
- Strategic alternative (architecture change)

**Integration**:
- Must work across all three systems
- Must respect scope boundaries
- Must support cross-system routing

### 4. Mitigation Router

**Purpose**: Decide safe mitigations

**Input**: Incident

**Output**: Mitigation actions

**Mitigations**:
- Temporary fix
- Degraded mode
- Feature disable
- Rollback
- Escalation

**Integration**:
- Must work across all three systems
- Must respect decision rights
- Must support system-specific mitigations

### 5. Escalation Engine

**Purpose**: Escalate to human when needed

**Input**: Incident requiring human approval

**Output**: Escalation packet

**Escalation Packet**:
- Incident summary
- Root cause
- Fix proposal
- Risk assessment
- Recommended action
- Decision deadline

**Integration**:
- Must work across all three systems
- Must respect decision rights
- Must support system-specific escalation

### 6. Strategic Alternatives Engine

**Purpose**: Explore build vs buy vs replace

**Input**: Incident requiring architectural decision

**Output**: Strategic alternatives brief

**Alternatives**:
- Continue upgrading current subsystem
- Port in existing plugin
- Replace subsystem entirely
- Isolate and narrow subsystem role
- Wrap current system harder

**Evaluation Criteria**:
- Migration effort
- Reversibility
- Blast radius
- Trust impact
- Operational burden
- Speed to user benefit
- Long-term complexity
- Compatibility with product promises

**Integration**:
- Must work across all three systems
- Must support system-specific alternatives
- Must support cross-system comparisons

### 7. Redesign Trigger Engine

**Purpose**: Monitor triggers for redesign

**Input**: Recent incidents

**Output**: Redesign incident (if triggered)

**Triggers**:
- Same subsystem patched 3+ times in 7 days
- New sources of truth 2+ introduced
- Same complaint returns twice after "fix"
- Reliability vs complexity (reliability ↑ marginal, complexity ↑↑)

**Integration**:
- Must work across all three systems
- Must monitor cross-system patterns
- Must support system-specific triggers

### 8. Lesson Extractor

**Purpose**: Extract patterns from incidents

**Input**: Resolved incident

**Output**: Lesson with confidence

**Process**:
1. Analyze incident root cause
2. Identify pattern
3. Extract solution
4. Calculate confidence
5. Store lesson with decay

**Integration**:
- Must work across all three systems
- Must support cross-system pattern detection
- Must support lesson decay

### 9. Judge/Reviewer Orchestrator

**Purpose**: Coordinate judge suite

**Input**: Incident requiring review

**Output**: Adjudication decision

**Judges**:
- Technical verifier
- AI error reviewer
- Blind founder-judge
- Repair-debt auditor
- Test architect
- Strategic alternatives reviewer

**Integration**:
- Must work across all three systems
- Must support system-specific reviewers
- Must support cross-system coordination

---

## Shared Protocols

### Unified Issue Lifecycle

**States**:
```
COMPLAINT → INCIDENT → INVESTIGATING → FIXED → RESOLVED → CLOSED
    ↓           ↓           ↓            ↓         ↓
    └───────────┴───────────┴────────────┴─────────┴─> REOPENED (if fix fails)
```

**Transitions**:
- `complaint → incident`: Complaint verified, incident opened
- `incident → investigating`: Investigation started
- `investigating → fixed`: Fix implemented
- `fixed → resolved`: Fix verified
- `resolved → closed`: Incident closed
- `any → reopened`: Fix failed, reopen incident

**Integration**:
- Must work across all three systems
- Must support system-specific states
- Must support cross-system queries

---

## Shared Judges/Reviewers

### 1. Technical Verifier

**Role**: Verify technical correctness

**Tasks**:
- Review fix implementation
- Run tests
- Check acceptance criteria
- Verify rollback steps

**Output**: Technical verification report

### 2. AI Error Reviewer

**Role**: Review AI coding errors

**Tasks**:
- Check AI error catalog
- Run upstream defenses
- Run downstream defenses
- Verify no new AI errors

**Output**: AI error review report

### 3. Blind Founder-Judge

**Role**: Outside-human sanity check (limited context)

**Tasks**:
- Review complaint + diagnosis summary + files changed
- Ask: "Does this feel overcomplicated?"
- Ask: "Would a sane human think this is patch spaghetti?"
- Second informed pass (with diffs if needed)

**Output**: Founder-judge sanity report

### 4. Repair-Debt Auditor

**Role**: Look across recent incidents for accumulation patterns

**Tasks**:
- Analyze recent incidents (last 5-10)
- Count hot patches
- Track state surfaces
- Calculate complexity score
- Evaluate redesign triggers

**Output**: Repair-debt audit report

### 5. Test Architect

**Role**: Design test ladder

**Tasks**:
- Design acceptance criteria
- Define validation gates
- Review test coverage
- Verify test ladder completeness

**Output**: Test architecture report

### 6. Strategic Alternatives Reviewer

**Role**: Review strategic alternatives

**Tasks**:
- Review alternatives brief
- Evaluate options
- Check evaluation criteria
- Verify recommendation

**Output**: Strategic alternatives review report

---

## Implementation Plan

### Phase 1: Universal Stores (Week 1-2)

**Tasks**:
1. Create incident ledger (SQLite)
2. Create promise ledger (SQLite)
3. Create lesson store with decay (SQLite)
4. Create constraint registry (SQLite)
5. Create decision rights matrix (JSON)
6. Create repair debt ledger (SQLite)

**Deliverables**:
- `src/ledgers/incident_db.mjs`
- `src/ledgers/promise_db.mjs`
- `src/ledgers/lesson_store.mjs`
- `src/ledgers/constraint_registry.mjs`
- `src/ledgers/decision_rights.json`
- `src/ledgers/repair_debt_db.mjs`

### Phase 2: Universal Engines (Week 3-4)

**Tasks**:
1. Implement complaint grounding engine
2. Implement contract classifier
3. Implement scope router
4. Implement mitigation router
5. Implement escalation engine
6. Implement strategic alternatives engine
7. Implement redesign trigger engine
8. Implement lesson extractor
9. Implement judge/reviewer orchestrator

**Deliverables**:
- `src/engines/complaint_grounding.mjs`
- `src/engines/contract_classifier.mjs`
- `src/engines/scope_router.mjs`
- `src/engines/mitigation_router.mjs`
- `src/engines/escalation_engine.mjs`
- `src/engines/strategic_alternatives.mjs`
- `src/engines/redesign_trigger.mjs`
- `src/engines/lesson_extractor.mjs`
- `src/engines/judge_orchestrator.mjs`

### Phase 3: Shared Protocols (Week 5-6)

**Tasks**:
1. Implement unified issue lifecycle
2. Create state machine
3. Implement transitions
4. Create protocol documentation

**Deliverables**:
- `src/protocols/issue_lifecycle.mjs`
- `src/protocols/state_machine.mjs`
- `src/protocols/transitions.mjs`
- `src/protocols/protocol_docs.md`

### Phase 4: Shared Judges (Week 7-8)

**Tasks**:
1. Implement technical verifier
2. Implement AI error reviewer
3. Implement blind founder-judge
4. Implement repair-debt auditor
5. Implement test architect
6. Implement strategic alternatives reviewer

**Deliverables**:
- `src/judges/technical_verifier.mjs`
- `src/judges/ai_error_reviewer.mjs`
- `src/judges/founder_judge.mjs`
- `src/judges/repair_debt_auditor.mjs`
- `src/judges/test_architect.mjs`
- `src/judges/strategic_alternatives_reviewer.mjs`

### Phase 5: Integration (Week 9-10)

**Tasks**:
1. Integrate all components
2. Test end-to-end flows
3. Update documentation
4. Deploy to staging

**Deliverables**:
- Integration tests
- Documentation updates
- Staging deployment

---

## Verification

### Unit Tests

- [ ] Incident ledger CRUD operations work correctly
- [ ] Promise ledger tracks promises correctly
- [ ] Lesson store decays correctly
- [ ] Constraint registry manages constraints correctly
- [ ] Decision rights matrix enforces boundaries
- [ ] Repair debt ledger tracks debt correctly
- [ ] Complaint grounding resolves referents correctly
- [ ] Contract classifier classifies correctly
- [ ] Scope routes correctly
- [ ] Mitigation router suggests correct mitigations
- [ ] Escalation engine creates correct packets
- [ ] Strategic alternatives engine generates alternatives
- [ ] Redesign trigger engine detects triggers
- [ ] Lesson extractor extracts lessons correctly
- [ ] Judge orchestrator coordinates judges correctly

### Integration Tests

- [ ] End-to-end complaint → incident → fix → resolve flow
- [ ] Cross-system incident tracking
- [ ] Cross-system promise tracking
- [ ] Cross-system lesson sharing
- [ ] Cross-system decision rights enforcement
- [ ] Cross-system repair debt tracking

### Acceptance Criteria

- [ ] All three systems can use shared stores
- [ ] All three systems can use shared engines
- [ ] All three systems can use shared protocols
- [ ] All three systems can use shared judges
- [ ] Cross-system queries work correctly
- [ ] Cross-system pattern detection works

---

## Rollback Plan

### If Implementation Fails

1. **Revert changes** - Git revert of all new files
2. **Restore state** - No state changes (ledgers are new, no existing data)
3. **Document failure** - Record what went wrong
4. **Retry** - Fix issues and retry

---

## Summary

**Components**: 6 universal stores, 9 universal engines, 1 shared protocol, 6 shared judges

**Timeline**: 10 weeks for full implementation

**Deliverables**: 22+ files across 5 phases

**Verification**: Unit tests, integration tests, acceptance criteria

**Rollback**: Git revert, feature flags, documentation

**Integration**: Must work across OpenClaw, Scribblios, and SoftSpot

---

*Status: draft (pending implementation). Based on RAW THREAD FULL + RAW THREAD 2 CRITIQUE + All Three Repo Audits.*
