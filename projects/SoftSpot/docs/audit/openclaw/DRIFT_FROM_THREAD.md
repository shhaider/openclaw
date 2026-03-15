# DRIFT FROM META BUILDER v3.6 THREAD INTENT

**Generated:** 2026-03-14T23:08:00Z  
**Source:** This session's inspection of `/home/claw/.openclaw/openclaw.json` and `/home/claw/.openclaw/workspace/runtime/control_state.json`

---

## META BUILDER v3.6 INTENT (as captured in relevant memories)

The MetaBuilder v3.6 thread specified the following core design intents:

### 1. Control-Plane Isolation (MANDATORY)
> **Thread says:** "control-plane isolation mandatory"
> - Internal orchestration/jobs must NOT bind to live session (agent:main:main)
> - Background jobs must use isolated sessions with `delivery.mode: "none"`
> - Control-plane findings must flow to control_state.json, never to live transcript

### 2. Complaint-to-Incident Pipeline (DETERMINISTIC)
> **Thread says:** "complaint handling into deterministic incident/promise lane"
> - Complaints should compile into formal incidents
> - Incidents should generate promises/SLAs
> - Promise ledger should track commitment lifecycle

### 3. Trust Continuity System
> **Thread says:** "trust continuity system"
> - Persistent trust state across sessions
> - Historical accountability tracking
> - Repair lanes for broken promises

### 4. Strategic Alternatives Lane
> **Thread says:** "strategic alternatives lane"
> - Fallback paths for broken workflows
> - Multiple implementation options for key decisions

---

## REALITY VS. INTENT COMPARISON

| Component | Thread Intent | Current Reality | Status |
|-----------|---------------|-----------------|--------|
| Control-plane isolation | Mandatory, no agent:main:main binding | ✅ All cron jobs isolated with `sessionTarget: "isolated"`, `delivery.mode: "none"` | **IMPLEMENTED** |
| Control-state layer | control_state.json for timeout/polling tracking | ✅ `/home/claw/.openclaw/workspace/runtime/control_state.json` exists with active event tracking | **IMPLEMENTED** |
| LITELLM config lock | Lock API key source to env | ✅ `/home/claw/.openclaw/locks/litellm-apiKey.lock` exists with "LOCKED" status | **IMPLEMENTED** |
| Session compaction | Reserve tokens floor, soft threshold | ✅ `reserveTokensFloor=40000`, `softThresholdTokens=12000` in openclaw.json | **IMPLEMENTED** |
| Complaint-to-contract compiler | Deterministic incident/promise conversion | ❌ Complaints handled via chat behavior (no formal compiler) | **MISSING** |
| Promise ledger | Persistent commitment tracking | ❌ No promise ledger infrastructure | **MISSING** |
| Trust continuity system | Cross-session trust state | ❌ Trust state not persisted | **MISSING** |
| Repair lane | Broken promise recovery workflow | ❌ No formal repair lane | **MISSING** |
| Strategic alternatives | Fallback paths for key decisions | ⚠️ Fallbacks exist (model fallback via control_state) but not as formal lane | **PARTIAL** |

---

## DRIFT ANALYSIS

### What's CORRECTLY IMPLEMENTED ✅

1. **Control-plane isolation** - Fully implemented. All 7 orchestration jobs use isolated sessions with no agent:main:main contamination. Confirmed via control_state.json showing `sessionKey: ""` for cron jobs.

2. **Control-state layer** - Fully implemented. The `/home/claw/.openclaw/workspace/runtime/control_state.json` file actively tracks:
   - Model fallback events (anthropic → openrouter/qwen)
   - Polling stalls
   - Timeout events
   - Recovery notes

3. **LITELLM config lock** - Implemented. Lock file prevents regression to file-based API key source.

4. **Session compaction** - Implemented. Early compaction triggers at 40k tokens floor, soft threshold at 12k tokens.

5. **Telegram network override** - Implemented. `autoSelectFamily=false`, `dnsResultOrder=ipv4first` prevents Happy Eyeballs issues.

### What's MISSING ❌

1. **Complaint-to-contract compiler** - The thread's vision for deterministic incident handling remains unimplemented. Complaints still flow via chat (Telegram/WebChat) without formal compilation to promises/SLAs.

2. **Promise ledger** - No infrastructure exists for tracking commitment lifecycle, SLA breaches, or promise fulfillment rates.

3. **Trust continuity system** - Trust state is not persisted across sessions. Each session starts fresh without historical accountability context.

4. **Repair lane** - No formal workflow exists for broken promise recovery. Operator must manually intervene when tasks go overdue (as seen in current control_state.json watchdog warnings about "GitHub publish tasks 14+ min overdue").

5. **Strategic alternatives lane** - Model fallback exists but is reactive (triggered by rate limits), not a pre-planned strategic alternative lane with documented options and decision criteria.

### What's PARTIALLY IMPLEMENTED ⚠️

1. **Model fallback** - The system has automatic model fallback working (anthropic → openrouter/qwen via control_state events), but it's not documented as a "strategic alternative lane" with formal decision criteria.

2. **Cron isolation** - Implemented for orchestration jobs, but not extended to all possible cron patterns (some legacy services like `clinical-transcription-sweep.service` still point to old paths).

---

## GAPS SUMMARY

| Gap Category | Missing Components | Priority |
|--------------|-------------------|----------|
| **Phase 2 (Complaint-to-Incident)** | Complaint compiler, promise ledger, trust continuity | HIGH |
| **Phase 3 (Governance)** | Repair lane, strategic alternatives, governance integration | MEDIUM |
| **Legacy cleanup** | clinical-transcription-sweep.service, old bridge paths | LOW |

---

## NEXT ACTIONS

### Immediate (Phase 2)
1. Design complaint compiler architecture (chat input → incident record → promise generation)
2. Design promise ledger schema (commitments, SLAs, breach tracking)
3. Draft trust continuity system spec (cross-session state, accountability tracking)

### Medium (Phase 3)
1. Define repair lane workflow (broken promise detection → recovery actions)
2. Document strategic alternatives for critical decisions (model selection, vendor fallback, etc.)
3. Integrate MetaBuilder ring governance into agent supervisor system

### Long-term
1. Complete full MetaBuilder v3.6 architecture migration
2. Implement all 7 governance phases from thread intent
3. Establish fidelity scorecards for meaning preservation

---

**Conclusion:** The foundation controls (isolation, compaction, control-state, LITELLM lock) are solidly implemented. The missing pieces are Phase 2/3 MetaBuilder features (complaint compiler, promise ledger, trust continuity, repair lane) which require separate design and implementation work.
