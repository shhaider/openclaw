# Gaps vs Target Architecture: OpenClaw

**Date**: 2026-03-14  
**Source**: RAW THREAD FULL + RAW THREAD 2 CRITIQUE  
**Target**: MetaOS v2 architecture with domain-specific supervisors

---

## Missing Features (Critical)

### 1. No complaint-to-incident system
- **Status**: Not implemented
- **Impact**: Cannot process user complaints systematically
- **Required for**: RAW THREAD 2's core architecture

### 2. No meta-repair supervisor
- **Status**: Not implemented
- **Impact**: Cannot self-improve OpenClaw runtime
- **Required for**: Self-improving assistant

### 3. No complaint-to-contract compiler
- **Status**: Not implemented
- **Impact**: Cannot translate complaints to violated promises
- **Required for**: RAW THREAD 2's expansion layer

### 4. No complexity governor
- **Status**: Not implemented
- **Impact**: Cannot prevent patch spaghetti
- **Required for**: Preventing architectural debt

### 5. No safe-mode architecture
- **Status**: Not implemented
- **Impact**: Cannot handle sick states gracefully
- **Required for**: 7-state model from RAW THREAD 2

### 6. No meta-problem expansion loop
- **Status**: Not implemented
- **Impact**: Cannot solve families of problems
- **Required for**: RAW THREAD 2's meta-layer

### 7. No promise ledger
- **Status**: Not implemented
- **Impact**: Cannot track commitments to users
- **Required for**: Promise tracking from RAW THREAD 2

### 8. No decision-rights-and-constraints system
- **Status**: Not implemented
- **Impact**: Cannot enforce policy boundaries
- **Required for**: RAW THREAD 2's constraint management

---

## Missing Features (Medium Priority)

### 9. No trust/UX communication layer
- **Status**: Not implemented
- **Impact**: Cannot communicate issues to users calmly
- **Required for**: Trust continuity during failure

### 10. No lesson store with decay
- **Status**: Not implemented
- **Impact**: Cannot learn from incidents properly
- **Required for**: RAW THREAD 2's learning system

### 11. No strategic alternatives engine
- **Status**: Not implemented
- **Impact**: Cannot question architecture decisions
- **Required for**: RAW THREAD 2's architectural questioning

### 12. No timeout state ledger
- **Status**: Not implemented
- **Impact**: Timeout state lost across session gaps
- **Required for**: Delegation state tracking

### 13. No orthogonal scan passes
- **Status**: Not implemented
- **Impact**: Missing right-angle thinking
- **Required for**: RAW THREAD 2's meta-problem expansion

### 14. No simplification/deletion passes
- **Status**: Not implemented
- **Impact**: Cannot consolidate complexity
- **Required for**: RAW THREAD 2's compression phase

---

## Missing Features (Nice-to-Have)

### 15. No blue/green deployment
- **Status**: Not implemented
- **Impact**: No candidate environment for validation
- **Required for**: Safe deployments

### 16. No full test ladder
- **Status**: Partially implemented (some debugging tools exist)
- **Impact**: Cannot guarantee fixes work properly
- **Required for**: RAW THREAD 2's test ladder

### 17. No founder-judge integration
- **Status**: Not implemented
- **Impact**: No sanity checks for patch spaghetti
- **Required for**: RAW THREAD 2's meta-review

### 18. No repair-debt auditor
- **Status**: Not implemented
- **Impact**: Cannot track architectural debt
- **Required for**: RAW THREAD 2's debt tracking

---

## Partially Implemented Features

### 1. Session management
- **What exists**: Sophisticated system with scope modes, maintenance, reset policies
- **What's missing**: Complaint-to-incident integration, timeout state ledger
- **Gap**: Needs promise tracking integration

### 2. Memory system
- **What exists**: Daily logs, MEMORY.md, vector search, hybrid search, MMR, temporal decay
- **What's missing**: Promise ledger integration, decay mechanisms
- **Gap**: Needs promise tracking integration

### 3. Gateway health monitoring
- **What exists**: Health endpoints, runtime monitoring, debugging tools
- **What's missing**: Proactive incident triggering, silent incident system
- **Gap**: Needs incident integration

### 4. Plugin/skill system
- **What exists**: 29+ extensions, 55+ skills
- **What's missing**: Complexity tracking for extensions/skills
- **Gap**: Needs complexity governor integration

### 5. Debugging tools
- **What exists**: Sessions cleanup, status, context, stop, compact commands
- **What's missing**: Integration with complaint-to-incident system
- **Gap**: Needs complaint grounding

---

## Already Implemented (No Work Needed)

### 1. Session persistence
- `sessions.json` store
- JSONL transcripts
- Session key routing

### 2. Memory system
- Daily logs (`memory/YYYY-MM-DD.md`)
- `MEMORY.md` curated memory
- Vector search
- Hybrid search (BM25 + vectors)
- MMR re-ranking
- Temporal decay

### 3. Gateway architecture
- WebSocket protocol
- Pairing + local trust
- Invariants enforcement

### 4. Session maintenance
- Prune after TTL
- Max entries cap
- Disk budget support
- Rotate transcript files

### 5. Reset policies
- Daily reset
- Idle reset
- Manual reset triggers
- Per-channel overrides

### 6. Health endpoints
- `health` over WS
- `openclaw status`
- `openclaw gateway call health`

### 7. Debugging tools
- `/status` in chat
- `/context list`
- `/context detail`
- `/stop` abort
- `/compact` context summary

### 8. Plugin system
- In-process plugins
- Registry-only installs
- Skill bundles

---

## Prioritized Gap List

### Blockers (Must Fix Before Implementation)

1. **Complaint-to-incident system** - Critical for RAW THREAD 2 architecture
2. **Meta-repair supervisor** - Critical for self-improvement
3. **Promise ledger** - Critical for commitment tracking
4. **Complexity governor** - Critical for preventing patch spaghetti
5. **Safe-mode architecture** - Critical for graceful failure
6. **Complaint-to-contract compiler** - Critical for complaint grounding

### High Priority

7. **Meta-problem expansion loop** - RAW THREAD 2 meta-layer
8. **Decision-rights-and-constraints** - Policy enforcement
9. **Trust/UX communication layer** - User communication
10. **Timeout state ledger** - Delegation state tracking
11. **Lesson store with decay** - Proper memory management
12. **Strategic alternatives engine** - Architectural questioning

### Medium Priority

13. **Orthogonal scan passes** - Right-angle thinking
14. **Simplification/deletion passes** - Pipeline hygiene
15. **Blue/green deployment** - Safe deployments
16. **Full test ladder** - Quality assurance
17. **Founder-judge integration** - Sanity checks
18. **Repair-debt auditor** - Debt tracking

---

## Implementation Notes

### Complaint-to-Contract Compiler

**Current state**: No complaint processing exists

**Required**:
- Referent resolution over recent context
- Candidate list generation (3-4 options)
- Confirmation quiz (short, user-friendly)
- Broken contract classification (runtime/state/trust/capability/scope/architecture)
- Scope routing (user/tenant/cohort/global)

**Integration**:
- Must work with session transcript format
- Must respect session key routing
- Must integrate with session maintenance

### Promise Ledger

**Current state**: No promise tracking exists

**Required**:
- Track promises made to users
- Include: who, what, scope, status, update owed
- Prevent false closure until promises fulfilled
- Integrate with memory system
- Respect session compaction

### Complexity Governor

**Current state**: No complexity tracking exists

**Required**:
- Budget for state surfaces (max 5)
- Budget for services (max 3)
- Budget for flags (max 10)
- Budget for background loops (max 5)
- Budget for hot patches (max 2) - **CRITICAL**
- Budget for reviewer roles (max 4)
- Budget for deployment steps (max 6)

**Integration**:
- Must track plugin/skill complexity
- Must work with session maintenance
- Must trigger consolidation when exceeded

### Safe-Mode Architecture

**Current state**: Only implicit safe-mode (session maintenance)

**Required**:
- 7-state model:
  1. Normal
  2. Investigating
  3. Mitigated
  4. Degraded-safe
  5. Quarantined
  6. Candidate fix under validation
  7. Resolved / observing

**Integration**:
- Must respect session reset policies
- Must work with health endpoints
- Must have user communication templates per state

### Meta-Problem Expansion Loop

**Current state**: No bounded loop exists

**Required**:
- 7-pass bounded loop:
  1. Solve stated problem
  2. Generalize solution
  3. Extend to adjacent problems
  4. Orthogonal scan (security, UX, founder, adversary)
  5. Simplification and deletion
  6. Strategic alternatives scan
  7. Stop decision

**Integration**:
- Must work with debugging tools
- Must account for plugin/skill ecosystem
- Must respect session growth limits

---

## Summary

**Critical gaps**: 8 features missing (block implementation)

**Medium priority gaps**: 6 features missing (high impact)

**Nice-to-have gaps**: 4 features missing (lower priority)

**Partially implemented**: 5 features need completion

**Already implemented**: 8 features complete (no work needed)

**Total gaps**: 18 features identified

**Implementation effort**: 4-6 weeks for critical gaps, 8-12 weeks for full implementation

---

*Status: repo-audited (2026-03-14). Findings will inform Phase 1 spec hardening.*
