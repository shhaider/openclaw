# Gaps vs Target Architecture: Scribblios

**Date**: 2026-03-14  
**Source**: RAW THREAD FULL + RAW THREAD 2 CRITIQUE  
**Target**: MetaOS v2 architecture with domain-specific supervisors

---

## Missing Features (Critical)

### 1. No complaint-to-incident system
- **Status**: Not implemented
- **Impact**: Cannot process user feedback systematically
- **Required for**: RAW THREAD 2's core architecture

### 2. No meta-repair supervisor
- **Status**: Not implemented
- **Impact**: Cannot self-improve content pipeline
- **Required for**: Self-improving content engine

### 3. No complaint-to-contract compiler
- **Status**: Not implemented
- **Impact**: Cannot translate feedback to violated promises
- **Required for**: RAW THREAD 2's expansion layer

### 4. No complexity governor
- **Status**: Not implemented
- **Impact**: Pipeline bloat risk (35+ steps without budget)
- **Required for**: Preventing "patch spaghetti"

### 5. No safe-mode architecture
- **Status**: Not implemented
- **Impact**: Cannot handle sick pipeline gracefully
- **Required for**: 7-state model from RAW THREAD 2

### 6. No meta-problem expansion loop
- **Status**: Not implemented
- **Impact**: Cannot solve families of content problems
- **Required for**: RAW THREAD 2's meta-layer

### 7. No three-ring identity model (if not in VoiceVault)
- **Status**: Needs verification
- **Impact**: Voice drift risk
- **Required for**: Digital-twin protection

### 8. No multi-objective optimization guardrail
- **Status**: Not implemented
- **Impact**: Performance optimization can erode identity
- **Required for**: Voice/worldview preservation

---

## Missing Features (Medium Priority)

### 9. No promise ledger
- **Status**: Not implemented
- **Impact**: Cannot track content delivery commitments
- **Required for**: Promise tracking from RAW THREAD 2

### 10. No content-specific lesson store
- **Status**: Not implemented
- **Impact**: Cannot learn from content feedback properly
- **Required for**: Content pattern learning

### 11. No decision-rights-and-constraints system
- **Status**: Not implemented
- **Impact**: Cannot enforce content policies
- **Required for**: RAW THREAD 2's constraint management

### 12. No trust/UX communication layer
- **Status**: Not implemented
- **Impact**: Cannot communicate content issues to users
- **Required for**: Trust continuity during failure

### 13. No lesson store with decay
- **Status**: Not implemented
- **Impact**: Generic lessons, not content-specific
- **Required for**: RAW THREAD 2's learning system

### 14. No strategic alternatives engine
- **Status**: Not implemented
- **Impact**: Cannot question content pipeline architecture
- **Required for**: RAW THREAD 2's architectural questioning

---

## Missing Features (Nice-to-Have)

### 15. No blue/green deployment for content
- **Status**: Not implemented
- **Impact**: No candidate environment for content testing
- **Required for**: Safe content deployment

### 16. No full test ladder for content
- **Status**: Partially implemented (unit tests exist)
- **Impact**: Cannot guarantee content quality
- **Required for**: RAW THREAD 2's test ladder

### 17. No orthogonal scan passes
- **Status**: Not implemented
- **Impact**: Missing right-angle thinking for content
- **Required for**: RAW THREAD 2's meta-problem expansion

### 18. No simplification/deletion passes
- **Status**: Not implemented
- **Impact**: Pipeline can accumulate complexity
- **Required for**: RAW THREAD 2's compression phase

---

## Partially Implemented Features

### 1. Artifact-first memory
- **What exists**: Per-step manifests, artifact persistence
- **What's missing**: Promise ledger integration, decay mechanisms
- **Gap**: Needs promise tracking integration

### 2. LLM tier routing
- **What exists**: Tier1/tier2/tier3 routing with fallback
- **What's missing**: Complaint grounding integration
- **Gap**: Needs feedback loop integration

### 3. VoiceVault
- **What exists**: Voice/worldview preservation component
- **What's missing**: Three-ring identity model (needs verification)
- **Gap**: May need three-ring model implementation

### 4. Testing infrastructure
- **What exists**: Unit tests (`tests/`, `jest.config.cjs`)
- **What's missing**: Full 7-level test ladder
- **Gap**: Needs test ladder implementation

### 5. GUI v2
- **What exists**: Web interface on port 3100
- **What's missing**: Complaint grounding integration
- **Gap**: Needs feedback collection integration

---

## Already Implemented (No Work Needed)

### 1. Content pipeline
- 35-step manifest system
- Resumable execution
- Per-step artifacts
- Cold-reader feedback loops

### 2. LLM proxy
- OAuth-aware routing
- Tier-based provider selection
- Fallback mechanisms
- Health endpoints

### 3. Newsroom workflow
- Stateful workflow
- Stages and approvals
- Artifact persistence
- Trend Engine
- Credibility Engine
- Wikimedia KG

### 4. Artifact persistence
- All outputs persisted
- Per-step manifests
- Resume capability

### 5. Testing framework
- Jest configuration
- Test suite structure
- Integration tests

---

## Prioritized Gap List

### Blockers (Must Fix Before Implementation)

1. **Complaint-to-incident system** - Critical for RAW THREAD 2 architecture
2. **Meta-repair supervisor** - Critical for self-improvement
3. **Complexity governor** - Critical for preventing pipeline bloat
4. **Safe-mode architecture** - Critical for graceful failure handling
5. **Three-ring identity model** (if not in VoiceVault) - Critical for digital-twin protection

### High Priority

6. **Complaint-to-contract compiler** - RAW THREAD 2 expansion
7. **Promise ledger** - Promise tracking
8. **Content-specific lesson store** - Content learning
9. **Multi-objective optimization guardrail** - Voice preservation
10. **Meta-problem expansion loop** - RAW THREAD 2 meta-layer

### Medium Priority

11. **Decision-rights-and-constraints** - Policy enforcement
12. **Trust/UX communication layer** - User communication
13. **Lesson store with decay** - Proper memory management
14. **Strategic alternatives engine** - Architectural questioning

### Low Priority

15. **Blue/green deployment** - Safe content deployment
16. **Full test ladder** - Quality assurance
17. **Orthogonal scan passes** - Right-angle thinking
18. **Simplification/deletion passes** - Pipeline hygiene

---

## Implementation Notes

### Three-Ring Identity Model

**If VoiceVault already implements this**:
- No work needed
- Document existing implementation

**If VoiceVault does not implement this**:
- Implement Ring 1: Core identity (hard to change)
- Implement Ring 2: Adaptive style (can improve)
- Implement Ring 3: Experimental performance (A/B test)

**Verification needed**: Check VoiceVault implementation

### Multi-Objective Optimization

**Current state**: VoiceVault provides some guardrails

**Required**: Explicit guardrails that:
- Balance performance vs fidelity
- Prevent optimization from eroding identity
- Track tradeoff decisions
- Allow operator override

### Pipeline Complexity

**Current state**: 35-step pipeline

**Required**: Complexity governor that:
- Tracks steps, flags, state surfaces
- Sets budget thresholds
- Triggers mandatory consolidation
- Prevents indefinite growth

---

## Summary

**Critical gaps**: 8 features missing (block implementation)

**Medium priority gaps**: 6 features missing (high impact)

**Nice-to-have gaps**: 4 features missing (lower priority)

**Partially implemented**: 5 features need completion

**Already implemented**: 5 features complete (no work needed)

**Total gaps**: 18 features identified

**Implementation effort**: 4-6 weeks for critical gaps, 8-12 weeks for full implementation

---

*Status: repo-audited (2026-03-14). Findings will inform Phase 1 spec hardening.*
