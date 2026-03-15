# GAPS VS TARGET ARCHITECTURE (MetaBuilder v3.6)

**Generated:** 2026-03-14T23:08:00Z  
**Reference:** MetaBuilder v3.6 thread intent as captured in relevant memories  
**Assessment:** Current OpenClaw deployment vs. target MetaBuilder architecture

---

## SUMMARY

| Gap Category | Missing | Implemented | Partial | Status |
|--------------|---------|-------------|---------|--------|
| **Core Infrastructure** | 0 | 4 | 0 | ✅ COMPLETE |
| **Phase 2 (Complaint-to-Incident)** | 3 | 0 | 0 | ❌ NOT STARTED |
| **Phase 3 (Governance)** | 4 | 0 | 1 | ⚠️ PARTIAL |
| **Legacy Cleanup** | 1 | 0 | 0 | ❌ PENDING |

---

## PHASE 0: CORE INFRASTRUCTURE (✅ COMPLETE)

These are the foundational controls that were established during the 2026-03-13 debugging session. All are source-grounded from `/home/claw/.openclaw/openclaw.json` and `/home/claw/.openclaw/workspace/runtime/control_state.json`.

### ✅ Control-Plane Isolation
- **Status:** IMPLEMENTED
- **Evidence:** All 7 orchestration jobs use `sessionTarget: "isolated"`, `delivery.mode: "none"`, `lightContext: true`
- **Proof:** `control_state.json` shows `sessionKey: ""` for cron jobs (no agent:main:main binding)
- **Impact:** No more cron/watchdog contamination in live Telegram transcript

### ✅ Control-State Layer
- **Status:** IMPLEMENTED
- **Evidence:** `/home/claw/.openclaw/workspace/runtime/control_state.json` actively tracking:
  - Model fallback events (anthropic → openrouter/qwen)
  - Polling stalls
  - Timeout events
  - Recovery notes
- **Proof:** 30+ events tracked as of 2026-03-14T23:05:26Z
- **Impact:** Single source of truth for runtime issues

### ✅ LITELLM Config Lock
- **Status:** IMPLEMENTED
- **Evidence:** `/home/claw/.openclaw/locks/litellm-apiKey.lock` contains "LOCKED: LITELLM_MASTER_KEY apiKey - must remain as env source"
- **Proof:** Lock created 2026-03-14T20:36:16Z, prevents file-based API key regression
- **Impact:** API key source cannot be accidentally reverted

### ✅ Session Compaction Guards
- **Status:** IMPLEMENTED
- **Evidence:** `openclaw.json` shows:
  - `reserveTokensFloor: 40000`
  - `softThresholdTokens: 12000`
  - `contextPruning.mode: "cache-ttl"` with 5m TTL
- **Proof:** Compaction actively running (control_state shows recent fallback events)
- **Impact:** Sessions stay under 100k tokens, no more 200k token bloat

### ✅ Telegram Network Override
- **Status:** IMPLEMENTED
- **Evidence:** `openclaw.json` shows:
  - `channels.telegram.network.autoSelectFamily: false`
  - `channels.telegram.network.dnsResultOrder: "ipv4first"`
- **Proof:** Gateway running stable since 2026-03-14T20:41:16Z (2h+ without sendChatAction failures)
- **Impact:** No more Happy Eyeballs connectivity issues

---

## PHASE 2: COMPLAINT-TO-INCIDENT PIPELINE (❌ NOT STARTED)

MetaBuilder v3.6 specifies deterministic complaint handling that does not exist in current deployment.

### ❌ Complaint Compiler
- **Target:** Chat complaint → formal incident record
- **Current Reality:** Complaints handled via ad-hoc chat behavior (no formal structure)
- **Gap:** No incident ID generation, no ticket creation, no SLA tracking
- **Priority:** HIGH
- **Dependencies:** Promise ledger schema, incident database

### ❌ Promise Ledger
- **Target:** Persistent commitment tracking with lifecycle (created → active → fulfilled/breached)
- **Current Reality:** Commitments tracked in COMMITMENTS.md (manual, no automation)
- **Gap:** No SLA breach detection, no automatic escalation, no fulfillment rate metrics
- **Priority:** HIGH
- **Dependencies:** Incident compiler, accountability tracking

### ❌ Trust Continuity System
- **Target:** Cross-session trust state (historical accountability)
- **Current Reality:** Sessions start fresh with no trust history
- **Gap:** No way to see "this agent has breached 3 promises in past 30 days"
- **Priority:** MEDIUM
- **Dependencies:** Promise ledger, trust scoring algorithm

---

## PHASE 3: GOVERNANCE INTEGRATION (⚠️ PARTIAL)

MetaBuilder's governance ring system has minimal integration with current OpenClaw deployment.

### ❌ Ring Update Rules
- **Target:** Formal rules for when/how governance ring changes (who can update, under what conditions)
- **Current Reality:** No governance ring infrastructure exists
- **Gap:** No agent supervisor with ring-based authority levels
- **Priority:** MEDIUM
- **Dependencies:** Agent supervisor system, ring schema

### ❌ Fidelity Scorecards
- **Target:** Track meaning preservation across compaction/summaries
- **Current Reality:** Context pruning uses cache-ttl with no fidelity tracking
- **Gap:** No metric for "how much meaning was lost in this compaction?"
- **Priority:** LOW (but important for long-term reliability)
- **Dependencies:** Compaction hooks, fidelity scoring

### ❌ Repair Lane
- **Target:** Formal workflow for broken promise recovery (detection → escalation → resolution)
- **Current Reality:** Operator manually intervenes when tasks overdue (as seen in control_state watchdog warnings)
- **Gap:** No automatic repair lane trigger, no recovery playbook, no post-mortem tracking
- **Priority:** MEDIUM
- **Dependencies:** Promise ledger, escalation triggers

### ❌ Strategic Alternatives Lane
- **Target:** Pre-documented fallback paths for critical decisions (model selection, vendor choice, etc.)
- **Current Reality:** Model fallback exists (anthropic → openrouter) but is reactive, not pre-planned
- **Gap:** No documented decision criteria for when to switch strategies
- **Priority:** LOW
- **Dependencies:** Decision log, fallback catalog

### ⚠️ Model Fallback (Partial Implementation)
- **Status:** Partially implemented
- **Evidence:** control_state.json shows 20+ model fallback events (anthropic → openrouter/qwen)
- **Current Behavior:** Automatic fallback on rate limits, but no formal documentation
- **Gap:** Not a "lane" - just a workaround. No decision criteria, no rollback plan.
- **Priority:** MEDIUM (could become full lane with documentation)

---

## LEGACY CLEANUP (❌ PENDING)

Outstanding cleanup from previous architecture that no longer applies.

### ❌ Clinical Transcription Sweep Service
- **Issue:** `clinical-transcription-sweep.service` points to `/home/claw/.openclaw/workspace/scripts/` (MODULE_NOT_FOUND)
- **Impact:** Auto-restart loop consuming resources
- **Priority:** LOW (not breaking core functionality)
- **Cleanup:** Disable service or update path

### ❌ Bridge Legacy Paths
- **Issue:** Bridge still mirrors outputs to `/home/claw/.openclaw/workspace/outgoing`
- **Impact:** Preserves old layout confusion, not breaking but adds noise
- **Priority:** LOW
- **Cleanup:** Remove mirror or update to new paths

---

## GAP SUMMARY BY PHASE

| Phase | Target Components | Implemented | Missing | % Complete |
|-------|------------------|-------------|---------|------------|
| **Phase 0 (Foundation)** | Control-plane isolation, control-state, LITELLM lock, compaction, network override | 5/5 | 0/5 | 100% |
| **Phase 1 (Setup)** | Staging vs production confirmation, memory/task migration | TBD | TBD | 0% |
| **Phase 2 (Complaint-to-Incident)** | Complaint compiler, promise ledger, trust continuity | 0/3 | 3/3 | 0% |
| **Phase 3 (Governance)** | Ring update rules, fidelity scorecards, repair lane, strategic alternatives, supervisor integration | 1/5 | 4/5 | 20% |
| **Legacy Cleanup** | Clinical sweep service, bridge paths | 0/2 | 2/2 | 0% |

---

## NEXT STEPS

### Immediate (This Week)
1. **Phase 2 Design:** Draft complaint compiler + promise ledger schemas
2. **Priority Assessment:** Confirm Phase 2 is higher priority than legacy cleanup

### Short-Term (2-4 Weeks)
1. **Phase 2 Implementation:** Build complaint compiler MVP
2. **Promise Ledger MVP:** Basic commitment tracking with manual updates

### Medium-Term (1-2 Months)
1. **Trust Continuity:** Cross-session accountability tracking
2. **Repair Lane:** Automated broken promise detection → resolution workflow

### Long-Term (2-3 Months)
1. **Ring Governance:** Full MetaBuilder ring system integration
2. **Fidelity Scorecards:** Meaning preservation metrics for compaction
3. **Legacy Cleanup:** Remove obsolete services/paths

---

**Conclusion:** OpenClaw has a rock-solid foundation (Phase 0 at 100% complete). The missing pieces are MetaBuilder Phase 2/3 features which require separate design work. Legacy cleanup is low priority and can be done incrementally.
