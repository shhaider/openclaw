# OpenClaw System Cards - Audit Documentation

**Generated:** 2026-03-14T23:08:00Z  
**Status:** Complete (6/6 files)

---

## FILE INVENTORY

| # | File | Purpose | Status |
|---|------|---------|--------|
| 1 | [SYSTEM_CARD.md](SYSTEM_CARD.md) | Current reality snapshot (Gateway, session mgmt, cron, control-state, LITELLM lock) | ✅ Complete |
| 2 | [RUNTIME_MAP.md](RUNTIME_MAP.md) | All runtime surfaces, entry points, and paths | ✅ Complete |
| 3 | [STATE_OWNERSHIP_MAP.md](STATE_OWNERSHIP_MAP.md) | Component state ownership and write permissions | ✅ Complete |
| 4 | [REVIEWER_AND_GUARD_MAP.md](REVIEWER_AND_GUARD_MAP.md) | Existing reviewers/guards and missing governance | ✅ Complete |
| 5 | [DRIFT_FROM_THREAD.md](DRIFT_FROM_THREAD.md) | Gap analysis vs MetaBuilder v3.6 thread intent | ✅ Complete |
| 6 | [GAPS_VS_TARGET_ARCHITECTURE.md](GAPS_VS_TARGET_ARCHITECTURE.md) | Detailed phase-by-phase gap assessment | ✅ Complete |

---

## KEY FINDINGS SUMMARY

### ✅ Implemented (Phase 0 - 100% Complete)
- Control-plane isolation (all cron jobs isolated from agent:main:main)
- Control-state layer (`/home/claw/.openclaw/workspace/runtime/control_state.json`)
- LITELLM config lock (env source, locked via lock file)
- Session compaction guards (reserveTokensFloor=40k, softThresholdTokens=12k)
- Telegram network override (autoSelectFamily=false, dnsResultOrder=ipv4first)

### ❌ Not Started (Phase 2 - 0% Complete)
- Complaint compiler (chat → incident conversion)
- Promise ledger (commitment lifecycle tracking)
- Trust continuity system (cross-session accountability)

### ⚠️ Partial (Phase 3 - 20% Complete)
- Model fallback (works but not documented as formal lane)
- Ring governance (no integration)
- Fidelity scorecards (no tracking)
- Repair lane (no automated workflow)
- Strategic alternatives (no pre-documented paths)

### 📅 Legacy Cleanup (0% Complete)
- Clinical transcription sweep service (MODULE_NOT_FOUND loop)
- Bridge legacy paths (not breaking but confusing)

---

## REFERENCES

- Main config: `/home/claw/.openclaw/openclaw.json`
- Control state: `/home/claw/.openclaw/workspace/runtime/control_state.json`
- LITELLM lock: `/home/claw/.openclaw/locks/litellm-apiKey.lock`
- MetaBuilder thread: Referenced in relevant memories (decision 2026-03-13)

---

## NEXT ACTIONS

1. **Phase 2 Design** (Priority: HIGH) - Draft complaint compiler + promise ledger schemas
2. **Phase 2 Implementation** (Priority: HIGH) - Build MVP for commitment tracking
3. **Legacy Cleanup** (Priority: LOW) - Disable clinical-transcription-sweep.service
4. **Governance Integration** (Priority: MEDIUM) - Document model fallback as strategic lane

---

**Note:** All claims in these files are source-grounded from inspected files or marked as [~model] where not verified.
