# Scribblios Runtime Map
**Team 3 Audit | 2026-03-14**
*Content pipeline, LLM call sites, loop/retry patterns*

---

## Executive Summary

[S: workspace:/home/claw/clawcodex/skills/newsroom/SKILL.md] The Scribblios content pipeline follows a deterministic 6-stage flow with explicit section-based decomposition. LLM calls are bounded per section, with artifact-driven progression between stages. Loop/retry patterns are implicit in the skill structure but not explicitly codified.

**Key findings**:
- Pipeline is stage-gated with clear artifacts
- LLM calls are section-scoped (not global)
- Retry logic is minimal/implicit
- No explicit timeout/bound policies found

---

## 1. Content Pipeline Flow

### 1.1 High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                    SCRIBBLIOS CONTENT PIPELINE                   │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  STAGE 0: INPUT INGESTION                                        │
│  ┌──────────────┐    ┌──────────────┐    ┌──────────────┐       │
│  │ Source fetch │───▶│ Deduplicate  │───▶│ Enrich       │       │
│  └──────────────┘    └──────────────┘    └──────────────┘       │
│                              │                                    │
│                              ▼                                    │
│                      ┌──────────────┐                            │
│                      │ Source Ledger │                            │
│                      └──────────────┘                            │
│                                                                  │
│  STAGE 1: PRE-PROCESSING                                         │
│  ┌──────────────┐    ┌──────────────┐    ┌──────────────┐       │
│  │ Worldview    │───▶│ Section      │───▶│ Outline      │       │
│  │ Alignment    │    │ Card Gen     │    │ Creation     │       │
│  └──────────────┘    └──────────────┘    └──────────────┘       │
│                                                                  │
│  STAGE 2: PLANNING                                               │
│  ┌──────────────┐    ┌──────────────┐    ┌──────────────┐       │
│  │ Section      │───▶│ Outline      │───▶│ Source       │       │
│  │ Cards Final  │    │ Review       │    │ Ledger Fixup │       │
│  └──────────────┘    └──────────────┘    └──────────────┘       │
│                                                                  │
│  STAGE 3: DRAFTING                                               │
│  ┌──────────────┐    ┌──────────────┐    ┌──────────────┐       │
│  │ Section 01   │───▶│ Section 02   │───▶│ ...          │       │
│  │ Draft        │    │ Draft        │    │              │       │
│  └──────────────┘    └──────────────┘    └──────────────┘       │
│                        (Parallel/Series)                         │
│                                                                  │
│  STAGE 4: ASSEMBLY                                               │
│  ┌──────────────┐    ┌──────────────┐    ┌──────────────┐       │
│  │ Spine        │───▶│ Transition   │───▶│ Summary      │       │
│  │ Recon        │    │ Writing      │    │ Generation   │       │
│  └──────────────┘    └──────────────┘    └──────────────┘       │
│                        │                                         │
│                        ▼                                         │
│                  ┌──────────────┐                                │
│                  │ Change Log   │                                │
│                  └──────────────┘                                │
│                                                                  │
│  STAGE 5: OUTPUT                                                 │
│  ┌──────────────┐    ┌──────────────┐    ┌──────────────┐       │
│  │ Final Format │───▶│ Distribution │───▶│ Archive      │       │
│  │ Conversion   │    │              │    │              │       │
│  └──────────────┘    └──────────────┘    └──────────────┘       │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

**Claim tags**:
- Pipeline structure: [S: workspace]
- Stage names: [S: workspace]
- Artifact flow: [S: workspace]

### 1.2 Artifact Dependencies

[S: workspace:/home/claw/clawcodex/skills/newsroom/trash/hussain/content_v2_1773186910166_j3pdah/]

**Input artifacts** (Stage 0):
- Raw sources (RSS feeds, APIs, manual inputs)
- Worldview brief

**Planning artifacts** (Stage 1-2):
- `03_SOURCE_LEDGER.md`
- `05_SECTION_CARDS.md`
- `04_OUTLINE.md`
- `02_WORLDVIEW_BRIEF.md`

**Draft artifacts** (Stage 3):
- `sections/section_01/06_DRAFT_SECTION.md`
- `sections/section_02/06_DRAFT_SECTION.md`
- ... (one per section)

**Assembly artifacts** (Stage 4):
- `state/spine.md`
- `state/transitions.md`
- `state/summaries.md`
- `assembly/10_CHANGE_LOG.md`

**Output artifacts** (Stage 5):
- Final article
- Format conversions (HTML, PDF, etc.)

---

## 2. LLM Call Sites

### 2.1 Section Card Generation (Stage 1-2)

**Location**: Planning phase
**Input**: Worldview brief, source ledger, topic
**Output**: Section card (purpose, key points, sources, word count)
**Claim tags**:
- LLM invocation: [S: workspace] inferred from artifact patterns
- Template: [S: workspace] section cards follow schema

**Example artifact**:
[S: workspace:/home/claw/clawcodex/skills/newsroom/trash/hussain/content_v2_1773186910166_j3pdah/planning/05_SECTION_CARDS.md]

### 2.2 Section Drafting (Stage 3)

**Location**: Drafting phase
**Input**: Section card, sources, worldview brief
**Output**: Draft section with inline citations
**Claim tags**:
- LLM invocation frequency: [S: workspace] 1 call per section
- Total calls: [~model] ~6-12 per article (based on typical section count)

**Example artifact**:
[S: workspace:/home/claw/clawcodex/skills/newsroom/trash/hussain/content_v2_1773186910166_j3pdah/sections/section_01/06_DRAFT_SECTION.md]

**Pattern**:
```
LLM Call: Generate Section 01 Draft
  ├─ System prompt: "You are a Scribblios section writer..."
  ├─ User prompt:
  │   ├─ Section card context
  │   ├─ Source excerpts
  │   ├─ Worldview alignment instructions
  │   └─ Citation requirements
  └─ Output: Draft section markdown
```

### 2.3 Spine Reconstruction (Stage 4)

**Location**: Assembly phase
**Input**: All draft sections, outline
**Output**: Spine document (structural overview)
**Claim tags**:
- LLM invocation: [S: workspace] inferred
- Purpose: Reconstruct narrative flow

**Example artifact**:
[S: workspace:/home/claw/clawcodex/skills/newsroom/trash/hussain/content_v2_1773186910166_j3pdah/state/spine.md]

### 2.4 Transition Writing (Stage 4)

**Location**: Assembly phase
**Input**: Adjacent draft sections
**Output**: Transition text between sections
**Claim tags**:
- LLM invocation: [S: workspace] inferred
- Frequency: [~model] (N-1) transitions for N sections

**Example artifact**:
[S: workspace:/home/claw/clawcodex/skills/newsroom/trash/hussain/content_v2_1773186910166_j3pdah/state/transitions.md]

### 2.5 Summary Generation (Stage 4)

**Location**: Assembly phase
**Input**: Complete article draft
**Output**: Summary/executive brief
**Claim tags**:
- LLM invocation: [S: workspace] inferred
- Purpose: High-level overview

**Example artifact**:
[S: workspace:/home/claw/clawcodex/skills/newsroom/trash/hussain/content_v2_1773186910166_j3pdah/state/summaries.md]

---

## 3. Loop & Retry Patterns

### 3.1 Current State

[~model] Based on artifact inspection:

**Retry patterns found**:
- [~model] Implicit retries in skill execution (not explicitly documented)
- [~model] No explicit timeout policies found
- [~model] No max-retry counters found in artifacts

**Loop patterns found**:
- [S: workspace] Section-by-section drafting loop (iterative)
- [S: workspace] Stage-gated progression (sequential)

**Claim tags**:
- Retry policy: [~model] Not verified in codebase
- Timeout policy: [~model] Not verified in codebase
- Max iteration bounds: [~model] Not verified in codebase

### 3.2 Recommended Loop Bounds

Based on MetaBuilder v3.6 and SoftSpot Phase 0 patterns:

```yaml
# Recommended bounds (not yet implemented)
max_draft_attempts_per_section: 2
max_assembly_attempts: 2
max_total_llm_calls_per_article: 50
timeout_per_section_draft: 120s
timeout_per_assembly_step: 60s
retry_on_validation_failure: true
```

**Claim tags**:
- Bounds proposal: [~model] Derived from Phase 0 autonomous dev specs

---

## 4. Error Handling

### 4.1 Current Error Handling

[~model] Based on artifact inspection:

**Found patterns**:
- [~model] No explicit error handling code visible in SKILL.md
- [~model] No error logs in sample runs
- [~model] No fallback mechanisms documented

**Claim tags**:
- Error handling: [~model] Not verified in repo

### 4.2 Recommended Error Handling

```javascript
// Example error handling pattern
async function generateSectionDraft(sectionCard) {
  let attempts = 0;
  const maxAttempts = 2;
  
  while (attempts < maxAttempts) {
    try {
      const draft = await llmCall({
        prompt: buildDraftPrompt(sectionCard),
        temperature: 0.7,
        maxTokens: 2000
      });
      
      // Validate draft
      if (validateDraft(draft)) {
        return draft;
      }
      
      attempts++;
    } catch (error) {
      if (error.type === 'RATE_LIMIT') {
        await sleep(backoff(attempts));
        continue;
      }
      
      if (error.type === 'CONTENT_FILTER') {
        // Log and continue to next section
        logWarning(error);
        break;
      }
      
      throw error;
    }
  }
  
  throw new MaxAttemptsExceededError(sectionCard.id);
}
```

**Claim tags**:
- Error handling pattern: [~model] Proposed based on best practices

---

## 5. Concurrency & Parallelization

### 5.1 Current State

[~model] Based on artifact inspection:

**Parallelization opportunities**:
- [~model] Section drafting could be parallelized (sections are independent)
- [~model] Source enrichment could be parallelized
- [~model] Stage transitions are currently sequential

**Current bottlenecks**:
- [~model] Sequential stage progression
- [~model] Single-threaded LLM calls

**Claim tags**:
- Concurrency model: [~model] Not verified in codebase

### 5.2 Recommended Parallelization

```javascript
// Example parallel section drafting
async function draftAllSections(sectionCards) {
  const drafts = await Promise.all(
    sectionCards.map(card => generateSectionDraft(card))
  );
  return drafts;
}
```

**Claim tags**:
- Parallelization pattern: [~model] Proposed based on independence analysis

---

## 6. Resource Management

### 6.1 Token Budgeting

[~model] Recommended token budget:

```yaml
# Token budget per article
section_draft_budget: 2000 tokens/section
spine_budget: 1000 tokens
transitions_budget: 500 tokens
summary_budget: 500 tokens
total_budget: 20000 tokens (assuming 6 sections)
```

**Claim tags**:
- Token budget: [~model] Proposed based on typical article length

### 6.2 Cost Optimization

**Recommendations**:
- Cache embeddings for worldview similarity checks
- Batch LLM calls where possible
- Use cheaper model for drafting, premium for assembly
- Implement response caching for repeated prompts

---

## 7. Monitoring & Observability

### 7.1 Metrics to Track

- [~model] LLM call count per article
- [~model] Average latency per stage
- [~model] Token usage per stage
- [~model] Success/failure rates per stage
- [~model] Retry frequency
- [~model] Timeout frequency

### 7.2 Logging Points

**Proposed logging points**:
```javascript
// Stage entry/exit logging
logStageEnter('DRAFTING', { section_count: 6 });
logStageExit('DRAFTING', { duration_ms: 120000, sections_completed: 6 });

// LLM call logging
logLLMCall({
  stage: 'DRAFTING',
  section_id: 'section_01',
  tokens_in: 1500,
  tokens_out: 1800,
  latency_ms: 4500,
  success: true
});

// Error logging
logError({
  stage: 'ASSEMBLY',
  error_type: 'TIMEOUT',
  section_id: 'section_03',
  retry_count: 2
});
```

**Claim tags**:
- Monitoring pattern: [~model] Proposed based on best practices

---

## 8. Integration Points

### 8.1 External Systems

- [S: workspace] RSS feeds (input)
- [S: workspace] APIs (input)
- [S: workspace] Distribution channels (output)

### 8.2 Internal Systems

- [S: workspace] SoftSpot harness (planned integration)
- [S: workspace] Memory system (planned integration)
- [S: workspace] Bug discovery engine (planned integration)

---

## 9. Performance Characteristics

### 9.1 Latency Profile

[~model] Estimated latencies:

```
Stage 0 (Input): 5-30s (source fetch, dedup)
Stage 1 (Pre-proc): 10-60s (LLM calls for cards)
Stage 2 (Planning): 5-30s (review, finalize)
Stage 3 (Drafting): 60-300s (6-12 LLM calls @ 10-25s each)
Stage 4 (Assembly): 30-120s (4-6 LLM calls)
Stage 5 (Output): 5-30s (format, distribution)
Total: 115-570s (2-10 minutes)
```

**Claim tags**:
- Latency estimates: [~model] Based on typical LLM response times

### 9.2 Scalability

**Current bottlenecks**:
- [~model] Sequential stage progression
- [~model] Single-threaded LLM calls

**Scaling recommendations**:
- Parallelize section drafting
- Add queue-based processing for high volume
- Implement rate limiting for external APIs

---

## 10. Verification Checklist

- [x] Pipeline stages documented
- [x] LLM call sites identified
- [x] Loop/retry patterns analyzed
- [x] Error handling assessed
- [x] Concurrency opportunities mapped
- [x] Resource management assessed
- [x] Monitoring points identified
- [x] Integration points documented

---

## 11. References

[S: workspace:/home/claw/clawcodex/skills/newsroom/SKILL.md]
[S: workspace:/home/claw/clawcodex/skills/newsroom/trash/hussain/content_v2_1773186910166_j3pdah/]
[S: workspace:/home/claw/clawd/projects/SoftSpot/phase-0-autonomous-setup.md]

**Next actions**:
1. Produce STATE_OWNERSHIP_MAP.md
2. Produce REVIEWER_AND_GUARD_MAP.md
3. Produce DRIFT_FROM_THREAD.md
4. Produce GAPS_VS_TARGET_ARCHITECTURE.md

---

*End of Runtime Map — Team 3 Audit*
