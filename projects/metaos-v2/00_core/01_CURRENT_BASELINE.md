# Current Baseline - What We Think We Know

**Status**: thread-derived  
**Last updated**: 2026-03-14  
**Purpose**: Document current understanding of OpenClaw, Scribblios, and SoftSpot state

---

## Evidence Status

This document is **thread-derived**. It summarizes claims from RAW THREAD FULL and RAW THREAD 2, plus prior Codex reports, but has NOT yet been validated against actual repo/runtime audits.

**Before treating as implementation truth**:
1. Run repo audits per `04_phases/PHASE_0_REPO_AUDITS.md`
2. Update this document with `repo-verified claims` section
3. Mark which thread-derived claims were right/wrong/needs-change

---

## Thread-Derived Claims (Unverified)

### OpenClaw State

**Known issues**:
- Session bloat over time
- Timeout handling inconsistent
- Delegation state lost across session gaps
- Complaint-to-repair loop missing
- Control-state can become stale
- Cron jobs can contaminate main session
- Limited safe-mode options (only "normal/broken")
- Trust UX weak during failure
- No promise tracking
- No complaint grounding (no referent resolution)

**Known capabilities**:
- Hooks system exists
- Cron system exists
- Isolated sessions work
- Session lifecycle controls exist
- GitHub repo exists
- Basic Codex bridge exists

**Known architecture**:
- Single process runtime
- Main session scratchpad
- Plugin system
- Provider routing (LiteLLM)
- Memory system
- Control-state JSON file

**Unverified**:
- Exact session token counts
- Current failure modes
- Actual cron contamination patterns
- Real timeout behavior
- Plugin registry state
- Control-state structure

### Scribblios State

**Known issues**:
- Voice/worldview drift possible
- Optimization can erode identity
- No three-ring identity model
- Performance vs fidelity tradeoff unclear
- Pipeline drift undetected
- Editor/reviewer consistency weak
- No digital-twin safeguards

**Known capabilities**:
- Multi-agent pipeline exists
- Writers/editors/reviewers roles
- Prompt MD files
- Memory layers
- Feedback loops
- Chatbot for content feedback

**Unverified**:
- Actual content quality metrics
- Voice drift patterns
- Current pipeline bottlenecks
- Reviewer effectiveness

### SoftSpot / Software Engine State

**Known issues**:
- AI coding errors common
- No error catalog
- No upstream/downstream error defenses
- Limited test ladder (smoke tests only)
- No release governance
- Direct prod patching possible (shouldn't be)
- No blue/green deployment
- No repair debt tracking
- No redesign triggers

**Known capabilities**:
- Codex on server exists
- Bounded dev cycles (8 files/400 lines)
- AGENTS.md system
- Task/memory protocol
- Some bug discovery (reasoning_checker_adversarial, etc.)

**Unverified**:
- Current test coverage
- Actual AI error patterns
- Release frequency
- Migration safety

---

## Target Architecture (From Threads)

### Shared MetaOS Core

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
- Complaint grounding
- Contract classifier
- Scope router
- Mitigation router
- Escalation engine
- Strategic alternatives engine
- Redesign trigger engine
- Lesson extractor
- Judge/reviewer orchestrator

### Local Supervisors

Each system gets its own supervisor:
- `openclaw-supervisor`
- `scribblios-supervisor`
- `dev-supervisor`

**Responsibilities**:
- Ground complaints
- Inspect local evidence
- Classify broken contracts
- Decide mitigations
- Write Codex specs
- Review outputs
- Run tests
- Escalate when needed

### Embedded Guards

**OpenClaw**:
- Liveness watchdogs
- Complaint detector
- Safe-mode trigger
- Control-state checker
- Truthfulness checker

**Scribblios**:
- Voice fidelity checker
- Belief alignment checker
- Drift detector

**Software engine**:
- Invariant checker
- AI error reviewer
- Source-of-truth checker

---

## What Needs Verification

### Before Hardening Specs, Must Audit:

1. **OpenClaw repo** (`/home/claw/openclaw-dev/`)
   - Current session token counts
   - Real failure modes
   - Control-state structure
   - Plugin registry state
   - Cron contamination patterns
   - Timeout handling implementation
   - Memory system structure

2. **Scribblios repo** (`/home/claw/clawcodex/`)
   - Pipeline structure
   - Agent roles
   - Prompt organization
   - Reviewer implementation
   - Memory layers
   - Current quality metrics

3. **SoftSpot repo** (`/home/claw/clawd/extensions/softspot/`)
   - Dev team structure
   - Test ladder implementation
   - Codex bridge
   - Bounded cycle enforcement
   - Bug discovery implementation
   - Release process

### Required Audit Outputs

For each repo:
- `AUDIT_REPORT.md` - Current state, gaps vs target
- `DRIFT_FROM_THREAD.md` - Which thread assumptions were right/wrong
- `GAPS_VS_TARGET_ARCHITECTURE.md` - Missing vs spec

---

## Assumptions (To Be Verified)

### Infrastructure Assumptions

**Assumed**:
- Single VPS deployment for OpenClaw
- GitHub repo for each system
- Codex on server available
- Telegram webhook/poller exists
- Reverse proxy (nginx/caddy) available

**Verify**:
- Actual deployment model
- Service structure
- Port bindings
- State location
- Ingress ownership

### Technical Assumptions

**Assumed**:
- OpenClaw is stateful (sessions, memory)
- Scribblios needs digital-twin protection
- Software engine needs release governance
- All three systems use LLM agents
- All three use MD files for prompts/specs

**Verify**:
- Actual state management
- Memory architecture
- Agent patterns
- Prompt organization

### Operational Assumptions

**Assumed**:
- Need separate repaird sidecar
- Need blue/green deployment
- Need long soak testing
- Need Playwright for GUI testing
- Need founder-judge for sanity checks

**Verify**:
- Actual operational needs
- Current pain points
- Most frequent failure modes

---

## Known Gaps vs Target

### OpenClaw Gaps

**From thread**:
- Missing complaint grounding (referent resolution, confirmation quiz)
- Missing promise ledger
- Missing 7-state safe-mode architecture
- Missing complexity governor
- Missing meta-problem expansion loop
- Missing strategic alternatives engine
- Missing truth/UX communication layer
- Missing closure loop with user

**Verify against repo**:
- What's actually missing vs assumed?
- What's partially implemented?
- What needs full implementation?

### Scribblios Gaps

**From thread**:
- Missing three-ring identity model
- Missing multi-objective optimization
- Missing drift detection
- Missing voice fidelity enforcement
- Missing digital-twin safeguards

**Verify**:
- Current pipeline structure
- Where drift happens
- What safeguards exist

### Software Engine Gaps

**From thread**:
- Missing AI coding error catalog
- Missing upstream/downstream error defenses
- Missing full test ladder (levels 1-7)
- Missing release governance
- Missing blue/green deployment
- Missing redesign triggers

**Verify**:
- Current test coverage
- AI error patterns
- Release process gaps

---

## Revision History

**2026-03-14**: Initial baseline from RAW THREAD FULL + RAW THREAD 2 summary
- Based on prior Codex reports and thread summaries
- NOT repo-audited yet
- Marked as thread-derived

---

## Next Steps

1. Run repo audits per `04_phases/PHASE_0_REPO_AUDITS.md`
2. Compare audit findings to thread-derived claims
3. Update this document with:
   - `repo_verified_claims` section
   - `disproven_assumptions` section
   - `corrected_baseline` section
4. Only then harden implementation specs

---

*Status: thread-derived. Do not treat as implementation truth until repo-audited.*
