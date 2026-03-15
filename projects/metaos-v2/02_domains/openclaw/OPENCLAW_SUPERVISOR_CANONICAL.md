# OpenClaw Supervisor Specification

**Status**: draft (pending implementation)  
**Source**: RAW THREAD FULL + RAW THREAD 2 CRITIQUE + OpenClaw Audit  
**Date**: 2026-03-14  
**Purpose**: Self-improving OpenClaw runtime with complaint-to-incident system

---

## Overview

The OpenClaw Supervisor is a **domain-aware repair/problem loop** that sits above the OpenClaw runtime and handles:
- Complaint grounding (referent resolution, confirmation quiz)
- Broken contract classification
- Promise tracking
- Safe-mode transitions
- Meta-repair supervision (Triage → Spec → Review)
- Escalation to human when needed

**Key insight**: OpenClaw runtime is sophisticated (session management, memory, gateway), but lacks self-improving infrastructure.

---

## Architecture

### Layered Model

```
User Complaint
    ↓
OpenClaw Supervisor (Layer 3)
    ↓
MetaOS Core (Layer 4)
    ↓
OpenClaw Runtime (Layer 1)
```

**Components**:
1. **Complaint-to-Contract Compiler** - Translate complaints to violated promises
2. **Incident Ledger** - Track all incidents (complaints, alerts, opportunities)
3. **Promise Ledger** - Track all promises made to users
4. **Meta-Repair Supervisor** - Triage → Spec → Review loop
5. **Safe-Mode Manager** - 7-state model for sick systems
6. **Complexity Governor** - Budget for new artifacts
7. **Meta-Problem Expansion Loop** - 7-pass bounded loop

---

## Components

### 1. Complaint-to-Contract Compiler

**Purpose**: Translate complaints into violated promises/contracts

**Input**: User complaint (natural language)

**Output**: Broken contract with scope

**Process**:

1. **Referent Resolution**
   - Search recent context (last 7 days) for matching topics
   - Generate 3-4 candidate referents
   - Ask confirmation quiz: "Did you mean A, B, or C?"
   - User selects or clarifies

2. **Candidate List Generation**
   - Build list of likely targets from past context
   - Include: session IDs, task IDs, promise IDs, incident IDs
   - Rank by relevance (recency, similarity, user history)

3. **Confirmation Quiz**
   - Short quiz (3-4 options)
   - User-friendly language
   - Allow "none of these" option

4. **Contract Classification**
   - Classify into categories:
     - Runtime (liveness, performance, timeout)
     - State (memory loss, session bloat, data corruption)
     - Trust (false promise, broken commitment, misleading status)
     - Capability (missing feature, wrong behavior, incomplete work)
     - Scope (wrong user/tenant, cross-user contamination)
     - Architecture (wrong design, scalability issue, technical debt)

5. **Scope Routing**
   - Determine scope: user / tenant / cohort / global / vendor
   - Route to appropriate repair lane
   - Decide: local fix vs global fix

**Integration**:
- Must work with existing session transcript format (`~/.openclaw/agents/<agentId>/sessions/<SessionId>.jsonl`)
- Must respect existing session key routing (`session.dmScope`)
- Must integrate with existing session maintenance (`session.maintenance`)

**Output format**:
```json
{
  "complaint_id": "COMP-2026-03-14-001",
  "referent_resolved": true,
  "referent": {
    "type": "delegated_task",
    "id": "task-123",
    "session_key": "agent:main:telegram:dm:123456789"
  },
  "contract_classification": {
    "category": "trust",
    "subcategory": "broken_promise",
    "description": "Promised to complete task X by time Y, but task was lost"
  },
  "scope": {
    "level": "user",
    "user_id": "123456789",
    "channel": "telegram"
  },
  "severity": "high",
  "requires_incident": true,
  "requires_promise_tracking": true
}
```

---

### 2. Incident Ledger

**Purpose**: Central storage for all incidents (complaints, alerts, opportunities)

**Storage**: SQLite database (`~/.openclaw/ledgers/incidents.db`)

**Schema**:
```sql
CREATE TABLE incidents (
    id TEXT PRIMARY KEY,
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

CREATE INDEX idx_incidents_status ON incidents(status);
CREATE INDEX idx_incidents_created_at ON incidents(created_at);
CREATE INDEX idx_incidents_user_id ON incidents(user_id);
CREATE INDEX idx_incidents_category ON incidents(category);
```

**State Machine**:
```
OPEN → INVESTIGATING → FIXED → RESOLVED → CLOSED
    ↓          ↓           ↓
    └──────────┴───────────┴─> REOPENED (if fix fails)
```

**Artifacts**:
- Snapshots (before/after state)
- Diffs (code changes)
- Logs (relevant log lines)
- Tests (regression tests)
- Diffs (session state changes)

**Integration**:
- Must integrate with complaint-to-contract compiler
- Must link to promise ledger
- Must link to lesson store
- Must respect existing session state

---

### 3. Promise Ledger

**Purpose**: Track all promises made to users

**Storage**: SQLite database (`~/.openclaw/ledgers/promises.db`)

**Schema**:
```sql
CREATE TABLE promises (
    id TEXT PRIMARY KEY,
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

CREATE INDEX idx_promises_status ON promises(status);
CREATE INDEX idx_promises_created_at ON promises(created_at);
CREATE INDEX idx_promises_user_id ON promises(user_id);
CREATE INDEX idx_promises_expected_completion ON promises(expected_completion);
CREATE INDEX idx_promises_update_owed ON promises(update_owed);
```

**Operations**:
- `create_promise(user_id, channel, scope, text, type, expected_completion)`
- `fulfill_promise(promise_id, actual_completion)`
- `break_promise(promise_id, reason)`
- `check_overdue_promises()` - Check for overdue promises
- `get_pending_promises(user_id)` - Get pending promises for user
- `update_promise(promise_id, update_text)` - Add update to promise

**Integration**:
- Must integrate with complaint-to-contract compiler
- Must link to incident ledger
- Must integrate with memory system
- Must respect existing session compaction

---

### 4. Meta-Repair Supervisor

**Purpose**: Three-model-role loop (Triage → Spec → Review)

**Components**:

#### Triage Supervisor
**Role**: Heavy reasoning role, collect evidence, diagnose

**Tasks**:
- Collect evidence from incident
- Inspect session transcripts
- Check memory system
- Review recent changes
- Identify root cause
- Propose fix candidates

**Output**: Diagnosis report with fix candidates

#### Spec Writer
**Role**: Write Codex-ready patch specs

**Tasks**:
- Convert diagnosis to Codex spec
- Include: objective, deliverables, constraints, acceptance criteria
- Specify: files to change, lines to change, tests to write
- Include: rollback steps

**Output**: Codex task contract

#### Reviewer
**Role**: Review Codex reports, decide next action

**Tasks**:
- Review Codex output
- Run tests
- Check acceptance criteria
- Decide: accept / patch_again / rollback / escalate
- Update incident status

**Output**: Review memo with decision

**Integration**:
- Must work with existing Codex integration
- Must respect bounded dev cycles (MAX_FILES_CHANGED_DEV=8, MAX_LINES_CHANGED_DEV=400)
- Must include mandatory tests
- Must include rollback steps

---

### 5. Safe-Mode Manager

**Purpose**: 7-state model for sick systems

**States**:
1. **Normal** - System healthy, no issues
2. **Investigating** - Complaint received, investigating root cause
3. **Mitigated** - Temporary fix applied, system usable
4. **Degraded-safe** - Limited functionality, no data loss
5. **Quarantined** - Problem isolated, no further spread
6. **Candidate fix under validation** - Fix in progress, testing
7. **Resolved / Observing** - Fix verified, monitoring for recurrence

**State Transitions**:
```
Normal → Investigating → Mitigated → Degraded-safe → Quarantined → Candidate fix → Resolved
    ↓           ↓             ↓             ↓             ↓              ↓
    └───────────┴─────────────┴─────────────┴─────────────┴──────────────┘
                         (can go back to previous state if fix fails)
```

**User Communication Templates**:
- **Normal**: "Everything is working normally."
- **Investigating**: "I received your complaint and I'm investigating. Service is still usable."
- **Mitigated**: "I've applied a temporary fix. The issue should be resolved, but I'm monitoring."
- **Degraded-safe**: "Some features are temporarily limited, but core functionality works."
- **Quarantined**: "I've isolated the problem to prevent further issues."
- **Candidate fix**: "I'm testing a fix. I'll update you when it's ready."
- **Resolved**: "The issue is fixed. I'll monitor for recurrence."

**Integration**:
- Must integrate with existing session reset policies
- Must respect existing session maintenance
- Must work with existing health endpoints
- Must have user communication templates per state

---

### 6. Complexity Governor

**Purpose**: Budget for new state/services/flags/loops/hot-patches

**Budget Categories**:
- State surfaces (max 5)
- Services (max 3)
- Flags (max 10)
- Background loops (max 5)
- Hot patches (max 2) - **CRITICAL**
- Reviewer roles (max 4)
- Deployment steps (max 6)

**Thresholds**:
- **Green zone**: <70% of budget
- **Yellow zone**: 70-100% of budget
- **Red zone**: >budget → MANDATORY consolidation

**Complexity Scorecard**:
```json
{
  "fix_id": "FIX-2026-03-14-001",
  "incident_id": "INC-2026-03-14-001",
  "complexity_added": {
    "state_surfaces": 1,
    "state_details": [{"type": "sqlite_table", "name": "timeout_ledger"}],
    "services": 0,
    "flags": 2,
    "flag_details": ["timeout_ledger_v2_enabled", "repair_note_dedupe_enabled"],
    "background_loops": 1,
    "loop_details": [{"type": "cron", "name": "timeout_ledger_cleanup", "frequency": "daily"}],
    "hot_patches": 0,
    "reviewer_roles": 0,
    "deployment_steps": 1,
    "deployment_detail": [{"step": "timeout_ledger_migration", "rollback_complexity": "medium"}]
  },
  "complexity_removed": {
    "deprecated_flags": 1,
    "removed_flags": ["legacy_timeout_handling"]
  },
  "net_complexity_change": {
    "state_surfaces": "+1",
    "services": "0",
    "flags": "+1",
    "background_loops": "+1",
    "hot_patches": "0",
    "reviewer_roles": "0",
    "deployment_steps": "+1",
    "overall": "+4 points"
  },
  "complexity_risk": "medium",
  "recommendation": "Approve but schedule consolidation pass in 30 days"
}
```

**Consolidation Triggers**:
- Any category > budget → MANDATORY consolidation
- Same subsystem patched 3+ times in 7 days → redesign
- New sources of truth 2+ introduced → consolidate
- Same complaint returns twice after "fix" → root cause not addressed

**Integration**:
- Must track plugin/skill complexity
- Must work with existing session maintenance
- Must trigger consolidation when exceeded

---

### 7. Meta-Problem Expansion Loop

**Purpose**: Bounded 7-pass loop with expansion and compression

**Passes**:

1. **Solve stated problem** - Make the direct thing work
2. **Generalize solution** - What family of problems does this solve?
3. **Extend to adjacent problems** - What nearby failure modes become solvable?
4. **Orthogonal scan** - Security, UX, founder, adversary perspectives
5. **Simplification and deletion** - What can be removed?
6. **Strategic alternatives scan** - Build vs buy vs replace vs narrow
7. **Stop decision** - Continue or stop?

**Stop Conditions**:
- Pass produces no net complexity reduction
- Pass produces more complexity than value
- Marginal gain falling below threshold
- Time/effort exceeding budget
- Strategic alternative clearly superior

**Continue Conditions**:
- Clear leverage identified
- Major simplification possible
- Strategic insight emerging
- Root cause not yet addressed

**Iteration Limits**: 3-7 passes maximum

**Integration**:
- Must work with existing debugging tools
- Must account for existing plugin/skill ecosystem
- Must respect existing session growth limits

---

## Implementation Plan

### Phase 1: Foundation (Week 1-2)

**Tasks**:
1. Create incident ledger (SQLite)
2. Create promise ledger (SQLite)
3. Implement complaint-to-contract compiler
4. Implement incident state machine

**Deliverables**:
- `src/ledgers/incident_db.mjs`
- `src/ledgers/promise_db.mjs`
- `src/grounding/complaint_compiler.mjs`
- `src/incidents/state_machine.mjs`

### Phase 2: Meta-Repair (Week 3-4)

**Tasks**:
1. Implement Triage supervisor
2. Implement Spec writer
3. Implement Reviewer
4. Integrate with Codex

**Deliverables**:
- `src/supervisor/triage.mjs`
- `src/supervisor/spec_writer.mjs`
- `src/supervisor/reviewer.mjs`
- `src/supervisor/codex_integration.mjs`

### Phase 3: Safe-Mode (Week 5-6)

**Tasks**:
1. Implement 7-state model
2. Implement state transitions
3. Create user communication templates
4. Integrate with health endpoints

**Deliverables**:
- `src/safe_mode/states.mjs`
- `src/safe_mode/transitions.mjs`
- `src/safe_mode/communication_templates.mjs`
- `src/safe_mode/integration.mjs`

### Phase 4: Complexity Governor (Week 7-8)

**Tasks**:
1. Implement budget tracking
2. Implement threshold checking
3. Implement consolidation triggers
4. Create complexity scorecards

**Deliverables**:
- `src/governor/complexity.mjs`
- `src/governor/budgets.mjs`
- `src/governor/triggers.mjs`
- `src/governor/scorecards.mjs`

### Phase 5: Meta-Problem Loop (Week 9-10)

**Tasks**:
1. Implement 7-pass loop
2. Implement stop conditions
3. Implement iteration limits
4. Create pass templates

**Deliverables**:
- `src/loops/expansion_loop.mjs`
- `src/loops/stop_conditions.mjs`
- `src/loops/iteration_limits.mjs`
- `src/loops/pass_templates.mjs`

### Phase 6: Integration (Week 11-12)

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

- [ ] Complaint-to-contract compiler correctly resolves referents
- [ ] Complaint-to-contract compiler generates correct confirmation quiz
- [ ] Complaint-to-contract compiler classifies contracts correctly
- [ ] Incident ledger state machine works correctly
- [ ] Promise ledger tracks promises correctly
- [ ] Safe-mode state transitions work correctly
- [ ] Complexity governor tracks budget correctly
- [ ] Meta-problem loop stops at correct conditions

### Integration Tests

- [ ] End-to-end complaint → incident → fix → resolve flow
- [ ] Promise tracking across session boundaries
- [ ] Safe-mode transitions with user communication
- [ ] Complexity governor consolidation triggers
- [ ] Meta-problem loop expansion and compression

### Acceptance Criteria

- [ ] Complaint grounding works with existing session transcripts
- [ ] Promise tracking integrates with memory system
- [ ] Safe-mode transitions respect session reset policies
- [ ] Complexity governor respects plugin/skill ecosystem
- [ ] Meta-problem loop works with debugging tools

---

## Rollback Plan

### If Implementation Fails

1. **Revert changes** - Git revert of all new files
2. **Restore state** - No state changes (ledgers are new, no existing data)
3. **Document failure** - Record what went wrong
4. **Retry** - Fix issues and retry

### If Integration Fails

1. **Disable new features** - Feature flags to disable new components
2. **Keep existing behavior** - Fall back to existing complaint handling
3. **Document integration issues** - Record what failed
4. **Retry integration** - Fix issues and retry

---

## Summary

**Components**: 7 major components (complaint-to-contract compiler, incident ledger, promise ledger, meta-repair supervisor, safe-mode manager, complexity governor, meta-problem expansion loop)

**Timeline**: 12 weeks for full implementation

**Deliverables**: 28+ files across 6 phases

**Verification**: Unit tests, integration tests, acceptance criteria

**Rollback**: Git revert, feature flags, documentation

**Integration**: Must work with existing session management, memory system, gateway architecture, plugin/skill system

---

*Status: draft (pending implementation). Based on RAW THREAD FULL + RAW THREAD 2 CRITIQUE + OpenClaw Audit.*
