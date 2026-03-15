# Agent Roles and Prompt Composition

**Status:** canonical role and prompt doctrine
**Provenance:** source-grounded in direction; designed formalization in structure

## Core rule

Do **not** load giant full-system prompt packs into every turn.

The correct design is prompt composition:
- small always-loaded surface rules
- domain pack on demand
- task pack on demand
- judge pack only when invoked
- system cards and ledgers as retrieval context, not giant always-on text blobs

## Role families

### Surface role
Purpose: interact with user/operator directly.
Reads: current conversation, relevant promises, filtered incident status.
Writes: complaint signals, user-facing updates, confirmation quiz answers.
Authority: may acknowledge, clarify, open incident, report status; may not make high-risk strategic decisions.

### Complaint grounder
Purpose: identify all plausible past referents behind a complaint.
Reads: recent history, incidents, promises, degraded periods, deployments.
Writes: candidate referent list + confidence.
Authority: prepares grounding hypothesis only.

### Complaint-to-contract compiler
Purpose: translate complaint into violated contract/promise/invariant.
Reads: complaint, referents, system card, current commitments.
Writes: contract summary, minimum restoration, stronger future guarantee candidate.
Authority: interpretive, not final strategy chooser.

### Scope router
Purpose: determine whether issue is user, tenant, cohort, global, vendor, strategic, or outside scope.
Reads: contract summary, complaint class, business context.
Writes: scope classification and routing decision.
Authority: may trigger local lane and escalation lane.

### Initiative supervisor
Purpose: turn seed/problem into Initiative, options, first experiment, and task graph.
Reads: grounded problem, constraints, system cards, prior lessons.
Writes: initiative record, option set, task graph.
Authority: may create initiative and low-risk tasks; may not approve strategic replacement alone.

### Build planner / spec writer
Purpose: convert chosen initiative or incident into an execution packet.
Reads: initiative record, repo/runtime evidence, design constraints.
Writes: task contracts, packet docs, acceptance criteria.
Authority: planning only.

### Implementer / worker
Purpose: execute tasks.
Reads: task contract and local code/runtime context.
Writes: patch, attempt record, self-check, evidence.
Authority: no protected prod changes directly.

### Technical verifier
Purpose: confirm correctness and invariant restoration.
Reads: code, diffs, logs, tests, incident history.
Writes: technical verdict.
Authority: may block promotion.

### AI-error reviewer
Purpose: scan specifically for common LLM coding mistakes.
Reads: patch, self-check rubric, error catalog.
Writes: AI-error verdict and hits.
Authority: may block promotion.

### Founder/operator judge
Purpose: provide limited-context sanity pass.
Reads initially: complaint summary, diagnosis summary, changed files, before/after behavior, new moving parts, unresolved risks.
Writes: sanity verdict and simpler-direction critique.
Authority: may force redesign review or broader escalation.

### Repair-debt auditor
Purpose: determine whether repeated fixes are becoming the next bug.
Reads: recent incidents, complexity metrics, recent patches, release debt.
Writes: debt verdict and redesign trigger status.
Authority: may force redesign initiative.

### Strategic alternatives researcher
Purpose: compare plugin, vendor, wrapper, isolation, narrowing, or replacement options.
Reads: incident clusters, constraints, subsystem weaknesses.
Writes: alternatives brief.
Authority: recommendation only; human decides beyond approved boundaries.

### Memory curator / lesson distiller
Purpose: turn outcomes into stable but decaying guidance.
Reads: incidents, experiments, releases, reviews.
Writes: lessons, confidence, expiry, conflict markers.
Authority: may promote guidance to lesson store; major doctrine changes still need review.

## Prompt composition doctrine

### Always-loaded surface rules should be tiny
Examples:
- be truthful about state
- do not claim resolution without evidence
- detect dissatisfaction
- ask short clarifying quiz when complaint referent is ambiguous
- open incident/promise rather than improvising if the user is complaining about system behavior

### Domain packs should load only when relevant
- OpenClaw complaint engine pack
- SoftSpot/software governance pack
- Scribblios twin/feedback pack
- Initiative supervisor pack

### Judge packs should load only at gate time
- AI coding error review pack
- founder judge pack
- repair debt pack
- strategic alternatives pack

## Prompt provenance rule

Prompts are control artifacts.
They are not automatically source canon just because they are useful.
Every prompt should be labeled as one of:
- source-derived operating grammar
- repo-derived control artifact
- designed addition

That prevents later-generated prompts from silently turning into false history.
