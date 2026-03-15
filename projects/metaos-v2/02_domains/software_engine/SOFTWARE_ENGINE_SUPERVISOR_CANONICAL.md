# SoftSpot Supervisor Specification

**Status**: draft (pending implementation)  
**Source**: RAW THREAD FULL + RAW THREAD 2 CRITIQUE + SoftSpot Audit + SoftSpot Gap Analysis  
**Date**: 2026-03-14  
**Purpose**: Autonomous dev team infrastructure with persistence, dispatch, routing, and MetaOS integration

---

## Overview

The SoftSpot Supervisor is a **domain-aware repair/problem loop** that sits above the SoftSpot task queue and handles:
- Task persistence (JSONL/SQLite/Redis)
- Workflow dispatch (bind tasks to workers)
- Routing policy (map tasks to teams)
- Concurrency/leases (multi-worker safety)
- Complaint-to-incident system for bug reports
- Meta-repair supervision (Triage → Spec → Review)
- Promise tracking for dev commitments
- Complexity governor to prevent code bloat
- Bug discovery engine (4 lanes)
- AI error defenses (catalog, upstream/downstream)

**Key insight**: SoftSpot has basic task queue and team registry, but is 83-100% missing vs spec (softspot-gap-analysis.md). Needs foundational infrastructure (persistence, dispatch, routing, concurrency) BEFORE MetaOS integration.

---

## Architecture

### Layered Model

```
Dev Task / Bug Report
    ↓
SoftSpot Supervisor (Layer 3)
    ↓
MetaOS Core (Layer 4)
    ↓
SoftSpot Task Queue (Layer 1)
```

**Components**:
1. **Persistence Adapter** - JSONL/SQLite/Redis backend (unique need)
2. **Workflow Dispatch Layer** - Bind tasks to workers (unique need)
3. **Routing Policy** - Map tasks to teams (unique need)
4. **Concurrency/Leases** - Multi-worker safety (unique need)
5. **Complaint-to-Contract Compiler** - Translate bug reports to violated promises
6. **Incident Ledger** - Track all dev incidents
7. **Promise Ledger** - Track dev commitments
8. **Meta-Repair Supervisor** - Triage → Spec → Review loop
9. **Safe-Mode Manager** - 7-state model for sick dev team
10. **Complexity Governor** - Budget for code changes
11. **Meta-Problem Expansion Loop** - 7-pass bounded loop
12. **Bug Discovery Engine** - 4 discovery lanes (unique need)
13. **AI Error Defenses** - Catalog, upstream/downstream (unique need)

---

## Components

### 1. Persistence Adapter (Unique Need - Blocker)

**Purpose**: Survive process restarts (in-memory only currently)

**Options**:
- **JSONL** - Simple, append-only, human-readable
- **SQLite** - Structured queries, transactions, indexed
- **Redis** - Distributed, high-performance, in-memory with persistence

**Recommendation**: Start with JSONL (simplest), migrate to SQLite if queries needed

**JSONL Schema**:
```json
{"type": "task_enqueued", "task_id": "task-123", "timestamp": "2026-03-14T16:00:00Z", "payload": {...}, "meta": {...}}
{"type": "task_dequeued", "task_id": "task-123", "timestamp": "2026-03-14T16:01:00Z", "worker_id": "worker-456"}
{"type": "task_completed", "task_id": "task-123", "timestamp": "2026-03-14T16:05:00Z", "result": {...}}
{"type": "task_failed", "task_id": "task-123", "timestamp": "2026-03-14T16:03:00Z", "error": "..."}
{"type": "task_expired", "task_id": "task-123", "timestamp": "2026-03-14T17:00:00Z"}
```

**SQLite Schema**:
```sql
CREATE TABLE tasks (
    id TEXT PRIMARY KEY,
    status TEXT,  -- QUEUED, ACTIVE, DONE, FAILED, EXPIRED
    payload TEXT,  -- JSON payload
    meta TEXT,  -- JSON meta (team, priority, etc.)
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    enqueued_at TIMESTAMP,
    activated_at TIMESTAMP,
    completed_at TIMESTAMP,
    failed_at TIMESTAMP,
    expired_at TIMESTAMP,
    expires_at TIMESTAMP,
    worker_id TEXT,
    retry_count INTEGER,
    next_retry_at TIMESTAMP,
    error TEXT,
    result TEXT
);

CREATE INDEX idx_tasks_status ON tasks(status);
CREATE INDEX idx_tasks_created_at ON tasks(created_at);
CREATE INDEX idx_tasks_worker_id ON tasks(worker_id);
CREATE INDEX idx_tasks_expires_at ON tasks(expires_at);
```

**Operations**:
- `enqueue(payload, meta)` → persist to storage
- `dequeue()` → query storage for next available task
- `complete(id, result)` → update status
- `fail(id, error)` → update status, schedule retry
- `sweepExpired()` → query and mark expired tasks
- `getTask(id)` → retrieve task by ID
- `getTasksByStatus(status)` → query tasks by status
- `getTasksByTeam(team)` → query tasks by team

**Integration**:
- Must work with existing task queue API
- Must support all lifecycle operations
- Must handle concurrent access (if SQLite/Redis)
- Must survive process restarts

---

### 2. Workflow Dispatch Layer (Unique Need - Blocker)

**Purpose**: Bind tasks to workers (tasks exist but no one executes them)

**Worker Types**:
- **OpenClaw workflows** - OpenClaw agent workflows
- **Agent runners** - Codex, Claude Code, Pi agents
- **External services** - Webhooks, HTTP endpoints

**Dispatch Logic**:
```
task = dequeue()
if (task) {
  worker = select_worker(task.meta.team, task.meta.priority)
  worker.execute(task.payload)
  if (success) {
    complete(task.id, result)
  } else {
    fail(task.id, error)
  }
}
```

**Worker Selection**:
- Match team responsibilities to task requirements
- Consider worker availability
- Consider worker load
- Consider worker priority

**Integration**:
- Must work with existing OpenClaw workflows
- Must support Codex agents
- Must support external services
- Must handle worker failures

---

### 3. Routing Policy (Unique Need - Blocker)

**Purpose**: Map tasks to correct teams (team assignments ignored currently)

**Routing Rules**:
```
if (task.meta.team) {
  route_to(task.meta.team)
} else if (task.payload.responsibilities) {
  match_team(task.payload.responsibilities)
} else {
  route_to(defaultTeam)
}
```

**Team Matching**:
- Match task responsibilities to team responsibilities
- Consider team capacity
- Consider team expertise
- Consider team load

**Default Team**:
- Use `defaultTeam` from config
- Fallback to round-robin
- Fallback to first available team

**Integration**:
- Must work with existing team registry
- Must respect `defaultTeam` config
- Must support responsibilities matching
- Must log routing decisions

---

### 4. Concurrency/Leases (Unique Need - Blocker)

**Purpose**: Multi-worker safety (not safe for multi-worker currently)

**Lease Mechanism**:
```
task = dequeue()
lease_task(task.id, worker_id, lease_duration)
worker.execute(task.payload)
if (success) {
  complete(task.id, result)
  release_lease(task.id)
} else {
  fail(task.id, error)
  release_lease(task.id)
}
```

**Heartbeat Mechanism**:
```
while (task is ACTIVE) {
  heartbeat(task.id, worker_id)
  wait(heartbeat_interval)
}
```

**Requeue on Timeout**:
```
if (lease_expired(task.id)) {
  requeue(task.id, "worker_timeout")
}
```

**Atomic Dequeue**:
- Use database transactions (SQLite)
- Use Redis locks (Redis)
- Use file locks (JSONL - not recommended for multi-worker)

**Integration**:
- Must work with persistence adapter
- Must support multiple workers
- Must prevent race conditions
- Must handle worker failures

---

### 5. Bug Discovery Engine (Unique Need)

**Purpose**: Proactively find bugs (not just reactive to reported bugs)

**Discovery Lanes**:

#### Lane 1: reasoning_checker_adversarial
**Purpose**: Adversarial testing, find edge cases

**Tests**:
- Try to break reasoning
- Find logical inconsistencies
- Test boundary conditions
- Test error handling

**Implementation**:
```
for (task in recent_tasks) {
  adversarial_inputs = generate_adversarial_inputs(task)
  for (input in adversarial_inputs) {
    result = execute(task, input)
    if (unexpected_result(result)) {
      open_incident("adversarial_failure", task, input, result)
    }
  }
}
```

#### Lane 2: meaning_preservation_regression
**Purpose**: Regression testing, ensure meaning preserved

**Tests**:
- Check semantic equivalence
- Check output quality
- Check consistency

**Implementation**:
```
for (task in recent_tasks) {
  original_output = task.result
  rerun_task(task)
  new_output = task.result
  if (meaning_changed(original_output, new_output)) {
    open_incident("regression", task, original_output, new_output)
  }
}
```

#### Lane 3: workflow_invariant_audit
**Purpose**: Invariant checking, ensure workflow invariants hold

**Tests**:
- Check preconditions
- Check postconditions
- Check invariants

**Implementation**:
```
for (task in recent_tasks) {
  if (!check_preconditions(task)) {
    open_incident("precondition_violation", task)
  }
  if (!check_postconditions(task)) {
    open_incident("postcondition_violation", task)
  }
  if (!check_invariants(task)) {
    open_incident("invariant_violation", task)
  }
}
```

#### Lane 4: db_artifact_source_reconciliation
**Purpose**: Data consistency, ensure artifacts match sources

**Tests**:
- Check artifact integrity
- Check data consistency
- Check source reconciliation

**Implementation**:
```
for (artifact in recent_artifacts) {
  source = get_source(artifact)
  if (!reconcile(artifact, source)) {
    open_incident("data_inconsistency", artifact, source)
  }
}
```

**Integration**:
- Must run in background (separate from dev loop)
- Must not block dev work
- Must open incidents for discovered bugs
- Must track discovery metrics

---

### 6. AI Error Defenses (Unique Need)

**Purpose**: Catch AI coding errors (upstream and downstream)

**AI Error Catalog**:
```json
{
  "error_type": "missing_import",
  "frequency": 42,
  "last_seen": "2026-03-14T16:00:00Z",
  "examples": [
    {"file": "src/foo.js", "code": "foo()", "fix": "import { foo } from './bar'"},
    {"file": "src/bar.js", "code": "bar()", "fix": "import { bar } from './baz'"}
  ],
  "prevention": "Add import validation step",
  "detection": "AST analysis, import check"
}
```

**Upstream Defenses** (before execution):
- **Import validation** - Check all imports exist
- **Type checking** - Check types match
- **Syntax validation** - Check syntax is valid
- **Security scan** - Check for security issues

**Downstream Defenses** (after execution):
- **Test execution** - Run tests
- **Lint check** - Run linter
- **Format check** - Check formatting
- **Build check** - Check build succeeds

**Integration**:
- Must run before and after code changes
- Must catch common AI errors
- Must track error patterns
- Must update catalog with new errors

---

## Implementation Plan

### Phase 0: Foundation (Week 1-2)

**Tasks**:
1. Implement persistence adapter (JSONL)
2. Implement workflow dispatch layer
3. Implement routing policy
4. Implement concurrency/leases

**Deliverables**:
- `src/persistence/jsonl_adapter.mjs`
- `src/dispatch/workflow_dispatch.mjs`
- `src/routing/policy.mjs`
- `src/concurrency/leases.mjs`

### Phase 1: MetaOS Integration (Week 3-6)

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

### Phase 2: Meta-Repair (Week 7-8)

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

### Phase 3: Bug Discovery (Week 9-10)

**Tasks**:
1. Implement bug discovery engine
2. Implement 4 discovery lanes
3. Create discovery metrics
4. Integrate with incident ledger

**Deliverables**:
- `src/discovery/engine.mjs`
- `src/discovery/lane1_adversarial.mjs`
- `src/discovery/lane2_regression.mjs`
- `src/discovery/lane3_invariant.mjs`
- `src/discovery/lane4_reconciliation.mjs`

### Phase 4: AI Error Defenses (Week 11-12)

**Tasks**:
1. Create AI error catalog
2. Implement upstream defenses
3. Implement downstream defenses
4. Integrate with Codex

**Deliverables**:
- `src/ai_errors/catalog.mjs`
- `src/ai_errors/upstream_defenses.mjs`
- `src/ai_errors/downstream_defenses.mjs`
- `src/ai_errors/codex_integration.mjs`

### Phase 5: Integration (Week 13-14)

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

- [ ] Persistence adapter survives restarts
- [ ] Workflow dispatch executes tasks correctly
- [ ] Routing policy routes to correct teams
- [ ] Concurrency/leases prevent race conditions
- [ ] Bug discovery engine finds bugs
- [ ] AI error defenses catch errors

### Integration Tests

- [ ] End-to-end task lifecycle (enqueue → dispatch → execute → complete)
- [ ] Multi-worker concurrency (no race conditions)
- [ ] Bug discovery finds bugs proactively
- [ ] AI error defenses catch errors upstream/downstream

### Acceptance Criteria

- [ ] Tasks survive process restarts
- [ ] Tasks are dispatched to workers
- [ ] Tasks are routed to correct teams
- [ ] Multiple workers can consume tasks safely
- [ ] Bugs are discovered proactively
- [ ] AI errors are caught upstream/downstream

---

## Rollback Plan

### If Implementation Fails

1. **Revert changes** - Git revert of all new files
2. **Restore state** - No state changes (ledgers are new)
3. **Document failure** - Record what went wrong
4. **Retry** - Fix issues and retry

---

## Summary

**Components**: 13 major components (persistence adapter, workflow dispatch, routing policy, concurrency/leases, complaint-to-contract compiler, incident ledger, promise ledger, meta-repair supervisor, safe-mode manager, complexity governor, meta-problem expansion loop, bug discovery engine, AI error defenses)

**Unique needs**: Persistence adapter, workflow dispatch, routing policy, concurrency/leases, bug discovery engine, AI error defenses

**Timeline**: 2-3 weeks for blockers (persistence, dispatch, routing, concurrency), 4-6 weeks for MetaOS integration, 8-12 weeks for full implementation

**Deliverables**: 52+ files across 6 phases

**Verification**: Unit tests, integration tests, acceptance criteria

**Rollback**: Git revert, feature flags, documentation

**Integration**: Must work with existing task queue, team registry, OpenClaw plugin structure, Codex integration

---

*Status: draft (pending implementation). Based on RAW THREAD FULL + RAW THREAD 2 CRITIQUE + SoftSpot Audit + SoftSpot Gap Analysis.*
