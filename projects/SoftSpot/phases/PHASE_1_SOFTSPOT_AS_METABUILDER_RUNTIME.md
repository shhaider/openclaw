# Phase 1 — SoftSpot as MetaBuilder Runtime

## Goal

Turn SoftSpot from thin orchestration seed into the first durable initiative runtime.

## Core work

1. durable queue and attempt persistence
2. worker lease / heartbeat / reclaim
3. initiative registry
4. initiative-to-task linkage
5. event ledger
6. authority and state precedence rules
7. reviewer hooks and first governance stack
8. operator-visible state model
9. first experiment record support

## Why this phase comes first

Because the owner’s original problem was not purely “repair OpenClaw.”
It was “stop relaying structured reasoning between chat model and code executor by hand.”
A durable runtime substrate is the shortest path to bottling that loop.

## Required proof

- restart durability
- no duplicate active claims without reclaim
- task belongs to initiative
- event completeness for state-changing actions
- reviewer and verdict data can be stored and queried

## Exit gate

Phase 1 exits only when SoftSpot can reliably serve as:
- initiative runtime
- task/attempt/event store
- orchestration substrate for later supervisor bridge work
