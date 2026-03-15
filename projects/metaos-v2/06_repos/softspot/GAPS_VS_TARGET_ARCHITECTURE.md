# Gaps vs Target Architecture: SoftSpot

**Date**: 2026-03-14  
**Source**: RAW THREAD FULL + RAW THREAD 2 CRITIQUE + SoftSpot Gap Analysis  
**Target**: MetaOS v2 architecture with domain-specific supervisors

---

## Missing Features (Critical)

### 1. No persistence adapter
- **Status**: Not implemented
- **Impact**: Tasks lost on restart
- **Required for**: Production use

### 2. No workflow dispatch layer
- **Status**: Not implemented
- **Impact**: Tasks not dispatched to workers
- **Required for**: Actual dev work

### 3. No routing policy
- **Status**: Not implemented
- **Impact**: Tasks not routed to correct teams
- **Required for**: Team-based work distribution

### 4. No observability
- **Status**: Not implemented
- **Impact**: No visibility into queue health
- **Required for**: Monitoring and debugging

### 5. No concurrency/leases
- **Status**: Not implemented
- **Impact**: Multi-worker unsafe
- **Required for**: Scalability

### 6. No complaint-to-incident system
- **Status**: Not implemented
- **Impact**: Cannot process bug reports
- **Required for**: RAW THREAD 2's core architecture

### 7. No meta-repair supervisor
- **Status**: Not implemented
- **Impact**: Cannot self-improve dev team
- **Required for**: Autonomous dev improvement

### 8. No complexity governor
- **Status**: Not implemented
- **Impact**: Cannot prevent dev bloat
- **Required for**: Code quality

### 9. No safe-mode architecture
- **Status**: Not implemented
- **Impact**: Cannot handle sick dev team
- **Required for**: Graceful failure

### 10. No promise ledger
- **Status**: Not implemented
- **Impact**: Cannot track dev commitments
- **Required for**: Promise tracking

---

## Missing Features (Medium Priority)

### 11. No AI error catalog
- **Status**: Not implemented
- **Impact**: Cannot track AI coding errors
- **Required for**: RAW THREAD 2's AI error defense

### 12. No upstream/downstream error defenses
- **Status**: Not implemented
- **Impact**: Cannot catch AI coding errors
- **Required for**: AI error defense

### 13. No full test ladder
- **Status**: Not implemented (only basic tests exist)
- **Impact**: Cannot guarantee code quality
- **Required for**: RAW THREAD 2's test ladder

### 14. No blue/green deployment
- **Status**: Not implemented
- **Impact**: No safe deployment
- **Required for**: Release safety

### 15. No redesign triggers
- **Status**: Not implemented
- **Impact**: Cannot trigger architecture changes
- **Required for**: RAW THREAD 2's redesign

### 16. No bug discovery engine
- **Status**: Not implemented
- **Impact**: Cannot proactively find bugs
- **Required for**: SoftSpot spec's bug discovery lanes

### 17. No health monitoring
- **Status**: Not implemented
- **Impact**: Cannot monitor dev team health
- **Required for**: SoftSpot spec's health monitoring

### 18. No memory/task protocol
- **Status**: Not implemented
- **Impact**: Cannot share memory across tasks
- **Required for**: SoftSpot spec's memory system

---

## Missing Features (Nice-to-Have)

### 19. No bounded dev cycle enforcement
- **Status**: Not implemented
- **Impact**: Cannot enforce MAX_FILES_CHANGED_DEV=8, MAX_LINES_CHANGED_DEV=400
- **Required for**: SoftSpot spec's bounded cycles

### 20. No Codex integration
- **Status**: Not implemented
- **Impact**: Cannot use Codex for dev tasks
- **Required for**: SoftSpot spec's Codex exec

### 21. No safety gates
- **Status**: Not implemented
- **Impact**: Cannot prevent unsafe changes
- **Required for**: SoftSpot spec's safety gates

### 22. No staging-only enforcement
- **Status**: Not implemented
- **Impact**: Cannot prevent prod changes
- **Required for**: SoftSpot spec's staging-only policy

---

## Partially Implemented Features

### 1. In-memory task queue
- **What exists**: QUEUED → ACTIVE → DONE | FAILED | EXPIRED states, TTL, retry with backoff
- **What's missing**: Persistence, dispatch, routing, observability, concurrency
- **Gap**: Needs persistence adapter + workflow dispatch

### 2. Team registry
- **What exists**: T1-T7 teams with responsibilities
- **What's missing**: Routing policy, team assignment enforcement
- **Gap**: Needs routing implementation

### 3. OpenClaw plugin structure
- **What exists**: openclaw.plugin.json, config schema, entry point exports
- **What's missing**: Config wiring, runtime integration
- **Gap**: Needs config integration

### 4. Basic unit tests
- **What exists**: tests/task-queue.test.js
- **What's missing**: Full 7-level test ladder
- **Gap**: Needs test ladder implementation

### 5. Task lifecycle
- **What exists**: enqueue, dequeue, complete, fail, sweepExpired
- **What's missing**: Concurrency safety, lease management, heartbeat handling
- **Gap**: Needs concurrency/leases implementation

---

## Already Implemented (No Work Needed)

### 1. Basic queue structure
- Task state machine
- TTL management
- Retry with exponential backoff
- Status tracking

### 2. Team registry format
- JSON-based registry
- Team metadata (id, slug, name, responsibilities, description)
- Default team support

### 3. Plugin scaffolding
- openclaw.plugin.json
- Config schema declaration
- Entry point exports
- Task queue factory

### 4. Basic task operations
- enqueue(payload, meta)
- dequeue()
- complete(id)
- fail(id, error)
- sweepExpired()

### 5. State constants
- STATES enum
- DEFAULT_TTL_MS
- MAX_RETRIES
- baseBackoffMs

---

## Prioritized Gap List

### Blockers (Must Fix Before Implementation)

**From SoftSpot Gap Analysis**:
1. **Persistence adapter** - Tasks lost on restart
2. **Workflow dispatch layer** - Tasks not executed
3. **Routing policy** - Tasks not assigned to teams
4. **Concurrency/leases** - Multi-worker unsafe

**From RAW THREAD 2**:
5. **Complaint-to-incident system** - Cannot process bug reports
6. **Meta-repair supervisor** - Cannot self-improve
7. **Promise ledger** - Cannot track commitments
8. **Complexity governor** - Cannot prevent bloat

### High Priority

9. **Observability** - No visibility into queue health
10. **AI error catalog** - Cannot track AI errors
11. **Bug discovery engine** - Cannot proactively find bugs
12. **Health monitoring** - Cannot monitor team health
13. **Safe-mode architecture** - Cannot handle sick states
14. **Full test ladder** - Cannot guarantee quality

### Medium Priority

15. **Upstream/downstream error defenses** - AI error catching
16. **Blue/green deployment** - Safe deployments
17. **Redesign triggers** - Architectural changes
18. **Memory/task protocol** - Task memory sharing
19. **Bounded dev cycle enforcement** - MAX_FILES/LINES limits
20. **Codex integration** - Use Codex for dev tasks

### Low Priority

21. **Safety gates** - Prevent unsafe changes
22. **Staging-only enforcement** - Prevent prod changes

---

## Implementation Notes

### Persistence Adapter

**Current state**: In-memory only

**Required**:
- JSONL backend (simple, append-only)
- SQLite backend (structured queries)
- Redis backend (distributed, high-performance)
- Survive process restarts
- Support queue operations (enqueue, dequeue, complete, fail, sweep)

**Priority**: **CRITICAL** - Blocker for production use

### Workflow Dispatch

**Current state**: Tasks exist but no execution

**Required**:
- Bind tasks to OpenClaw workflows
- Support agent runners
- Support external services
- Execute tasks asynchronously
- Track execution results

**Priority**: **CRITICAL** - Blocker for actual dev work

### Routing Policy

**Current state**: Teams exist but no routing

**Required**:
- Map task metadata to teams
- Support `defaultTeam`
- Support responsibilities matching
- Support priority-based routing
- Log routing decisions

**Priority**: **CRITICAL** - Blocker for team-based distribution

### Concurrency/Leases

**Current state**: Not safe for multi-worker

**Required**:
- Leases prevent race conditions
- Heartbeats detect worker failures
- Requeue on timeout
- Atomic dequeue operations
- Distributed lock support

**Priority**: **CRITICAL** - Blocker for scaling

### Complexity Governor

**Current state**: No complexity tracking

**Required**:
- Budget for files changed (max 8)
- Budget for lines changed (max 400)
- Budget for new state surfaces
- Budget for new services
- Budget for new flags
- Budget for new loops
- Trigger consolidation when exceeded

**Priority**: **HIGH** - Prevent code bloat

### Bug Discovery Engine

**Current state**: No proactive bug finding

**Required**:
- **reasoning_checker_adversarial**: Adversarial testing
- **meaning_preservation_regression**: Regression testing
- **workflow_invariant_audit**: Invariant checking
- **db_artifact_source_reconciliation**: Data consistency

**Priority**: **MEDIUM** - Proactive quality improvement

---

## Summary

**Critical gaps**: 10 features missing (block implementation)

**Medium priority gaps**: 8 features missing (high impact)

**Nice-to-have gaps**: 4 features missing (lower priority)

**Partially implemented**: 5 features need completion

**Already implemented**: 5 features complete (no work needed)

**Total gaps**: 22 features identified

**Implementation effort**: 2-3 weeks for persistence + dispatch (blockers), 4-6 weeks for MetaOS integration, 8-12 weeks for full implementation

**Status**: **Most incomplete of three repos** - 83-100% missing vs spec (softspot-gap-analysis.md)

**Next steps**:
1. Implement persistence adapter (2 weeks)
2. Implement workflow dispatch (2 weeks)
3. Implement routing policy (1 week)
4. Add concurrency/leases (1 week)
5. Integrate MetaOS core (4-6 weeks)

---

*Status: repo-audited (2026-03-14). Findings will inform Phase 1 spec hardening.*
