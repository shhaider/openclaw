# CHARTER — MetaSolver OS / MetaOS

## Why
We have multiple agent-driven systems (OpenClaw runtime, Scribblios content engine, software-dev engine) that each contain local reviewers, prompts, workflows, and patch loops — but they lack a unified, auditable **meta-level control plane**.

## What we are building
A federated MetaOS:
- shared meta-solver core
- local supervisor per domain
- embedded self-checks
- shared judges/review/testing ladder
- explicit human escalation gates for architectural/policy decisions

This charter’s focus is the **shared ledger + protocol layer** that every domain supervisor will use.

## Non-goals (for Phase 0)
- Rewriting domain engines
- Shipping large new UIs
- Migrating to a new database

## Success
- Every major complaint/incident can be grounded, classified, scoped, mitigated, repaired, verified, escalated, and learned-from using a consistent artifact trail.
