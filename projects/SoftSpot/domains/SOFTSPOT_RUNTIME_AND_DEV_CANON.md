# SoftSpot Runtime and Dev Canon

**Status:** canonical runtime substrate doctrine
**Provenance:** mixed; source-grounded direction plus prior repo-grounded audit carry-forward

## Current carried-forward repo-grounded picture

SoftSpot should currently be treated as:
- a thin orchestration seed
- not yet a full coding-team operating system
- likely the first runtime substrate for MetaBuilder if hardened correctly

Known carried-forward findings from prior audit:
- plugin/config boundary exists
- task queue exists
- team registry exists
- queue lifecycle tests exist
- durable state, initiative registry, worker lease logic, and full governance stack are not yet mature

## Target role

SoftSpot should become:
- durable initiative runtime
- task/attempt/event ledger substrate
- planner and supervisor execution fabric
- coding/review/testing orchestration runtime
- release and evidence collection substrate

## The crucial move

Turn SoftSpot from:
- product-shaped coding workflow engine or thin plugin seed

into:
- shared runtime kernel + domain adapters

## Shared runtime kernel should own

- initiative manifest / registry
- task registry
- attempt registry
- event ledger
- worker lease / heartbeat / reclaim
- router/orchestrator
- context builder
- judge orchestration hooks
- release and approval plumbing
- trust/status update hooks

## App adapters should own

- coding-team specialization
- OpenClaw bridge specifics
- Scribblios/content specialization
- any domain-specific evaluator rules

## Required governance stack

Every substantial change should pass through:
- planner/spec writer
- implementer
- technical verifier
- AI coding error reviewer
- founder/operator judge
- repair-debt auditor
- test architect
- release guard when promotion is involved

## Required operator-visible states

- queued
- investigating
- implementing
- awaiting-review
- blocked
- degraded
- candidate-fixed
- observing
- done

## Required invariants

1. every task belongs to an initiative
2. every attempt belongs to a task
3. every queued item reaches a terminal or still-valid leased state
4. every side-effecting transition is attributable
5. no hidden second source of truth is introduced without explicit authority rule
6. acceptance criteria and rollback note exist before promotion-relevant work is declared done

## Canonical warning

Do not universalize SoftSpot while state authority is still fuzzy.
Harden writer rules, retries, idempotency, approval semantics, and evidence logging before layering on more intelligence.
