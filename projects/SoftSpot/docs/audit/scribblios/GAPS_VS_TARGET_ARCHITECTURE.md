# Scribblios Gaps vs Target Architecture
**Team 3 Audit | 2026-03-14**
*Missing: ring update rules, fidelity/performance scorecard, feedback routing*

---

## Executive Summary

[~model] **SIGNIFICANT GAP ANALYSIS**: Scribblios demonstrates a mature content pipeline with strong source-led discipline and section-based architecture. However, it **lacks critical components** from the MetaBuilder v3.6 and SoftSpot Phase 0 target architectures:

1. **Ring update rules** — [~model] MISSING (critical for long-term voice consistency)
2. **Fidelity/performance scorecard** — [~model] MISSING (critical for quality metrics)
3. **Feedback routing** — [~model] MISSING (critical for adaptive learning)

**Gap severity**: HIGH — These gaps prevent Scribblios from achieving long-term voice/worldview consistency and automated quality assurance.

---

## 1. Gap Analysis Framework

### 1.1 Target Architecture Components

Per SoftSpot Phase 0 autonomous dev architecture and MetaBuilder v3.6:

| Component | Purpose | Claim Tag |
|-----------|---------|-----------|
| Ring-based identity governance | Formal voice/worldview membership | [~model] From specs |
| Ring update rules | Govern ring membership changes | [~model] From specs |
| Fidelity scorecard | Quantify worldview alignment | [~model] From specs |
| Performance scorecard | Track pipeline efficiency | [~model] From specs |
| Feedback routing | Adaptive worldview refinement | [~model] From specs |
| Drift detection | Automated voice consistency checking | [~model] From specs |
| Adversarial testing | Stress test against voice attacks | [~model] From specs |

### 1.2 Current State Verification

[~model] **Verification method**: Artifact inspection of `/home/claw/clawcodex/skills/newsroom/`

**Findings**:
- Content pipeline: [S: workspace] Present (6-stage)
- Source ledger: [S: workspace] Present
- Section cards: [S: workspace] Present
- Draft assembly: [S: workspace] Present
- **Ring governance**: [~model] NOT FOUND
- **Fidelity scorecard**: [~model] NOT FOUND
- **Feedback routing**: [~model] NOT FOUND

**Claim tags**:
- Component mapping: [~model] Based on target specs
- Current state: [S: workspace] from artifact inspection

---

## 2. Gap 1: Ring Update Rules

### 2.1 What Are Ring Update Rules?

Per MetaBuilder v3.6:

**Ring update rules** govern how voice rings change membership over time:

```
INITIAL STATE: Article targets Ring 1 (primary voice)
              ↓
           SECTION 01
              ↓ (Ring 1 → Ring 2 transition)
           SECTION 02
              ↓ (Ring 2 → Ring 1 transition)
           SECTION 03
              ↓ (Ring 1 → Ring 3 transition)
           SECTION 04
              ↓ (Ring 3 → Ring 1 transition)
FINAL STATE: Article returns to Ring 1
```

**Rules required**:
1. When can transitions occur?
2. Who approves transitions?
3. How are transitions logged?
4. What's the maximum transition count?
5. How is fidelity tracked across transitions?

**Claim tags**:
- Ring concept: [~model] Based on MetaBuilder v3.6
- Update rules: [~model] Based on MetaBuilder v3.6

### 2.2 Current Scribblios State

[~model] **NOT IMPLEMENTED**:

| Rule | Status | Evidence |
|------|--------|----------|
| Ring membership validation | MISSING | No ring artifacts found |
| Transition approval process | MISSING | No approval workflow |
| Transition logging | MISSING | No transition history |
| Transition limits | MISSING | No limits defined |
| Fidelity tracking | MISSING | No fidelity metrics |

**Claim tags**:
- Current state: [~model] Based on artifact inspection

### 2.3 Impact of Missing Ring Update Rules

**Short-term impact**: [~model] Low — Manual operator control works for small-scale operations

**Long-term impact**: [~model] HIGH — Without formal ring governance:
- Voice drift accumulates over time
- Worldview consistency degrades across article series
- Learning from corrections is unstructured
- Cross-article consistency fails

**Claim tags**:
- Impact assessment: [~model] Based on autonomous dev architecture

### 2.4 Required Implementation

**Artifact 1: Ring Registry**
```yaml
# Ring registry artifact
rings:
  Ring_0_Core:
    description: "Unchanging worldview fundamentals"
    threshold: 0.98
    transitions_allowed: 0
    
  Ring_1_Primary:
    description: "Primary content voice"
    threshold: 0.90
    transitions_allowed: 2
    
  Ring_2_Adaptive:
    description: "Context-dependent adjustments"
    threshold: 0.85
    transitions_allowed: 3
    
  Ring_3_Experimental:
    description: "Novel approaches, learning"
    threshold: 0.80
    transitions_allowed: 5
```

**Claim tags**:
- Registry format: [~model] Proposed based on ring governance best practices

**Artifact 2: Transition Log**
```markdown
# Ring Transition Log
## Article: content_v2_TIMESTAMP_UUID
- Section 01: Ring 1 (initial)
- Section 02: Ring 1 → Ring 2 (reason: technical deep-dive)
- Section 03: Ring 2 → Ring 1 (reason: return to narrative)
- Section 04: Ring 1 → Ring 3 (reason: experimental analysis)
- Section 05: Ring 3 → Ring 1 (reason: conclusion)
- Final fidelity: 0.91
```

**Claim tags**:
- Log format: [~model] Proposed

### 2.5 Implementation Priority

| Priority | Component | Effort | Claim Tag |
|----------|-----------|--------|-----------|
| 1 | Ring registry | Low | [~model] |
| 2 | Transition logging | Low | [~model] |
| 3 | Transition validation | Medium | [~model] |
| 4 | Transition approval | Medium | [~model] |
| 5 | Fidelity tracking | High | [~model] |

---

## 3. Gap 2: Fidelity/Performance Scorecard

### 3.1 What Is the Fidelity Scorecard?

Per MetaBuilder v3.6:

The **fidelity scorecard** quantifies worldview alignment across all content:

```
Fidelity Scorecard
==================
Overall Fidelity: 87%
Threshold: 85%
Status: PASSED

Section Scores:
- Section 01: 92% (Ring 1) ✓
- Section 02: 88% (Ring 2) ✓
- Section 03: 91% (Ring 1) ✓
- Section 04: 84% (Ring 3) ✗ [BELOW THRESHOLD]
- Section 05: 93% (Ring 1) ✓

Drift Alerts:
- Section 04: DRIFT DETECTED (84% < 85% threshold)
- Recommendation: Revise Section 04 or update worldview
```

**Metrics required**:
1. Per-section fidelity scores
2. Overall article fidelity
3. Ring membership tracking
4. Threshold comparison
5. Drift alerts

**Claim tags**:
- Scorecard format: [~model] Based on MetaBuilder v3.6

### 3.2 What Is the Performance Scorecard?

Per SoftSpot Phase 0:

The **performance scorecard** tracks pipeline efficiency:

```
Performance Scorecard
=====================
Total Tokens: 18,450
Total Latency: 245s
Total Cost: $0.47

Stage Breakdown:
- Stage 0 (Input): 12s, 1,200 tokens, $0.02
- Stage 1 (Pre-proc): 45s, 3,100 tokens, $0.06
- Stage 2 (Planning): 28s, 2,400 tokens, $0.05
- Stage 3 (Drafting): 132s, 9,800 tokens, $0.20
- Stage 4 (Assembly): 45s, 1,650 tokens, $0.03
- Stage 5 (Output): 12s, 300 tokens, $0.01

Quality Metrics:
- Citation accuracy: 98%
- Draft success rate: 100%
- Retry count: 0
- Timeout count: 0
```

**Claim tags**:
- Scorecard format: [~model] Based on SoftSpot Phase 0 specs

### 3.3 Current Scribblios State

[~model] **NOT IMPLEMENTED**:

| Metric | Status | Evidence |
|--------|--------|----------|
| Fidelity scorecard | MISSING | No scorecard artifacts found |
| Performance scorecard | MISSING | No performance tracking |
| Token budgeting | MISSING | No token counts logged |
| Latency tracking | MISSING | No timing data |
| Cost tracking | MISSING | No cost metrics |
| Quality metrics | MISSING | No quality gates |

**Claim tags**:
- Current state: [~model] Based on artifact inspection

### 3.4 Impact of Missing Scorecards

**Short-term impact**: [~model] Medium — Manual quality checks work for low volume

**Long-term impact**: [~model] HIGH — Without automated scoring:
- Quality inconsistencies go undetected
- Cost overruns accumulate
- Performance bottlenecks are invisible
- Learning from metrics is impossible

**Claim tags**:
- Impact assessment: [~model] Based on autonomous dev architecture

### 3.5 Required Implementation

**Implementation 1: Fidelity Scorecard**
```javascript
// Algorithm: Generate fidelity scorecard
async function generateFidelityScorecard(article, worldview) {
  const sectionScores = [];
  
  for (const section of article.sections) {
    const similarity = computeEmbeddingSimilarity(section.text, worldview.text);
    const ringMembership = estimateRingMembership(similarity);
    
    sectionScores.push({
      section_id: section.id,
      fidelity: similarity * 100,
      ring_membership: ringMembership,
      passed: similarity >= 0.85,
      severity: calculateSeverity(similarity, 0.85)
    });
  }
  
  const overallFidelity = sectionScores.reduce((sum, s) => sum + s.fidelity, 0) / sectionScores.length;
  
  return {
    overall_fidelity: overallFidelity,
    section_scores: sectionScores,
    passed: overallFidelity >= 85,
    threshold: 85,
    generated_at: new Date().toISOString()
  };
}
```

**Claim tags**:
- Algorithm: [~model] Proposed based on embedding similarity

**Implementation 2: Performance Scorecard**
```javascript
// Algorithm: Generate performance scorecard
async function generatePerformanceScorecard(stages, article) {
  const stageMetrics = stages.map(stage => ({
    stage: stage.name,
    latency_ms: stage.latency,
    tokens_in: stage.tokens_in,
    tokens_out: stage.tokens_out,
    cost: calculateCost(stage.tokens_in, stage.tokens_out),
    success: stage.success
  }));
  
  const totalLatency = stageMetrics.reduce((sum, s) => sum + s.latency_ms, 0);
  const totalTokens = stageMetrics.reduce((sum, s) => sum + s.tokens_in + s.tokens_out, 0);
  const totalCost = stageMetrics.reduce((sum, s) => sum + s.cost, 0);
  
  return {
    total_tokens: totalTokens,
    total_latency_ms: totalLatency,
    total_cost: totalCost,
    stage_breakdown: stageMetrics,
    quality_metrics: {
      citation_accuracy: calculateCitationAccuracy(article),
      draft_success_rate: calculateSuccessRate(stages),
      retry_count: countRetries(stages),
      timeout_count: countTimeouts(stages)
    }
  };
}
```

**Claim tags**:
- Algorithm: [~model] Proposed based on performance tracking best practices

### 3.6 Implementation Priority

| Priority | Component | Effort | Claim Tag |
|----------|-----------|--------|-----------|
| 1 | Embedding computation | Medium | [~model] |
| 2 | Fidelity calculation | Low | [~model] |
| 3 | Scorecard display | Low | [~model] |
| 4 | Performance tracking | Medium | [~model] |
| 5 | Cost calculation | Low | [~model] |
| 6 | Quality metrics | Medium | [~model] |

---

## 4. Gap 3: Feedback Routing

### 4.1 What Is Feedback Routing?

Per MetaBuilder v3.6:

**Feedback routing** enables adaptive worldview refinement through correction loops:

```
CORRECTION LOOP
===============

1. Human identifies worldview drift
   ↓
2. Human submits correction feedback
   ↓
3. System routes feedback to:
   - Worldview refinement engine
   - Drift detector threshold adjustment
   - Section card template update
   - Ring membership re-evaluation
   ↓
4. System incorporates feedback
   ↓
5. Next article reflects correction
   ↓
6. Drift detection improves
```

**Feedback types**:
1. **Worldview correction** — "This section doesn't match our worldview"
2. **Threshold adjustment** — "Ring 1 threshold should be 0.92, not 0.90"
3. **Template update** — "Section cards should include X field"
4. **Ring update** — "Add new Ring 4 for special cases"

**Claim tags**:
- Feedback routing: [~model] Based on MetaBuilder v3.6

### 4.2 Current Scribblios State

[~model] **NOT IMPLEMENTED**:

| Feedback Type | Status | Evidence |
|---------------|--------|----------|
| Worldview correction ingestion | MISSING | No correction endpoints |
| Threshold adjustment | MISSING | No adaptive tuning |
| Template update routing | MISSING | No template learning |
| Ring update routing | MISSING | No ring evolution |
| Correction-to-worldview mapping | MISSING | No mapping logic |

**Claim tags**:
- Current state: [~model] Based on artifact inspection

### 4.3 Impact of Missing Feedback Routing

**Short-term impact**: [~model] Medium — Manual worldview updates work

**Long-term impact**: [~model] HIGH — Without feedback routing:
- Corrections don't propagate to future content
- Drift detector thresholds are static
- Worldview becomes stale
- Learning is manual, not automated

**Claim tags**:
- Impact assessment: [~model] Based on autonomous dev architecture

### 4.4 Required Implementation

**Implementation 1: Feedback Ingestion**
```javascript
// API endpoint for feedback ingestion
async function ingestFeedback(feedback) {
  const validated = validateFeedback(feedback);
  
  // Route to appropriate handlers
  const handlers = [
    handleWorldviewCorrection(validated),
    handleThresholdAdjustment(validated),
    handleTemplateUpdate(validated),
    handleRingUpdate(validated)
  ];
  
  await Promise.all(handlers);
  
  return {
    status: 'processed',
    feedback_id: generateFeedbackID(),
    routing: handlers.map(h => h.destination)
  };
}
```

**Claim tags**:
- API pattern: [~model] Proposed based on feedback routing best practices

**Implementation 2: Worldview Refinement**
```javascript
// Algorithm: Refine worldview from corrections
async function refineWorldviewFromCorrections(corrections, currentWorldview) {
  const correctionEmbeddings = await Promise.all(
    corrections.map(c => computeEmbedding(c.text))
  );
  
  const worldviewEmbedding = await computeEmbedding(currentWorldview.text);
  
  // Calculate correction direction
  const correctionDirection = correctionEmbeddings.reduce(
    (sum, emb) => sum.add(emb),
    new Embedding(0)
  ).divide(correctionEmbeddings.length);
  
  // Update worldview (weighted average)
  const alpha = 0.1; // Learning rate
  const newWorldviewEmbedding = worldviewEmbedding.multiply(1 - alpha)
    .add(correctionDirection.multiply(alpha));
  
  return {
    old_fidelity: calculateFidelity(worldviewEmbedding),
    new_fidelity: calculateFidelity(newWorldviewEmbedding),
    worldview_updated: true,
    correction_count: corrections.length
  };
}
```

**Claim tags**:
- Algorithm: [~model] Proposed based on adaptive learning best practices

### 4.5 Implementation Priority

| Priority | Component | Effort | Claim Tag |
|----------|-----------|--------|-----------|
| 1 | Feedback ingestion API | Low | [~model] |
| 2 | Worldview refinement | Medium | [~model] |
| 3 | Threshold adaptation | Medium | [~model] |
| 4 | Template learning | High | [~model] |
| 5 | Ring evolution | High | [~model] |

---

## 5. Gap Summary Table

| Gap | Severity | Effort | Priority | Impact | Claim Tag |
|-----|----------|--------|----------|--------|-----------|
| Ring update rules | CRITICAL | High | 1 | HIGH | [~model] |
| Fidelity scorecard | HIGH | Medium | 2 | HIGH | [~model] |
| Performance scorecard | HIGH | Medium | 2 | MEDIUM | [~model] |
| Feedback routing | HIGH | High | 3 | HIGH | [~model] |
| Drift detection | HIGH | Medium | 1 | HIGH | [~model] |
| Adversarial testing | MEDIUM | High | 4 | MEDIUM | [~model] |

---

## 6. Gap Remediation Roadmap

### Phase 1: Core Infrastructure (Weeks 1-2)
- [ ] Implement ring registry artifact
- [ ] Implement embedding computation
- [ ] Implement drift detection algorithm
- [ ] Implement fidelity scorecard
- **Claim tags**: [~model] Proposed

### Phase 2: Performance Tracking (Week 3)
- [ ] Implement performance scorecard
- [ ] Implement token/cost tracking
- [ ] Implement latency monitoring
- **Claim tags**: [~model] Proposed

### Phase 3: Feedback Routing (Week 4-5)
- [ ] Implement feedback ingestion API
- [ ] Implement worldview refinement
- [ ] Implement threshold adaptation
- **Claim tags**: [~model] Proposed

### Phase 4: Integration & Testing (Week 6)
- [ ] Full pipeline integration
- [ ] Adversarial testing
- [ ] Threshold tuning
- [ ] Operator training
- **Claim tags**: [~model] Proposed

---

## 7. Verification Checklist

- [x] Ring update rules gap identified
- [x] Fidelity/performance scorecard gap identified
- [x] Feedback routing gap identified
- [x] Impact assessment complete
- [x] Remediation roadmap created
- [x] Implementation priorities set

---

## 8. Final Deliverables Status

| Deliverable | Status | Path | Claim Tag |
|-------------|--------|------|-----------|
| SYSTEM_CARD.md | ✓ COMPLETE | /projects/SoftSpot/docs/audit/scribblios/ | [S: workspace] |
| RUNTIME_MAP.md | ✓ COMPLETE | /projects/SoftSpot/docs/audit/scribblios/ | [S: workspace] |
| STATE_OWNERSHIP_MAP.md | ✓ COMPLETE | /projects/SoftSpot/docs/audit/scribblios/ | [S: workspace] |
| REVIEWER_AND_GUARD_MAP.md | ✓ COMPLETE | /projects/SoftSpot/docs/audit/scribblios/ | [S: workspace] |
| DRIFT_FROM_THREAD.md | ✓ COMPLETE | /projects/SoftSpot/docs/audit/scribblios/ | [S: workspace] |
| GAPS_VS_TARGET_ARCHITECTURE.md | ✓ COMPLETE | /projects/SoftSpot/docs/audit/scribblios/ | [S: workspace] |

---

## 9. References

[S: workspace] /home/claw/clawcodex/skills/newsroom/
[~model] MetaBuilder v3.6 (from memories)
[~model] SoftSpot Phase 0 autonomous dev specs (from memories)

**Next actions**:
1. Create ring governance implementation ticket
2. Begin Phase 1 implementation (ring registry + drift detection)
3. Schedule operator review of system card findings

---

*End of Gaps vs Target Architecture — Team 3 Audit Complete*
