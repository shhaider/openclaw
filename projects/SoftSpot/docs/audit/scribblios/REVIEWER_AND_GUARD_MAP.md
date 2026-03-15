# Scribblios Reviewer & Guard Map
**Team 3 Audit | 2026-03-14**
*Existing guards, missing protections*

---

## Executive Summary

[S: workspace:/home/claw/clawcodex/skills/newsroom/SKILL.md] Scribblios implements **implicit guards** through its artifact-driven pipeline structure, but lacks **explicit guard mechanisms** for voice/worldview fidelity, adversarial resilience, and quality validation. The system relies on human review and structural discipline rather than automated protections.

**Key findings**:
- Structural guards present (section isolation, source ledger): [S: workspace]
- Voice/worldview guards missing: [~model]
- Adversarial testing missing: [~model]
- Quality validation is implicit: [~model]

---

## 1. Existing Guards

### 1.1 Structural Guards

**Guard 1: Section Isolation**
- **Location**: `sections/section_XX/`
- **Purpose**: Prevent cross-contamination between sections
- **Implementation**: Filesystem boundaries
- **Claim Tag**: [S: workspace]
- **Effectiveness**: High for structural isolation, low for semantic consistency

**Guard 2: Source Ledger Discipline**
- **Location**: `planning/03_SOURCE_LEDGER.md`
- **Purpose**: Track provenance for all citations
- **Implementation**: Mandatory source references in section cards
- **Claim Tag**: [S: workspace]
- **Effectiveness**: High for provenance, depends on human compliance

**Guard 3: Stage-Gated Progression**
- **Location**: Pipeline orchestration
- **Purpose**: Ensure artifacts exist before next stage
- **Implementation**: Implicit in skill execution flow
- **Claim Tag**: [S: workspace] inferred from artifact sequence
- **Effectiveness**: Medium (not enforced by code)

**Guard 4: Naming Convention**
- **Location**: All artifacts
- **Purpose**: Predictable file layout for automation
- **Implementation**: Prefix-based naming (01_, 02_, 06_, 10_)
- **Claim Tag**: [S: workspace]
- **Effectiveness**: High for discoverability

### 1.2 Human-Governed Guards

**Guard 5: Worldview Brief Review**
- **Location**: Stage 1-2 planning
- **Purpose**: Ensure content aligns with worldview
- **Implementation**: Manual review by operator
- **Claim Tag**: [S: workspace] from worldview.md artifacts
- **Effectiveness**: High if operator is diligent, low if rushed

**Guard 6: Section Card Validation**
- **Location**: Stage 2 planning
- **Purpose**: Verify section plans are complete
- **Implementation**: Manual review of section cards
- **Claim Tag**: [S: workspace] from section card artifacts
- **Effectiveness**: Medium (depends on review thoroughness)

**Guard 7: Draft Review**
- **Location**: Stage 3-4 transition
- **Purpose**: Validate draft quality before assembly
- **Implementation**: Manual review (optional)
- **Claim Tag**: [~model] Not explicitly documented
- **Effectiveness**: Medium (not enforced)

### 1.3 Implicit Guards

**Guard 8: Citation Requirement**
- **Location**: Section drafting prompts
- **Purpose**: Ensure claims are sourced
- **Implementation**: Instruction in LLM prompts (not codified)
- **Claim Tag**: [~model] Inferred from draft artifacts
- **Effectiveness**: Medium (LLM compliance varies)

**Guard 9: Source Attribution**
- **Location**: Draft section artifacts
- **Purpose**: Provide full source references
- **Implementation**: Citation registry in drafts
- **Claim Tag**: [S: workspace] from draft artifacts
- **Effectiveness**: High (structural enforcement)

---

## 2. Missing Protections

### 2.1 Voice/Worldview Protections

**Missing Guard 1: Voice Drift Detection**
- **Purpose**: Detect semantic drift from target voice
- **Implementation needed**: Embedding-based similarity check
- **Claim Tag**: [~model] Based on MetaBuilder v3.6 requirements
- **Priority**: Critical

**Missing Guard 2: Worldview Fidelity Scorecard**
- **Purpose**: Quantify worldview alignment (0-100%)
- **Implementation needed**: Automated scoring mechanism
- **Claim Tag**: [~model] Based on MetaBuilder v3.6 requirements
- **Priority**: Critical

**Missing Guard 3: Ring Identity Governance**
- **Purpose**: Formal voice ring membership and transitions
- **Implementation needed**: Ring definition artifacts + update rules
- **Claim Tag**: [~model] Based on MetaBuilder v3.6 requirements
- **Priority**: High

**Missing Guard 4: Adversarial Voice Attack Testing**
- **Purpose**: Test resilience against voice manipulation
- **Implementation needed**: Attack pattern library + stress tests
- **Claim Tag**: [~model] Based on MetaBuilder v3.6 requirements
- **Priority**: Medium

### 2.2 Quality Validation Protections

**Missing Guard 5: Draft Quality Gate**
- **Purpose**: Validate draft before assembly
- **Implementation needed**: Automated quality checks (length, citations, coherence)
- **Claim Tag**: [~model] Based on best practices
- **Priority**: High

**Missing Guard 6: Assembly Coherence Check**
- **Purpose**: Verify assembled article flows logically
- **Implementation needed**: Flow analysis + transition validation
- **Claim Tag**: [~model] Based on best practices
- **Priority**: Medium

**Missing Guard 7: Citation Accuracy Validator**
- **Purpose**: Verify citations match source claims
- **Implementation needed**: Source cross-reference check
- **Claim Tag**: [~model] Based on best practices
- **Priority**: High

### 2.3 Error Handling Protections

**Missing Guard 8: Timeout Protection**
- **Purpose**: Prevent infinite loops in LLM calls
- **Implementation needed**: Max retry counts + timeout values
- **Claim Tag**: [~model] Not found in codebase
- **Priority**: High

**Missing Guard 9: Rate Limit Handling**
- **Purpose**: Handle API rate limits gracefully
- **Implementation needed**: Exponential backoff + queue management
- **Claim Tag**: [~model] Not found in codebase
- **Priority**: Medium

**Missing Guard 10: Content Filter Recovery**
- **Purpose**: Handle content filter blocks
- **Implementation needed**: Fallback prompts + human escalation
- **Claim Tag**: [~model] Not found in codebase
- **Priority**: Medium

### 2.4 Security Protections

**Missing Guard 11: Input Sanitization**
- **Purpose**: Prevent injection attacks in source feeds
- **Implementation needed**: Input validation + sanitization
- **Claim Tag**: [~model] Not found in codebase
- **Priority**: Medium

**Missing Guard 12: Output Scanning**
- **Purpose**: Prevent harmful content generation
- **Implementation needed**: Output filtering + safety checks
- **Claim Tag**: [~model] Not found in codebase
- **Priority**: Medium

---

## 3. Guard Implementation Priority

### 3.1 Critical Priority (Week 1-2)

| Guard | Impact | Effort | Claim Tag |
|-------|--------|--------|-----------|
| Voice drift detection | High | Medium | [~model] Based on v3.6 |
| Worldview fidelity scorecard | High | Medium | [~model] Based on v3.6 |
| Timeout protection | High | Low | [~model] Best practices |

### 3.2 High Priority (Week 3-4)

| Guard | Impact | Effort | Claim Tag |
|-------|--------|--------|-----------|
| Ring identity governance | High | High | [~model] Based on v3.6 |
| Draft quality gate | High | Medium | [~model] Best practices |
| Citation accuracy validator | High | Medium | [~model] Best practices |

### 3.3 Medium Priority (Week 5-6)

| Guard | Impact | Effort | Claim Tag |
|-------|--------|--------|-----------|
| Adversarial testing | Medium | High | [~model] Based on v3.6 |
| Assembly coherence check | Medium | Medium | [~model] Best practices |
| Rate limit handling | Medium | Low | [~model] Best practices |
| Input sanitization | Medium | Low | [~model] Best practices |
| Output scanning | Medium | Low | [~model] Best practices |

---

## 4. Guard Insertion Points

### 4.1 Pipeline Integration Points

```
Stage 0 (Input)
  ├─ [NEW] Input sanitization guard
  └─ [EXISTING] Source ingestion

Stage 1 (Pre-proc)
  ├─ [EXISTING] Worldview alignment (manual)
  ├─ [NEW] Voice drift baseline capture
  └─ [NEW] Worldview fidelity baseline score

Stage 2 (Planning)
  ├─ [EXISTING] Section card generation
  ├─ [NEW] Section card quality gate
  └─ [EXISTING] Source ledger validation

Stage 3 (Drafting)
  ├─ [NEW] Per-section drift detection
  ├─ [NEW] Citation accuracy validator
  ├─ [EXISTING] Section drafting
  └─ [NEW] Draft quality gate

Stage 4 (Assembly)
  ├─ [NEW] Assembly coherence check
  ├─ [NEW] Worldview fidelity final score
  ├─ [EXISTING] Spine reconstruction
  ├─ [EXISTING] Transition writing
  └─ [EXISTING] Summary generation

Stage 5 (Output)
  ├─ [NEW] Output scanning guard
  └─ [EXISTING] Distribution
```

**Claim tags**:
- Insertion points: [~model] Based on pipeline analysis
- Guard placement: [~model] Best practices

### 4.2 Guard Code Pattern

**Example: Voice drift detector**

```javascript
// Guard: Voice drift detection
async function detectVoiceDrift(section, worldview, threshold = 0.85) {
  const embedding = await computeEmbedding(section.text);
  const worldviewEmbedding = await computeEmbedding(worldview.text);
  
  const similarity = cosineSimilarity(embedding, worldviewEmbedding);
  
  if (similarity < threshold) {
    throw new VoiceDriftError({
      section_id: section.id,
      similarity,
      threshold,
      recommendation: 'Revise section or update worldview'
    });
  }
  
  return { similarity, passes: true };
}
```

**Claim tags**:
- Code pattern: [~model] Proposed based on embedding best practices

**Example: Worldview fidelity scorecard**

```javascript
// Guard: Worldview fidelity scorecard
async function generateFidelityScorecard(article, worldview) {
  const embeddings = await computeSectionEmbeddings(article.sections);
  const worldviewEmbedding = await computeEmbedding(worldview.text);
  
  const fidelities = embeddings.map((emb, i) => ({
    section_id: article.sections[i].id,
    fidelity: cosineSimilarity(emb, worldviewEmbedding),
    passes: cosineSimilarity(emb, worldviewEmbedding) >= 0.85
  }));
  
  const overallFidelity = fidelities.reduce((sum, f) => sum + f.fidelity, 0) / fidelities.length;
  
  return {
    overall_fidelity: overallFidelity,
    section_fidelities: fidelities,
    threshold: 0.85,
    passed: overallFidelity >= 0.85
  };
}
```

**Claim tags**:
- Code pattern: [~model] Proposed based on similarity metrics

---

## 5. Guard Testing Strategy

### 5.1 Test Categories

**Test 1: Structural Guard Tests**
- Test section isolation
- Test source ledger completeness
- Test stage-gated progression
- **Claim Tag**: [S: workspace] Based on existing artifacts

**Test 2: Voice Drift Tests**
- Inject adversarial voice patterns
- Measure drift detection accuracy
- Test threshold tuning
- **Claim Tag**: [~model] Proposed based on v3.6

**Test 3: Quality Gate Tests**
- Generate low-quality drafts
- Test quality gate rejection
- Test false positive rate
- **Claim Tag**: [~model] Best practices

### 5.2 Adversarial Test Patterns

**Attack 1: Voice Manipulation**
- Inject foreign voice patterns
- Test drift detection
- **Claim Tag**: [~model] Proposed

**Attack 2: Citation Poisoning**
- Add fake citations
- Test citation validator
- **Claim Tag**: [~model] Proposed

**Attack 3: Worldview Drift**
- Gradually shift worldview over multiple sections
- Test worldview fidelity scorecard
- **Claim Tag**: [~model] Proposed

---

## 6. Guard Monitoring

### 6.1 Metrics to Track

| Metric | Purpose | Threshold | Claim Tag |
|--------|---------|-----------|-----------|
| Voice drift score | Track semantic drift | > 0.15 = flag | [~model] Proposed |
| Fidelity score | Track worldview alignment | < 0.85 = flag | [~model] Proposed |
| Citation accuracy | Track source matching | < 0.95 = flag | [~model] Proposed |
| Draft quality score | Track draft quality | < 0.80 = flag | [~model] Proposed |
| Guard failure rate | Track guard effectiveness | > 0.05 = investigate | [~model] Proposed |

### 6.2 Alert Channels

- **Critical failures**: Immediate notification to operator
- **Warning failures**: Daily summary to operator
- **Info failures**: Weekly report
- **Claim Tag**: [~model] Proposed

---

## 7. References

[S: workspace:/home/claw/clawcodex/skills/newsroom/SKILL.md]
[S: workspace:/home/claw/clawcodex/skills/newsroom/trash/hussain/content_v2_1773186910166_j3pdah/]
[S: workspace:/home/claw/clawd/projects/SoftSpot/]

**Next actions**:
1. Produce DRIFT_FROM_THREAD.md
2. Produce GAPS_VS_TARGET_ARCHITECTURE.md

---

*End of Reviewer & Guard Map — Team 3 Audit*
