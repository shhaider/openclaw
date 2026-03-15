# Shared Core vs Domain Supervisors

**Status:** canonical architecture split
**Provenance:** source-grounded

## The correct answer

Do not build:
- three disconnected meta-solvers
nor
- one giant omniscient super-agent that directly runs everything

Build:
- one **shared MetaBuilder/MetaSolver core**
- one **local supervisor per domain/system**
- lightweight **embedded guards** inside each runtime/pipeline
- one **strategic governance layer** above all of them

## Shared core responsibilities

The shared core should own:
- shared objects and ledgers
- complaint / contract / promise doctrine
- decision-rights matrix
- lessons with decay
- repair debt and complexity budgets
- strategic alternatives registry
- experiment governance
- release doctrine
- stop rules and recursive expansion logic
- prompt composition doctrine
- memory model

## Local supervisor responsibilities

### OpenClaw local supervisor
Owns:
- complaint grounding in assistant/runtime context
- promise lifecycle in user-facing assistant flows
- liveness and degraded-safe logic
- repaird / Codex / supervisor bridge behavior
- runtime-specific health signals and safe modes

### SoftSpot / software-dev local supervisor
Owns:
- initiative-to-task runtime
- worker dispatch and attempt management
- coder/verifier/reviewer orchestration
- AI coding error defense
- release and rollback execution discipline
- evidence collection for implementation work

### Scribblios local supervisor
Owns:
- ring-based identity governance
- feedback routing into local versus global adaptation
- meaning preservation and worldview protection
- performance experiments with identity constraints
- content pipeline drift and evaluator discipline

## Embedded guards

These live inside the systems themselves for immediate quality control.

Examples:
- OpenClaw: liveness, no-reply, duplicate-note, control-state consistency, safe-mode trigger
- SoftSpot: idempotency, lease expiry, attempt completeness, task contract enforcement
- Scribblios: voice fidelity, factuality, worldview alignment, ring-rule compliance, packaging completeness

## Strategic governance layer

This layer asks:
- should we keep upgrading this subsystem?
- should we narrow, wrap, or replace it?
- is this a local fix or a product/company initiative?
- is current architecture still the right substrate?

## Canonical interaction model

- Embedded guards emit signals
- Local supervisor interprets domain-specific meaning
- Shared core stores truth and applies cross-system doctrine
- Strategic governance escalates broad questions
- Human decision makers decide where autonomy should stop
