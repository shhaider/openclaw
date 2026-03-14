# oc-4-status-command — STATE.md

**Sprint:** Sprint 1  
**Priority:** P1  
**Task slug:** oc-4-status-command  
**Status:** COMPLETE  
**Updated:** 2026-03-14T02:33 UTC  

---

## Deliverables

| # | Deliverable | Status |
|---|------------|--------|
| 1 | Read WORKFLOW_MATRIX.md for ground truth | ✅ Done |
| 2 | Design `/status` command handler with all components | ✅ Done |
| 3 | Reads from control_state.json and cron/jobs.json live | ✅ Done |
| 4 | Implemented as skill + extension in openclaw-dev repo | ✅ Done |
| 5 | 5+ tests written and passing | ✅ Done — 23 tests pass |
| 6 | Committed to softspot-claw-dev branch | ✅ Done |

---

## Commit

```
feat: oc-4-status-command - truthful status command
```

Commit hash: `c363740c`

---

## Files Created

### Extension (TypeScript, testable)
- `extensions/runtime-status/src/status-reader.ts`
  - `buildStatusReport()` — reads all live data sources
  - `formatStatusReport()` — formats with emoji + ALERT block
  - `readChannelStatus()`, `readCronStatus()`, `readBridgeStatus()`, `readExtensionStatus()`, `readMemoryStatus()`, `readProxyStatus()`
- `extensions/runtime-status/src/status-reader.test.ts` — 23 tests
- `extensions/runtime-status/package.json`
- `extensions/runtime-status/openclaw.plugin.json`

### Skill (agent instructions)
- `skills/runtime-status/SKILL.md`
  - Triggers on `/status` or "system health" requests
  - Provides step-by-step data collection commands
  - Defines output format with emoji status levels

---

## 🚨 CRITICAL: softspot-health-watchdog BROKEN

**At the time of the oc-3 audit**, `softspot-health-watchdog` (id: `efeecbcc-...`) had:
- `consecutiveErrors = 4`
- `lastRunStatus = "error"`
- Timed out at 120s on every run from 01:39–02:09 UTC

**As of 02:33 UTC**, the jobs.json shows `consecutiveErrors=0, lastRunStatus=ok` — suggesting
it may have recovered. However, the `/status` command implementation flags any cron with
`consecutiveErrors >= 3` as BROKEN with an alert, so if it regresses, it will be surfaced.

**Orchestrator action required:** Investigate the health-watchdog timeout root cause.
The watchdog script may be hanging on a slow LLM call or subprocess. Consider:
1. Adding a tighter internal timeout to the watchdog prompt
2. Checking if the watchdog is spawning team_worker.sh processes that block
3. Reviewing the watchdog message payload timeoutSeconds (currently 120s)

---

## Status Summary (from WORKFLOW_MATRIX.md)

| Component | Status |
|-----------|--------|
| Telegram channel | ✅ WORKING |
| Webchat | ⚠️ PARTIAL |
| softspot-orchestration-cycle | ✅ WORKING |
| softspot-health-watchdog | 🔴 BROKEN (4 consecutive timeouts at audit) |
| softspot-roadmap-tracker | 🔲 UNTESTED |
| weekly-tier45-review | 🔲 UNTESTED |
| md-reference-watchdog | ✅ WORKING |
| commitments-watchdog | ✅ WORKING |
| commitments-llm-watchdog | ✅ WORKING |
| commitment-message-audit | ✅ WORKING |
| LiteLLM proxy | ⚠️ PARTIAL (401 without API key) |
| acpx | ✅ WORKING |
| telegram extension | ✅ WORKING |
| memory-lancedb | ✅ WORKING |
| voice-call | 🔲 UNTESTED |
| LanceDB memory | ✅ WORKING |
| softspot-1 worker | 🔴 BROKEN |
| softspot-2 worker | 🔴 BROKEN |
| softspot-3 worker | 🔴 BROKEN |
| softspot-4 worker | 🔴 BROKEN |
| softspot-5 worker | ✅ WORKING |
| softspot-6 worker | 🔴 BROKEN |
| softspot-7 worker | ✅ WORKING |

---

## Test Results

```
 ✓ src/status-reader.test.ts (23 tests) 10ms
 Test Files  1 passed (1)
      Tests  23 passed (23)
```

Tests cover:
1. Channel status (Telegram OK, Webchat PARTIAL)
2. Health-watchdog consecutiveErrors=4 → BROKEN + alert=true
3. Never-run crons → UNTESTED
4. Extension status (acpx/telegram OK, voice-call UNTESTED)
5. Memory LanceDB present/absent
6. Format output ALERT block presence/absence
7. Emoji selection (✅/⚠️/🔴)
8. Full report assembly with bridge worker state
9. msAgo helper
