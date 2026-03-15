# Code-Ready Index

**Status:** implementation handoff index
**Provenance:** mixed; based on source direction and v3.5 audit carry-forward

## Purpose

This file lists the next implementation slices that are worth turning into actual coding packets.
It is intentionally smaller than the full canon.

## Slice 1 — SoftSpot durable initiative runtime

Needed because:
- SoftSpot is still a thin kernel seed
- MetaBuilder needs a real runtime substrate

Packet should cover:
- durable queue
- attempt table / attempt records
- worker lease / heartbeat / reclaim
- initiative registry
- initiative-to-task linkage
- event ledger
- better-sqlite3 or chosen storage contract if still current

## Slice 2 — OpenClaw complaint / promise lane

Packet should cover:
- complaint detection entry points
- referent retrieval
- short confirmation quiz
- complaint-to-contract compiler
- promise ledger hooks
- trust continuity states
- repair lane + strategic alternatives lane
- user-facing update cadence rules

## Slice 3 — SoftSpot supervisor bridge

Packet should cover:
- initiative creation from grounded problem
- task-graph generation
- Codex or worker delegation
- reviewer stack invocation
- patch_again / rollback / escalate / accept transitions

## Slice 4 — AI coding error review layer

Packet should cover:
- AI error catalog schema
- upstream task contract template
- coder self-check rubric
- downstream AI-error reviewer
- redesign triggers

## Slice 5 — release promotion and rollback discipline

Packet should cover:
- protected prod doctrine
- repair branches
- green/canary/promotion states
- rollback path
- Playwright and soak gates
- post-release watch and release debt scoring

## Slice 6 — Scribblios ring governance and feedback routing

Packet should cover:
- ring 1 / 2 / 3 update rules
- performance vs fidelity scorecard
- local vs global correction routing
- experiment record format
- drift and meaning-preservation gates

## Slice 7 — shared core schemas and authority matrix

Packet should cover:
- initiative / incident / promise / experiment objects
- field ownership
- immutable vs mutable fields
- arbitration rules if local and shared stores disagree
- stale record and idempotency policy

## Rule for coding packets

A coding packet should include only:
- execution packet
- implementation spec
- schema or contract files
- runtime protocol
- patch plan
- acceptance tests
- environment or dependency decision file if needed

Do not hand the coding model the whole philosophy pack when the task is narrow and implementation-specific.
