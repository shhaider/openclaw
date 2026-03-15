# Scribblios Supervisor Specification

**Status**: draft (pending implementation)  
**Source**: RAW THREAD FULL + RAW THREAD 2 CRITIQUE + Scribblios Audit  
**Date**: 2026-03-14  
**Purpose**: Self-improving content engine with voice/worldview protection

---

## Overview

The Scribblios Supervisor is a **domain-aware repair/problem loop** that sits above the Scribblios content pipeline and handles:
- Complaint grounding for content feedback
- Voice/worldview drift detection
- Multi-objective optimization guardrails
- Promise tracking for content delivery
- Safe-mode transitions for content pipeline
- Meta-repair supervision (Triage → Spec → Review)
- Escalation to human when needed

**Key insight**: Scribblios has sophisticated content pipeline (35-step manifest, LLM routing, artifact-first design), but lacks voice/worldview protection and self-improving infrastructure.

---

## Architecture

### Layered Model

```
User Feedback / Content Complaint
    ↓
Scribblios Supervisor (Layer 3)
    ↓
MetaOS Core (Layer 4)
    ↓
Scribblios Content Pipeline (Layer 1)
```

**Components**:
1. **Complaint-to-Contract Compiler** - Translate feedback to violated promises
2. **Incident Ledger** - Track all content incidents
3. **Promise Ledger** - Track content delivery commitments
4. **Meta-Repair Supervisor** - Triage → Spec → Review loop
5. **Safe-Mode Manager** - 7-state model for sick pipeline
6. **Complexity Governor** - Budget for pipeline steps/flags
7. **Meta-Problem Expansion Loop** - 7-pass bounded loop
8. **Three-Ring Identity Model** - Voice/worldview protection (unique need)
9. **Multi-Objective Optimization Guardrail** - Performance vs fidelity (unique need)

---

## Components

### 1. Complaint-to-Contract Compiler

**Purpose**: Translate content feedback into violated promises/contracts

**Input**: User feedback on content (natural language)

**Output**: Broken contract with scope

**Process**:

1. **Referent Resolution**
   - Search recent content outputs (last 7 days)
   - Generate 3-4 candidate content items
   - Ask confirmation quiz: "Did you mean A, B, or C?"
   - User selects or clarifies

2. **Candidate List Generation**
   - Build list of likely content items
   - Include: content IDs, run IDs, manifest step IDs
   - Rank by relevance (recency, topic similarity, user history)

3. **Confirmation Quiz**
   - Short quiz (3-4 options)
   - User-friendly language
   - Allow "none of these" option

4. **Contract Classification**
   - Classify into categories:
     - Voice (voice drift, tone mismatch, style inconsistency)
     - Worldview (belief mismatch, stance inconsistency, worldview drift)
     - Quality (factual error, poor structure, weak argument)
     - Performance (low engagement, poor conversion, wrong audience)
     - Fidelity (doesn't sound like user, brand dilution)
     - Delivery (late delivery, wrong format, incomplete content)

5. **Scope Routing**
   - Determine scope: user / tenant / cohort / global
   - Route to appropriate repair lane
   - Decide: local fix (user-specific) vs global fix (pipeline change)

**Integration**:
- Must work with existing content artifact format (`skills/newsroom/runs_v2/`)
- Must respect existing manifest structure (`skills/newsroom/content_v2/manifest.js`)
- Must integrate with existing VoiceVault

**Output format**:
```json
{
  "complaint_id": "COMP-2026-03-14-002",
  "referent_resolved": true,
  "referent": {
    "type": "content_output",
    "id": "run-456",
    "manifest_step": 12,
    "output_path": "skills/newsroom/runs_v2/2026-03-14/content-456.md"
  },
  "contract_classification": {
    "category": "voice",
    "subcategory": "voice_drift",
    "description": "Content tone is too formal, doesn't match user's casual voice"
  },
  "scope": {
    "level": "user",
    "user_id": "user-789",
    "channel": "scribblios_gui"
  },
  "severity": "medium",
  "requires_incident": true,
  "requires_promise_tracking": true,
  "requires_voice_audit": true
}
```

---

### 2. Three-Ring Identity Model (Unique Need)

**Purpose**: Protect voice/worldview from drift during optimization

**Structure**:

#### Ring 1: Core Identity (Hard to Change)
**Characteristics**:
- Core beliefs/worldview boundaries
- Non-negotiable preferences
- Voice identity anchors
- Tone boundaries
- Taboo topics or forbidden styles
- Strategic brand promises

**Change Policy**:
- Requires explicit user approval
- Requires founder-judge review
- Requires A/B testing with metrics
- Cannot be changed by automated optimization

**Examples**:
- "I don't use clickbait headlines"
- "I maintain a professional but approachable tone"
- "I don't discuss politics"
- "My core belief: quality over quantity"

#### Ring 2: Adaptive Style (Can Improve)
**Characteristics**:
- Intros
- Cadence
- Preferred transitions
- Structure
- Punchiness
- CTA style
- Length preferences
- Format tendencies

**Change Policy**:
- Can be improved through automated optimization
- Requires monitoring for drift
- Can be rolled back if quality degrades
- No explicit approval needed for improvements

**Examples**:
- "My intros should be 2-3 sentences"
- "I prefer short paragraphs (2-4 sentences)"
- "My CTAs should be subtle, not pushy"

#### Ring 3: Experimental Performance (A/B Test Aggressively)
**Characteristics**:
- Headlines
- Hooks
- Sequencing
- Structure variants
- Packaging
- Platform adaptation
- A/B tested conversion tweaks

**Change Policy**:
- Can be A/B tested aggressively
- Can be changed based on performance metrics
- No approval needed
- Roll back if performance drops

**Examples**:
- "Test different headline styles"
- "Try different content lengths"
- "Experiment with different CTAs"

**Implementation**:
```json
{
  "three_ring_model": {
    "ring1_core_identity": {
      "beliefs": ["quality_over_quantity", "professional_but_approachable"],
      "taboos": ["clickbait", "politics", "controversial_topics"],
      "tone_boundaries": ["no_formal", "no_casual", "stay_middle_ground"],
      "voice_anchors": ["casual_professional", "thoughtful", "evidence_based"],
      "change_policy": "explicit_approval_required"
    },
    "ring2_adaptive_style": {
      "intros": "2-3_sentences",
      "paragraphs": "2-4_sentences",
      "transitions": "smooth",
      "structure": "logical_flow",
      "punchiness": "moderate",
      "cta_style": "subtle",
      "length": "medium",
      "change_policy": "automated_optimization_allowed"
    },
    "ring3_experimental": {
      "headlines": "a_b_test",
      "hooks": "a_b_test",
      "sequencing": "a_b_test",
      "packaging": "a_b_test",
      "platform_adaptation": "a_b_test",
      "change_policy": "aggressive_a_b_testing"
    }
  }
}
```

**Integration**:
- Must integrate with VoiceVault (if VoiceVault doesn't have this)
- Must enforce during content generation
- Must prevent Ring 1 drift during optimization
- Must allow Ring 3 experimentation

---

### 3. Multi-Objective Optimization Guardrail (Unique Need)

**Purpose**: Balance performance vs fidelity (prevent optimization from eroding identity)

**Objectives**:
1. **Performance** - Engagement, conversion, reach, virality
2. **Voice Fidelity** - Matches user's voice
3. **Worldview Fidelity** - Matches user's beliefs
4. **User Preference Fidelity** - Matches user's preferences
5. **Factual Integrity** - Factually accurate
6. **Audience Trust** - Maintains trust
7. **Platform Suitability** - Appropriate for platform

**Tradeoff Rules**:
- **Ring 1**: Performance cannot override fidelity (identity is non-negotiable)
- **Ring 2**: Performance can trade off with fidelity (balanced optimization)
- **Ring 3**: Performance dominates (experimentation focus)

**Guardrail Logic**:
```
if (change affects Ring 1) {
  if (fidelity_decreases) {
    reject_change("Ring 1 identity cannot be compromised");
  }
  if (performance_increases && fidelity_increases) {
    approve_change("Both improved");
  }
} else if (change affects Ring 2) {
  if (fidelity_decreases > threshold) {
    require_approval("Fidelity decreased too much");
  } else if (performance_increases) {
    approve_change("Performance improved with acceptable fidelity");
  }
} else if (change affects Ring 3) {
  if (performance_increases) {
    approve_change("Performance improved");
  } else {
    reject_change("Performance did not improve");
  }
}
```

**Metrics**:
- Voice fidelity score (0-1)
- Worldview fidelity score (0-1)
- Performance score (0-1)
- Combined score = weighted average

**Integration**:
- Must enforce during content generation
- Must prevent Ring 1 drift
- Must allow Ring 3 experimentation
- Must track tradeoff decisions

---

### 4. Content-Specific Lesson Store (Unique Need)

**Purpose**: Learn from content feedback (content patterns decay differently than bugs)

**Storage**: SQLite database (`~/.scribblios/ledgers/content_lessons.db`)

**Schema**:
```sql
CREATE TABLE content_lessons (
    id TEXT PRIMARY KEY,
    lesson_type TEXT,  -- voice_pattern, worldview_pattern, quality_pattern, performance_pattern
    confidence REAL,  -- 0-1 confidence level
    recency_weight REAL,  -- 0-1 recency weight
    created_at TIMESTAMP,
    updated_at TIMESTAMP,
    expires_at TIMESTAMP,
    decay_rate REAL,  -- decay rate per day
    content_category TEXT,  -- blog, social, email, etc.
    topic TEXT,
    voice_pattern TEXT,  -- JSON pattern
    worldview_pattern TEXT,  -- JSON pattern
    performance_pattern TEXT,  -- JSON pattern
    effectiveness_score REAL,  -- 0-1 effectiveness
    conflict_with TEXT,  -- conflicting lesson ID
    conflict_resolved BOOLEAN,
    artifacts TEXT,  -- JSON array of artifact paths
    user_id TEXT,
    scope_level TEXT
);

CREATE INDEX idx_content_lessons_type ON content_lessons(lesson_type);
CREATE INDEX idx_content_lessons_confidence ON content_lessons(confidence);
CREATE INDEX idx_content_lessons_created_at ON content_lessons(created_at);
CREATE INDEX idx_content_lessons_expires_at ON content_lessons(expires_at);
```

**Decay Mechanism**:
- Content lessons decay based on `decay_rate` per day
- Recency weight decreases over time
- Confidence decreases if pattern not reinforced
- Lessons expire after `expires_at`

**Integration**:
- Must handle content patterns (different from bug patterns)
- Must integrate with three-ring identity model
- Must respect multi-objective optimization guardrails

---

### 5. Meta-Repair Supervisor

**Purpose**: Three-model-role loop for content pipeline (Triage → Spec → Review)

**Components**:

#### Triage Supervisor
**Role**: Heavy reasoning role, collect evidence, diagnose content issues

**Tasks**:
- Collect evidence from content feedback
- Inspect content artifacts
- Check VoiceVault
- Review recent content outputs
- Identify root cause (voice drift, quality issue, delivery issue)
- Propose fix candidates

**Output**: Diagnosis report with fix candidates

#### Spec Writer
**Role**: Write Codex-ready content fix specs

**Tasks**:
- Convert diagnosis to Codex spec
- Include: objective, deliverables, constraints, acceptance criteria
- Specify: content changes, voice adjustments, quality improvements
- Include: rollback steps

**Output**: Codex task contract

#### Reviewer
**Role**: Review Codex output, decide next action

**Tasks**:
- Review Codex output
- Check voice/worldview fidelity
- Run quality checks
- Decide: accept / patch_again / rollback / escalate
- Update incident status

**Output**: Review memo with decision

**Integration**:
- Must work with existing content pipeline
- Must respect three-ring identity model
- Must enforce multi-objective optimization guardrails
- Must include voice/worldview checks

---

## Implementation Plan

### Phase 1: Foundation (Week 1-2)

**Tasks**:
1. Create incident ledger (SQLite)
2. Create promise ledger (SQLite)
3. Implement complaint-to-contract compiler
4. Implement incident state machine

**Deliverables**:
- `src/ledgers/incident_db.mjs`
- `src/ledgers/promise_db.mjs`
- `src/grounding/complaint_compiler.mjs`
- `src/incidents/state_machine.mjs`

### Phase 2: Three-Ring Identity Model (Week 3-4)

**Tasks**:
1. Implement three-ring identity model
2. Integrate with VoiceVault (if not already present)
3. Create ring enforcement logic
4. Create ring change policies

**Deliverables**:
- `src/identity/three_ring_model.mjs`
- `src/identity/ring_enforcement.mjs`
- `src/identity/change_policies.mjs`
- `src/identity/integration.mjs`

### Phase 3: Multi-Objective Optimization (Week 5-6)

**Tasks**:
1. Implement multi-objective optimization guardrail
2. Create tradeoff rules
3. Implement metrics tracking
4. Create guardrail enforcement

**Deliverables**:
- `src/optimization/guardrail.mjs`
- `src/optimization/tradeoff_rules.mjs`
- `src/optimization/metrics.mjs`
- `src/optimization/enforcement.mjs`

### Phase 4: Content Lesson Store (Week 7-8)

**Tasks**:
1. Implement content lesson store
2. Create decay mechanisms
3. Implement conflict detection
4. Create lesson extraction

**Deliverables**:
- `src/lessons/content_lessons.mjs`
- `src/lessons/decay.mechanisms.mjs`
- `src/lessons/conflict_detection.mjs`
- `src/lessons/lesson_extraction.mjs`

### Phase 5: Meta-Repair (Week 9-10)

**Tasks**:
1. Implement Triage supervisor
2. Implement Spec writer
3. Implement Reviewer
4. Integrate with Codex

**Deliverables**:
- `src/supervisor/triage.mjs`
- `src/supervisor/spec_writer.mjs`
- `src/supervisor/reviewer.mjs`
- `src/supervisor/codex_integration.mjs`

### Phase 6: Integration (Week 11-12)

**Tasks**:
1. Integrate all components
2. Test end-to-end flows
3. Update documentation
4. Deploy to staging

**Deliverables**:
- Integration tests
- Documentation updates
- Staging deployment

---

## Verification

### Unit Tests

- [ ] Complaint-to-contract compiler correctly resolves content referents
- [ ] Three-ring identity model enforces Ring 1 boundaries
- [ ] Multi-objective optimization guardrail prevents Ring 1 drift
- [ ] Content lesson store decays correctly
- [ ] Meta-repair supervisor handles content issues correctly

### Integration Tests

- [ ] End-to-end content feedback → incident → fix → resolve flow
- [ ] Three-ring model prevents voice drift
- [ ] Multi-objective guardrail balances performance vs fidelity
- [ ] Content lessons decay and expire correctly

### Acceptance Criteria

- [ ] Complaint grounding works with existing content artifacts
- [ ] Three-ring model protects voice/worldview
- [ ] Multi-objective guardrail prevents identity erosion
- [ ] Content lessons improve over time

---

## Rollback Plan

### If Implementation Fails

1. **Revert changes** - Git revert of all new files
2. **Restore state** - No state changes (ledgers are new)
3. **Document failure** - Record what went wrong
4. **Retry** - Fix issues and retry

---

## Summary

**Components**: 9 major components (complaint-to-contract compiler, incident ledger, promise ledger, meta-repair supervisor, safe-mode manager, complexity governor, meta-problem expansion loop, **three-ring identity model**, **multi-objective optimization guardrail**, **content lesson store**)

**Unique needs**: Three-ring identity model, multi-objective optimization guardrail, content lesson store

**Timeline**: 12 weeks for full implementation

**Deliverables**: 36+ files across 6 phases

**Verification**: Unit tests, integration tests, acceptance criteria

**Rollback**: Git revert, feature flags, documentation

**Integration**: Must work with existing content pipeline, VoiceVault, LLM routing, artifact-first design

---

*Status: draft (pending implementation). Based on RAW THREAD FULL + RAW THREAD 2 CRITIQUE + Scribblios Audit.*
