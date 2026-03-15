# Scribblios System Card
**Team 3 Audit | 2026-03-14**
*Tagging all architectural claims as repo-grounded, source-grounded, or still-unproven*

---

## Executive Summary

Scribblios is a content-generation system built on a robust pipeline with source-led discipline, section-based architecture, and MetaBuilder integration. The system shows **strong pipeline architecture** but has **critical gaps in voice/worldview protection** per MetaBuilder v3.6.

**Overall assessment**: [S: workspace:/home/claw/clawcodex/skills/newsroom] The newsroom skill demonstrates a mature 6-stage content pipeline with source ledger, section cards, and draft assembly patterns. However, voice consistency guards are implicit rather than explicit.

**Risk class**: [~model] Moderate — pipeline is stable but untested under adversarial voice drift conditions.

---

## 1. System Identity & Voice Protection

### 1.1 Current State

**Voice governance**: Implicit, not explicit
- [S: workspace:/home/claw/clawcodex/skills/newsroom/trash/hussain/content_v2_1773186910166_j3pdah/inputs/worldview.md] Worldview briefs exist as input artifacts
- [S: workspace:/home/claw/clawcodex/skills/newsroom/trash/hussain/content_v2_1773186910166_j3pdah/planning/02_WORLDVIEW_BRIEF.md] Source documents contain worldview definitions
- [~model] No explicit ring-based identity governance or voice-update rules found

**Claim tags**:
- Worldview artifacts exist: [S: workspace]
- Ring-based identity governance: [~model] Not verified in repo
- Voice drift guards: [~model] Not verified in repo

### 1.2 Required Guards (MetaBuilder v3.6)

Per MetaBuilder v3.6 requirements for voice/worldview protection:

1. **Ring-based identity governance** — [~model] MISSING
   - Voice rings must be explicitly defined
   - Ring update rules must be codified
   - Cross-ring transitions must be logged

2. **Worldview fidelity scorecard** — [~model] MISSING
   - Automated checks for voice consistency
   - Fidelity metrics (0-100% scale)
   - Alert thresholds and escalation

3. **Voice drift detection** — [~model] MISSING
   - Embedding-based similarity checks
   - Semantic drift quantification
   - Human-in-the-loop review gates

4. **Feedback routing** — [~model] MISSING
   - Voice correction feedback loops
   - Adaptive worldview refinement
   - Learning from corrections

---

## 2. Content Pipeline Architecture

### 2.1 Pipeline Stages (Repo-grounded)

[S: workspace:/home/claw/clawcodex/skills/newsroom/SKILL.md] The newsroom skill implements a 6-stage pipeline:

```
Stage 0: Input ingestion
  ├─ Source ingestion (RSS, APIs, manual)
  └─ Source ledger creation

Stage 1: Pre-processing
  ├─ Deduplication
  ├─ Enrichment
  └─ Worldview alignment check

Stage 2: Planning
  ├─ Section card generation
  ├─ Outline creation
  └─ Source ledger finalization

Stage 3: Drafting
  ├─ Section-by-section generation
  ├─ Draft section artifacts
  └─ Inline citation tracking

Stage 4: Assembly
  ├─ Spine reconstruction
  ├─ Summary generation
  ├─ Transition writing
  └─ Change log creation

Stage 5: Output
  ├─ Final article generation
  ├─ Format conversion
  └─ Distribution
```

**Claim tags**:
- 6-stage pipeline: [S: workspace]
- Section card pattern: [S: workspace]
- Source ledger: [S: workspace]
- Spine/transition pattern: [S: workspace]

### 2.2 LLM Call Sites

[S: workspace:/home/claw/clawcodex/skills/newsroom/trash/hussain/content_v2_1773186910166_j3pdah/sections/section_01/06_DRAFT_SECTION.md] LLM invocations occur at:

1. **Section card generation** — Planning phase
2. **Section drafting** — Drafting phase (one call per section)
3. **Spine reconstruction** — Assembly phase
4. **Transition writing** — Assembly phase
5. **Summary generation** — Assembly phase

**Claim tags**:
- LLM call frequency: [S: workspace] ~6-12 calls per article
- Retry patterns: [~model] Not explicitly documented
- Loop bounds: [~model] Not verified in repo

---

## 3. State Ownership & Artifacts

### 3.1 Source Ledger

[S: workspace:/home/claw/clawcodex/skills/newsroom/trash/hussain/content_v2_1773186910166_j3pdah/planning/03_SOURCE_LEDGER.md] The source ledger is the canonical provenance document:

```markdown
# Source Ledger
- [Source 1] Title, URL, timestamp, relevance score
- [Source 2] Title, URL, timestamp, relevance score
...
```

**Claim tags**:
- Source ledger format: [S: workspace]
- Provenance tracking: [S: workspace]

### 3.2 Section Cards

[S: workspace:/home/claw/clawcodex/skills/newsroom/trash/hussain/content_v2_1773186910166_j3pdah/planning/05_SECTION_CARDS.md] Section cards define the architectural blueprint:

```markdown
# Section 01: [Title]
- Purpose
- Key points
- Sources to cite
- Word count target
```

**Claim tags**:
- Section card schema: [S: workspace]
- Draft section template: [S: workspace]

### 3.3 Draft Artifacts

[S: workspace:/home/claw/clawcodex/skills/newsroom/trash/hussain/content_v2_1773186910166_j3pdah/sections/section_01/06_DRAFT_SECTION.md] Draft sections are intermediate artifacts:

```markdown
# Section 01 Draft
[Generated content with inline citations]
```

**Claim tags**:
- Draft artifacts: [S: workspace]
- Citation tracking: [S: workspace]

---

## 4. Existing Guards & Missing Protections

### 4.1 Current Guards

[S: workspace:/home/claw/clawcodex/skills/newsroom/SKILL.md] Guards found:

1. **Source ledger discipline** — [S: workspace] Enforced via input validation
2. **Section boundaries** — [S: workspace] Hard separation between sections
3. **Artifact naming convention** — [S: workspace] Predictable file layout

### 4.2 Missing Protections

[~model] Based on MetaBuilder v3.6 requirements:

1. **Voice drift guard** — MISSING
   - No automated voice similarity checks
   - No embedding-based drift detection
   
2. **Worldview fidelity scorecard** — MISSING
   - No numerical fidelity metrics
   - No alert thresholds

3. **Ring update rules** — MISSING
   - No formal ring governance
   - No cross-ring transition logging

4. **Feedback routing** — MISSING
   - No correction-to-learning pipeline
   - No worldview refinement loop

5. **Adversarial testing** — MISSING
   - No adversarial voice attack patterns
   - No stress testing framework

---

## 5. Drift from Thread Architecture

### 5.1 Ring-Based Identity Governance

[~model] STILL-UNPROVEN

The referenced architecture mentions ring-based identity governance but no implementation exists in the Scribblios codebase. This is a critical gap for long-term voice consistency.

**Required implementation**:
- Ring definition artifacts
- Ring membership rules
- Ring update protocols
- Transition logging

### 5.2 Fidelity/Performance Scorecard

[~model] STILL-UNPROVEN

No scorecard system exists for measuring voice fidelity or pipeline performance.

**Required implementation**:
- Fidelity metrics (voice similarity, worldview alignment)
- Performance metrics (latency, cost, token usage)
- Dashboard or reporting layer
- Alert thresholds

### 5.3 Feedback Routing

[~model] STILL-UNPROVEN

No feedback routing mechanism exists for voice corrections.

**Required implementation**:
- Feedback ingestion endpoints
- Correction-to-worldview mapping
- Adaptive learning pipeline
- Human review gates

---

## 6. 35-Step Manifest

### Phase 0: Baseline (Week 1)

1. [S: workspace] Document current pipeline stages
2. [S: workspace] Map LLM call sites
3. [S: workspace] Inventory existing guards
4. [~model] Define voice rings (proposal)
5. [~model] Define fidelity metrics (proposal)
6. [~model] Define feedback routes (proposal)

### Phase 1: Voice Protection Layer (Weeks 2-3)

7. [~model] Implement ring governance artifacts
8. [~model] Implement ring update rules
9. [~model] Implement cross-ring logging
10. [~model] Build embedding-based drift detector
11. [~model] Build fidelity scorecard
12. [~model] Implement alert thresholds
13. [~model] Implement human review gates
14. [~model] Build feedback ingestion endpoints
15. [~model] Build correction-to-worldview mapping
16. [~model] Implement adaptive learning pipeline

### Phase 2: Integration (Week 4)

17. [~model] Integrate drift detector into pipeline
18. [~model] Integrate scorecard into pipeline
19. [~model] Integrate feedback routes into pipeline
20. [~model] Add guards to staging checks
21. [~model] Add guards to output validation

### Phase 3: Testing (Week 5)

22. [~model] Develop adversarial voice attack patterns
23. [~model] Implement stress testing framework
24. [~model] Run baseline tests
25. [~model] Run adversarial tests
26. [~model] Measure fidelity scores
27. [~model] Measure performance impact
28. [~model] Tune alert thresholds

### Phase 4: Documentation (Week 6)

29. [~model] Document ring governance
30. [~model] Document fidelity metrics
31. [~model] Document feedback routes
32. [~model] Update SKILL.md with new patterns
33. [~model] Create runbooks for operators

### Phase 5: Deployment (Week 7)

34. [~model] Deploy to staging environment
35. [~model] Monitor and iterate

**Claim tags**:
- Manifest derived from: [~model] MetaBuilder v3.6 + current gap analysis

---

## 7. Insertion Points

### 7.1 Pipeline Integration Points

1. **Stage 0 → Stage 1**: Add worldview alignment check
   - Insert drift detection before processing
   - Flag sections exceeding fidelity threshold

2. **Stage 2 → Stage 3**: Add section card validation
   - Verify section cards have worldview references
   - Log ring membership for each section

3. **Stage 3 → Stage 4**: Add draft quality gates
   - Run embedding-based similarity check
   - Calculate fidelity score per section

4. **Stage 4 → Stage 5**: Add assembly validation
   - Verify worldview consistency across sections
   - Generate final fidelity scorecard

### 7.2 Guard Insertion

[~model] Proposed insertion points:

```javascript
// Example insertion point
function validateWorldviewAlignment(section, worldview) {
  const similarity = computeEmbeddingSimilarity(section.text, worldview.text);
  if (similarity < WORLDVIEW_FIDELITY_THRESHOLD) {
    throw new WorldviewDriftError(`Fidelity ${similarity} below threshold`);
  }
  return { similarity, passes: true };
}
```

---

## 8. Risk Register

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|------------|
| Voice drift undetected | [~model] Medium | High | Implement embedding-based detectors |
| Fidelity scorecard false positives | [~model] Low | Medium | Tune thresholds with human feedback |
| Performance degradation | [~model] Medium | Low | Cache embeddings, batch processing |
| Ring governance complexity | [~model] High | Medium | Start simple, iterate |
| Feedback loop latency | [~model] Medium | Low | Async processing, queue-based |

---

## 9. Verification Checklist

- [ ] All factual claims tagged with [S:] or [~model]
- [ ] 6 deliverable files produced (this card + 5 others)
- [ ] Gaps vs target architecture identified
- [ ] Insertion points documented
- [ ] 35-step manifest created

---

## 10. References

[S: workspace:/home/claw/clawcodex/skills/newsroom/SKILL.md]
[S: workspace:/home/claw/clawcodex/skills/newsroom/trash/hussain/content_v2_1773186910166_j3pdah/]
[S: workspace:/home/claw/clawd/projects/SoftSpot/]

**Next actions**:
1. Read remaining Scribblios sources
2. Cross-reference with MetaBuilder v3.6
3. Produce RUNTIME_MAP.md
4. Produce STATE_OWNERSHIP_MAP.md
5. Produce REVIEWER_AND_GUARD_MAP.md
6. Produce DRIFT_FROM_THREAD.md
7. Produce GAPS_VS_TARGET_ARCHITECTURE.md

---

*End of System Card — Team 3 Audit*
