# Memory Architecture and Upgrade Path

**Status:** canonical memory doctrine
**Provenance:** source-grounded plus designed formalization

## Principle

Do not treat “memory” as one blob.
The threads clearly implied multiple layers with different authority and decay behavior.

## Layered memory model

### Layer 0 — volatile working context
Short-horizon conversation or task context.
Not authoritative.

### Layer 1 — authoritative operational ledgers
These are the primary truth stores:
- initiatives
- incidents
- promises
- tasks
- attempts
- events
- experiments
- decisions
- releases

### Layer 2 — evidence and artifact memory
Snapshots, logs, probes, diffs, generated specs, test results, screenshots, traces, source packets.

### Layer 3 — durable lessons with decay
Distilled patterns, good fixes, bad fixes, decision outcomes, evaluator findings.
Must carry:
- confidence
- applicability tags
- recency
- expiry/decay
- conflict tracking

### Layer 4 — retrieval / semantic memory
Vector or lexical retrieval over documents, artifacts, user preferences, prior work, or source materials.
Derived, not authoritative.

### Layer 5 — graph/entity memory
Relationships between users, systems, initiatives, constraints, incidents, promises, subjects, and components.
Useful for clustering and alternatives, but still not a replacement for primary ledgers.

### Layer 6 — compiled stable guidance
System cards, domain policies, ring rules, AI error catalog, decision-rights doctrine, prompt registry.
Slow-changing guidance that should be explicitly curated.

## Required stores by function

- **Operational DB**: primary shared truth for ledgers and authoritative states
- **Artifact filesystem/object store**: large evidence and generated artifacts
- **Lesson store**: JSONL/DB table with decay/conflict fields
- **Retrieval index**: vector/lexical index over approved sources
- **Graph store (later)**: optional once relationships justify it
- **Prompt registry**: curated control artifacts, not mixed with chat history

## Upgrade path

### Stage 1 — local-first minimum viable memory OS
- SQLite or Postgres for operational ledgers
- filesystem for artifacts
- JSONL/table for lessons
- light retrieval over curated docs

### Stage 2 — richer retrieval
- vector retrieval for source materials, incidents, exemplar content, code design docs
- namespace-aware filtering by system, tenant, subject, or initiative

### Stage 3 — graph/entity layer
- entity and relation modeling for cross-initiative clustering, alternatives, subject/twin management, and portfolio reasoning

### Stage 4 — replay/simulation lab
- replay past incidents
- replay deployment promotions
- replay user complaint patterns
- compare alternate repair or product strategies

## Twin memory doctrine for Scribblios and beyond

Separate:
- source materials
- compiled twin profile
- ring-specific editable guidance
- evaluation traces
- approved local adaptations

Do not let experimental performance learning silently overwrite core identity guidance.

## Memory anti-rot rule

Lessons must decay or be revalidated.
Otherwise the system becomes superstitious and overfits new problems to old patterns.
