# Scope, Authority, and Decision Rights

**Status:** canonical control and escalation doctrine
**Provenance:** source-grounded with formalization

## Why this file exists

The threads repeatedly made two points:
1. not every complaint should change the whole product
2. current constraints or architecture choices should not be treated as sacred; some decisions must escalate to humans

## Scope levels

Every issue, complaint, or initiative must be routed into one or more of:
- **user-scoped**
- **tenant/workspace-scoped**
- **cohort-scoped**
- **global product-scoped**
- **vendor/platform-scoped**
- **strategic/company-scoped**
- **outside software scope**

## Default scope rules

### User-scoped
Use when the problem is specific to one user’s settings, experience, style, or local workflow.

Examples:
- local content voice adjustments
- user-specific OpenClaw defaults
- scoped feature flags or workflow tweaks

### Tenant/workspace-scoped
Use when the issue affects one company, workspace, or tenant policy but should not change the global product yet.

### Cohort-scoped
Use when the issue may affect a segment or rollout cohort.

### Global product-scoped
Use when the core product contract or architecture is implicated.

### Vendor/platform-scoped
Use when the issue is fundamentally tied to an upstream provider or external dependency.

### Strategic/company-scoped
Use when the issue becomes a product direction, architecture replacement, pricing, policy, legal, or brand decision.

### Outside software scope
Use when software can only partially help and a human process/policy decision is required.

## Decision-rights matrix

### Autonomous system may decide
- open incidents
- open promises
- run referent retrieval and quiz
- apply reversible local mitigations
- create repair branches
- run validation and canary work
- make scoped user/tenant improvements within approved boundaries
- escalate to humans with concise decision brief
- research alternatives without committing to them

### Human must decide
- product scope expansion
- architecture replacement
- vendor adoption or migration
- global policy or pricing changes
- major trust/brand changes
- production approval for high-risk cutovers
- permanent widening of autonomy boundaries

### Mixed / parallel lane
These should often run in parallel:
- local fix or mitigation within current authority
- research or escalation about broader architectural alternatives

## Constraint registry doctrine

Every major constraint should record:
- origin
- rationale
- owner
- date adopted
- last validated date
- hardness level (`hard`, `soft`, `historical`, `temporary`)
- negotiability score

### Canonical rule

**Respect constraints operationally; do not mistake them for permanent strategy.**

That prevents the system from treating earlier architectural choices as untouchable dogma.

## Escalation brief standard

Whenever the system escalates, it should produce a short decision-ready brief:
- what the user or operator complained about
- which concrete instances are likely involved
- what contract was broken
- what we fixed already
- what remains unresolved
- why this now exceeds safe autonomous authority
- recommendation A / B / C
- what happens if no decision is made yet
