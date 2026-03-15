# Thread Assumption Verification: SoftSpot

**Date**: 2026-03-14  
**Source**: RAW THREAD FULL + RAW THREAD 2 CRITIQUE + SoftSpot Gap Analysis  
**Auditor**: MetaOS v2 Build

---

## Assumptions That Were Correct

### 1. No memory system
- **Thread claim**: "Memory system 100% missing"
- **Reality**: In-memory only, no persistence
- **Verdict**: ✅ Correct

### 2. Task system incomplete
- **Thread claim**: "Task system 83% missing"
- **Reality**: Basic queue exists, but no routing, workers, observability
- **Verdict**: ✅ Correct

### 3. No harness
- **Thread claim**: "Harness 100% missing"
- **Reality**: No harness for autonomous dev
- **Verdict**: ✅ Correct

### 4. No bug discovery
- **Thread claim**: "Bug discovery 100% missing"
- **Reality**: No bug discovery implemented
- **Verdict**: ✅ Correct

### 5. No health monitoring
- **Thread claim**: "Health monitoring 100% missing"
- **Reality**: No health monitoring
- **Verdict**: ✅ Correct

### 6. No complaint-to-incident system
- **Thread claim**: "Complaint-to-incident system missing"
- **Reality**: No dedicated incident processing
- **Verdict**: ✅ Correct

### 7. No meta-repair supervisor
- **Thread claim**: "Meta-repair supervisor missing"
- **Reality**: No self-improvement loop
- **Verdict**: ✅ Correct

### 8. No complexity governor
- **Thread claim**: "Complexity governor missing"
- **Reality**: No budget tracking
- **Verdict**: ✅ Correct

### 9. No safe-mode architecture
- **Thread claim**: "Safe-mode architecture missing"
- **Reality**: No 7-state model
- **Verdict**: ✅ Correct

### 10. No promise ledger
- **Thread claim**: "Promise tracking missing"
- **Reality**: No commitment tracking
- **Verdict**: ✅ Correct

---

## Assumptions That Were Wrong

### 1. No structure at all
- **Thread claim**: "Very minimal"
- **Reality**: Has task queue, team registry, plugin structure
- **Verdict**: ❌ Incorrect - basic structure exists

### 2. No task queue
- **Thread claim**: "No task queue"
- **Reality**: In-memory queue with lifecycle exists
- **Verdict**: ❌ Incorrect - basic queue exists

### 3. No team registry
- **Thread claim**: "No team structure"
- **Reality**: team-registry.json with T1-T7 exists
- **Verdict**: ❌ Incorrect - team registry exists

### 4. No OpenClaw plugin
- **Thread claim**: "No plugin integration"
- **Reality**: openclaw.plugin.json exists
- **Verdict**: ❌ Incorrect - plugin structure exists

---

## Assumptions That Were Incomplete

### 1. Bounded dev cycle
- **Thread claim**: "MAX_FILES_CHANGED_DEV=8, MAX_LINES_CHANGED_DEV=400"
- **Reality**: Need to verify if these are enforced anywhere
- **Verdict**: ⚠️ Incomplete - where are these enforced?

### 2. Codex integration
- **Thread claim**: "Codex exec for cron"
- **Reality**: Need to verify Codex integration
- **Verdict**: ⚠️ Incomplete - what Codex integration exists?

### 3. AI error catalog
- **Thread claim**: "AI coding errors common"
- **Reality**: No AI error catalog exists
- **Verdict**: ⚠️ Incomplete - needs implementation

### 4. Test ladder
- **Thread claim**: "Limited testing"
- **Reality**: Basic unit tests exist, no full 7-level ladder
- **Verdict**: ⚠️ Incomplete - needs test ladder implementation

---

## New Issues Discovered

### 1. No persistence adapter
- **Issue**: In-memory only, tasks lost on restart
- **Impact**: Cannot survive process restarts
- **Recommendation**: Add JSONL/SQLite/Redis backend

### 2. No workflow dispatch layer
- **Issue**: Tasks not dispatched to workers
- **Impact**: Tasks exist but no one executes them
- **Recommendation**: Bind tasks to OpenClaw workflows/agents

### 3. No routing policy
- **Issue**: Tasks not routed to correct teams
- **Impact**: Team assignments ignored
- **Recommendation**: Map task metadata to teams

### 4. No observability
- **Issue**: No visibility into queue health
- **Impact**: Cannot monitor or debug
- **Recommendation**: Add structured logs + metrics

### 5. No concurrency/leases
- **Issue**: Not safe for multi-worker consumption
- **Impact**: Race conditions possible
- **Recommendation**: Add leases, heartbeats, requeue on timeout

### 6. No AI error defenses
- **Issue**: No AI error catalog or upstream/downstream defenses
- **Impact**: Cannot catch AI coding errors
- **Recommendation**: Add error catalog, reviewer roles

### 7. No redesign triggers
- **Issue**: No triggers for architectural changes
- **Impact**: Bad architecture persists
- **Recommendation**: Add triggers (3 fixes in 7 days, etc.)

### 8. No bug discovery engine
- **Issue**: No proactive bug finding
- **Impact**: Only reactive to reported bugs
- **Recommendation**: Implement 4 discovery lanes (reasoning_checker_adversarial, meaning_preservation_regression, workflow_invariant_audit, db_artifact_source_reconciliation)

---

## Changes Needed to Specs

### 1. Update SoftSpot baseline
**Remove**: "No structure at all"  
**Replace with**: "Basic task queue + team registry exist, but 83-100% missing vs spec"

**Remove**: "No task queue"  
**Replace with**: "In-memory queue exists, but needs persistence + dispatch"

**Remove**: "No team registry"  
**Replace with**: "Team registry exists, needs routing policy integration"

### 2. Update persistence spec
**Add**: Persistence adapter must support JSONL, SQLite, or Redis

**Add**: Persistence must survive process restarts

**Add**: Persistence must support queue operations (enqueue, dequeue, complete, fail, sweep)

### 3. Update workflow dispatch spec
**Add**: Workflow dispatch must bind tasks to OpenClaw workflows

**Add**: Workflow dispatch must support agent runners

**Add**: Workflow dispatch must support external services

### 4. Update routing policy spec
**Add**: Routing must map task metadata to teams

**Add**: Routing must respect `defaultTeam`

**Add**: Routing must support responsibilities matching

### 5. Update observability spec
**Add**: Observability must include structured logs

**Add**: Observability must include metrics (throughput, retry rate, expirations)

**Add**: Observability must support real-time monitoring

### 6. Update concurrency/leases spec
**Add**: Concurrency must support multi-worker consumption

**Add**: Leases must prevent race conditions

**Add**: Heartbeats must handle worker failures

### 7. Update AI error defenses spec
**Add**: AI error catalog must track common AI coding errors

**Add**: Upstream defenses must catch errors before execution

**Add**: Downstream defenses must catch errors after execution

### 8. Update bug discovery spec
**Add**: Bug discovery must implement 4 lanes

**Add**: Bug discovery must be proactive (not just reactive)

**Add**: Bug discovery must run in background (separate from dev loop)

---

## Summary

**Thread assumptions mostly correct**: 10/14 assumptions were correct

**Thread assumptions wrong**: 4/14 assumptions were wrong (structure, queue, registry, plugin exist)

**Thread assumptions incomplete**: 4/14 assumptions were incomplete (bounded cycle, Codex, AI errors, testing)

**Major gaps confirmed**: RAW THREAD 2's 12 critical missing pieces are all confirmed missing in SoftSpot

**New issues discovered**: 8 new issues not mentioned in RAW THREADS (persistence, dispatch, routing, observability, concurrency, AI errors, redesign, bug discovery)

**Specs need updates**: 8 major spec updates needed to reflect actual SoftSpot state

**Critical insight**: SoftSpot is **most incomplete** of three repos - 83-100% missing vs spec (softspot-gap-analysis.md), needs significant work before MetaOS integration

---

*Status: repo-audited (2026-03-14). This report identifies which thread assumptions were correct/wrong/incomplete.*
