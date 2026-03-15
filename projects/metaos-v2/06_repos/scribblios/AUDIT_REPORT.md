# Repo Audit: Scribblios

**Date**: 2026-03-14  
**Auditor**: MetaOS v2 Build  
**Path**: `/home/claw/clawcodex`  
**Version**: Current (2026-03-14)

---

## Current State Summary

**Scribblios** (formerly ClawCodex) is an **artifact-first long-form writing system**: a multi-step pipeline that turns a topic + constraints into a packaged draft via research, planning gates, editing passes, and cold-reader feedback loops.

**Key components**:
- Scribblios Content Engine (`content_v2`) - 35-step pipeline with manifests
- Scribblios GUI v2 (`skills/newsroom/gui`) - web interface on port 3100
- OAuth-aware LLM proxy (tier routing) - OpenAI-compatible proxy on port 4020
- Newsroom Engine (legacy + shared primitives) - stateful newsroom workflow
- Operator Console (phased UI) - API server + web frontend

**Architecture**: Node.js-based, artifact-first design with per-step manifests and resumable execution.

---

## Key Components

### 1. Content Engine (`skills/newsroom/content_v2`)

**Step pipeline**:
- 35 steps defined in `skills/newsroom/content_v2/manifest.js`
- Runs output root: `skills/newsroom/runs_v2`
- CLI docs: `skills/newsroom/content_v2/CLI_GUIDE.md`
- Config: `skills/newsroom/content_v2/config.yaml`

**LLM Proxy**:
- OpenAI-compatible `/v1/chat/completions` endpoint
- Tier routing: `tier1/tier2/tier3` across providers with fallback
- Health endpoint: `http://127.0.0.1:4020/health`
- Implementation: `skills/newsroom/content_v2/llm_proxy.js`

### 2. GUI v2 (`skills/newsroom/gui`)

**Features**:
- Create projects
- Run/resume pipelines
- Edit outputs
- Server: `skills/newsroom/gui/server.js` (port 3100)
- Docs: `skills/newsroom/gui/README.md`

**Input surface audit**:
- `FORM_FIELD_AUDIT.md` documents which fields influence output

### 3. Newsroom Engine

**Legacy + shared primitives**:
- Stateful, auditable newsroom workflow
- Stages, approvals, artifact persistence
- Entry point: `skills/newsroom/SKILL.md`
- Includes: Trend Engine, VoiceVault, Credibility Engine, Wikimedia KG

### 4. Operator Console

**Split into**:
- API server: `skills/newsroom/ui-server/`
- Web frontend: `skills/newsroom/ui/`
- Phased hardening plan exists

---

## Existing Systems

### ✅ Content Pipeline (Complete)

- 35-step manifest system
- Resumable execution
- Per-step artifacts
- Input field audit (`FORM_FIELD_AUDIT.md`)
- GUI v2 for project management

### ✅ LLM Tier Routing (Complete)

- OAuth-aware LLM proxy
- Tier routing (tier1/tier2/tier3)
- Provider fallback
- Health endpoints
- Deployment docs

### ✅ Artifact-First Design (Complete)

- All pipeline outputs persisted as artifacts
- Per-step manifests
- Resumable execution
- Cold-reader feedback loops

### ✅ Newsroom Workflow (Complete)

- Stateful workflow
- Stages and approvals
- Artifact persistence
- Trend Engine integration
- VoiceVault integration
- Credibility Engine integration
- Wikimedia KG integration

---

## Thread-Assumed vs Reality

### ✅ Assumptions Confirmed

**Content pipeline complexity**:
- **Thread claim**: "Content pipeline complex with many steps"
- **Reality**: 35-step manifest system confirmed
- **Verdict**: ✅ Correct

**Multi-agent pipeline**:
- **Thread claim**: "Writers/editors/reviewers roles"
- **Reality**: Pipeline has research, planning, editing, cold-reader passes
- **Verdict**: ✅ Correct

**Voice/worldview handling**:
- **Thread claim**: "VoiceVault integration"
- **Reality**: VoiceVault is a core component
- **Verdict**: ✅ Correct

### ⚠️ Assumptions Needing Clarification

**Three-ring identity model**:
- **Thread claim**: "No three-ring identity model"
- **Reality**: Need to verify if VoiceVault implements this
- **Verdict**: ⚠️ Needs investigation - VoiceVault may already implement ring-based identity

**Digital-twin safeguards**:
- **Thread claim**: "No digital-twin safeguards"
- **Reality**: Credibility Engine may provide some safeguards
- **Verdict**: ⚠️ Needs investigation - what safeguards exist?

**Drift detection**:
- **Thread claim**: "Pipeline drift undetected"
- **Reality**: Per-step manifests may enable drift detection
- **Verdict**: ⚠️ Needs investigation - does the system compare step outputs over time?

### ❌ Assumptions That Were Wrong

**Memory system**:
- **Thread claim**: "No sophisticated memory system"
- **Reality**: Artifact-first design with per-step manifests provides strong memory
- **Verdict**: ❌ Incorrect - memory is better than assumed

**Testing**:
- **Thread claim**: "Limited testing"
- **Reality**: Test suite exists (`tests/`, `jest.config.cjs`)
- **Verdict**: ❌ Incorrect - testing infrastructure present

---

## Major Gaps Identified

### 🔴 Critical Gaps (Block Implementation)

1. **No complaint-to-incident system**
   - Missing: Complaint grounding (referent resolution, confirmation quiz)
   - Missing: Broken contract classification
   - Missing: Promise ledger for tracking content delivery commitments
   - **Impact**: Cannot implement RAW THREAD 2's core architecture for Scribblios

2. **No meta-repair supervisor**
   - Missing: Triage supervisor for content quality issues
   - Missing: Spec writer for pipeline fixes
   - Missing: Reviewer for Codex content changes
   - **Impact**: Cannot implement self-improvement loop

3. **No complaint-to-contract compiler**
   - Missing: Referent resolution over past content feedback
   - Missing: Candidate list generation
   - Missing: Confirmation quiz
   - **Impact**: Cannot implement RAW THREAD 2's expansion for content feedback

4. **No complexity governor**
   - Missing: Budget tracking for pipeline steps, flags, state
   - Missing: Green/yellow/red zone thresholds
   - **Impact**: Cannot prevent pipeline bloat

5. **No safe-mode architecture**
   - Missing: 7-state model for sick content pipeline
   - Missing: State transition hooks
   - Missing: User communication templates per state
   - **Impact**: Cannot design for being sick gracefully

6. **No meta-problem expansion loop**
   - Missing: 7-pass bounded loop for content problems
   - Missing: Stop decision logic
   - **Impact**: Cannot implement RAW THREAD 2's meta-layer for content

### 🟡 Medium Priority Gaps

7. **No three-ring identity model** (if not already in VoiceVault)
   - Missing: Core identity (hard to change)
   - Missing: Adaptive style (can improve)
   - Missing: Experimental performance (A/B test)
   - **Impact**: Voice drift risk

8. **No multi-objective optimization guardrail**
   - Missing: Performance vs fidelity tradeoff enforcement
   - Missing: Brand voice preservation
   - **Impact**: Optimization can erode identity

9. **No content-specific lesson store**
   - Missing: Confidence levels for content patterns
   - Missing: Expiry mechanisms
   - **Impact**: Can't learn from content feedback properly

### 🟢 Nice-to-Have Gaps

10. **No blue/green deployment for content**
    - Current: Single pipeline
    - Gap: No candidate environment for content testing
    - **Impact**: Can implement later

11. **No full test ladder for content**
    - Current: Unit tests exist
    - Gap: No formal levels 1-7 test ladder (exact repro → acceptance)
    - **Impact**: Can implement later

---

## Cross-Repo Dependencies

### Scribblios → MetaOS Core

Scribblios supervisor is the **second priority** after OpenClaw:
- Shares same MetaOS core (incident ledger, promise ledger, lesson store)
- Needs OpenClaw's complaint grounding for user feedback on content
- Needs OpenClaw's promise tracking for content delivery commitments
- Needs OpenClaw's complexity governor to prevent pipeline bloat

### OpenClaw Dependencies

OpenClaw supervisor needs:
- Scribblios's voice/worldview patterns (for trust/UX communication)
- Scribblios's multi-agent pipeline patterns (for lesson extraction)
- Scribblios's artifact-first design (for memory structure)

### Software Engine Dependencies

Software engine supervisor needs:
- Scribblios's testing patterns (for test ladder design)
- Scribblios's artifact persistence (for release governance)
- Scribblios's GUI patterns (for UX communication)

---

## Recommendations

### For Scribblios Specifically

1. **Add complaint-to-contract compiler**
   - Implement referent resolution over past content feedback
   - Add confirmation quiz (3-4 options)
   - Add broken contract classification (voice drift, quality issue, delivery issue)

2. **Add promise ledger**
   - Track all content delivery commitments to users
   - Include: who, what (content topic), scope, status, update owed
   - Prevent false closure until promises fulfilled

3. **Add three-ring identity model** (if not in VoiceVault)
   - Ring 1: Core identity (hard to change) - beliefs, worldview, non-negotiables
   - Ring 2: Adaptive style - can improve more freely
   - Ring 3: Experimental performance - A/B tested most aggressively

4. **Add complexity governor**
   - Track pipeline steps, flags, state surfaces
   - Set budget thresholds
   - Add mandatory consolidation when exceeded

5. **Add safe-mode architecture**
   - Add 7-state model for sick content pipeline
   - Add state transition hooks
   - Add user communication templates

### For MetaOS v2 Overall

1. **Start with OpenClaw supervisor** (first priority)
   - Most immediate need
   - Complaint grounding is foundational
   - Reusable by Scribblios

2. **Implement Scribblios supervisor in parallel**
   - Voice/worldview protection is critical
   - Three-ring identity model must be implemented
   - Multi-objective optimization guardrails needed

3. **Build shared MetaOS core**
   - Incident ledger (can start as SQLite)
   - Promise ledger (critical for content delivery)
   - Lesson store with decay (content patterns decay differently than bug patterns)
   - Complexity governor (pipeline steps are major complexity surface)

---

## Summary

**Current state**: Scribblios has sophisticated content pipeline, LLM tier routing, artifact-first design, and newsroom workflow - but lacks the self-improving infrastructure described in RAW THREADS.

**Major gaps**: No complaint-to-incident system, no meta-repair supervisor, no complaint-to-contract compiler, no complexity governor, no safe-mode architecture, no meta-problem expansion loop.

**Unique needs**: Three-ring identity model (if not already in VoiceVault), multi-objective optimization guardrails, content-specific lesson store.

**Next phase**: Implement Scribblios supervisor (voice/worldview protection) in parallel with OpenClaw supervisor.

**Timeline**: 2-3 weeks for Scribblios supervisor, 4-6 weeks for full MetaOS core integration.

---

*Status: repo-audited (2026-03-14). Findings will inform Phase 1 spec hardening.*
