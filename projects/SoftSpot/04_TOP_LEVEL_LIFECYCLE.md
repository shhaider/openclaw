# Top-Level Lifecycle

**Status:** canonical lifecycle
**Provenance:** source-grounded with organizational refinement

## The builder lifecycle

The correct top-level lifecycle is:

**sense → ground → frame → expand → constrain → choose → spec → build → launch → observe → repair → evolve**

That builder lifecycle contains the narrower MetaSolver repair lifecycle inside it.

## Expanded form

1. **Signal intake**
   - complaint
   - friction
   - desire
   - market gap
   - opportunity
   - idea seed
   - proactive health signal

2. **Grounding**
   - identify likely referents if the signal points to prior behavior
   - retrieve candidate past events, incidents, complaints, promises, deployments, or artifacts
   - run clarifying quiz when ambiguity matters

3. **Problem framing**
   - what happened
   - what was expected
   - what contract or promise was violated
   - what desired future state exists
   - what is merely symptom versus root problem

4. **Scope routing**
   - user-scoped
   - tenant/workspace-scoped
   - cohort-scoped
   - product-global
   - vendor/platform
   - strategic / architecture
   - outside software scope

5. **Option generation**
   - local fix
   - local mitigation
   - scoped improvement
   - global improvement
   - redesign
   - replacement / migration
   - no-build / habit / process answer
   - product or business initiative

6. **Recursive expansion pass**
   - direct fix
   - generalize to broader family
   - extend to adjacent issues
   - orthogonal scan
   - simplification/deletion pass
   - strategic substitution pass
   - stop decision

7. **Initiative creation**
   - create or update Initiative record
   - attach incidents, promises, evidence, constraints, options, and decisions

8. **Specification**
   - architecture / plan
   - task graph
   - test ladder
   - rollout discipline
   - decision brief where human approval is needed

9. **Build / change execution**
   - delegate to local runtime or domain-specific workers
   - enforce reviewer stack
   - record evidence and events

10. **Launch / rollout**
    - candidate state
    - canary / green
    - promotion
    - rollback if needed

11. **Observation**
    - runtime health
    - user trust signals
    - product metrics
    - business outcome metrics
    - complaint clustering

12. **Repair and improvement**
    - local mitigation
    - local fix
    - broader system improvement
    - strategic alternative research

13. **Evolution**
    - redesign, expansion, replacement, or portfolio reprioritization

## Inner repair lifecycle

Within the broader lifecycle, MetaSolver’s inner lifecycle is:

**complaint detected → referent grounded → contract classified → scope routed → incident opened → promise recorded → mitigation/fix/elevation → verification → closure → lesson**

## Stop condition

A cycle should stop when the next proposed pass does **not** create one of:
- a cleaner invariant
- a broader reusable capability
- a meaningful adjacent capability
- a deleted component or deleted complexity
- a trust improvement
- a reduction in future incident surface

If the next pass only adds knobs, wrappers, or watchers, the system should stop expanding and either ship, defer, or redesign more centrally.
