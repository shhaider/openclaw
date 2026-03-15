# Existing-Product Evolution Engine

**Status:** canonical evolution layer
**Provenance:** source-grounded with formalization

## Purpose

MetaBuilder is not only a greenfield engine.
It must also govern the evolution of already-running products and systems.

## Inputs that should trigger this layer

- repeated incidents in one subsystem
- repeated user complaints after previous “fixes”
- broken trust patterns
- capability gaps discovered in live use
- workflow friction inside an otherwise working product
- excessive patch accumulation
- new plugin/vendor options that make continued upgrading questionable

## Four main outputs

### 1. Local fix
Stay local and repair within current architecture.

### 2. Global product improvement
The problem is systemic enough that the product core should change.

### 3. Redesign initiative
The architecture or control model needs a broader redesign.

### 4. Strategic replacement / migration initiative
A plugin, vendor, wrapper, isolation, narrowing, or subsystem replacement should be investigated.

## Core doctrine

**Fix now if safely possible, research better in parallel when warranted.**

That avoids both traps:
- waiting forever because a better architecture might exist
- endlessly patching a system that should really be narrowed, replaced, or wrapped

## Signals that local repair is no longer enough

- same subsystem gets 3 meaningful fixes in 7 days
- same user-facing complaint returns twice
- two or more new sources of truth appear
- compiled/runtime hot patches become routine
- reliability gain is marginal while complexity rises
- trust continues to degrade even when smoke tests pass

## Existing-product roles

The evolution engine should involve:
- local supervisor for the domain
- technical verifier
- AI-error reviewer
- founder/operator judge
- repair-debt auditor
- strategic alternatives researcher
- human decision maker when boundaries are crossed

## Strategic alternatives lane

When wider action is warranted, compare at least:
- continue upgrading current subsystem
- isolate and narrow it
- wrap it harder
- adopt plugin
- adopt external vendor/service
- replace subsystem entirely

Comparison dimensions:
- migration effort
- reversibility
- blast radius
- trust impact
- speed to user benefit
- operational burden
- long-term complexity

## Scribblios-specific evolution rule

In content systems, improvement must balance:
- performance gains
- identity fidelity
- worldview fidelity
- audience trust
- factual integrity

A better-converting system that ceases to feel like the subject is not a win.

## OpenClaw-specific evolution rule

In assistant systems, local fixes should not hide broken continuity or misleading status. Trust continuity is part of the product, not only a side concern.

## SoftSpot/software-specific evolution rule

In build systems, repeated patching without invariant restoration is itself a failure signal. The software engine should treat repair debt as input for redesign, not just as a reporting field.
