# Complexity Governor

**Status**: thread-derived  
**Source**: Raw Thread 2, Section 4 (Complexity-Governor Layer)  
**Purpose**: Budget for new state/services/flags/loops to prevent "brilliant monster"

---

## The Problem

Raw Thread 2's critique identified this as **huge missing piece**:

> "Right now we have repair-debt thinking, but the more meta version is a real complexity budget. Every fix should consume or release budget in categories like: new state surfaces, new services, new flags, new background loops, new hot patches, new reviewer roles, new deployment steps. Once complexity passes a threshold, the next action is not another patch. It becomes: consolidate, delete, redesign, or replace. Without that, even your meta-solver becomes the next bug source."

Without complexity governor:
- Repairs accumulate like "patch spaghetti"
- System becomes more fragile with each "fix"
- No visibility into architectural debt
- Can't tell when to stop patching and start consolidating
- Meta-solver itself becomes the next bug

---

## Complexity Categories

Every fix must be scored across these categories:

| Category | What Counts | Max Budget | Current Usage | Status |
|----------|-------------|------------|---------------|--------|
| **New state surfaces** | New files, DB tables, state stores, ledgers | 5 | 3 | 🟢 OK |
| **New services** | New processes, daemons, workers | 3 | 1 | 🟢 OK |
| **New flags** | Feature flags, config toggles, switches | 10 | 7 | 🟡 WARNING |
| **New background loops** | Cron jobs, watch loops, pollers | 5 | 4 | 🟡 WARNING |
| **New hot patches** | Compiled bundle patches, runtime edits | 2 | 2 | 🔴 CRITICAL |
| **New reviewer roles** | New gates in judge suite | 4 | 3 | 🟡 WARNING |
| **New deployment steps** | New CI/CD steps, validation gates | 6 | 4 | 🟢 OK |

---

## Complexity Scoring

### Individual Fix Scoring

Every fix produces a complexity scorecard:

```json
{
  "fix_id": "FIX-2026-03-14-001",
  "incident": "INC-2026-03-14-001",
  "complexity_added": {
    "new_state_surfaces": 1,
    "new_state_details": [
      {
        "type": "sqlite_table",
        "name": "task_ledger",
        "ownership": "OpenClaw",
        "risk": "low"
      }
    ],
    "new_services": 0,
    "new_flags": 2,
    "new_flag_details": [
      "timeout_ledger_v2_enabled",
      "repair_note_dedupe_enabled"
    ],
    "new_background_loops": 1,
    "new_loop_details": [
      {
        "type": "cron",
        "name": "task_ledger_cleanup",
        "frequency": "daily",
        "risk": "low"
      }
    ],
    "new_hot_patches": 0,
    "new_reviewer_roles": 0,
    "new_deployment_steps": 1,
    "new_deployment_detail": [
      {
        "step": "task_ledger_migration",
        "rollback_complexity": "medium"
      }
    ]
  },
  "complexity_removed": {
    "deprecated_flags": 1,
    "removed_flags": ["legacy_timeout_handling"],
    "simplified_loops": 0,
    "consolidated_state": 0
  },
  "net_complexity_change": {
    "state_surfaces": +1,
    "services": 0,
    "flags": +1,
    "background_loops": +1,
    "hot_patches": 0,
    "reviewer_roles": 0,
    "deployment_steps": +1,
    "overall": "+4 points"
  },
  "complexity_risk": "medium",
  "recommendation": "Approve but schedule consolidation pass in 30 days"
}
```

### Cumulative Complexity Dashboard

```json
{
  "dashboard_id": "2026-03-14",
  "period": "last_30_days",
  "total_fixes": 12,
  "cumulative_complexity": {
    "state_surfaces": {
      "added": 8,
      "removed": 2,
      "net": 6,
      "budget": 5,
      "status": "EXCEEDED"
    },
    "services": {
      "added": 1,
      "removed": 0,
      "net": 1,
      "budget": 3,
      "status": "OK"
    },
    "flags": {
      "added": 15,
      "removed": 5,
      "net": 10,
      "budget": 10,
      "status": "AT_LIMIT"
    },
    "background_loops": {
      "added": 6,
      "removed": 1,
      "net": 5,
      "budget": 5,
      "status": "AT_LIMIT"
    },
    "hot_patches": {
      "added": 4,
      "removed": 0,
      "net": 4,
      "budget": 2,
      "status": "CRITICAL"
    }
  },
  "red_triggers": [
    {
      "trigger": "hot_patches_exceeded",
      "severity": "critical",
      "description": "4 hot patches in 30 days, budget is 2",
      "action_required": "MANDATORY_CONSOLIDATION_PASS"
    },
    {
      "trigger": "state_surfaces_exceeded",
      "severity": "high",
      "description": "6 net state surfaces, budget is 5",
      "action_required": "CONSOLIDATION_RECOMMENDED"
    }
  ],
  "next_actions": [
    {
      "priority": 1,
      "action": "Mandatory consolidation pass",
      "deadline": "7 days",
      "focus": "Reduce hot patches to 0"
    },
    {
      "priority": 2,
      "action": "State surface audit",
      "deadline": "14 days",
      "focus": "Remove 1 redundant state surface"
    },
    {
      "priority": 3,
      "action": "Flag cleanup",
      "deadline": "30 days",
      "focus": "Remove 5 unused flags"
    }
  ]
}
```

---

## Budget Thresholds

### Green Zone (OK)
- All categories at < 70% of budget
- Action: Continue normal operations
- Monitoring: Standard

### Yellow Zone (WARNING)
- Any category at 70-100% of budget
- Action: Schedule consolidation pass
- Monitoring: Enhanced (daily)

### Red Zone (CRITICAL)
- Any category > budget
- Action: MANDATORY consolidation or redesign
- Monitoring: Real-time
- Stop condition: No more patches until consolidated

---

## Mandatory Consolidation Pass

When red zone triggered, system MUST run consolidation before next fix:

### Consolidation Requirements

1. **Audit all new artifacts** (since last green zone)
   - List all state surfaces added
   - List all flags added
   - List all background loops added
   - Identify duplicates and redundancies

2. **Find consolidation opportunities**
   - Merge duplicate state surfaces
   - Remove unused flags
   - Combine overlapping background loops
   - Consolidate hot patches into shared helpers

3. **Measure consolidation results**
   - State surfaces reduced by X
   - Flags removed: X
   - Background loops merged: X
   - Complexity score improvement

4. **Verify consolidation didn't break anything**
   - Run all tests
   - Verify no regressions
   - Check all incident paths still work

5. **Report results**
   - Before/after complexity comparison
   - What was removed
   - What's still problematic
   - Next steps

---

## Redesign Triggers

### Automatic Triggers

System should open redesign incident when:

| Trigger | Threshold | Action |
|---------|-----------|--------|
| **Same subsystem patched** | 3+ times in 7 days | Stop patching, redesign |
| **New sources of truth** | 2+ introduced | Consolidate to single source |
| **Same complaint returns** | Twice after "fix" | Root cause not addressed |
| **Hot patches to compiled** | Repeated hot patches | Centralize into shared logic |
| **Reliability vs complexity** | Reliability ↑ marginal, complexity ↑↑ | Redesign architecture |

### Redesign Brief Format

```json
{
  "redesign_id": "REDESIGN-2026-03-14-001",
  "trigger": "hot_patches_exceeded",
  "trigger_details": {
    "hot_patch_count": 4,
    "budget": 2,
    "timeframe": "30 days",
    "pattern": "Runtime bundle hot patches for timeout handling"
  },
  "current_state": {
    "subsystem": "timeout_handling",
    "components": [
      "runtime_timeout_patch_1",
      "runtime_timeout_patch_2",
      "runtime_timeout_patch_3",
      "runtime_timeout_patch_4"
    ],
    "complexity_score": 8,
    "reliability_score": 0.6,
    "repair_debt": "high"
  },
  "redesign_options": [
    {
      "option": "Shared timeout helper",
      "description": "Centralize all timeout logic into one shared helper module",
      "effort": "Medium (1 week)",
      "reversibility": "High",
      "blast_radius": "Medium",
      "complexity_impact": "-5 points",
      "reliability_impact": "+0.3",
      "risk": "Medium - requires testing all timeout paths"
    },
    {
      "option": "State machine for timeouts",
      "description": "Replace ad-hoc patches with formal state machine",
      "effort": "High (2 weeks)",
      "reversibility": "Medium",
      "blast_radius": "High",
      "complexity_impact": "-7 points",
      "reliability_impact": "+0.5",
      "risk": "High - significant architectural change"
    },
    {
      "option": "Replace timeout subsystem",
      "description": "Use existing library instead of custom implementation",
      "effort": "Medium (1 week)",
      "reversibility": "Medium",
      "blast_radius": "Medium",
      "complexity_impact": "-6 points",
      "reliability_impact": "+0.4",
      "risk": "Medium - library compatibility testing"
    }
  ],
  "recommendation": "Option 1: Shared timeout helper (best balance of effort/risk/benefit)",
  "human_decision_required": true,
  "deadline": "7 days"
}
```

---

## Complexity Budget by System

### OpenClaw Budget

| Category | Budget | Rationale |
|----------|--------|-----------|
| New state surfaces | 5 | Critical for OpenClaw, must be conservative |
| New services | 3 | Keep OpenClaw as single process |
| New flags | 10 | Feature flags useful for gradual rollout |
| New background loops | 5 | Cron jobs common, but must monitor |
| New hot patches | 2 | **CRITICAL**: Must minimize, immediate consolidation required |
| New reviewer roles | 4 | Judge suite can grow but adds complexity |
| New deployment steps | 6 | Validation gates important |

### Scribblios Budget

| Category | Budget | Rationale |
|----------|--------|-----------|
| New state surfaces | 8 | More flexible, content state is ephemeral |
| New services | 5 | May need separate content pipeline services |
| New flags | 15 | A/B testing, voice variants |
| New background loops | 8 | Content generation can be async |
| New hot patches | 3 | Less critical than OpenClaw |
| New reviewer roles | 6 | Multiple review layers common |
| New deployment steps | 8 | Content pipeline validation complex |

### Software Engine Budget

| Category | Budget | Rationale |
|----------|--------|-----------|
| New state surfaces | 6 | Database migrations important but costly |
| New services | 4 | Microservices can help |
| New flags | 12 | Feature flags standard practice |
| New background loops | 6 | Job queues common |
| New hot patches | 1 | **CRITICAL**: No compiled bundle patches allowed |
| New reviewer roles | 5 | Review layers essential |
| New deployment steps | 10 | Release governance critical |

---

## Implementation Requirements

### Files to Create

- `shared_core/complexity/governor.py`
- `shared_core/complexity/scorecard.py`
- `shared_core/complexity/budgets/`
- `openclaw/src/hooks/complexity_check.py`
- `softspot/src/hooks/complexity_enforcement.py`
- `scripts/complexity_dashboard.sh`

### Tools Needed

1. **Complexity tracker**
   - Track all fixes and their complexity scores
   - Aggregate across period
   - Compare against budget

2. **Budget manager**
   - Define budgets per system
   - Track current usage
   - Calculate thresholds

3. **Redesign trigger**
   - Monitor triggers
   - Auto-open redesign incident when thresholds hit
   - Generate redesign briefs

4. **Consolidation planner**
   - Audit artifacts
   - Find consolidation opportunities
   - Generate consolidation plan

---

## Example: Full Complexity Flow

### Scenario: 4th hot patch in 30 days

**1. Hot patch applied**
- Codex patches runtime bundle for timeout handling
- Fix works, incident closed
- Complexity scorecard generated:
  ```json
  {
    "hot_patches": +1,
    "cumulative_hot_patches": 4,
    "budget": 2,
    "status": "EXCEEDED"
  }
  ```

**2. Dashboard updated**
- `hot_patches` now at 4/2 (CRITICAL)
- Red trigger fires: `hot_patches_exceeded`
- Mandatory consolidation pass required

**3. Fix blocked**
- Next incident opened
- System checks complexity dashboard
- Detects red zone in `hot_patches`
- **Blocks all new patches** until consolidation complete

**4. Mandatory consolidation pass**
- Audit all hot patches
- Find: All 4 patches modify same timeout logic in different places
- Consolidation opportunity: Create shared timeout helper
- Plan: Centralize into one helper, remove 4 hot patches

**5. Execute consolidation**
- Codex creates `src/timeout_helper.py`
- Codex removes 4 hot patches
- Codex updates all callers to use helper
- Tests pass
- Complexity reduced: -4 hot patches

**6. Dashboard updated**
- `hot_patches` now at 0/2 (Green zone)
- Red trigger cleared
- Normal operations resume

**7. Lessons stored**
```json
{
  "lesson_id": "LESSON-2026-03-14-001",
  "pattern": "hot_patch_accumulation_indicates_need_for_centralization",
  "trigger": "hot_patches_exceeded",
  "resolution": "consolidation_pass",
  "complexity_reduced": {
    "hot_patches": -4
  },
  "invariant_added": "timeout_logic_must_be_centralized_in_shared_helper",
  "prevention": "Mandatory consolidation when hot_patches > budget"
}
```

---

## Why This Matters

Raw Thread 2's critique emphasized:

> "Without that [complexity governor], even your meta-solver becomes the next bug source."

Without complexity governor:
- System becomes "patch spaghetti"
- Each fix makes next fix harder
- Meta-solver itself becomes unmaintainable
- Users lose trust from "band-aid" feel
- Same classes of bugs repeat

With complexity governor:
- Visibility into architectural debt
- Automatic triggers for consolidation
- Prevents "brilliant monster" syndrome
- Forces periodic simplification
- Keeps system maintainable

---

*Status: thread-derived. Requires repo audit before implementation. Identified as critical missing piece in Raw Thread 2's critique.*
