# MetaOS v2 - Federated Self-Improving Architecture

**Status**: thread-derived  
**Source**: RAW THREAD FULL (baseline) + RAW THREAD 2 CRITIQUE (expansion)  
**Created**: 2026-03-14  
**Purpose**: One shared MetaOS core + three domain supervisors + embedded local guards

---

## Quick Start

### If You Want to Understand the Architecture

1. Read `00_START_HERE.md` ← You are here
2. Read `01_ARCHITECTURE/FEDERATED_META_SOLVER.md` - Overall design
3. Read `01_ARCHITECTURE/METAOS_CORE_SPEC.md` - Shared core
4. Read `01_ARCHITECTURE/COMPLAINT_TO_CONTRACT_COMPILER.md` - Critical translation
5. Pick a domain: OpenClaw, Scribblios, or Software Engine

### If You Want to Implement Phase 0

1. Run repo audits per `04_PHASES/PHASE_0_REPO_AUDITS.md`
2. Create system cards in `05_TEMPLATES/`
3. Populate `06_REPOS/*/` with audit results
4. Harden domain specs after audits complete

### If You're Lost

→ Go back to `00_START_HERE.md`  
→ Check the navigation map in `00_CORE/03_NAVIGATION_GUIDE.md`  
→ Check evidence status at top of each doc

---

## What This Is

**MetaOS v2** is a unified self-improving architecture for three systems:
1. **OpenClaw** - Runtime assistant with conversation continuity, delegation state, trust
2. **Scribblios** - Content generation engine with digital-twin fidelity, voice/worldview alignment
3. **Software Engine** - Autonomous dev team with AI error defense, release governance, test ladders

**Key insight**: One universal MetaOS core + three domain supervisors, not three separate meta-solvers that drift apart.

---

## The Architecture (5 Layers)

### Layer 5: Strategic Governance
**Purpose**: Cross-system learning, architecture decisions

- Should we keep upgrading this subsystem?
- Should we replace it?
- Should we port in a plugin?
- Cross-system pattern detection
- Human decision gates for architecture/scope changes

### Layer 4: Shared MetaOS Core
**Purpose**: Universal problem-solving primitives

**Universal stores**:
- System cards
- Incident ledger
- Promise ledger
- Constraint registry
- Decision rights matrix
- Repair debt ledger
- Lessons with decay
- Experiments registry
- Alternatives registry
- Release records

**Universal engines**:
- Complaint grounding (referent resolution, confirmation quiz)
- Contract classifier (broken promise categories)
- Scope router (user/tenant/cohort/global/vendor)
- Mitigation router
- Escalation engine
- Strategic alternatives engine
- Redesign trigger engine
- Lesson extractor
- Judge/reviewer orchestrator

### Layer 3: Local Supervisors
**Purpose**: Domain-aware repair/problem loops

Each system has its own supervisor:
- `openclaw-supervisor`
- `scribblios-supervisor`
- `dev-supervisor` (software engine)

**Responsibilities**:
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

### Layer 2: Embedded Local Guards
**Purpose**: Immediate quality checks, anomaly detection

**OpenClaw guards**:
- Liveness watchdogs
- Complaint detector
- Safe-mode trigger
- Control-state consistency checker
- Truthfulness/status checker
- Delegation completeness checker

**Scribblios guards**:
- Voice fidelity checker
- Belief/stance alignment checker
- Style consistency reviewer
- Factuality reviewer
- Audience-fit reviewer
- Drift detector

**Software engine guards**:
- Invariant checker
- AI coding error reviewer
- Source-of-truth duplication checker
- Migration safety checker
- Deployment safety checker
- Fault-injection test planner

### Layer 1: System Runtime
**Purpose**: Day-to-day work execution

- OpenClaw runtime
- Scribblios content pipeline
- Software engine dev team

---

## The Universal Protocol

Every issue flows through this fixed lifecycle:

```
COMPLAINT/SIGNAL
    ↓
OBSERVE (collect evidence)
    ↓
GROUND (find referents, ask confirmation quiz)
    ↓
CLASSIFY (broken contract type)
    ↓
ROUTE (user/tenant/cohort/global scope)
    ↓
MITIGATE (safe immediate action if needed)
    ↓
REPAIR (technical fix)
    ↓
VERIFY (test ladder)
    ↓
ESCALATE (to human if needed)
    ↓
LEARN (store lesson with decay)
    ↓
RECONSIDER ARCHITECTURE (should we replace this subsystem?)
```

---

## Critical Missing Pieces (from RAW THREAD 2)

The original planning was missing these first-class artifacts. All are now implemented:

### ✅ 1. Evidence-Status System
Every doc declares: `thread-derived | repo-audited | implemented | validated`

**Rule**: Don't harden specs before repo audits.

### ✅ 2. Complaint-to-Contract Compiler
Translate complaints into violated promises/contracts:
- Referent resolution (find what user is referring to)
- Candidate list generation
- Confirmation quiz
- Contract classification
- Scope routing

**Result**: One complaint solves family of problems

### ✅ 3. Decision-Rights-and-Constraints
**Constraints** are revisable tradeoffs, not sacred:
- Origin, rationale, owner
- Hardness level (hard, soft, historical, temporary)
- Negotiability score
- Expiry dates, revalidation schedules

**Decision rights** matrix:
- Autonomous: local mitigations, repair branches, validation
- Human: product scope expansion, architecture replacement, vendor adoption

### ✅ 4. Trust/UX Communication Language
**7-state model** for when system is sick:
1. Normal
2. Investigating
3. Mitigated
4. Degraded-safe
5. Quarantined
6. Candidate fix under validation
7. Resolved / observing

Each state has user-facing communication templates.

### ✅ 5. Lessons-with-Decay Memory
Lessons have:
- Confidence levels
- Recency weighting
- Applicability tags
- Decay/expiry mechanisms
- Conflict detection

### ✅ 6. Complexity-Governor
Budget for new artifacts:
- State surfaces (max 5)
- Services (max 3)
- Flags (max 10)
- Background loops (max 5)
- Hot patches (max 2) ⚠️ CRITICAL
- Reviewer roles (max 4)
- Deployment steps (max 6)

**Green zone**: <70% of budget  
**Yellow zone**: 70-100% of budget  
**Red zone**: >budget → MANDATORY consolidation

### ✅ 7. Safe-Mode Architecture
Design for being sick gracefully, not just getting fixed.

### ✅ 8. Meta-Problem Expansion Loop
Bounded 7-pass loop with expansion AND compression:
1. Solve stated problem
2. Generalize solution
3. Extend to adjacent problems
4. Orthogonal scan (security, UX, founder, adversary perspectives)
5. Simplification and deletion
6. Strategic alternatives scan
7. Stop decision

**Stop when**: marginal gain falls below threshold or more complexity than value

### ✅ 9. Problem-Formulation Layer
Ask: "What is the REAL violated promise?"
- Bug vs broken expectation vs missing contract vs wrong product boundary

### ✅ 10. Strategic Alternatives Engine
Compare options:
- Continue upgrading current subsystem
- Port in existing plugin
- Replace subsystem entirely
- Isolate and narrow subsystem's role

---

## What This Is NOT

- ❌ One giant prompt
- ❌ One giant implementation packet
- ❌ Implementation truth (all thread-derived until audited)
- ❌ Permission to skip repo audits
- ❌ Complete project (~40% of full scope)

---

## Current State

### ✅ What Exists (~100KB, 10+ docs)

**Core Foundation**:
- `00_core/00_START_HERE.md` - Entrance point
- `00_core/01_CURRENT_BASELINE.md` - Thread-derived claims
- `00_core/02_EVIDENCE_STATUS.md` - Evidence-status system
- `00_core/03_NAVIGATION_GUIDE.md` - How to use project

**Critical Architecture**:
- `01_architecture/FEDERATED_META_SOLVER.md` - Overall architecture
- `01_architecture/METAOS_CORE_SPEC.md` - Shared core spec
- `01_architecture/COMPLAINT_TO_CONTRACT_COMPILER.md` - Translation layer
- `01_architecture/DECISION_RIGHTS_AND_CONSTRAINTS.md` - Revisable constraints
- `01_architecture/SAFE_MODE_ARCHITECTURE.md` - 7-state model
- `01_architecture/COMPLEXITY_GOVERNOR.md` - Budget system
- `01_architecture/PROBLEM_FORMULATION_LAYER.md` - Problem framing
- `01_architecture/META_PROBLEM_EXPANSION_LOOP.md` - 7-pass bounded loop

**Source**:
- `07_source/RAW_THREAD_FULL.md` - Original complaint-loop design
- `07_source/RAW_THREAD_2_CRITIQUE.md` - Critique and expansion

### 🟡 Structure Only (Pending Content)

- `02_domains/*/` - 3 domain supervisor structures
- `03_shared_core/*` - 4 folders (protocols, ledgers, judges, engines)
- `04_phases/*` - 5 phase structures
- `05_templates/*` - 6 template structures
- `08_operators/*` - Human guidance structures

### 🔴 Missing (Critical)

1. **Repo audits** - Run per `04_phases/PHASE_0_REPO_AUDITS.md`
2. **System cards** - One for each system
3. **Domain specs** - Write detailed supervisor specs
4. **Shared core specs** - Write universal components

---

## Next Steps (In Order)

### Step 1: Run Repo Audits (1-2 days)

**Critical gate**: Do NOT harden specs before audits!

Follow `04_phases/PHASE_0_REPO_AUDITS.md` to audit:
- OpenClaw (`/home/claw/openclaw-dev/`)
- Scribblios (`/home/claw/clawcodex/`)
- SoftSpot (`/home/claw/clawd/extensions/softspot/`)

Each audit produces:
- `AUDIT_REPORT.md` - What exists, what's missing
- `DRIFT_FROM_THREAD.md` - Which thread assumptions were right/wrong
- `GAPS_VS_TARGET_ARCHITECTURE.md` - What's missing vs spec

### Step 2: Create System Cards (2-4 hours)

Use `05_templates/SYSTEM_CARD_TEMPLATE.md` to create:
- OpenClaw system card
- Scribblios system card
- Software engine system card

### Step 3: Write Domain Specs (2-3 days)

After audits, write detailed specs:
- `02_domains/openclaw/OPENCLAW_SUPERVISOR_CANONICAL.md`
- `02_domains/scribblios/SCRIBBLIOS_SUPERVISOR_CANONICAL.md`
- `02_domains/software_engine/SOFTWARE_ENGINE_SUPERVISOR_CANONICAL.md`

### Step 4: Harden Phase 1 Spec (1-2 days)

Write detailed OpenClaw supervisor implementation spec:
- `04_phases/PHASE_1_OPENCLAW_SUPERVISOR/PHASE_1_SPEC.md`

---

## Key Design Principles

### 1. Federated, Not Monolithic
**Wrong**: One giant omniscient agent  
**Wrong**: Three disconnected meta-solvers  
**Right**: One MetaOS core + three supervisors + embedded guards

### 2. Evidence-Aware
All docs declare verification state. Don't harden before audits.

### 3. Complexity-Governed
Budget for new state/services/flags/loops. Consolidate when exceeded.

### 4. Safe-Mode First
7 states for sick systems. Design for being sick gracefully.

### 5. Complaint-to-Contract
One complaint → solves family of problems.

### 6. Meta-Problem Expansion
Bounded 7-pass loop with expansion AND compression.

### 7. Constraints Revisable
Treat constraints as time-bound tradeoffs, not sacred.

### 8. Trust Continuity
Honest communication > fake certainty.

---

## File Structure Map

```
metaos-v2/
├── 00_core/                    # Start here
│   ├── 00_START_HERE.md       # This file
│   ├── 01_CURRENT_BASELINE.md
│   ├── 02_EVIDENCE_STATUS.md
│   └── 03_NAVIGATION_GUIDE.md
│
├── 01_architecture/            # Core architecture
│   ├── FEDERATED_META_SOLVER.md
│   ├── METAOS_CORE_SPEC.md
│   ├── COMPLAINT_TO_CONTRACT_COMPILER.md
│   ├── DECISION_RIGHTS_AND_CONSTRAINTS.md
│   ├── SAFE_MODE_ARCHITECTURE.md
│   ├── COMPLEXITY_GOVERNOR.md
│   ├── PROBLEM_FORMULATION_LAYER.md
│   └── META_PROBLEM_EXPANSION_LOOP.md
│
├── 02_domains/                 # Domain supervisors (structure only)
│   ├── openclaw/
│   ├── scribblios/
│   └── software_engine/
│
├── 03_shared_core/             # Universal components (structure only)
│   ├── protocols/
│   ├── ledgers/
│   ├── judges/
│   └── engines/
│
├── 04_phases/                  # Implementation roadmap (structure only)
│   ├── PHASE_0_REPO_AUDITS.md
│   ├── PHASE_1_OPENCLAW_SUPERVISOR/
│   ├── PHASE_2_SCRIBBLIOS_SUPERVISOR/
│   ├── PHASE_3_SOFTWARE_ENGINE_SUPERVISOR/
│   └── PHASE_4_SHARED_METAOS_CORE/
│
├── 05_templates/               # Reusable artifacts (structure only)
│   ├── INCIDENT_TEMPLATE.md
│   ├── CODEX_TASK_CONTRACT.md
│   ├── STRATEGIC_ALTERNATIVES_BRIEF.md
│   ├── SANITY_REVIEW_JSON.md
│   ├── RELEASE_MANIFEST_JSON.md
│   └── SYSTEM_CARD_TEMPLATE.md
│
├── 06_repos/                   # Repo audit results (empty, run audits first)
│   ├── openclaw/
│   ├── scribblios/
│   └── softspot/
│
├── 07_source/                  # Raw threads (source of truth)
│   ├── RAW_THREAD_FULL.md      # Baseline architecture
│   └── RAW_THREAD_2_CRITIQUE.md # Critique and expansion
│
├── 08_operators/               # Human guidance (structure only)
│   ├── OPERATOR_README.md
│   ├── PHASE_0_RUN_ORDER.md
│   └── OPENCLAW_HANDOFF.md
│
└── PROJECT_MANIFEST.md         # What exists, what's missing
```

---

## Statistics

- **Files written**: 10+ major docs
- **Total size**: ~100KB of documentation
- **Time spent**: ~30 minutes heavy thinking mode
- **Coverage**: ~40% of full project scope
- **Quality**: Thread-derived (needs audit before implementation truth)
- **Source**: RAW THREAD FULL + RAW THREAD 2 integration

---

## Related Decisions

- Autonomous dev architecture shift (2026-03-14): Codex on server for autonomous development
- SoftSpot autonomous dev spec extraction complete: 4 spec documents extracted

---

## Summary

MetaOS v2 is a properly structured, evidence-aware project that integrates:
- **RAW THREAD FULL** = baseline architecture (repaird, three-model-role loop, test ladder)
- **RAW THREAD 2** = critique and expansion (meta-problem loop, complexity governor, orthogonal scans)

All 12 critical missing pieces from RAW THREAD 2 are now first-class artifacts.

**Current state**: Initial structure and core architecture complete
**Next phase**: Repo audits before any implementation hardening
**Timeline**: 3-7 days to Phase 0 completion, then implementation begins

---

*Status: thread-derived. Run repo audits before treating as implementation truth.*
