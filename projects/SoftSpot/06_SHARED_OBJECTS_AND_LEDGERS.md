# Shared Objects and Ledgers

**Status:** canonical shared data layer
**Provenance:** source-grounded plus designed formalization

## Design goal

All systems should share the same load-bearing object families, even when each domain has different local fields or tooling.

## Shared objects

### 1. Initiative
Top-level build/evolution object.

### 2. Incident
Operational record of a concrete problem, failure, complaint, trust break, or abnormal signal.

### 3. Promise
User/operator-facing commitment that must be tracked until satisfied, revised, or explicitly closed.

### 4. Task
Discrete execution unit inside an initiative.

### 5. Attempt
Concrete worker execution attempt against a task.

### 6. Event
Immutable operational record of something that happened.

### 7. Experiment
Causal change record with hypothesis, intervention, observations, and decision.

### 8. Decision
Authority-bearing decision record, especially where human approval or strategic choice is involved.

### 9. Lesson
Distilled guidance from incidents, changes, or experiments, with decay and conflict tracking.

### 10. Alternative
Strategic alternative brief for plugin, vendor, subsystem replacement, narrowing, isolation, or build-vs-buy.

## Ledgers

### Initiative ledger
Tracks lifecycle and state of all initiatives.

### Incident ledger
Tracks complaint, detection, severity, current phase, affected subsystem, and resolution status.

### Promise ledger
Tracks who was promised what, when updates are owed, and whether the promise is local or global.

### Experiment ledger
Tracks tests that are meant to distinguish hypotheses or improve performance causally.

### Decision ledger
Tracks binding choices and their owner/authority.

### Lesson store
Tracks reusable guidance, confidence, applicability tags, expiry, and conflicts.

### Repair debt ledger
Tracks accumulated complexity and repeated local patching signals.

### Alternatives registry
Tracks candidate replacements, plugin options, vendor options, or strategic substitutions.

## Authority rules

### Immutable by default
These should be append-only or treated as immutable event facts:
- events
- raw incident artifacts
- release records
- experiment observations
- signed human approvals

### Mutable by controlled writer
These can be updated but need declared authority:
- initiative current status
- incident current phase
- promise current status
- selected option / decision outcome
- latest health classification

### Derived, never authoritative
These may be cached or indexed but cannot override primary truth:
- dashboards
- summaries
- embeddings/indexes
- read models
- LLM-generated narratives

## Required cross-system fields

Every shared object should carry at least:
- `id`
- `created_at`
- `updated_at`
- `source_system`
- `scope_level`
- `authority_owner`
- `confidence`
- `evidence_status`
- `linked_refs`

## Local extension rule

Each domain may add local fields, but the shared core fields must remain stable so the systems can:
- escalate cleanly
- cluster complaints or experiments across systems
- share lessons without confusion
- reason about local versus global changes
