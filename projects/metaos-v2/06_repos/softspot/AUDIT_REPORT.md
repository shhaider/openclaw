# Repo Audit: SoftSpot

**Date**: 2026-03-14  
**Auditor**: MetaOS v2 Build  
**Path**: `/home/claw/clawd/extensions/softspot`  
**Version**: Current (2026-03-14)

---

## Current State Summary

**SoftSpot** is an **orchestration layer** for the OpenClaw ecosystem: it provides a small, composable **task queue** primitive and a **team registry** describing specialized "dev teams" that higher-level runtimes can route work to.

**Key components**:
- **Team Registry** (`team-registry.json`) - T1-T7 teams with responsibilities
- **In-memory TaskQueue** (`task-queue.js`) - Lifecycle + retries
- **OpenClaw plugin** (`openclaw.plugin.json`) - Plugin config schema
- **Entry point** (`index.js`) - Exports queue factory and registry

**Architecture**: Node.js-based, in-memory queue with team routing, packaged as OpenClaw extension.

---

## Key Components

### 1. Team Registry

**Teams** (T1-T7):
- Scribblios teams (core/gui/voice/pipeline/infra)
- OpenClaw dev
- Self-upgrade team

**Structure**:
- `id`, `slug`, `name`
- `responsibilities` (free-form tags)
- `description`

### 2. TaskQueue

**Lifecycle**:
- States: `QUEUED → ACTIVE → DONE | FAILED | EXPIRED`
- TTL: 24h default (`DEFAULT_TTL_MS`)
- Retry: exponential backoff, max 60s, capped at `MAX_RETRIES`

**Operations**:
- `enqueue(payload, meta?)` → QUEUED
- `dequeue()` → ACTIVE (returns next available)
- `complete(id)` → DONE
- `fail(id, error?)` → re-queue or FAILED
- `sweepExpired()` → EXPIRED

### 3. OpenClaw Plugin

**Config schema** (`openclaw.plugin.json`):
- `teamRegistryPath` - Path to team registry
- `defaultTeam` - Default team for unassigned tasks
- `workflowTimeoutMs` - Workflow timeout
- `enableSelfUpgrade` - Self-upgrade enablement

**Note**: Config keys are **declared** but not yet **wired into runtime behavior**

---

## Existing Systems

### ✅ Basic Task Queue (Complete)

- In-memory queue with lifecycle
- QUEUED → ACTIVE → DONE | FAILED | EXPIRED states
- TTL/expiry (24h default)
- Retry with exponential backoff
- Status tracking (timestamps, error strings)

### ✅ Team Registry (Complete)

- 7 teams defined
- Responsibilities tracking
- Scribblios, OpenClaw dev, self-upgrade teams
- JSON-based registry

### ✅ OpenClaw Plugin Structure (Complete)

- Plugin metadata
- Config schema declared
- Entry point exports
- Task queue factory

---

## Thread-Assumed vs Reality

### ✅ Assumptions Confirmed

**Minimal implementation**:
- **Thread claim**: "83% missing vs spec"
- **Reality**: Basic queue and registry exist, but no persistence, no workflow dispatch
- **Verdict**: ✅ Correct - highly incomplete

**No memory system**:
- **Thread claim**: "Memory system 100% missing"
- **Reality**: In-memory only, no persistence
- **Verdict**: ✅ Correct

**No task system**:
- **Thread claim**: "Task system 83% missing"
- **Reality**: Basic queue exists, but no routing, no workers, no observability
- **Verdict**: ✅ Correct - mostly missing

**No harness**:
- **Thread claim**: "Harness 100% missing"
- **Reality**: No harness for autonomous dev
- **Verdict**: ✅ Correct

**No bug discovery**:
- **Thread claim**: "Bug discovery 100% missing"
- **Reality**: No bug discovery implemented
- **Verdict**: ✅ Correct

**No health monitoring**:
- **Thread claim**: "Health monitoring 100% missing"
- **Reality**: No health monitoring
- **Verdict**: ✅ Correct

### ⚠️ Assumptions Needing Clarification

**Bounded dev cycle**:
- **Thread claim**: "MAX_FILES_CHANGED_DEV=8, MAX_LINES_CHANGED_DEV=400"
- **Reality**: Need to verify if these are enforced anywhere
- **Verdict**: ⚠️ Needs investigation - where are these enforced?

**Codex integration**:
- **Thread claim**: "Codex exec for cron"
- **Reality**: Need to verify Codex integration
- **Verdict**: ⚠️ Needs investigation - what Codex integration exists?

### ❌ Assumptions That Were Wrong

**No structure at all**:
- **Thread claim**: "Very minimal"
- **Reality**: Has task queue, team registry, plugin structure
- **Verdict**: ⚠️ Partially wrong - structure exists but incomplete

---

## Major Gaps Identified

### 🔴 Critical Gaps (Block Implementation)

**From existing spec (softspot-gap-analysis.md)**:

1. **No persistence adapter**
   - **Status**: Not implemented
   - **Impact**: Tasks lost on restart
   - **Required for**: Production use

2. **No workflow dispatch layer**
   - **Status**: Not implemented
   - **Impact**: Tasks not dispatched to workers
   - **Required for**: Actual dev work

3. **No routing policy**
   - **Status**: Not implemented
   - **Impact**: Tasks not routed to correct teams
   - **Required for**: Team-based work distribution

4. **No observability**
   - **Status**: Not implemented
   - **Impact**: No visibility into queue health
   - **Required for**: Monitoring and debugging

5. **No concurrency/leases**
   - **Status**: Not implemented
   - **Impact**: Multi-worker unsafe
   - **Required for**: Scalability

**From RAW THREAD 2 meta-architecture**:

6. **No complaint-to-incident system**
   - **Status**: Not implemented
   - **Impact**: Cannot process bug reports
   - **Required for**: RAW THREAD 2's core architecture

7. **No meta-repair supervisor**
   - **Status**: Not implemented
   - **Impact**: Cannot self-improve dev team
   - **Required for**: Autonomous dev improvement

8. **No complexity governor**
   - **Status**: Not implemented
   - **Impact**: Cannot prevent dev bloat
   - **Required for**: Code quality

9. **No safe-mode architecture**
   - **Status**: Not implemented
   - **Impact**: Cannot handle sick dev team
   - **Required for**: Graceful failure

10. **No promise ledger**
    - **Status**: Not implemented
    - **Impact**: Cannot track dev commitments
    - **Required for**: Promise tracking

### 🟡 Medium Priority Gaps

11. **No AI error catalog**
    - **Status**: Not implemented
    - **Impact**: Cannot track AI coding errors
    - **Required for**: RAW THREAD 2's AI error defense

12. **No upstream/downstream error defenses**
    - **Status**: Not implemented
    - **Impact**: Cannot catch AI coding errors
    - **Required for**: AI error defense

13. **No full test ladder**
    - **Status**: Not implemented (only basic tests exist)
    - **Impact**: Cannot guarantee code quality
    - **Required for**: RAW THREAD 2's test ladder

14. **No blue/green deployment**
    - **Status**: Not implemented
    - **Impact**: No safe deployment
    - **Required for**: Release safety

15. **No redesign triggers**
    - **Status**: Not implemented
    - **Impact**: Cannot trigger architecture changes
    - **Required for**: RAW THREAD 2's redesign

### 🟢 Nice-to-Have Gaps

16. **No bug discovery engine**
    - **Status**: Not implemented
    - **Impact**: Cannot proactively find bugs
    - **Required for**: SoftSpot spec's bug discovery lanes

17. **No health monitoring**
    - **Status**: Not implemented
    - **Impact**: Cannot monitor dev team health
    - **Required for**: SoftSpot spec's health monitoring

18. **No memory/task protocol**
    - **Status**: Not implemented
    - **Impact**: Cannot share memory across tasks
    - **Required for**: SoftSpot spec's memory system

---

## Cross-Repo Dependencies

### SoftSpot → MetaOS Core

SoftSpot supervisor is the **third priority** (after OpenClaw, Scribblios):
- Shares same MetaOS core (incident ledger, promise ledger, lesson store)
- Needs OpenClaw's complaint grounding for bug reports
- Needs OpenClaw's complexity governor to prevent code bloat
- Needs Scribblios's testing patterns (for test ladder design)

### OpenClaw Dependencies

OpenClaw supervisor needs:
- SoftSpot's task queue (for bounded dev cycles)
- SoftSpot's team routing (for distributed work)
- SoftSpot's plugin structure (for integration)

### Scribblios Dependencies

Scribblios supervisor needs:
- SoftSpot's task queue (for content pipeline tasks)
- SoftSpot's team routing (for content teams)
- SoftSpot's plugin structure (for integration)

---

## Recommendations

### For SoftSpot Specifically

**From existing spec (softspot-gap-analysis.md)**:

1. **Add persistence adapter**
   - JSONL, SQLite, or Redis backend
   - Survive process restarts
   - Priority: HIGH

2. **Add workflow dispatch layer**
   - Bind queue tasks to workers
   - Support OpenClaw workflows, agent runners, external services
   - Priority: HIGH

3. **Add routing policy**
   - Map task metadata to teams
   - Support `defaultTeam`
   - Priority: HIGH

4. **Add observability**
   - Structured logs
   - Metrics for throughput, retry rate, expirations
   - Priority: MEDIUM

5. **Add concurrency/leases**
   - Safe for multi-worker consumption
   - Leases, heartbeats, requeue on timeout
   - Priority: HIGH

**From RAW THREAD 2 meta-architecture**:

6. **Add complaint-to-incident system**
   - Implement RAW THREAD 2's core architecture
   - Priority: MEDIUM (after persistence)

7. **Add meta-repair supervisor**
   - Self-improve dev team
   - Priority: MEDIUM

8. **Add complexity governor**
   - Prevent dev bloat
   - Priority: MEDIUM

9. **Add promise ledger**
   - Track dev commitments
   - Priority: MEDIUM

10. **Add AI error defenses**
    - AI error catalog
    - Upstream/downstream error defenses
    - Priority: MEDIUM

### For MetaOS v2 Overall

1. **Start with OpenClaw supervisor** (first priority)
   - Most immediate need
   - Complaint grounding is foundational

2. **Implement Scribblios supervisor** (second priority)
   - Voice/worldview protection critical
   - Three-ring identity model needed

3. **Implement SoftSpot supervisor** (third priority)
   - Needs persistence first
   - Then meta-architecture integration

4. **Build shared MetaOS core**
   - Incident ledger (SQLite)
   - Promise ledger
   - Lesson store with decay
   - Complexity governor

---

## Summary

**Current state**: SoftSpot has basic task queue, team registry, and plugin structure - but is 83-100% missing vs spec (softspot-gap-analysis.md) and missing all RAW THREAD 2 meta-architecture components.

**Major gaps**: No persistence, no workflow dispatch, no routing policy, no observability, no concurrency/leases, no complaint-to-incident system, no meta-repair supervisor, no complexity governor, no promise ledger.

**Unique needs**: Persistence adapter, workflow dispatch, routing policy (from existing spec); AI error defenses, bug discovery engine, health monitoring (from existing spec).

**Next phase**: Implement persistence + workflow dispatch first, then integrate MetaOS core.

**Timeline**: 2-3 weeks for persistence + dispatch, 4-6 weeks for full MetaOS integration.

**Status**: Most incomplete of three repos - needs significant work before MetaOS integration.

---

*Status: repo-audited (2026-03-14). Findings will inform Phase 1 spec hardening.*
