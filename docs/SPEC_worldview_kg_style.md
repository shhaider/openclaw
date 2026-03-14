# Worldview Knowledge Graph & Style Emulator — Implementation Specification

## Document Information

| Field | Value |
|-------|-------|
| Version | 1.0 |
| Date | 2026-03-12 |
| Author | Claude Opus 4.6 / Hussain |
| Status | Draft — Ready for Review |
| Depends On | VoiceVault (Phase 6), Wikimedia KG, Content v2 Pipeline, Clawd Software Engine |

---

## 1. Executive Summary

This specification defines the architecture for two interconnected systems that transform how the Scribblios content pipeline understands and reproduces the author's voice, worldview, and intellectual framework:

**System A — Worldview Knowledge Graph (WKG):** A structured, query-able knowledge store that maps the author's thinking processes, philosophical positions, trusted authorities, and intellectual lineage. Rather than a monolithic worldview document that grows into a book, the WKG maintains a compact "hot layer" of high-impact worldview priors loaded into every pipeline run, backed by a deep archival layer the pipeline queries dynamically when a topic overlaps stored knowledge.

**System B — Style Emulator (SE):** An enhanced version of the existing VoiceVault system that ingests archival content (blog posts, Twitter interactions, comments, podcast transcripts) to build a living model of the author's voice — not just lexical patterns but argumentative structure, epistemic posture, and rhetorical moves in context.

Both systems are designed to follow the Clawd software development pipeline methodology (spec → plan → implement → verify → repair → review → finalize) at every stage of their own development.

---

## 2. Problem Statement

### 2.1 Current State

The existing worldview document (`spec/reference/worldview.md`, 196 lines) is a static, manually-written file that captures the author's philosophical framework at a single point in time. It works well for its size but has fundamental limitations:

- **No dynamic retrieval.** The architect agent reads the entire document every time, regardless of topic relevance. A 196-line document is manageable, but the author's actual worldview is far richer.
- **No source attribution.** The worldview document states positions ("removal of harm takes precedence over gaining benefit") without linking to the archival discussions, arguments, and evidence that support those positions.
- **No trusted authority integration.** The author has specific trusted sources (Chris Masterjohn for biochemistry, Pierre Kory for long COVID, Peter McCullough/Justus R. Hope for mainstream-adjacent medicine, the Midwestern Doctor for historical health context) whose perspectives should inform the pipeline's research and framing — not as blind trust, but as preferred starting points for investigation.
- **No evolution mechanism.** The worldview document doesn't update as the author writes more. New insights from articles don't feed back.
- **No Twitter/social integration.** The author's interactions with health claims on Twitter represent real-time worldview expression — agreements, pushbacks, nuanced takes — that currently have no pathway into the system.

### 2.2 The Voice Problem

VoiceVault (Phase 6) provides excellent lexical-level style emulation: sentence rhythm, word choice, hedging rates, certainty patterns. But it currently lacks:

- **Argumentative voice.** How the author constructs arguments, sequences evidence, handles uncertainty.
- **Topic-specific voice variation.** The author may write differently about biochemistry vs. institutional critique vs. personal health journeys.
- **Contextual exemplar retrieval.** Exemplars are retrieved by topic similarity to the current section, but not by argumentative function ("here's how the author steelmans an opposing position" or "here's how the author introduces a counterintuitive claim").

### 2.3 Target State

A pipeline where:

1. The architect receives a compact worldview brief (~500 tokens) of the highest-impact priors, plus dynamic access to deeper archival knowledge relevant to the specific article topic.
2. The researcher knows the author's trusted authorities and uses them as starting points (not endpoints) for investigation.
3. The writer receives contextual exemplars matched not just by topic but by rhetorical function — "this is how the author explains a mechanism" or "this is how the author challenges institutional consensus."
4. The worldview evolves: completed articles feed back insights; Twitter interactions update epistemic positions; new archival content enriches the graph.

---

## 3. Architecture

### 3.1 High-Level Architecture

```
┌──────────────────────────────────────────────────────┐
│                 WORLDVIEW KNOWLEDGE GRAPH              │
│                                                        │
│  ┌─────────────┐  ┌──────────────┐  ┌──────────────┐ │
│  │  Hot Layer   │  │ Topic Index  │  │  Authority   │ │
│  │ (~500 tok)   │  │  (by domain) │  │   Registry   │ │
│  │ Always loaded│  │  On-demand   │  │  Per-source  │ │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘ │
│         │                 │                 │          │
│  ┌──────┴─────────────────┴─────────────────┴───────┐ │
│  │              Archive Store (SQLite)                │ │
│  │  Nodes: positions, arguments, sources, evidence   │ │
│  │  Edges: supports, contradicts, refines, cites     │ │
│  └───────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────┐
│                   STYLE EMULATOR                       │
│                                                        │
│  ┌─────────────┐  ┌──────────────┐  ┌──────────────┐ │
│  │  VoiceVault  │  │  Argument    │  │  Rhetorical  │ │
│  │  Enhanced    │  │  Pattern DB  │  │  Function    │ │
│  │  (existing)  │  │  (new)       │  │  Index (new) │ │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘ │
│         │                 │                 │          │
│  ┌──────┴─────────────────┴─────────────────┴───────┐ │
│  │           Contextual Exemplar Retrieval            │ │
│  │    Query: topic + rhetorical_function + section    │ │
│  └───────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────┘
```

### 3.2 Storage Architecture

All data lives in SQLite databases (consistent with existing VoiceVault and Wikimedia KG patterns):

**worldview_kg.db** (new database):
- `wkg_positions` — Core worldview positions with strength, domain, source_ids
- `wkg_arguments` — Expanded arguments supporting/challenging positions
- `wkg_authorities` — Trusted source registry with domains, trust levels, notes
- `wkg_evidence` — Specific evidence items (studies, anecdotes, mechanisms)
- `wkg_edges` — Relationships between nodes (supports, contradicts, refines, cites, exemplifies)
- `wkg_topic_index` — FTS index mapping topics → relevant position/argument clusters
- `wkg_hot_layer` — Curated high-impact priors for always-load context
- `wkg_twitter_signals` — Parsed Twitter interactions mapped to positions
- `wkg_evolution_log` — Track changes to positions over time (when/why a position strengthened/weakened)

**voicevault.db** (existing, extended):
- `vv_rhetorical_functions` — (new table) Tags chunks by argumentative role: steelman, mechanism_explain, counterintuitive_intro, evidence_cascade, personal_anecdote, institutional_critique, epistemic_hedge, authority_citation
- `vv_argument_patterns` — (new table) Stored argument templates extracted from archival content with topic domain tags

### 3.3 The Two-Layer Worldview System

#### Hot Layer (Always Loaded, ~500 tokens)

A curated, compact document regenerated periodically from the full graph. Contains:

- 8-12 highest-impact worldview priors (e.g., "removal of harm takes precedence over gaining benefit")
- 3-5 core epistemic principles (e.g., "the body is not stupid — symptoms are adaptive responses")
- 2-3 presentation principles (e.g., "steelman conventional explanations fairly, then identify hidden assumptions")
- Pointer instructions: "For expanded context on [domain], query the Worldview Knowledge Graph"

The hot layer is what the architect, writer, and frame editor receive in every pipeline run. It replaces the current static `worldview.md` as the default context load.

**Update frequency:** Regenerated after every 5 completed articles, or manually triggered. The regeneration is an LLM task that reads the full graph and selects the most impactful, broadly-applicable priors.

#### Deep Layer (Queried On-Demand)

The full knowledge graph, queried by topic when the pipeline detects overlap between the article subject and stored knowledge. The query interface returns:

- Relevant positions with supporting arguments
- Specific evidence items and their provenance
- Relevant authority perspectives
- Contradictions or tensions the author has noted
- Archival excerpts where the author has discussed this topic in depth

**Query trigger:** The architect agent, after receiving the research synthesis and before creating section cards, runs a WKG query with the article topic and key themes. Results are appended to the architect's context as "Author's Prior Thinking on This Topic."

### 3.4 Trusted Authority Registry

The authority registry is not a trust-blindly system. It's a "start here, verify always" system that the researcher agent uses to prioritize sources.

| Authority | Domain | Trust Level | Usage Notes | Named in Output |
|-----------|--------|-------------|-------------|-----------------|
| Chris Masterjohn | Biochemistry, nutrition, micronutrients | High — mechanism-level expertise | Use for biochemical pathways, nutrient interactions, metabolic mechanisms. Cross-reference with primary literature. | Yes |
| Pierre Kory | Long COVID, ivermectin, repurposed drugs, minerals/health | High — clinical expertise | Use for treatment protocols, clinical observations, mineral-disease connections. Note: controversial figure — always steelman opposition. | Yes |
| Midwestern Doctor (Substack: "The Forgotten Side of Medicine") | Historical context of medicine, vaccine injury, medical dissent | Medium-High — anonymous but deeply researched | Use for historical patterns, institutional critique background, forgotten medical knowledge. Do NOT name as source (anonymous). Attribute ideas to the historical evidence cited. | No — attribute to underlying evidence |
| Peter McCullough | Cardiology, COVID treatment, mainstream-adjacent medicine | High — credentialed mainstream-adjacent | Use as bridge between conventional and holistic perspectives. Represents accessible, credentialed dissent. | Yes |
| Justus R. Hope (Substack) | COVID treatment, medical freedom, evidence synthesis | Medium — synthesis and advocacy | Use for aggregated evidence and alternative treatment landscapes. Cross-reference primary sources. | Yes |

**Implementation:** The researcher agent's system prompt receives the authority registry as a structured block. When researching a topic that falls within an authority's domain, the researcher:
1. Searches that authority's published content first
2. Extracts their position and evidence
3. Cross-references with primary literature
4. Notes agreement/disagreement with the author's worldview
5. Marks source with appropriate tier in the source ledger

### 3.5 Twitter Feed Integration

The author's Twitter interactions (likes, replies, quote tweets, bookmarks) represent real-time worldview expression. The integration works through periodic ingestion:

**Ingestion Pipeline:**
1. Export Twitter data (archive download or API access via existing trends connector)
2. Filter for health/disease/medicine-related interactions
3. For each interaction, extract:
   - The claim being engaged with
   - The author's response type (agreement, disagreement, nuance, question)
   - Key phrases from the author's reply (if any)
   - The original poster's authority domain
4. Map interactions to existing WKG positions (strengthen, weaken, or create new positions)
5. Store in `wkg_twitter_signals` with timestamp, interaction type, and mapped position IDs

**Privacy:** Twitter data is processed locally. No external API calls except the initial data fetch. Stored signals are abstracted — the graph stores "author expressed agreement with mechanism X" not the raw tweet text.

**Update frequency:** Batch ingestion weekly or on-demand. Not real-time — the worldview graph represents considered positions, not hot takes.

---

## 4. Pipeline Integration Points

### 4.1 Research Phase (Phase 2)

**Current behavior:** Researcher searches broadly based on topic.

**New behavior:** Researcher receives the authority registry and:
- Searches trusted authority content for the specific topic before broader search
- Marks authority-sourced findings with a `trusted_authority` tag in research output
- Notes where authority positions align with or diverge from mainstream consensus
- Queries WKG for the author's prior thinking on this topic and includes it as research context

**File changes:** `spec/agents/02_researcher.md` — Add authority registry block and WKG query instruction to system prompt.

### 4.2 Architecture Phase (Phase 4)

**Current behavior:** Architect reads full `worldview.md` (196 lines).

**New behavior:** Architect receives:
- Hot layer (~500 tokens, always)
- WKG query results for article topic (variable, 0-2000 tokens)
- Authority registry relevant to topic domains

The architect uses WKG results to:
- Identify sections where the author has strong prior positions → mark for frame pass
- Identify sections where trusted authorities have relevant perspectives → note in DEPLOY
- Identify potential contradictions between the author's worldview and research findings → flag for explicit handling in section cards

**File changes:** `spec/agents/04_architect.md` — Replace static worldview load with hot layer + dynamic WKG query. Add WORLDVIEW_RELEVANCE field to section cards.

### 4.3 Drafting Phase (Phase 6)

**Current behavior:** Writer receives section card with voice brief.

**New behavior:** Writer receives:
- Section card (unchanged)
- Voice exemplars matched by BOTH topic similarity AND rhetorical function
- If section card has WORLDVIEW_RELEVANCE flag, writer also receives relevant WKG arguments and evidence

The style emulator's rhetorical function index means the writer gets exemplars like "here's how the author explains a biochemical mechanism" rather than just "here's a paragraph about biochemistry."

**File changes:** `lib/user_style_resolver.js` — Add rhetorical function parameter to exemplar retrieval. `phase_handlers.js` — Pass WKG query results to writer context when WORLDVIEW_RELEVANCE is flagged.

### 4.4 Frame Pass (Phase 6b)

**Current behavior:** Frame editor receives worldview document + section text.

**New behavior:** Frame editor receives:
- Hot layer (always)
- WKG deep query results specific to section topic
- Relevant archival arguments where the author has discussed this topic in their own writing

This means the frame pass has access to how the author has actually argued about similar topics before, not just their abstract philosophical positions.

**File changes:** `spec/agents/06_frame_editor.md` — Add WKG query results to context load. (Handler: `runFramePass` in phase_handlers.js, registered as `frame_pass` step.)

### 4.5 Learning Loop (Phase 10)

**Current behavior:** Learning analyst evaluates the completed article.

**New behavior:** Learning analyst additionally:
- Identifies new worldview positions expressed in the article
- Identifies refinements to existing positions
- Identifies new trusted authority citations used
- Feeds these back to the WKG ingestion pipeline as article-derived signals

**File changes:** Add `wkg_feedback` step after learning_analyst in pipeline. New function in `phase_handlers.js`.

---

## 5. Data Schemas

### 5.1 WKG Position Schema

```json
{
  "position_id": "pos_001",
  "statement": "Removal of harm should take precedence over gaining benefit",
  "domain": ["healing_framework", "general_philosophy"],
  "strength": "strong",
  "source_type": "core_belief",
  "evidence_ids": ["ev_001", "ev_002", "ev_015"],
  "argument_ids": ["arg_003", "arg_007"],
  "authority_ids": [],
  "hot_layer": true,
  "created_at": "2026-01-15T00:00:00Z",
  "updated_at": "2026-03-10T00:00:00Z",
  "evolution_notes": "Strengthened through clinical examples in articles on detox protocols"
}
```

### 5.2 WKG Authority Schema

```json
{
  "authority_id": "auth_001",
  "name": "Chris Masterjohn",
  "anonymous": false,
  "domains": ["biochemistry", "nutrition", "micronutrients", "metabolic_pathways"],
  "trust_level": "high",
  "trust_rationale": "PhD in nutritional science, mechanism-level depth, primary literature engagement",
  "named_in_output": true,
  "substack_url": null,
  "twitter_handle": null,
  "content_archive_path": "/home/claw/kb_external/substack/chris_masterjohn",
  "last_ingested": null,
  "notes": "Use for biochemical pathways, nutrient interactions. Cross-reference with primary literature."
}
```

### 5.3 Rhetorical Function Tags

```json
{
  "function_tags": [
    "steelman_opposition",
    "mechanism_explanation",
    "counterintuitive_claim_intro",
    "evidence_cascade",
    "personal_anecdote_bridge",
    "institutional_critique",
    "epistemic_hedge",
    "authority_citation_with_context",
    "historical_pattern_reveal",
    "correspondence_model_application",
    "harm_removal_argument",
    "body_intelligence_argument",
    "reframing_conventional_diagnosis"
  ]
}
```

### 5.4 Twitter Signal Schema

```json
{
  "signal_id": "tw_001",
  "tweet_id": "1234567890",
  "interaction_type": "reply",
  "topic_domain": ["vaccine_injury", "institutional_critique"],
  "claim_summary": "CDC underreporting adverse events by orders of magnitude",
  "author_response_type": "agreement_with_nuance",
  "author_key_phrases": ["reporting infrastructure itself is the problem", "not malice but structural"],
  "mapped_position_ids": ["pos_012", "pos_045"],
  "strength_signal": "reinforce",
  "timestamp": "2026-02-15T14:30:00Z"
}
```

---

## 6. Implementation Plan — Following the Clawd Pipeline

Each phase below mirrors the Clawd software engine's deterministic workflow: spec → plan → implement → verify → repair → review → finalize.

### Phase 1: WKG Database & Schema (Week 1)

**Spec:** Create `worldview_kg/` module under `skills/newsroom/` with SQLite schema, init script, and query API.

**Plan:**
- M1: Schema design + init_db.js script
- M2: CRUD operations for positions, arguments, authorities, evidence, edges
- M3: FTS topic index builder
- M4: Hot layer generator (LLM-powered curation)

**Verify:** Unit tests for all CRUD ops. Schema validation. FTS query returns relevant results.

**Deliverables:**
- `skills/newsroom/worldview_kg/data/worldview_kg.db`
- `skills/newsroom/worldview_kg/lib/db.js`
- `skills/newsroom/worldview_kg/lib/positions.js`
- `skills/newsroom/worldview_kg/lib/authorities.js`
- `skills/newsroom/worldview_kg/lib/query.js`
- `skills/newsroom/worldview_kg/lib/hot_layer.js`
- `skills/newsroom/worldview_kg/scripts/wkg_init_db.js`
- `skills/newsroom/worldview_kg/tests/wkg.unit.test.js`

### Phase 2: Archival Content Ingestion (Week 1-2)

**Spec:** Build ingestion pipelines for:
- Existing worldview.md → seed WKG positions
- Substack archives from trusted authorities → authority content store
- Author's own archival blog posts → WKG positions + VoiceVault exemplars
- Twitter archive → twitter_signals table

**Plan:**
- M1: Worldview.md parser — extract positions, principles, frameworks
- M2: Substack archive ingester — read from /home/claw/kb_external/substack/
- M3: Author archive ingester — process existing VoiceVault corpus for argumentative patterns
- M4: Twitter archive processor — filter health interactions, extract signals

**Verify:** Position count matches expected. Authority content indexed. Twitter signals mapped to positions.

**Deliverables:**
- `skills/newsroom/worldview_kg/scripts/wkg_seed_from_worldview.js`
- `skills/newsroom/worldview_kg/scripts/wkg_ingest_substack.js`
- `skills/newsroom/worldview_kg/scripts/wkg_ingest_author_archive.js`
- `skills/newsroom/worldview_kg/scripts/wkg_ingest_twitter.js`
- `skills/newsroom/worldview_kg/lib/ingest/` (shared ingestion utilities)

### Phase 3: Authority Registry & Researcher Integration (Week 2)

**Spec:** Wire authority registry into researcher agent. Modify research phase to query WKG.

**Plan:**
- M1: Authority registry data seeding (5 named authorities + structure for more)
- M2: Researcher agent prompt modification — add authority block + WKG query instruction
- M3: WKG query function callable from phase_handlers.js
- M4: Research output tagging for authority-sourced findings

**Verify:** Run research phase on test topic (e.g., "magnesium and sleep") — verify Pierre Kory and Chris Masterjohn content appears in research. Verify WKG query returns relevant author positions.

**Deliverables:**
- Modified `spec/agents/02_researcher.md`
- New `content_v2/lib/wkg_query.js` (thin wrapper around worldview_kg/lib/query.js)
- Modified `phase_handlers.js` — research step now queries WKG

### Phase 4: Rhetorical Function Tagging (Week 2-3)

**Spec:** Extend VoiceVault to tag existing chunks by rhetorical function. Build retrieval that accepts function tags.

**Plan:**
- M1: Schema migration — add `vv_rhetorical_functions` table
- M2: LLM-powered bulk tagger — process existing chunks in batches
- M3: Extend retrieval.js to accept `rhetorical_function` filter
- M4: Extend user_style_resolver.js to pass function context from section cards

**Verify:** Query "steelman_opposition" returns chunks where author steelmans. Query "mechanism_explanation" returns biochemistry explanations. Exemplar quality assessed by human review.

**Deliverables:**
- VoiceVault schema migration
- `skills/newsroom/voicevault/scripts/vv_tag_rhetorical_functions.js`
- Modified `skills/newsroom/voicevault/lib/retrieval.js`
- Modified `skills/newsroom/lib/user_style_resolver.js`

### Phase 5: Architect & Writer Integration (Week 3)

**Spec:** Replace static worldview loading with hot layer + dynamic WKG queries in architect and writer phases.

**Plan:**
- M1: Hot layer generation from seeded WKG
- M2: Architect prompt modification — hot layer + WKG query + WORLDVIEW_RELEVANCE field
- M3: Writer context modification — pass WKG results when flagged
- M4: Section card schema extension — add WORLDVIEW_RELEVANCE field

**Verify:** Run full pipeline on test article. Compare architect output with vs. without WKG. Verify writer receives relevant worldview context. Verify hot layer stays under 500 tokens.

**Deliverables:**
- Modified `spec/agents/04_architect.md`
- Modified `phase_handlers.js` (architect + writer steps)
- Generated hot layer document

### Phase 6: Frame Pass & Learning Loop Integration (Week 3-4)

**Spec:** Enhance frame pass with WKG deep context. Add learning loop feedback to WKG.

**Plan:**
- M1: Frame editor prompt modification — receive WKG deep query results
- M2: Learning loop WKG feedback function
- M3: Hot layer regeneration trigger after N articles
- M4: Evolution log tracking

**Verify:** Frame pass produces more author-aligned framing. Learning loop correctly identifies new positions. Hot layer updates reflect new learnings.

**Deliverables:**
- Modified frame editor agent prompt
- New `wkg_feedback` step in phase_handlers.js
- Hot layer regeneration script

### Phase 7: End-to-End Testing (Week 4)

**Spec:** Run complete pipeline on 3 test articles spanning different domains. Compare quality with and without WKG+SE enhancements.

**Plan:**
- M1: Test article 1 — health/nutrition topic (exercises Masterjohn/Kory authorities)
- M2: Test article 2 — institutional critique topic (exercises Midwestern Doctor, McCullough)
- M3: Test article 3 — general wellness topic (exercises worldview framework broadly)
- M4: Comparative scoring using existing testing_protocols.md framework

**Verify:** Pipeline Quality test category. Voice drift scoring. Manual review of worldview alignment. Token budget compliance.

---

## 7. Clawd Pipeline Reference — Software Development Process

This section documents the Clawd software development pipeline at `/home/claw/clawd/` for use as a process template in future development work. It is a standalone reference that can be followed without re-reading the full codebase.

### 7.1 Core Workflow

```
spec → plan → implement → verify → repair → review → finalize
```

Every task, regardless of complexity, follows this sequence. The depth of each phase scales with task complexity (L0-L4).

### 7.2 Complexity Classification

- **L0:** Trivial acknowledgement/admin check — stay on main tier2
- **L1:** Single-step work, <2 minutes — stay on main tier2
- **L2:** Multi-step work with tool usage or code edits — spawn 1 specialist subagent
- **L3:** Long-horizon with research + implementation + verification — spawn 2-4 subagents (researcher tier3, implementer tier3, verifier tier2/3)
- **L4:** Multi-domain project with staged delivery — mandatory multi-subagent plan plus milestone checkpoints and merge reviews

### 7.3 Required Artifacts (L2+)

Every L2+ task produces these artifacts in `projects/<slug>/`:

| Artifact | Purpose |
|----------|---------|
| TASKSPEC.md | Objective, deliverables, constraints, assumptions, risk class |
| CHARTER.md | Project scope and boundaries |
| PLAN.md | Milestones, tools, verification, rollback, artifact paths |
| STATE.md | Live working context (max 3KB, auto-pruned) |
| DECISIONS.md | Architectural and design decisions with rationale |
| WORKLOG.md | Chronological execution log |
| REVIEW.md | Quality/risk review before completion |

### 7.4 Execution Roles

| Role | Function |
|------|----------|
| Orchestrator | User-facing coordinator, dispatches and merges |
| Researcher | Gathers context and constraints |
| Architect | Defines module boundaries and contracts |
| Implementer | Executes code changes |
| Verifier | Runs tests/checks, records evidence |
| Reviewer | Quality/risk review before completion |
| Release Summarizer | Prepares runbook, change summary, rollback |

### 7.5 Quality Gates

Before any task is declared complete:

1. Required artifacts exist (TASKSPEC/CHARTER/PLAN/STATE/DECISIONS/WORKLOG/REVIEW)
2. Verification evidence exists (`verification/*.log` and/or output files)
3. Syntax/build/test checks pass
4. Security/safety check performed for high-risk surfaces
5. Final summary includes rollback information
6. Freshness gate: all evidence newer than run start marker

### 7.6 Safety Boundaries

- **Two-way door:** Act now, keep rollback trail
- **One-way door:** Ask once with recommended default
- **Staging only:** No production writes during development
- **Branch scoped:** Work on branches, not main
- **Diffable:** All results must be diffable back to baseline
- **Session isolation:** Each task gets its own session ID

### 7.7 Bridge Queue System

The bridge at `/home/claw/clawd/bridge/` provides queue-backed task automation:

- `queue/inbox/` — Task input queue
- `queue/active/` — Currently executing tasks
- `queue/outbox/` — Result reports
- `state/tasks/<task_id>/` — Canonical task artifacts

Commands: `cowork_submit.sh`, `cowork_status.sh`, `cowork_result.sh`, `cowork_course_correct.sh`, `cowork_pause.sh`, `cowork_resume.sh`

### 7.8 Synthetic Evaluation Lanes

- **GUI synthetic testing:** `scripts/gui/run_gui_synthetic.sh [scenario_json]`
- **Pipeline quality:** `scripts/pipeline_quality/run_pipeline_scenario.sh [scenario_json]`
- **Baseline + experiments:** `scripts/experiments/run_experiment_cycle.sh baseline|prompt-only|logic-only`
- **A/B comparisons:** `scripts/experiments/run_ab_test.sh [scenario_json] [left] [right]`

### 7.9 Applying This to Feature Development

When implementing a new feature (like the WKG), follow this process:

1. **Intake:** Convert requirements to TASKSPEC.md with objective, deliverables, constraints, risk class
2. **Plan:** Define milestones, tools, verification approach, rollback strategy
3. **Implement:** Execute milestones. For L3+ work, spawn subagents per SUBAGENT-POLICY
4. **Verify:** Run tests, syntax checks, integration tests. Record evidence.
5. **Repair:** If verification fails, inspect errors, attempt materially different workaround
6. **Review:** Quality/risk review. Check artifacts exist. Validate tool results. Multi-critic loop if complex.
7. **Finalize:** Commit, report outcome, provide rollback steps

---

## 8. Migration Plan

### 8.1 From Static Worldview to WKG

1. Parse existing `worldview.md` into WKG positions (automated, LLM-assisted)
2. Generate initial hot layer from parsed positions
3. Validate hot layer captures the same essential content as the original document
4. Update architect agent prompt to use hot layer instead of full worldview.md
5. Keep worldview.md as read-only archive — WKG is now the source of truth

### 8.2 From Basic VoiceVault to Enhanced Style Emulator

1. Run rhetorical function tagger on existing VoiceVault chunks (batch LLM process)
2. Validate tag quality with human review of sample
3. Extend retrieval API — backwards compatible, new `rhetorical_function` parameter is optional
4. Update user_style_resolver.js — rhetorical function context passed when available from section cards
5. Old exemplar retrieval still works unchanged for existing pipeline runs

### 8.3 Trusted Authority Bootstrapping

1. Seed authority registry with 5 defined authorities
2. Ingest available Substack archives from `/home/claw/kb_external/substack/`
3. Index authority content into WKG evidence store
4. Generate authority-position mappings (which authorities support which positions)
5. Wire researcher agent to use authority registry

---

## 9. Token Budget Analysis

### 9.1 Architect Context Window

| Component | Current | With WKG | Change |
|-----------|---------|----------|--------|
| Worldview document | ~800 tokens | 0 (removed) | -800 |
| Hot layer | 0 | ~500 tokens | +500 |
| WKG query results | 0 | ~1000-2000 tokens | +1500 avg |
| Authority registry | 0 | ~300 tokens | +300 |
| **Net change** | | | **+1500 tokens avg** |

This is well within the architect's context budget (currently uses ~40K of available ~200K tokens).

### 9.2 Writer Context Window

| Component | Current | With SE | Change |
|-----------|---------|---------|--------|
| Voice exemplars (topic) | ~1000 tokens | ~800 tokens | -200 |
| Voice exemplars (function) | 0 | ~500 tokens | +500 |
| WKG arguments (when flagged) | 0 | ~500-1000 tokens | +750 avg |
| **Net change** | | | **+1050 tokens avg** |

Also well within budget. Voice budget system (voice_budget.js) enforces hard caps.

### 9.3 Hot Layer Regeneration Cost

- Input: Full WKG graph dump (~5000-10000 tokens)
- Output: Curated hot layer (~500 tokens)
- Model: tier2 (Sonnet)
- Cost: ~$0.03 per regeneration
- Frequency: Every 5 articles or manual trigger
- Negligible cost impact

---

## 10. Risk Analysis

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|------------|
| WKG grows too large for efficient queries | Low | Medium | FTS indexes + topic clustering. SQLite handles millions of rows. |
| Hot layer drifts from author intent | Medium | High | Human review after regeneration. Approval gate before deployment. |
| Rhetorical function tags are low quality | Medium | Medium | Start with high-confidence tags only. Human review of sample. Iterative improvement. |
| Twitter data contains off-the-cuff opinions author doesn't want in worldview | Medium | Medium | Twitter signals have lower weight than archival positions. Author can review/remove. |
| Authority content becomes outdated | Low | Low | Periodic re-ingestion. Timestamp tracking. Freshness indicators. |
| Token budget exceeded in writer context | Low | Medium | voice_budget.js hard caps. WKG results truncated if over budget. |

---

## 11. Testing Strategy (Mirroring Content Pipeline's 6 Categories)

### 11.1 Constraint Limit Calibration
- Test hot layer at various token sizes (300, 500, 700, 1000) — measure downstream quality impact
- Test WKG query result sizes — find sweet spot between too little context and token waste

### 11.2 Researcher Mode Comparison
- Cold start (no WKG) vs. warm start (WKG + authorities) — measure source quality and relevance
- Adversarial mode: topic where author's worldview conflicts with mainstream — test if researcher still finds balanced sources

### 11.3 Pipeline Quality
- A/B test: Full pipeline with WKG vs. without — blind evaluation of output quality
- Focus metrics: worldview alignment, voice consistency, argument depth, source authority

### 11.4 Revision Pass Value
- Measure frame pass quality delta with WKG archival arguments vs. without
- Measure voice pass quality delta with rhetorical function exemplars vs. basic exemplars

### 11.5 Memory Retrieval Comparison
- Compare WKG topic query results against naive full-text search of worldview.md
- Compare rhetorical function exemplar retrieval against basic topic-only retrieval

### 11.6 Canary Section Validation
- Deliberately create a section that should trigger strong worldview framing (e.g., "autoimmunity is the body attacking itself")
- Verify WKG provides the author's reframe ("autoimmunity as controlled demolition")
- Test that the pipeline uses the reframe in the frame pass

---

## 12. File Manifest

### New Files

```
skills/newsroom/worldview_kg/
├── config/
│   └── worldview_kg.config.json
├── data/
│   └── worldview_kg.db (created by init script)
├── lib/
│   ├── db.js
│   ├── positions.js
│   ├── authorities.js
│   ├── arguments.js
│   ├── evidence.js
│   ├── edges.js
│   ├── query.js
│   ├── hot_layer.js
│   └── ingest/
│       ├── worldview_parser.js
│       ├── substack_ingester.js
│       ├── author_archive_ingester.js
│       └── twitter_ingester.js
├── scripts/
│   ├── wkg_init_db.js
│   ├── wkg_seed_from_worldview.js
│   ├── wkg_ingest_substack.js
│   ├── wkg_ingest_author_archive.js
│   ├── wkg_ingest_twitter.js
│   ├── wkg_build_hot_layer.js
│   ├── wkg_query.js (CLI)
│   └── wkg_seed_authorities.js
├── tests/
│   ├── wkg.unit.test.js
│   └── wkg.integration.test.js
└── README.md
```

### Modified Files

```
skills/newsroom/content_v2/
├── spec/agents/02_researcher.md          (+authority registry, +WKG query instruction)
├── spec/agents/04_architect.md           (+hot layer replaces worldview.md, +WKG query, +WORLDVIEW_RELEVANCE)
├── spec/agents/06_frame_editor.md       (+WKG deep query results in context)
├── phase_handlers.js                     (+WKG queries in research/architect/writer/frame steps, +wkg_feedback step)
├── lib/wkg_query.js (new)                (thin wrapper for worldview_kg query API)
└── manifest.js                           (+wkg_feedback step in PIPELINE_STEPS if applicable)

skills/newsroom/voicevault/
├── lib/retrieval.js                      (+rhetorical_function filter)
├── scripts/vv_tag_rhetorical_functions.js (new)
└── data/voicevault.db                    (+vv_rhetorical_functions table, +vv_argument_patterns table)

skills/newsroom/lib/
├── user_style_resolver.js                (+rhetorical function parameter)
└── voice_budget.js                       (no changes needed — budget enforcement already works)
```

---

## 13. Success Criteria

1. **Hot layer < 500 tokens** and captures the author's 10 most impactful worldview priors
2. **WKG query latency < 200ms** for topic-based retrieval
3. **Authority content indexed** for all 5 named authorities with domain tags
4. **Rhetorical function tags** applied to >80% of VoiceVault chunks with >70% accuracy (human-evaluated sample)
5. **Pipeline quality score** equal to or better than baseline on test articles
6. **Frame pass alignment** measurably improved — blind evaluation shows better worldview incorporation
7. **No token budget violations** — all context stays within existing limits
8. **Learning loop functional** — new article produces at least 1 WKG position update
9. **Twitter signals processed** — batch ingestion completes without errors, signals map to positions
10. **Backward compatible** — existing pipeline runs without WKG still produce identical output
