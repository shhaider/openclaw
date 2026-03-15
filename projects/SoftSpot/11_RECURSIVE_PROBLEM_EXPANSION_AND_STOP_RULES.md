# Recursive Problem Expansion and Stop Rules

**Status:** canonical meta-problem loop
**Provenance:** source-grounded

## Why this exists

The threads explicitly developed a loop above normal repair. The aim was to bottle the way the owner and reasoning assistant kept improving an answer by asking:
- is there a more general version of this problem?
- is there an adjacent extension worth taking?
- is there an orthogonal risk or opportunity we are missing?
- what can now be simplified or removed?
- should we stop?

## Fixed pass order

### Pass 1 — solve the direct stated problem
The immediate thing must actually work.

### Pass 2 — generalize
Ask:
- what wider family of similar problems does this solve?
- can one invariant or subsystem replace multiple special cases?

### Pass 3 — extend slightly into adjacent problems
Ask:
- what nearby problems become solvable with a small extension?
- what natural next capability falls out without major complexity?

### Pass 4 — orthogonal scan
Ask:
- what would security, trust, UX, operator, business, or adversarial perspectives notice?
- what right-angle issue are we still missing?

### Pass 5 — simplification and deletion
Ask:
- what can now be removed?
- what addition was only compensating for a shallower architecture?
- are we building a machine only its inventors understand?

### Pass 6 — strategic substitution
Ask:
- are we solving the wrong problem in the wrong layer?
- should this subsystem be narrowed, wrapped, isolated, or replaced?

### Pass 7 — stop decision
Ask:
- did the last pass create real leverage?
- did it delete or prevent future work?
- is marginal gain now falling below added complexity?

## Complexity governor

Every expansion pass should score:
- new state surfaces
- new services
- new flags
- new prompts
- new watchers or reviewer roles
- new deployment steps

If complexity rises faster than leverage, stop expanding.

## Value-of-investigation controller

Not every issue deserves 7 passes.
Budget should depend on:
- blast radius
- trust damage risk
- cost of mistake
- opportunity upside
- current complexity budget
- owner preference / cost constraints

## Anti-self-deception rule

The loop must ask whether it is:
- mistaking observability for reality
- mistaking passing tests for restored user trust
- mistaking more watchers for better architecture
- hiding the problem by changing the measurement

## What counts as real leverage

Only continue if the next pass yields at least one of:
- cleaner invariant
- broader reusable capability
- meaningful adjacent capability
- deleted component or deleted complexity
- reduced incident surface
- improved trust continuity

If the next pass only yields more knobs, wrappers, monitors, or special cases, stop.
