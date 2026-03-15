# Phase 0 Execution Plan - Metabuilder v3.6

**Status:** Code-ready - teams dispatched
**Date:** 2026-03-14 23:00 UTC
**Source:** `/home/claw/clawd/projects/SoftSpot/15_BUILD_ORDER_AND_PHASE_PLAN.md` + `18_CODE_READY_INDEX.md`

## Mission

Complete Phase 0: Repo Reality and System Cards for OpenClaw, SoftSpot, and Scribblios.

## Exit Gate

All major architectural claims tagged as:
- ✅ repo-grounded
- ✅ source-grounded  
- ⚠️ still-unproven

## Team Dispatch

### Team 1: OpenClaw System Card
**Deliverables:**
- `docs/audit/openclaw/SYSTEM_CARD.md`
- `docs/audit/openclaw/RUNTIME_MAP.md`
- `docs/audit/openclaw/STATE_OWNERSHIP_MAP.md`
- `docs/audit/openclaw/REVIEWER_AND_GUARD_MAP.md`
- `docs/audit/openclaw/DRIFT_FROM_THREAD.md`
- `docs/audit/openclaw/GAPS_VS_TARGET_ARCHITECTURE.md`

**Focus:**
- Current gateway state, session handling, cron isolation
- Control-plane vs user-facing flows
- What's actually deployed vs what's planned

### Team 2: SoftSpot System Card
**Deliverables:**
- `docs/audit/softspot/SYSTEM_CARD.md`
- `docs/audit/softspot/RUNTIME_MAP.md`
- `docs/audit/softspot/STATE_OWNERSHIP_MAP.md`
- `docs/audit/softspot/REVIEWER_AND_GUARD_MAP.md`
- `docs/audit/softspot/DRIFT_FROM_THREAD.md`
- `docs/audit/softspot/GAPS_VS_TARGET_ARCHITECTURE.md`

**Focus:**
- Thin kernel seed reality
- What exists (task queue, team registry) vs what's missing (durable queue, worker lease)
- Initiative registry status
- Plugin/config boundary

### Team 3: Scribblios System Card
**Deliverables:**
- `docs/audit/scribblios/SYSTEM_CARD.md`
- `docs/audit/scribblios/RUNTIME_MAP.md`
- `docs/audit/scribblios/STATE_OWNERSHIP_MAP.md`
- `docs/audit/scribblios/REVIEWER_AND_GUARD_MAP.md`
- `docs/audit/scribblios/DRIFT_FROM_THREAD.md`
- `docs/audit/scribblios/GAPS_VS_TARGET_ARCHITECTURE.md`

**Focus:**
- 35-step manifest reality
- Ring-based identity governance
- Voice/worldview protection
- Content pipeline state

## Bug Testing Protocol

### Before Phase 0 Completion:
Each team runs comprehensive bug tests:

```bash
# Team 1: OpenClaw
cd /home/claw/clawd/projects/SoftSpot
./scripts/ops/bug-test-system-card.sh openclaw

# Team 2: SoftSpot  
cd /home/claw/clawd/projects/SoftSpot
./scripts/ops/bug-test-system-card.sh softspot

# Team 3: Scribblios
cd /home/claw/clawd/projects/SoftSpot
./scripts/ops/bug-test-system-card.sh scribblios
```

**Test Coverage:**
- State ownership conflicts
- Missing auth/tenant guards
- Dead code paths
- Unverified architectural claims
- Drift from thread intent

### After Phase 0 Complete:
```bash
# Cross-system integration tests
./scripts/ops/bug-test-phase-0-integration.sh
```

## Code-Ready Commands (Post-Phase 0)

Once Phase 0 completes, these 7 slices will be ready for coding teams:

1. **SoftSpot durable initiative runtime** - queue, attempts, leases, event ledger
2. **OpenClaw complaint/promise lane** - complaint-to-contract compiler
3. **SoftSpot supervisor bridge** - initiative creation, task graphs
4. **AI coding error review layer** - error catalog, reviewer stack
5. **Release promotion and rollback** - green/canary/promotion states
6. **Scribblios ring governance** - ring update rules, scorecards
7. **Shared core schemas** - initiative/incident/promise/experiment objects

## Timeline

- **Day 1-2:** Teams 1-3 build system cards (parallel)
- **Day 3:** Cross-system integration review
- **Day 4:** Bug testing and gap closure
- **Day 5:** Phase 0 completion gate

## Success Criteria

1. All 3 systems have complete system cards
2. All architectural claims tagged (repo/source/unproven)
3. Drift analysis complete for each system
4. Gap vs target architecture documented
5. All insertion points identified
6. State ownership maps complete
7. Reviewer/guard maps complete

## Phase 0 → Phase 1 Transition

When Phase 0 completes, run:
```bash
./scripts/ops/start-phase-1.sh
```

This will:
1. Validate Phase 0 outputs
2. Dispatch coding teams to Slice 1 (SoftSpot durable runtime)
3. Begin iterative build cycle
