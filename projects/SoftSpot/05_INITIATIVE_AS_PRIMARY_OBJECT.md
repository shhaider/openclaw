# Initiative as the Primary Object

**Status:** canonical ontology
**Provenance:** source-grounded with formalization

## Why Initiative is primary

The threads explicitly moved away from treating complaint, incident, or task as the top-level organizing unit.

A complaint may start the process, but a complaint can turn into:
- a local user fix
- a product redesign
- a workflow improvement
- a new feature
- a new internal tool
- a new business or product initiative

The object that can hold all of those is **Initiative**.

## Definition

An Initiative is the canonical record for any meaningful change effort, whether that effort is:
- a bug repair
- a workflow improvement
- a product feature
- a subsystem replacement
- a company or department creation effort
- a content-system improvement
- a coding-runtime upgrade
- a strategic alternatives investigation

## Minimum Initiative fields

- `initiative_id`
- `title`
- `initiative_type`
- `seed_type` (complaint, friction, idea, market gap, proactive signal, strategic decision)
- `origin_summary`
- `desired_future_state`
- `stakeholders`
- `scope_level`
- `constraints`
- `current_status`
- `selected_option`
- `task_graph_refs`
- `incident_refs`
- `promise_refs`
- `experiment_refs`
- `release_refs`
- `lesson_refs`
- `decision_refs`
- `owner_human_or_system`
- `human_approval_required`
- `last_reviewed_at`

## Child objects

An Initiative can contain or link to:
- incidents
- complaints
- promises
- tasks
- attempts
- events
- experiments
- releases
- lessons
- decisions
- strategic alternatives briefs

## Why task is not enough

A task is too small because it usually cannot represent:
- the real problem
- the user or stakeholder contract
- the broader option set
- the long-term desired state
- the relationship between multiple incidents and a redesign
- the link between repairs and future strategic replacement

## Why incident is not enough

An incident is too repair-shaped. It is valuable, but it overfits to:
- failure
- outage
- regression
- trust break

MetaBuilder also needs to represent:
- greenfield idea work
- opportunity mining
- company / workflow / department building
- performance evolution and experimentation
- strategic substitution

## Canonical rule

- **Initiative is the primary shared object.**
- Incident remains a first-class feeder object.
- Tasks remain first-class execution objects.
- Promises remain first-class trust objects.
- Experiments remain first-class learning objects.

## Consequence for SoftSpot

SoftSpot should evolve from:
- queue of tasks

to:
- runtime that holds Initiatives, tasks, attempts, events, verdicts, promises, experiments, and releases

That shift is one of the most important concrete consequences of the MetaBuilder reframing.
