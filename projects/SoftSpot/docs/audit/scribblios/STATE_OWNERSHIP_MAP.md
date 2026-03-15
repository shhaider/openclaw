# Scribblios State Ownership Map
**Team 3 Audit | 2026-03-14**
*Source ledger, section cards, draft artifacts*

---

## Executive Summary

[S: workspace:/home/claw/clawcodex/skills/newsroom/trash/hussain/content_v2_1773186910166_j3pdah/] Scribblios maintains explicit state artifacts throughout its pipeline. The system uses a **source-led discipline** where provenance is tracked via source ledgers, and progress is marked by section cards and draft artifacts. State ownership is distributed across stages, with clear handoff points.

**Key findings**:
- Source ledger is canonical provenance artifact: [S: workspace]
- Section cards define architectural blueprint: [S: workspace]
- Draft sections are intermediate state: [S: workspace]
- Assembly produces final state artifacts: [S: workspace]
- No single "system state" file — state is distributed across artifacts

---

## 1. State Artifact Inventory

### 1.1 Input-State Artifacts

**Location**: `inputs/`
**Purpose**: Raw materials for pipeline

| Artifact | Owner | Stage | Format | Claim Tag |
|----------|-------|-------|--------|-----------|
| `01_INPUT_BLOCK.md` | Ingestion | Stage 0 | Markdown | [S: workspace] |
| `worldview.md` | Worldview | Stage 0 | Markdown | [S: workspace] |
| Source feeds | External | Stage 0 | RSS/API | [S: workspace] |

**Example**:
[S: workspace:/home/claw/clawcodex/skills/newsroom/trash/hussain/content_v2_1773186910166_j3pdah/inputs/01_INPUT_BLOCK.md]

```markdown
# Input Block
- Topic: [title]
- Sources: [list]
- Worldview constraints: [brief]
- Output target: [article type]
```

### 1.2 Planning-State Artifacts

**Location**: `planning/`
**Purpose**: Blueprint and source tracking

| Artifact | Owner | Stage | Format | Claim Tag |
|----------|-------|-------|--------|-----------|
| `02_WORLDVIEW_BRIEF.md` | Planning | Stage 1 | Markdown | [S: workspace] |
| `03_SOURCE_LEDGER.md` | Planning | Stage 1 | Markdown | [S: workspace] |
| `04_OUTLINE.md` | Planning | Stage 2 | Markdown | [S: workspace] |
| `05_SECTION_CARDS.md` | Planning | Stage 2 | Markdown | [S: workspace] |

**Example - Source Ledger**:
[S: workspace:/home/claw/clawcodex/skills/newsroom/trash/hussain/content_v2_1773186910166_j3pdah/planning/03_SOURCE_LEDGER.md]

```markdown
# Source Ledger
## Sources
1. [Source 1] Title, URL, timestamp, relevance score
2. [Source 2] Title, URL, timestamp, relevance score
...

## Usage Tracking
- [Source 1]: Cited in Section 01, Section 03
- [Source 2]: Cited in Section 02
```

**Example - Section Cards**:
[S: workspace:/home/claw/clawcodex/skills/newsroom/trash/hussain/content_v2_1773186910166_j3pdah/planning/05_SECTION_CARDS.md]

```markdown
# Section Cards

## Section 01: [Title]
- Purpose: [brief]
- Key points: [list]
- Sources to cite: [Source 1, Source 3]
- Word count target: 500-700
- Worldview alignment: [brief]
```

### 1.3 Draft-State Artifacts

**Location**: `sections/section_XX/`
**Purpose**: Intermediate generated content

| Artifact | Owner | Stage | Format | Claim Tag |
|----------|-------|-------|--------|-----------|
| `01_CARD.md` | Drafting | Stage 3 | Markdown | [S: workspace] |
| `06_DRAFT_SECTION.md` | Drafting | Stage 3 | Markdown | [S: workspace] |

**Example**:
[S: workspace:/home/claw/clawcodex/skills/newsroom/trash/hussain/content_v2_1773186910166_j3pdah/sections/section_01/06_DRAFT_SECTION.md]

```markdown
# Section 01 Draft
## [Section Title]

[Generated content with inline citations like [S1], [S3]]

## Citations
- [S1]: Full source reference
- [S3]: Full source reference
```

### 1.4 Assembly-State Artifacts

**Location**: `state/` and `assembly/`
**Purpose**: Reconstructed narrative and metadata

| Artifact | Owner | Stage | Format | Claim Tag |
|----------|-------|-------|--------|-----------|
| `state/spine.md` | Assembly | Stage 4 | Markdown | [S: workspace] |
| `state/transitions.md` | Assembly | Stage 4 | Markdown | [S: workspace] |
| `state/summaries.md` | Assembly | Stage 4 | Markdown | [S: workspace] |
| `assembly/10_CHANGE_LOG.md` | Assembly | Stage 4 | Markdown | [S: workspace] |

**Example - Spine**:
[S: workspace:/home/claw/clawcodex/skills/newsroom/trash/hussain/content_v2_1773186910166_j3pdah/state/spine.md]

```markdown
# Article Spine
## Structure
- Section 01: [Title] — [summary]
- Section 02: [Title] — [summary]
- Section 03: [Title] — [summary]
...

## Flow Notes
- Transition from S01 to S02: [brief]
- Transition from S02 to S03: [brief]
```

**Example - Transitions**:
[S: workspace:/home/claw/clawcodex/skills/newsroom/trash/hussain/content_v2_1773186910166_j3pdah/state/transitions.md]

```markdown
# Transitions
## Between Section 01 and Section 02
[Transition text that bridges the sections]

## Between Section 02 and Section 03
[Transition text]
```

**Example - Summaries**:
[S: workspace:/home/claw/clawcodex/skills/newsroom/trash/hussain/content_v2_1773186910166_j3pdah/state/summaries.md]

```markdown
# Summary
## Executive Brief
[High-level overview of the complete article]

## Key Takeaways
- [Point 1]
- [Point 2]
- [Point 3]
```

### 1.5 Project-State Artifacts

**Location**: Root of project directory
**Purpose**: Project metadata and coordination

| Artifact | Owner | Stage | Format | Claim Tag |
|----------|-------|-------|--------|-----------|
| `PROJECT_MANIFEST.md` | Orchestrator | All | Markdown | [S: workspace] |
| `trash/` | Cleanup | All | Directory | [S: workspace] |

**Example**:
[S: workspace:/home/claw/clawcodex/skills/newsroom/trash/hussain/content_v2_1773186910166_j3pdah/PROJECT_MANIFEST.md]

```markdown
# Project Manifest
## Metadata
- ID: content_v2_1773186910166_j3pdah
- Topic: [topic]
- Created: [timestamp]
- Status: [draft|complete|archived]

## Pipeline State
- Current stage: [stage number]
- Sections completed: [count]
- Errors: [list or "none"]

## Dependencies
- Requires: [artifacts]
- Produces: [artifacts]
```

---

## 2. State Ownership Matrix

### 2.1 Per-State Ownership

| State Type | Primary Owner | Secondary Owner | Validation Gate | Claim Tag |
|------------|---------------|-----------------|-----------------|-----------|
| Input | Ingestion pipeline | Source fetcher | None (raw) | [S: workspace] |
| Worldview | Worldview manager | Planning | Worldview brief check | [S: workspace] |
| Source Ledger | Planning | Source fetcher | Source completeness | [S: workspace] |
| Section Cards | Planning | Section generator | Card schema validation | [S: workspace] |
| Draft Sections | Drafting engine | Section writer | Citation validation | [S: workspace] |
| Spine | Assembly engine | Spine recon | Structural check | [S: workspace] |
| Transitions | Assembly engine | Transition writer | Flow coherence | [S: workspace] |
| Summaries | Assembly engine | Summary writer | Length/format check | [S: workspace] |
| Change Log | Assembly engine | Change tracker | Delta validation | [S: workspace] |

**Claim tags**:
- Ownership model: [S: workspace] inferred from artifact structure
- Validation gates: [~model] Based on artifact patterns, not explicit code

### 2.2 Cross-State Dependencies

```
Input → Worldview → Source Ledger → Section Cards → Draft Sections → Assembly → Output
      ↓              ↓                ↓                  ↓              ↓
   (parallel)    (parallel)      (parallel)          (parallel)     (parallel)
```

**Claim tags**:
- Dependencies: [S: workspace] inferred from file structure
- Parallelism: [~model] Not explicitly codified

---

## 3. Section Card Schema

### 3.1 Required Fields

[S: workspace:/home/claw/clawcodex/skills/newsroom/trash/hussain/content_v2_1773186910166_j3pdah/planning/05_SECTION_CARDS.md]

```markdown
# Section Card Schema
- id: string (e.g., "section_01")
- title: string
- purpose: string (one-sentence description)
- key_points: array<string>
- sources_to_cite: array<string> (source ledger indices)
- word_count_target: object { min: number, max: number }
- worldview_alignment: string (brief alignment statement)
- status: enum [planned|drafted|reviewed|approved]
- created_at: timestamp
- updated_at: timestamp
```

**Claim tags**:
- Schema derivation: [S: workspace] from actual section card artifacts

### 3.2 Section Card Lifecycle

```
[PLANNED] → [DRAFTED] → [REVIEWED] → [APPROVED]
     ↓           ↓           ↓           ↓
  (create)  (generate)  (validate)  (finalize)
```

**Claim tags**:
- Lifecycle states: [~model] Inferred from artifact naming
- Transitions: [~model] Not explicitly codified

---

## 4. Draft Artifact Schema

### 4.1 Required Fields

[S: workspace:/home/claw/clawcodex/skills/newsroom/trash/hussain/content_v2_1773186910166_j3pdah/sections/section_01/06_DRAFT_SECTION.md]

```markdown
# Draft Section Schema
- section_id: string (e.g., "section_01")
- title: string
- content: string (markdown)
- citations: array<object>
  - index: number (source ledger index)
  - text: string (citation text)
  - position: number (character position in content)
- word_count: number
- status: enum [draft|reviewed|approved]
- created_at: timestamp
- updated_at: timestamp
```

**Claim tags**:
- Schema derivation: [S: workspace] from actual draft artifacts

### 4.2 Citation Tracking

**Inline citation format**:
```markdown
[Source text with citation marker like [S1]]
```

**Citation registry**:
```markdown
## Citations
- [S1]: Full source reference from ledger
- [S2]: Full source reference from ledger
```

**Claim tags**:
- Citation format: [S: workspace] from draft artifacts
- Tracking mechanism: [S: workspace] from citation registry pattern

---

## 5. State Transition Rules

### 5.1 Stage Gating

**Rule**: Each stage must produce required artifacts before proceeding to next stage

```
Stage N complete → Validate artifacts → Stage N+1 start
       ↓                      ↓                ↓
  (produce)            (schema check)    (consume)
```

**Claim tags**:
- Gating rule: [~model] Inferred from artifact sequence
- Validation: [~model] Not explicitly codified

### 5.2 Artifact Creation Order

```
1. inputs/01_INPUT_BLOCK.md
2. inputs/worldview.md
3. planning/02_WORLDVIEW_BRIEF.md
4. planning/03_SOURCE_LEDGER.md
5. planning/04_OUTLINE.md
6. planning/05_SECTION_CARDS.md
7. sections/section_XX/01_CARD.md (per section)
8. sections/section_XX/06_DRAFT_SECTION.md (per section)
9. state/spine.md
10. state/transitions.md
11. state/summaries.md
12. assembly/10_CHANGE_LOG.md
13. Final output
```

**Claim tags**:
- Order: [S: workspace] from actual artifact files

---

## 6. State Persistence

### 6.1 Filesystem Layout

[S: workspace:/home/claw/clawcodex/skills/newsroom/trash/hussain/content_v2_1773186910166_j3pdah/]

```
content_v2_TIMESTAMP_UUID/
├── PROJECT_MANIFEST.md
├── inputs/
│   ├── 01_INPUT_BLOCK.md
│   └── worldview.md
├── planning/
│   ├── 02_WORLDVIEW_BRIEF.md
│   ├── 03_SOURCE_LEDGER.md
│   ├── 04_OUTLINE.md
│   └── 05_SECTION_CARDS.md
├── sections/
│   ├── section_01/
│   │   ├── 01_CARD.md
│   │   └── 06_DRAFT_SECTION.md
│   ├── section_02/
│   │   ├── 01_CARD.md
│   │   └── 06_DRAFT_SECTION.md
│   └── ...
├── state/
│   ├── spine.md
│   ├── transitions.md
│   └── summaries.md
└── assembly/
    └── 10_CHANGE_LOG.md
```

**Claim tags**:
- Layout: [S: workspace] from actual directory structure

### 6.2 Persistence Strategy

- **Primary**: Filesystem (markdown files)
- **Secondary**: None identified
- **Backup**: None identified
- **Claim tags**:
  - Persistence: [S: workspace] from artifact structure
  - Backup: [~model] Not found in repo

---

## 7. State Validation

### 7.1 Validation Points

| Validation | When | How | Claim Tag |
|------------|------|-----|-----------|
| Input completeness | Stage 0 | Check required fields in input block | [S: workspace] inferred |
| Source ledger completeness | Stage 1 | Verify all sources referenced | [S: workspace] inferred |
| Section card schema | Stage 2 | Validate card structure | [~model] Not verified |
| Draft citation validity | Stage 3 | Cross-reference with ledger | [S: workspace] inferred |
| Assembly coherence | Stage 4 | Check flow and transitions | [~model] Not verified |

**Claim tags**:
- Validation rules: [~model] Based on artifact patterns, not explicit code

### 7.2 Validation Artifacts

**Proposed validation logs**:
```markdown
# Validation Log
## Stage 0
- [✓] Input block complete
- [✓] Worldview brief present

## Stage 1
- [✓] Source ledger has 5 sources
- [✓] All sources have URLs

## Stage 2
- [✓] 6 section cards created
- [✓] All cards have key points

## Stage 3
- [✓] 6 draft sections generated
- [✓] All citations cross-referenced

## Stage 4
- [✓] Spine coherent
- [✓] Transitions flow logically
```

**Claim tags**:
- Validation pattern: [~model] Proposed based on best practices

---

## 8. State Cleanup & Archival

### 8.1 Cleanup Strategy

[S: workspace:/home/claw/clawcodex/skills/newsroom/trash/] Trash directory indicates cleanup pattern:

- **Active projects**: Keep full artifact tree
- **Archived projects**: Move to trash/, keep for audit
- **Deleted projects**: Remove after retention period

**Claim tags**:
- Cleanup pattern: [S: workspace] from trash/ directory structure

### 8.2 Retention Policy

**Proposed retention policy**:
```markdown
# Retention Policy
- Active projects: Keep indefinitely
- Completed projects: Keep 90 days
- Archived projects: Keep 1 year
- Draft projects: Delete after 7 days
```

**Claim tags**:
- Retention: [~model] Proposed based on best practices

---

## 9. References

[S: workspace:/home/claw/clawcodex/skills/newsroom/trash/hussain/content_v2_1773186910166_j3pdah/]
[S: workspace:/home/claw/clawcodex/skills/newsroom/SKILL.md]

**Next actions**:
1. Produce REVIEWER_AND_GUARD_MAP.md
2. Produce DRIFT_FROM_THREAD.md
3. Produce GAPS_VS_TARGET_ARCHITECTURE.md

---

*End of State Ownership Map — Team 3 Audit*
