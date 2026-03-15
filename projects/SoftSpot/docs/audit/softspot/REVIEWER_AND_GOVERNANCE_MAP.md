# SoftSpot Reviewer and Governance Map

**Version:** 0.2.0  
**Audit Date:** 2026-03-14  
**Classification:** [repo-grounded] for code present, [~model] for design intent

---

## Executive Summary

SoftSpot has **zero governance stack**. No reviewers, no judges, no task contracts, no release governance, no compliance checks.

This is **intentionally deferred** in Phase 0B. The immediate goal is a durable kernel, not a governance layer.

Governance will be added in **Phase 2 (Software Development Supervisor)** after the durable substrate is green.

---

## Current State: Zero Governance [repo-grounded]

### 1. Reviewers

**Status:** **100% missing**

**What Exists:**
- None. No reviewer registry. No reviewer assignment logic. No review queue.

**Evidence:**
- No `reviewers` table in design docs
- No reviewer API in `.metabuilder/`
- No review-related code in `task-queue.js`

**What's Missing:**
- Reviewer registry (who can review)
- Reviewer assignment (who reviews what)
- Review queue (pending reviews)
- Review status tracking (pending/approved/rejected)
- Review comments/feedback
- Review deadlines
- Review escalation

### 2. Judges

**Status:** **100% missing**

**What Exists:**
- None. No judge system. No automated quality gates. No AI coding error detection.

**Evidence:**
- No `judges` table in design docs
- No judge API in `.metabuilder/`
- No quality gate code in `task-queue.js`

**What's Missing:**
- Judge registry (what judges exist)
- Judge rules (what each judge checks)
- Judge execution (run judges on tasks)
- Judge results (pass/fail/warning)
- Judge escalation (failures → human review)

### 3. Task Contracts

**Status:** **100% missing**

**What Exists:**
- Tasks have `payload` (arbitrary JSON) and `meta` (arbitrary JSON). No contract schema.

**Evidence:**
- `task-queue.js` has no contract validation
- No contract schema in `.metabuilder/`
- No acceptance criteria enforcement

**What's Missing:**
- Task contract schema (acceptance criteria, constraints)
- Contract validation on enqueue
- Contract enforcement during execution
- Contract violation detection
- Contract updates (versioned contracts)

### 4. Release Governance

**Status:** **100% missing**

**What Exists:**
- No release workflow. No deployment tracking. No rollback mechanism.

**Evidence:**
- No release tables in design docs
- No release API in `.metabuilder/`
- No deployment hooks in `task-queue.js`

**What's Missing:**
- Release registry (what has been released)
- Release workflow (candidate → protected → prod)
- Release approvals (who can approve)
- Release rollbacks (revert releases)
- Release metrics (success rate, MTTR)

### 5. Compliance Checks

**Status:** **100% missing**

**What Exists:**
- No compliance layer. No policy enforcement. No audit hooks.

**Evidence:**
- No compliance tables in design docs
- No compliance API in `.metabuilder/`
- No policy checks in `task-queue.js`

**What's Missing:**
- Compliance policy registry
- Policy enforcement hooks
- Compliance audit trail
- Compliance violation detection
- Compliance reporting

### 6. Audit Hooks

**Status:** **100% missing**

**What Exists:**
- No audit infrastructure. No external audit integration.

**Evidence:**
- No audit tables in design docs
- No audit API in `.metabuilder/`
- No external audit hooks in `task-queue.js`

**What's Missing:**
- Audit log storage
- Audit query API
- Audit export (for external tools)
- Audit retention policy
- Audit compliance reports

---

## Target Governance Stack (Phase 2+) [repo-grounded from .metabuilder docs]

### 1. Initiative Supervisor Governance

**Purpose:** Ensure initiatives follow proper lifecycle and constraints.

**Components:**

#### Initiative State Machine

**States:** `SEED → SCOPING → READY → ACTIVE → BLOCKED → REVIEW → DONE`

**Transitions:**
- `SEED → SCOPING` — scoping complete
- `SCOPING → READY` — scoping approved
- `READY → ACTIVE` — resources allocated
- `ACTIVE → BLOCKED` — blocked by dependency
- `BLOCKED → ACTIVE` — unblocked
- `ACTIVE → REVIEW` — ready for review
- `REVIEW → DONE` — approved
- `REVIEW → ACTIVE` — changes requested
- Any → `ABANDONED` — abandoned
- Any → `CANCELLED` — cancelled

**Governance Rules:**
- Only `REVIEW` state requires human approval
- `BLOCKED` state blocks child tasks
- `ABANDONED`/`CANCELLED` state prevents new tasks
- State transitions must be logged in event ledger

#### Initiative Constraints

**Types:**
- `max_active_tasks` — limit concurrent tasks
- `max_file_changes` — limit file modifications per task
- `max_line_changes` — limit line modifications per task
- `max_fix_attempts` — limit retry attempts
- `require_review` — force review before completion
- `require_test_pass` — force test pass before completion
- `require_approval` — force approval before completion

**Enforcement:**
- Checked on task enqueue
- Checked on task claim
- Checked on task complete
- Violations → `BLOCKED` state

### 2. Software Development Supervisor Governance

**Purpose:** Ensure coding work follows quality standards and safety gates.

**Components:**

#### Task Contracts

**Schema:**
```json
{
  "title": "string",
  "description": "string",
  "acceptance_criteria": ["string"],
  "constraints": {
    "max_files_changed": 8,
    "max_lines_changed": 400,
    "max_fix_attempts": 2,
    "require_tests": true,
    "require_review": true
  },
  "risk_level": "low|medium|high",
  "estimated_effort": "hours"
}
```

**Validation:**
- On enqueue: validate schema, check constraints
- On claim: verify constraints still apply
- On complete: verify acceptance criteria met
- Violations → `BLOCKED` state

#### Review Queue

**Purpose:** Human review before task completion.

**Flow:**
1. Task reaches `REVIEW` state
2. Task added to review queue
3. Reviewer assigned (human or AI judge)
4. Reviewer approves/rejects with comments
5. If approved: transition to `DONE`
6. If rejected: transition to `ACTIVE` with comments

**Reviewer Assignment:**
- Auto-assign to team lead
- Round-robin among reviewers
- Skill-based routing (specialist reviewers)
- Load-based assignment (lightest load first)

#### Judge Stack

**Purpose:** Automated quality gates.

**Judges:**

| Judge | Checks | Action on Fail |
|-------|--------|----------------|
| `reasoning_checker_adversarial` | Reasoning quality, logical soundness | Block completion |
| `meaning_preservation_regression` | Output fidelity, no semantic drift | Block completion |
| `workflow_invariant_audit` | Process compliance, invariant checks | Block completion |
| `db_artifact_source_reconciliation` | Data consistency, provenance | Block completion |
| `test_pass` | All tests pass | Block completion |
| `lint_pass` | Linting passes | Block completion |
| `security_scan` | Security vulnerabilities | Block completion |
| `code_quality` | Code quality metrics | Warn (non-blocking) |
| `documentation` | Documentation completeness | Warn (non-blocking) |

**Execution:**
- Run on task claim (pre-flight)
- Run on task complete (post-flight)
- Failures → `BLOCKED` state
- Warnings → logged, non-blocking

#### Release Governance

**Purpose:** Safe deployment of coding work.

**Flow:**
1. Task completes → candidate release
2. Release added to candidate environment
3. Automated tests run on candidate
4. Human approval (if required)
5. Release promoted to protected environment
6. Canary deployment (small % traffic)
7. Monitor metrics (error rate, latency)
8. Full rollout or rollback

**Governance Rules:**
- `require_approval` flag forces human approval
- `canary_percentage` controls rollout speed
- `rollback_on_error_rate > X%` automatic rollback
- `maintenance_window` restricts deployment times

### 3. Cross-Domain Governance

**Purpose:** Shared governance across OpenClaw, Scribblios, and software domains.

**Components:**

#### Shared Judge Registry

**Purpose:** Central registry of all judges.

**Schema:**
```json
{
  "id": "judge-id",
  "name": "Judge Name",
  "category": "security|quality|compliance|test",
  "rules": [...],
  "severity": "block|warn",
  "auto_run": true|false,
  "requires_approval": true|false
}
```

**Judges:**
- Domain-specific judges (reasoning_checker for coding, meaning_preservation for content)
- Cross-domain judges (security_scan, test_pass)
- Custom judges (user-defined)

#### Compliance Policy Engine

**Purpose:** Central policy enforcement.

**Rules:**
- `policy_id`: unique identifier
- `scope`: initiative/task/attempt/queue
- `conditions`: when to check
- `constraints`: what to enforce
- `actions`: what to do on violation
- `exceptions`: who can bypass

**Examples:**
- `no_prod_without_review` — all production tasks require review
- `max_file_changes_dev` — dev tasks limited to 8 files
- `require_test_pass` — all tasks must pass tests
- `no_secrets_in_code` — scan for secrets in commits

#### Audit Trail

**Purpose:** Durable history of governance decisions.

**Events:**
- `GOVERNANCE_RULE_CREATED` — new rule
- `GOVERNANCE_RULE_UPDATED` — rule modified
- `GOVERNANCE_CHECK_PASSED` — check passed
- `GOVERNANCE_CHECK_FAILED` — check failed
- `GOVERNANCE_EXCEPTION_GRANTED` — exception granted
- `GOVERNANCE_EXCEPTION_REVOKED` — exception revoked

**Retention:**
- 90 days for recent audits
- 1 year for compliance audits
- Permanent for security audits
- Exportable for external compliance

---

## Governance Insertion Points (Phase 0B)

### What NOT to Add in Phase 0B

**Explicitly Deferred:**
- No reviewer registry
- No judge stack
- No task contracts
- No release governance
- No compliance checks
- No audit hooks

**Reason:** Phase 0B is about **durable substrate**, not governance. Adding governance before durability is green creates coupling and risk.

### Minimal Governance Foundations

**What TO Add in Phase 0B:**

1. **Constraint fields on tasks** — `max_files_changed`, `max_lines_changed`, `max_fix_attempts`
   - Store in `tasks.constraints_json`
   - No enforcement yet (Phase 2)

2. **Risk level field** — `risk_level` on tasks
   - `low`, `medium`, `high`
   - No gating yet (Phase 2)

3. **Event types for governance** — `GOVERNANCE_CHECK_FAILED`, `GOVERNANCE_EXCEPTION_GRANTED`
   - Reserve event types in schema
   - No emission yet (Phase 2)

4. **Review state placeholder** — `REVIEW` state on initiatives
   - Add to state enum
   - No workflow yet (Phase 2)

**Rationale:**
- Storage schema is stable; adding fields is cheap
- Governance logic can be added later without schema changes
- Event types reserved for future emission

---

## Governance Workload (Phase 2+)

### Estimated Effort

| Component | Effort | Dependencies |
|-----------|--------|--------------|
| Initiative state machine | 1 week | Phase 0B durable kernel |
| Task contract schema | 3 days | Phase 0B durable kernel |
| Review queue | 1 week | Initiative state machine |
| Judge stack (core) | 2 weeks | Task contract schema |
| Release governance | 2 weeks | Judge stack |
| Compliance engine | 2 weeks | Judge stack |
| Audit trail | 1 week | All above |
| Integration tests | 1 week | All above |

**Total:** ~10 weeks for full governance stack

**Phase 0B impact:** Zero. Governance is completely deferred.

---

## Evidence Sources

- `/extensions/softspot/task-queue.js` — zero governance logic [repo-grounded]
- `/extensions/softspot/.metabuilder/` — no governance docs (only initiative/task/attempt/event) [repo-grounded]
- `/extensions/softspot/.metabuilder/implementation/SOFTSPOT_PHASE_0B_IMPLEMENTATION_PACKET.md` — explicit non-goals exclude governance [repo-grounded]
- `/extensions/softspot/.metabuilder/09_ROADMAP.md` — governance in Phase 2, not Phase 0B [repo-grounded]
- Memory recall 2026-03-14 — "bug discovery 100% missing, health monitoring 100% missing" (governance-related) [~model]

---

## Next Steps

### Phase 0B (Now)

1. **Implement durable kernel** — storage, lease, initiative, event ledger
2. **Add constraint fields** — `max_files_changed`, `max_lines_changed`, `max_fix_attempts` (storage only)
3. **Reserve event types** — `GOVERNANCE_CHECK_FAILED`, `GOVERNANCE_EXCEPTION_GRANTED`
4. **Green acceptance tests** — all 6 categories (A0-F2)

### Phase 2 (After Phase 0B Green)

5. **Implement initiative state machine** — transitions, constraints
6. **Implement task contracts** — schema, validation
7. **Implement judge stack** — core judges (reasoning_checker, meaning_preservation, etc.)
8. **Implement review queue** — human review workflow
9. **Implement release governance** — candidate → protected → prod flow
10. **Implement compliance engine** — policy enforcement
11. **Implement audit trail** — governance event logging

---

## Governance vs. Runtime Separation

**Key Principle:** Governance is a **layer on top of runtime**, not part of runtime core.

**Runtime (Phase 0B):**
- Durable storage
- Task lifecycle
- Lease management
- Event emission

**Governance (Phase 2+):**
- State transitions (on top of runtime)
- Constraint enforcement (on top of runtime)
- Judge execution (on top of runtime)
- Review workflow (on top of runtime)

**Why Separate?**
- Runtime can be reused by different governance stacks
- Governance can evolve without breaking runtime
- Clear boundary for testing (runtime tests ≠ governance tests)
- Easier to reason about (separation of concerns)

**Implementation Pattern:**
```javascript
// Runtime (Phase 0B)
class DurableQueue {
  async completeTask({ taskId, workerId, leaseToken }) {
    // Core completion logic
    taskStore.updateToDone();
    attemptStore.close(SUCCEEDED);
    eventStore.append(TASK_COMPLETED);
  }
}

// Governance (Phase 2+)
class GovernanceLayer {
  async completeTask({ taskId, workerId, leaseToken }) {
    // Run governance checks
    await this.runJudges(taskId);
    await this.checkConstraints(taskId);
    
    // If checks pass, call runtime
    await durableQueue.completeTask({ taskId, workerId, leaseToken });
  }
}
```

This pattern keeps Phase 0B simple and governance optional.
