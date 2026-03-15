# Evidence Status System

**Purpose**: Every major doc must declare its verification state so readers know whether to treat it as planning control plane or implementation truth.

---

## Evidence Status Banner Format

Every major doc starts with:

```markdown
---
title: <Document Title>
status: <thread-derived | repo-audited | implemented | validated>
last_updated: <YYYY-MM-DD>
evidence:
  - <source1>
  - <source2>
provenance:
  - <what supports each claim>
---
```

---

## Status Categories

### `thread-derived`
- **Meaning**: Sourced from raw thread discussion only
- **Trust level**: Intent and direction, not implementation truth
- **Action**: Must be repo-audited before hardening into specs
- **Examples**: 
  - `01_CURRENT_BASELINE.md`
  - `METAOS_CORE_SPEC.md` (until audited)
  - Domain supervisor specs (until audited)

### `repo-audited`
- **Meaning**: Compared against actual repo/runtime evidence
- **Trust level**: Higher - confirmed what's real vs assumed
- **Action**: Can harden into implementation specs
- **Required output per audit**:
  - `AUDIT_REPORT.md` - What exists, what's missing
  - `DRIFT_FROM_THREAD.md` - Which thread assumptions were right/wrong/obsolete
  - `GAPS_VS_TARGET_ARCHITECTURE.md` - What's missing vs spec
  - `GAPS_VS_THREAD_INTENT.md` - What diverged from original design

### `implemented`
- **Meaning**: Code exists and matches spec
- **Trust level**: High for implementation, but still needs testing
- **Action**: Run acceptance tests
- **Examples**: 
  - SoftSpot Phase 0B substrate (once built)
  - OpenClaw supervisor bridge (once built)

### `validated`
- **Meaning**: Implemented + tested + working in production
- **Trust level**: Highest - this is real
- **Action**: Can reference as truth in other specs
- **Examples**:
  - After Phase 0 completion gates pass
  - After real incident traverses full loop

---

## Why This Matters

Raw Thread 2's critique identified this as **critical missing piece**:

> "The improvement I would make is to add an explicit evidence-status banner at the top of every major doc: thread-derived, repo-audited, implemented, or validated. Right now the folder warns about this globally, but not per file."

Without per-file evidence status:
- Readers can't distinguish planning from truth
- Implementers may build on thread-derived assumptions
- Repo audits become optional rather than required gates
- Drift accumulates silently

---

## Current Evidence Status (2026-03-14)

| Doc | Status | Notes |
|-----|--------|-------|
| `00_START_HERE.md` | thread-derived | From raw thread consolidation |
| `01_CURRENT_BASELINE.md` | thread-derived | Needs repo audit |
| `02_EVIDENCE_STATUS.md` | thread-derived | Self-referential |
| `FEDERATED_META_SOLVER.md` | thread-derived | Architecture design |
| `METAOS_CORE_SPEC.md` | thread-derived | Needs repo audit |
| `COMPLAINT_TO_CONTRACT_COMPILER.md` | thread-derived | **New artifact from critique** |
| `DECISION_RIGHTS_AND_CONSTRAINTS.md` | thread-derived | **New artifact from critique** |
| `SAFE_MODE_ARCHITECTURE.md` | thread-derived | **New artifact from critique** |
| `COMPLEXITY_GOVERNOR.md` | thread-derived | **New artifact from critique** |
| Domain supervisor specs | thread-derived | Needs repo audit |
| All Phase docs | thread-derived | Needs repo audit before hardening |

---

## Required Before Hardening

No doc may change from `thread-derived` to `repo-audited` or higher unless:

1. ✅ Repo audit completed for relevant codebase
2. ✅ `DRIFT_FROM_THREAD.md` created and populated
3. ✅ `GAPS_VS_TARGET_ARCHITECTURE.md` created
4. ✅ Provenance documented (what evidence supports each claim)
5. ✅ Explicitly called out disproven assumptions

---

## Template for Audit Reports

```markdown
---
title: <Repo Name> Audit Report
status: repo-audited
audited: <YYYY-MM-DD>
auditor: <human or AI tool used>
---

## Evidence Collected

- Direct repo inspection: <paths>
- Runtime inspection: <ports, services, state>
- Config inspection: <files read>
- Session inspection: <logs, control_state>

## Thread-Derived Claims vs Reality

| Claim | Status | Evidence |
|-------|--------|----------|
| "SoftSpot is in-memory queue" | CONFIRMED | `phases/PHASE_0A_REALITY_BASELINE.md` |
| "OpenClaw has complaint loop" | DISPROVEN | No incident state machine found |
| "Scribblios has identity governance" | PARTIALLY_TRUE | Ring 1 exists, Rings 2-3 missing |

## Disproven Assumptions

1. <Assumption> - Why wrong, what's actual state
2. <Assumption> - Why wrong, what's actual state

## Gaps vs Target Architecture

- <Missing component 1>
- <Missing component 2>

## Gaps vs Thread Intent

- <Where implementation diverged from original design>
- <Whether divergence was appropriate or problematic>

## Next Steps

- <Required actions to close gaps>
```

---

## Implementation Notes

- Add `evidence_status` field to all YAML frontmatter in major docs
- Create `scripts/check_evidence_status.sh` to validate all docs have banners
- Add GitHub action to fail PRs missing evidence banners on major docs
- Update banners when docs move between status categories

---

*This doc itself is thread-derived until repo audits complete. The evidence-status system was identified as critical missing piece in Raw Thread 2's critique.*
