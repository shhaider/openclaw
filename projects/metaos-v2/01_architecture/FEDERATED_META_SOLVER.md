# Federated Meta-Solver Architecture

**Status**: thread-derived  
**Source**: Raw Thread 1 + Raw Thread 2 consolidation  
**Purpose**: Single source of truth for MetaOS architecture

---

## Executive Summary

This document describes the **Federated Meta-Solver** architecture - a system for self-improving, self-repairing software that can govern:
- OpenClaw (runtime assistant)
- Scribblios (content/digital-twin engine)
- Software engine (SoftSpot autonomous dev)

**Key insight**: Build one universal MetaOS core with domain adapters, not three separate meta-solvers that drift apart, and not one giant omniscient agent that runs everything directly.

---

## The Architecture

### Layered Model

```
┌─────────────────────────────────────────────────────────┐
│              Layer 5: Strategic Governance               │
│    (Architecture replacement, product decisions,         │
│     cross-system learning, human approval)              │
└─────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────┐
│              Layer 4: Shared MetaOS Core                 │
│    (Universal protocols, ledgers, judges, engines,       │
│     incidents, promises, constraints, lessons)           │
└─────────────────────────────────────────────────────────┘
                            ↓
        ┌───────────────────┬───────────────────┐
        │                   │                   │
        ↓                   ↓                   ↓
┌───────────────┐  ┌───────────────┐  ┌───────────────┐
│  OpenClaw     │  │  Scribblios   │  │  Software     │
│  Supervisor   │  │  Supervisor   │  │  Engine       │
│  (Layer 3)    │  │  (Layer 3)    │  │  Supervisor   │
└───────────────┘  └───────────────┘  └───────────────┘
        ↓                   ↓                   ↓
┌───────────────┐  ┌───────────────┐  ┌───────────────┐
│  Local Guards │  │  Local Guards │  │  Local Guards │
│  (Layer 2)    │  │  (Layer 2)    │  │  (Layer 2)    │
└───────────────┘  └───────────────┘  └───────────────┘
        ↓                   ↓                   ↓
┌───────────────┐  ┌───────────────┐  ┌───────────────┐
│  OpenClaw     │  │  Scribblios   │  │  SoftSpot     │
│  Runtime      │  │  Runtime      │  │  Runtime      │
│  (Layer 1)    │  │  (Layer 1)    │  │  (Layer 1)    │
└───────────────┘  └───────────────┘  └───────────────┘
```

---

## Layer 1: System Runtime

**Purpose**: Day-to-day work execution

**Components**:
- OpenClaw runtime
- Scribblios content pipeline
- Software engine (SoftSpot) dev team

**Responsibilities**:
- Execute work
- Produce outputs
- Emit events
- Trigger local guards

**Not responsible for**:
- Deep diagnosis
- Strategic decisions
- Cross-system learning

---

## Layer 2: Embedded Local Guards

**Purpose**: Immediate quality checks, anomaly detection

### OpenClaw Local Guards
- Liveness watchdogs
- Complaint detector
- Safe-mode trigger
- Control-state consistency checker
- Truthfulness/status checker
- Delegation completeness checker

### Scribblios Local Guards
- Voice fidelity checker
- Belief/stance alignment checker
- Style consistency reviewer
- Factuality reviewer
- Audience-fit reviewer
- Business-outcome reviewer
- Drift detector

### Software Engine Local Guards
- Invariant checker
- AI coding error reviewer
- Source-of-truth duplication checker
- Migration safety checker
- Deployment safety checker
- Regression/fault-injection test planner

**Key principle**: Fast, narrow, domain-intimate

---

## Layer 3: Local Supervisors

**Purpose**: Domain-aware repair/problem loops

### Responsibilities

For each supervisor:
- Ground the complaint/problem
- Inspect local evidence
- Classify broken contract
- Decide if mitigation needed
- Decide if local fix possible
- Write Codex/agent specs
- Review output
- Run tests
- Decide whether to escalate
- Feed results upward to MetaOS

### OpenClaw Supervisor
**Focus**:
- Conversation continuity
- Delegation state
- Liveness
- Trust-preserving communication
- Safe/degraded modes
- Complaint-to-incident routing

### Scribblios Supervisor
**Focus**:
- Content quality
- Digital twin fidelity
- Voice/worldview alignment
- Pipeline drift detection
- Multi-objective optimization
- Identity governance (three-ring model)

### Software Engine Supervisor
**Focus**:
- Correctness
- AI coding error defense
- Release safety
- Migration safety
- Test ladder
- Deployment governance
- Architectural redesign triggers

**Key principle**: Domain-aware, uses MetaOS protocols

---

## Layer 4: Shared MetaOS Core

**Purpose**: Universal problem-solving primitives

### Universal Stores

#### Incident Ledger
- All incidents (complaints, alerts, opportunities)
- State machine (open → investigating → fixed → resolved)
- Artifacts (snapshots, diffs, logs, tests)
- Promises made during incident

#### Promise Ledger
- All promises made to users
- Who, what, scope (user/tenant/global)
- Status (pending, fulfilled, broken)
- Update owed tracking

#### Constraint Registry
- All constraints (hard, soft, historical, temporary)
- Origin, rationale, owner
- Negotiability score
- Expiry dates, revalidation schedules

#### Repair Debt Ledger
- Complexity tracking per category
- Budget vs actual
- Triggers for consolidation
- History of debt reduction

#### Lesson Store with Decay
- Patterns learned from incidents
- Confidence levels
- Recency weighting
- Decay/expiry mechanisms
- Conflict detection

#### System Cards
- Canonical description of each system
- Purpose, promises, metrics
- Non-negotiables, constraints
- Known weak points
- Local evaluators
- Deployment model

#### Experiments Registry
- Active and completed experiments
- Hypotheses, methods, results
- Causal vs narrative claims
- Reproducibility status

#### Alternatives Registry
- Strategic alternatives explored
- Comparison results
- Decision rationale
- Revisiting schedules

#### Release Records
- All releases and promotions
- Branch, environment, cutover time
- Test results, metrics
- Rollback status

#### User-Scoped Improvements
- Personalized defaults
- Tenant-level tweaks
- User-specific UX
- Cohort optimizations

### Universal Engines

#### Complaint Grounding Engine
- Referent resolution (find what user is referring to)
- Candidate list generation
- Confirmation quiz
- Contract classification
- Scope routing

#### Contract Classifier
- Classify complaint into categories
- Runtime vs state vs trust vs capability vs scope vs architecture
- Output: broken contract with scope

#### Scope Router
- Route to user/tenant/cohort/global/vendor scope
- Determine local vs global repair lane
- Decide if escalation needed

#### Mitigation Router
- Decide safe mitigations
- Apply within authority
- Track in promise ledger

#### Escalation Engine
- When to escalate to human
- Build escalation packet
- Route to appropriate human
- Track decisions

#### Strategic Alternatives Engine
- Explore build vs buy vs replace
- Compare options
- Generate decision brief
- Recommend path

#### Redesign Trigger Engine
- Monitor triggers (same fix 3x in 7 days, etc.)
- Auto-open redesign incident
- Generate redesign brief

#### Lesson Extractor
- Extract patterns from incidents
- Store in lesson store with decay
- Connect to similar past lessons

#### Judge/Reviewer Orchestrator
- Coordinate judge suite
- Assign independent memos
- Compile adjudication
- Make final decision

---

## Layer 5: Strategic Governance

**Purpose**: Cross-system learning, architecture decisions

### Responsibilities

- Should we keep upgrading this subsystem?
- Should we replace it?
- Should we port in a plugin?
- Should this only be a local fix?
- Are we overfitting to current architecture?
- Is this a product expansion decision?

### Components

**Founder-Judge** (Strategic Layer):
- Would a founder think this direction makes sense?
- Is this "patch spaghetti"?
- Should this fix exist in this form?

**Repair-Debt Auditor**:
- Look across all systems
- Identify accumulation patterns
- Mandate consolidation when needed

**Test Architect**:
- Design test ladders
- Define validation gates
- Review acceptance criteria

**Meta-Problem Expansion Loop**:
- Run 3-7 pass bounded loop
- Expand and compress
- Stop when marginal gain falls

---

## The Single Best Abstraction

**Complaint/Signal → Broken Contract → Scope → Mitigation → Fix → Verify → Learn → Rethink Architecture**

This flows through all three systems because they're all the same kind of machine:
- Take goals
- Operate under constraints
- Use agents + English-language artifacts
- Have memory and context
- Produce outputs
- Can disappoint users
- Can drift
- Can improve
- Can accumulate repair debt
- Can become wrong architecture

---

## Domain Packs

Each system plugs in domain-specific ontology, metrics, tools, evaluators:

### OpenClaw Domain Pack
- Conversation continuity
- Delegation state
- Liveness
- Truthful status communication
- Tool/runtime health
- Provider routing
- Cron/job isolation
- Session growth
- Safe/degraded modes
- User trust during failure

### Software Engine Domain Pack
- Correctness
- Hidden reasoning errors
- Invariants
- Release safety
- Migration safety
- Bug reproduction
- Regression proof
- Deployment/canary/rollback
- Code-review patterns
- Architecture debt

### Scribblios Domain Pack
- Content quality
- Performance outcomes
- Digital twin fidelity
- Voice/style fidelity
- Worldview alignment
- Audience fit
- Trustworthiness
- Factuality
- Content pipeline drift
- Editor/reviewer consistency
- Multi-objective optimization (performance vs fidelity)

---

## Key Design Principles

### 1. Federated, Not Monolithic

**Wrong**: One giant omniscient agent  
**Wrong**: Three disconnected meta-solvers  
**Right**: One MetaOS core + three supervisors + local guards

### 2. Hybrid: Baked In + Above

**Inside**: Immediate quality, local self-correction  
**Above**: Reflection, strategic change, cross-system learning

### 3. Universal Protocol

All issues flow through:
```
observe → ground → classify → scope → mitigate → repair → verify → escalate → learn → reconsider architecture
```

### 4. Evidence-Aware

Every doc declares: `thread-derived | repo-audited | implemented | validated`

Don't harden specs before repo audits.

### 5. Complexity-Governed

Budget for state/services/flags/loops/hot-patches.
When budget exceeded → mandatory consolidation.

### 6. Safe-Mode First

Normal → Investigating → Mitigated → Degraded-Safe → Quarantined → Candidate-Fixed → Resolved → Observing

Design for being sick gracefully, not just getting fixed.

### 7. Complaint-to-Contract

Convert complaints into violated promises/contracts.
One complaint → solve family of problems.

### 8. Meta-Problem Expansion

Bounded 3-7 pass loop:
1. Solve stated problem
2. Generalize
3. Extend adjacent
4. Orthogonal scan
5. Simplify/delete
6. Strategic alternatives
7. Stop decision

Alternate expansion and compression.

### 9. Constraints Revisable

Treat constraints as time-bound tradeoffs, not sacred.
Track origin, rationale, negotiability, expiry.

### 10. Trust Continuity

User experience while sick matters.
Honest communication > fake certainty.

---

## What This Is NOT

- ❌ One giant prompt
- ❌ One giant implementation packet
- ❌ Permission to skip repo audits
- ❌ Proof that every detail is solved
- ❌ Final implementation truth until validated

---

## Critical Missing Pieces (from Raw Thread 2)

The original metaos-system folder was missing these first-class artifacts:

1. ✅ **Evidence-status system** - Every doc declares verification state
2. ✅ **Complaint-to-contract compiler** - Translate complaints to contracts
3. ✅ **Decision-rights-and-constraints** - Who decides what, constraints revisable
4. ✅ **Trust/UX communication language** - State machine for status updates
5. ✅ **Lessons-with-decay memory** - Confidence, recency, expiry, conflict tracking
6. ✅ **Complexity-governor layer** - Budget for new state/services/flags
7. ✅ **Safe-mode architecture** - Degraded but honest states
8. ✅ **Problem-formulation layer** - What is the real violated promise?
9. ✅ **Meta-problem expansion loop** - Bounded outer loop with expansion/compression
10. ✅ **Orthogonal scan passes** - Right-angle thinking (security, UX, founder, adversary)
11. ✅ **Simplification/deletion passes** - Every expansion has compression
12. ✅ **Strategic alternatives engine** - Build vs buy vs replace vs narrow

This rebuild promotes all of these to first-class artifacts.

---

## Next Steps

### Phase 0 (Current)

1. Drop raw threads into `07_source/`
2. Run repo audits per `04_phases/PHASE_0_REPO_AUDITS.md`
3. Populate `06_repos/*/AUDIT_REPORT.md` for all three repos
4. Create system cards in `05_templates/`
5. Harden Phase 1 specs against audit findings

### Critical Gate

**DO NOT harden implementation specs before repo audits complete.**

The original folder warned about this; this rebuild preserves that guardrail.

---

## References

### Source Materials

- `07_source/RAW_THREAD_FULL.md` - Original complaint-loop design
- `07_source/RAW_THREAD_2_CRITIQUE.md` - Critique and expansion
- `01_CURRENT_BASELINE.md` - Thread-derived claims (unverified)

### Implementation Packets

- `04_phases/PHASE_0_MASTER_SPEC.md` - What Phase 0 builds
- `04_phases/PHASE_1_OPENCLAW_SUPERVISOR/` - First domain supervisor
- `04_phases/PHASE_2_SCRIBBLIOS_SUPERVISOR/` - Second domain supervisor
- `04_phases/PHASE_3_SOFTWARE_ENGINE_SUPERVISOR/` - Third domain supervisor
- `04_phases/PHASE_4_SHARED_METAOS_CORE/` - Universal core

### Templates

- `05_templates/INCIDENT_TEMPLATE.md`
- `05_templates/CODEX_TASK_CONTRACT.md`
- `05_templates/STRATEGIC_ALTERNATIVES_BRIEF.md`
- `05_templates/SANITY_REVIEW_JSON.md`
- `05_templates/RELEASE_MANIFEST_JSON.md`
- `05_templates/SYSTEM_CARD_TEMPLATE.md`

---

*Status: thread-derived. Requires repo audit before treating as implementation truth. This document consolidates insights from both Raw Thread 1 and Raw Thread 2, promoting all missing first-class artifacts to proper location.*
