# Phase 0 - Repo Audits

**Status**: thread-derived → waiting for repo-audited  
**Purpose**: Inspect actual repos before hardening implementation specs  
**Critical gate**: DO NOT harden specs until all three audits complete

---

## Why Repo Audits Are Required

### The Thread Warned About This

RAW THREAD FULL and RAW THREAD 2 both emphasize:

> "Don't treat these planning docs as implementation truth until you've audited the actual repos."

> "The folder warns about this globally, but not per file. Add evidence-status banners."

### What We Know vs What We Need to Verify

**Thread-derived claims** (from RAW THREADS):
- OpenClaw has session bloat, timeout issues, no promise tracking
- Scribblios has voice drift risk, no three-ring identity model
- SoftSpot has AI coding errors, no full test ladder, no release governance

**Unverified assumptions** (need repo audit):
- Actual session token counts
- Real failure mode patterns
- Current implementation details
- What's actually missing vs partially implemented
- Actual repo structure and state

**Without repo audits**, we risk:
- Building specs that don't match reality
- Missing critical implementation details
- Overlooking existing solutions already in the repo
- Creating work that duplicates what already exists

---

## Audit Scope

### Three Repos to Audit

1. **OpenClaw** (`/home/claw/openclaw-dev/`)
   - Current complaint loop implementation (or lack thereof)
   - Session management and token growth
   - Timeout handling
   - Memory system structure
   - Control-state JSON
   - Cron job implementation
   - Plugin system
   - Provider routing (LiteLLM)
   - Actual failure modes

2. **Scribblios** (`/home/claw/clawcodex/`)
   - Pipeline structure
   - Agent roles (writers, editors, reviewers)
   - Prompt organization
   - Memory layers
   - Voice/worldview handling
   - Current quality metrics
   - Drift detection (if any)

3. **SoftSpot** (`/home/claw/clawd/extensions/softspot/`)
   - Dev team structure
   - Codex bridge
   - Bounded cycle enforcement
   - Bug discovery implementation
   - Test ladder (current state)
   - Release process
   - AI error handling

---

## Audit Method

### For Each Repo

**Step 1: Inventory Current State**
- List all files and folders
- Identify key components
- Map current architecture
- Document existing systems

**Step 2: Compare to Target Architecture**
- What exists that matches the thread vision?
- What's missing entirely?
- What's partially implemented?
- What needs full implementation?

**Step 3: Identify Gaps**
- Critical gaps (block implementation)
- Medium gaps (need attention)
- Nice-to-have gaps (defer if needed)

**Step 4: Check Thread Assumptions**
- Which thread-derived claims were right?
- Which were wrong or outdated?
- What new issues emerged?

**Step 5: Document Findings**
- Write `AUDIT_REPORT.md`
- Write `DRIFT_FROM_THREAD.md`
- Write `GAPS_VS_TARGET_ARCHITECTURE.md`

---

## Required Output Files

### Per Repo

Each repo audit must produce:

1. **AUDIT_REPORT.md**
   - Current state summary
   - Key components and structure
   - Existing systems
   - What's working well

2. **DRIFT_FROM_THREAD.md**
   - Which thread assumptions were correct
   - Which assumptions were wrong
   - What's different from thread expectations
   - New issues discovered

3. **GAPS_VS_TARGET_ARCHITECTURE.md**
   - Missing features vs target spec
   - Partially implemented features
   - Implementation status
   - Prioritized gap list

### Summary Report

After all three audits:

- `06_repos/SUMMARY_AUDIT_REPORT.md`
  - Cross-repo findings
  - Common patterns
  - Shared gaps
  - Dependencies between repos
  - Recommended order of implementation

---

## Audit Checklist

### For OpenClaw

- [ ] Session token count and growth patterns
- [ ] Current timeout handling implementation
- [ ] Memory system structure and location
- [ ] Control-state JSON format and usage
- [ ] Cron job implementation and isolation
- [ ] Plugin system and registry
- [ ] Provider routing (LiteLLM config)
- [ ] Hooks system implementation
- [ ] Actual complaint/reply patterns
- [ ] Known failure modes from logs
- [ ] Session lifecycle controls
- [ ] Current safe-mode options (if any)
- [ ] Promise tracking (does it exist?)
- [ ] Delegation state handling

### For Scribblios

- [ ] Pipeline structure and agent roles
- [ ] Prompt organization and MD files
- [ ] Memory layers and location
- [ ] Voice/worldview handling
- [ ] Reviewer implementation
- [ ] Current quality metrics
- [ ] Drift detection (if any)
- [ ] Three-ring identity model (does it exist?)
- [ ] Digital-twin safeguards
- [ ] Multi-objective optimization
- [ ] Content generation flow
- [ ] Feedback loop implementation
- [ ] Chatbot integration

### For SoftSpot

- [ ] Dev team structure
- [ ] Codex bridge implementation
- [ ] Bounded cycle enforcement (MAX_FILES_CHANGED, MAX_LINES_CHANGED)
- [ ] Bug discovery lanes (reasoning_checker_adversarial, etc.)
- [ ] Test ladder implementation
- [ ] Release process and deployment
- [ ] AI error handling
- [ ] AGENTS.md integration
- [ ] Task/memory protocol
- [ ] Health monitoring implementation
- [ ] Blue/green deployment (does it exist?)
- [ ] Test coverage
- [ ] Migration safety

---

## Execution Order

### Recommended Sequence

1. **OpenClaw** (highest priority)
   - Most immediate need
   - Complaint grounding is foundational
   - Affects all other systems

2. **SoftSpot** (second priority)
   - Software dev supervisor is critical
   - Need to understand current dev pipeline
   - AI error defense is urgent

3. **Scribblios** (third priority)
   - Important but less immediately critical
   - Can be done in parallel with others

### Parallel Execution

Can run all three audits in parallel if needed:
- Use separate terminal sessions
- Or spawn subagents for each audit
- Merge results at end

---

## Audit Tools

### Manual Inspection

```bash
cd /home/claw/openclaw-dev
find . -type f -name "*.py" | head -50
find . -type f -name "*.json" | head -20
cat src/session_manager.py | head -100
# etc.
```

### Automated Queries

```bash
# Count files by type
find . -type f | grep -E "\.(py|md|json|yml|yaml)$" | wc -l

# Find key components
grep -r "session" src/ | wc -l
grep -r "timeout" src/ | wc -l
grep -r "memory" src/ | wc -l

# Check for existing implementations
grep -r "complaint" src/ | wc -l
grep -r "incident" src/ | wc -l
grep -r "promise" src/ | wc -l
```

### Log Analysis

```bash
# Check logs for failure patterns
tail -1000 /path/to/logs/*.log | grep -i error | wc -l
tail -1000 /path/to/logs/*.log | grep -i timeout | wc -l
tail -1000 /path/to/logs/*.log | grep -i "forgot" | wc -l
```

---

## Time Estimate

### Per Repo

- **OpenClaw**: 2-4 hours (most complex)
- **SoftSpot**: 1-2 hours (moderate complexity)
- **Scribblios**: 1-2 hours (moderate complexity)

### Total

- **Full audit**: 4-8 hours
- **Can run in parallel**: 2-4 hours

---

## Critical Gate

### Before Hardening Specs

**DO NOT proceed to Phase 1** until:
1. All three repo audits complete
2. All audit reports written
3. Summary report merged
4. All major gaps identified

**If you skip this**:
- Specs will be wrong
- Implementation will fail
- Time will be wasted
- Drift from reality will compound

---

## Audit Templates

### AUDIT_REPORT.md Template

```markdown
# Repo Audit: {REPO_NAME}

**Date**: {YYYY-MM-DD}  
**Auditor**: {NAME}  
**Path**: {REPO_PATH}

## Current State Summary

{Brief overview of what exists}

## Key Components

{List of major components}

## Existing Systems

{Systems already implemented}

## Current Architecture

{Description of current architecture}

## What's Working Well

{Positive observations}

## Issues Discovered

{Problems found during audit}
```

### DRIFT_FROM_THREAD.md Template

```markdown
# Thread Assumption Verification: {REPO_NAME}

**Date**: {YYYY-MM-DD}  
**Source**: RAW THREAD FULL + RAW THREAD 2 CRITIQUE

## Assumptions That Were Correct

- {Assumption 1}: Confirmed
- {Assumption 2}: Confirmed

## Assumptions That Were Wrong

- {Assumption 1}: {What was actually found}
- {Assumption 2}: {What was actually found}

## New Issues Discovered

- {Issue 1}
- {Issue 2}

## Changes Needed to Specs

{List of spec changes required based on audit}
```

### GAPS_VS_TARGET_ARCHITECTURE.md Template

```markdown
# Gaps vs Target Architecture: {REPO_NAME}

**Date**: {YYYY-MM-DD}

## Missing Features (Critical)

- {Feature 1}: Not implemented
- {Feature 2}: Not implemented

## Missing Features (Medium Priority)

- {Feature 1}
- {Feature 2}

## Partially Implemented Features

- {Feature 1}: {What exists, what's missing}
- {Feature 2}: {What exists, what's missing}

## Already Implemented (No Work Needed)

- {Feature 1}
- {Feature 2}

## Prioritized Gap List

1. {Gap 1} - Blocker
2. {Gap 2} - High priority
3. {Gap 3} - Medium priority
```

---

## Next Steps After Audit

### Once All Three Audits Complete

1. **Merge findings** into summary report
2. **Update specs** based on actual repo state
3. **Remove false assumptions** from planning docs
4. **Add missing pieces** discovered during audit
5. **Harden Phase 1 spec** for OpenClaw supervisor
6. **Begin implementation** with accurate understanding

### Before Implementation

**Verify**:
- All critical gaps identified
- All assumptions verified
- All specs updated to match reality
- All templates ready for implementation
- All implementation steps clear

---

## Dependencies

### This Phase Depends On

- RAW THREAD FULL (source of truth)
- RAW THREAD 2 CRITIQUE (expansion)
- Current baseline understanding

### This Phase Enables

- Phase 1: OpenClaw supervisor implementation
- Phase 2: Scribblios supervisor implementation
- Phase 3: Software engine supervisor implementation
- Phase 4: Shared MetaOS core implementation

---

*Status: thread-derived. Must complete repo audits before hardening implementation specs.*
