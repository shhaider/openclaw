# Navigation Guide

**Purpose**: How to use this project without context bloat

---

## Golden Rule

**Start every session at `00_START_HERE.md`**

Don't jump into phase docs or domain specs without reading the context first. This prevents:
- Building on wrong assumptions
- Missing critical architecture decisions
- Creating docs that conflict with existing ones
- Context bloat from jumping around

---

## Reading Paths

### Path A: Understanding the System (First Time)

**Time**: 30-60 minutes

1. `00_START_HERE.md` ← **START HERE**
2. `01_CURRENT_BASELINE.md` - What we think we know
3. `02_EVIDENCE_STATUS.md` - How to interpret docs
4. `FEDERATED_META_SOLVER.md` - Overall architecture
5. `METAOS_CORE_SPEC.md` - Shared core details
6. `COMPLAINT_TO_CONTRACT_COMPILER.md` - Critical translation layer
7. `04_phases/PHASE_0_MASTER_SPEC.md` - What Phase 0 builds

**Result**: You understand the system architecture and can contribute

---

### Path B: Implementing Phase 0

**Time**: Variable (weeks)

1. `00_START_HERE.md`
2. `04_phases/PHASE_0_REPO_AUDITS.md`
3. `04_phases/PHASE_1_OPENCLAW_SUPERVISOR` (or relevant phase)
4. Read domain-specific docs in `02_domains/`
5. Read shared core in `03_shared_core/`
6. Implement
7. Update `06_repos/` with audit results

**Result**: Working implementation

---

### Path C: Troubleshooting a Design Decision

**Time**: 10-20 minutes

1. `00_START_HERE.md` - Check evidence status
2. Find relevant doc in `01_architecture/`
3. Check `EVIDENCE_STATUS` banner - is it thread-derived or repo-audited?
4. If thread-derived, check `07_source/RAW_THREAD_*` for intent
5. If unsure, run repo audit to verify

**Result**: Clarity on whether decision is proven or assumed

---

### Path D: Adding New Feature

**Time**: Variable

1. `00_START_HERE.md` - Understand constraints
2. `01_architecture/DECISION_RIGHTS_AND_CONSTRAINTS.md` - Can we do this?
3. `01_architecture/COMPLEXITY_GOVERNOR.md` - What's the complexity budget?
4. `01_architecture/META_PROBLEM_EXPANSION_LOOP.md` - Should we run the loop?
5. `05_templates/` - Use appropriate template
6. Create new docs in appropriate location

**Result**: Well-scoped feature with proper documentation

---

## Quick Reference

### Need to...

#### Find what Phase 0 is building?
→ `04_phases/PHASE_0_MASTER_SPEC.md`

#### Understand what MetaOS core includes?
→ `01_architecture/METAOS_CORE_SPEC.md`

#### Add a new domain supervisor?
→ Read existing domain in `02_domains/`, then mirror structure

#### Run repo audits?
→ `04_phases/PHASE_0_REPO_AUDITS.md`

#### Find templates?
→ `05_templates/`

#### Read original raw threads?
→ `07_source/RAW_THREAD_FULL.md` and `RAW_THREAD_2_CRITIQUE.md`

#### Check what decisions require human approval?
→ `01_architecture/DECISION_RIGHTS_AND_CONSTRAINTS.md`

#### Understand state transitions?
→ `01_architecture/SAFE_MODE_ARCHITECTURE.md`

#### Track complexity?
→ `01_architecture/COMPLEXITY_GOVERNOR.md`

#### Run meta-expansion loop?
→ `01_architecture/META_PROBLEM_EXPANSION_LOOP.md`

---

## File Location Map

```
00_core/                    # Start here
├── 00_START_HERE.md       # This is the entrance point
├── 01_CURRENT_BASELINE.md
├── 02_EVIDENCE_STATUS.md
└── 03_NAVIGATION_GUIDE.md # You are here

01_architecture/            # Core architecture
├── FEDERATED_META_SOLVER.md
├── METAOS_CORE_SPEC.md
├── COMPLAINT_TO_CONTRACT_COMPILER.md
├── DECISION_RIGHTS_AND_CONSTRAINTS.md
├── SAFE_MODE_ARCHITECTURE.md
├── COMPLEXITY_GOVERNOR.md
├── PROBLEM_FORMULATION_LAYER.md
└── META_PROBLEM_EXPANSION_LOOP.md

02_domains/                 # Domain supervisors
├── openclaw/
│   ├── OPENCLAW_SUPERVISOR_CANONICAL.md
│   ├── COMPLAINT_GROUNDING.md
│   ├── PROMISE_LEDGER.md
│   └── TRUST_UX_COMMUNICATION.md
├── scribblios/
│   └── (same structure)
└── software_engine/
    └── (same structure)

03_shared_core/             # Universal components
├── protocols/
│   └── UNIFIED_ISSUE_LIFECYCLE.md
├── ledgers/
│   ├── INCIDENT_LEDGER.md
│   ├── PROMISE_LEDGER.md
│   ├── CONSTRAINT_REGISTRY.md
│   ├── REPAIR_DEBT_LEDGER.md
│   └── LESSON_STORE_WITH_DECAY.md
├── judges/
│   ├── JUDGE_SUITE.md
│   ├── BLIND_FOUNDER_JUDGE.md
│   ├── AI_ERROR_REVIEWER.md
│   └── REPAIR_DEBT_AUDITOR.md
└── engines/
    ├── STRATEGIC_ALTERNATIVES_ENGINE.md
    ├── ESCALATION_ENGINE.md
    ├── EXPERIMENT_ENGINE.md
    └── REDESIGN_TRIGGER_ENGINE.md

04_phases/                  # Implementation roadmap
├── PHASE_0_REPO_AUDITS.md
├── PHASE_1_OPENCLAW_SUPERVISOR/
├── PHASE_2_SCRIBBLIOS_SUPERVISOR/
├── PHASE_3_SOFTWARE_ENGINE_SUPERVISOR/
├── PHASE_4_SHARED_METAOS_CORE/
└── PHASE_5_INTEGRATION_AND_TESTING/

05_templates/               # Reusable artifacts
├── INCIDENT_TEMPLATE.md
├── CODEX_TASK_CONTRACT.md
├── STRATEGIC_ALTERNATIVES_BRIEF.md
├── SANITY_REVIEW_JSON.md
├── RELEASE_MANIFEST_JSON.md
└── SYSTEM_CARD_TEMPLATE.md

06_repos/                   # Repo audit results (to be populated)
├── openclaw/
├── scribblios/
└── softspot/

07_source/                  # Original raw threads (source of truth)
├── RAW_THREAD_FULL.md
├── RAW_THREAD_2_CRITIQUE.md
└── THREAD_SUMMARY.md

08_operators/               # Human operator guidance
├── OPERATOR_README.md
├── PHASE_0_RUN_ORDER.md
├── OPENCLAW_HANDOFF.md
└── COMMITMENTS_TRACKING.md
```

---

## Navigation Tips

### Tip 1: Check Evidence Status First

Every doc has a banner like:

```yaml
---
status: thread-derived
last_updated: 2026-03-14
---
```

- **thread-derived**: Still planning, not implementation truth
- **repo-audited**: Compared against actual code
- **implemented**: Code exists matching spec
- **validated**: Implemented + tested + working

**Rule**: Don't treat `thread-derived` as final truth until repo-audited

---

### Tip 2: Follow the Read Order

Each doc says "Read in this order" at the top. Follow it.

Don't skip ahead. The sequence matters because:
- Earlier docs establish context
- Later docs build on earlier assumptions
- Skipping causes confusion and mistakes

---

### Tip 3: Use the Index

This file (`03_NAVIGATION_GUIDE.md`) is the index. If you're lost:

1. Go back to `00_START_HERE.md`
2. Read the "What to read first" section
3. Follow the recommended order
4. Return to this guide if still lost

---

### Tip 4: Don't Jump Between Unrelated Docs

Wrong:
```
Reading: COMPLAINT_TO_CONTRACT_COMPILER.md
→ Jump to: BLUE_GREEN_DEPLOYMENT.md
→ Jump to: THREE_RING_IDENTITY_MODEL.md
→ Jump to: PHASE_0_MASTER_SPEC.md
```

Right:
```
Reading: COMPLAINT_TO_CONTRACT_COMPILER.md
→ Finish reading it
→ Note dependencies
→ Read dependencies in order
→ Then move to next doc
```

---

### Tip 5: Check Dependencies

Many docs reference others:

```markdown
## See also
- [COMPLEXITY_GOVERNOR.md](../COMPLEXITY_GOVERNOR.md)
- [SAFE_MODE_ARCHITECTURE.md](../SAFE_MODE_ARCHITECTURE.md)
```

Read dependencies first. They often contain critical context.

---

### Tip 6: Use Git History

When in doubt, check git history:

```bash
git log --oneline <file>
```

See who changed what and why. Commit messages often explain decisions.

---

### Tip 7: Ask Before Adding

New doc? Before creating:

1. Check if exists in similar form
2. Check if should go in different location
3. Check if it's really needed or just "nice to have"
4. Ask in Slack if unsure

---

## Common Mistakes

### ❌ Mistake 1: Skipping `00_START_HERE.md`

**Result**: Building on wrong assumptions, context bloat

**Fix**: Always start at entrance point

---

### ❌ Mistake 2: Treating thread-derived as truth

**Result**: Implementing specs that don't match reality

**Fix**: Run repo audits before hardening

---

### ❌ Mistake 3: Creating docs in wrong location

**Result**: Docs hard to find, navigation broken

**Fix**: Follow file location map above

---

### ❌ Mistake 4: Not updating evidence status

**Result**: Readers can't trust doc's verification state

**Fix**: Update banner when status changes

---

### ❌ Mistake 5: Jumping between unrelated docs

**Result**: Missing context, confusion

**Fix**: Follow read order in each doc

---

## Escalation Path

When stuck:

1. **First**: Check `00_START_HERE.md` - are you in right place?
2. **Second**: Check evidence status - is doc repo-audited?
3. **Third**: Read dependencies in order
4. **Fourth**: Check raw threads in `07_source/`
5. **Fifth**: Ask human operator for clarification

---

## Summary

**Golden Rule**: Start at `00_START_HERE.md` every time

**Evidence Status**: Check the banner before trusting a doc

**Read Order**: Follow the sequence recommended in each doc

**Dependencies**: Read referenced docs before using them

**Location**: Put new docs in the right place (see file map)

**Mistakes**: Avoid jumping around, treating thread-derived as truth

**Escalation**: If stuck, go back to entrance point and restart

---

*This guide is thread-derived. Run repo audits before treating as implementation truth.*
