# Clawd Software Development Pipeline — Standalone Reference

**Location:** `/home/claw/clawd/`
**Last Updated:** March 12, 2026
**Purpose:** This document captures the complete Clawd software development pipeline so future sessions can follow the methodology without re-reading the entire codebase.

---

## 1. Core Workflow

```
spec → plan → implement → verify → repair → review → finalize
```

Every task, regardless of complexity, follows this sequence. The depth of each phase scales with task complexity (L0-L4).

---

## 2. Complexity Classification

| Level | Description | Agent Strategy |
|-------|-------------|----------------|
| L0 | Trivial acknowledgement/admin check | Stay on main tier2 |
| L1 | Single-step work, <2 minutes | Stay on main tier2 |
| L2 | Multi-step work with tool usage or code edits | Spawn 1 specialist subagent |
| L3 | Long-horizon with research + implementation + verification | Spawn 2-4 subagents (researcher tier3, implementer tier3, verifier tier2/3) |
| L4 | Multi-domain project with staged delivery | Mandatory multi-subagent plan + milestone checkpoints + merge reviews |

---

## 3. Required Artifacts (L2+)

Every L2+ task produces these artifacts in `projects/<slug>/`:

| Artifact | Purpose |
|----------|---------|
| TASKSPEC.md | Objective, deliverables, constraints, assumptions, risk class |
| CHARTER.md | Project scope and boundaries |
| PLAN.md | Milestones, tools, verification, rollback, artifact paths |
| STATE.md | Live working context (max 3KB, auto-pruned) |
| DECISIONS.md | Architectural and design decisions with rationale |
| WORKLOG.md | Chronological execution log |
| REVIEW.md | Quality/risk review before completion |

---

## 4. Execution Roles

| Role | Function |
|------|----------|
| Orchestrator | User-facing coordinator, dispatches and merges |
| Researcher | Gathers context and constraints |
| Architect | Defines module boundaries and contracts |
| Implementer | Executes code changes |
| Verifier | Runs tests/checks, records evidence |
| Reviewer | Quality/risk review before completion |
| Release Summarizer | Prepares runbook, change summary, rollback |

---

## 5. Quality Gates

Before any task is declared complete:

1. Required artifacts exist (TASKSPEC/CHARTER/PLAN/STATE/DECISIONS/WORKLOG/REVIEW)
2. Verification evidence exists (`verification/*.log` and/or output files)
3. Syntax/build/test checks pass
4. Security/safety check performed for high-risk surfaces
5. Final summary includes rollback information
6. Freshness gate: all evidence newer than run start marker

---

## 6. Safety Boundaries

- **Two-way door:** Act now, keep rollback trail
- **One-way door:** Ask once with recommended default
- **Staging only:** No production writes during development
- **Branch scoped:** Work on branches, not main
- **Diffable:** All results must be diffable back to baseline
- **Session isolation:** Each task gets its own session ID

---

## 7. Bridge Queue System

The bridge at `/home/claw/clawd/bridge/` provides queue-backed task automation:

### Queue Structure
- `queue/inbox/` — Task input queue
- `queue/active/` — Currently executing tasks
- `queue/outbox/` — Result reports
- `state/tasks/<task_id>/` — Canonical task artifacts

### Commands
- `cowork_submit.sh` — Submit a new task
- `cowork_status.sh` — Check task status
- `cowork_result.sh` — Retrieve task results
- `cowork_course_correct.sh` — Mid-flight course correction
- `cowork_pause.sh` — Pause a running task
- `cowork_resume.sh` — Resume a paused task

---

## 8. Synthetic Evaluation Lanes

- **GUI synthetic testing:** `scripts/gui/run_gui_synthetic.sh [scenario_json]`
- **Pipeline quality:** `scripts/pipeline_quality/run_pipeline_scenario.sh [scenario_json]`
- **Baseline + experiments:** `scripts/experiments/run_experiment_cycle.sh baseline|prompt-only|logic-only`
- **A/B comparisons:** `scripts/experiments/run_ab_test.sh [scenario_json] [left] [right]`

---

## 9. Session Bootstrap

When an agent starts a session, it reads (in order):
1. `MODE` — Current operating mode
2. `OPERATOR.md` — Execution contract and delegation rules
3. `SOUL.md` — Agent personality/constraints (if present)
4. `USER.md` — User preferences and context
5. `STATE.md` — Current project state
6. `memory/` — Persistent memory store

---

## 10. Autonomy Policy

- **Two-way doors** (reversible): Act autonomously, log the decision
- **One-way doors** (irreversible): Ask user once with recommended default, then proceed
- Source-task enforcement: only do work that traces back to a TaskSpec
- Completion review gate: every task goes through REVIEW.md before finalization

---

## 11. Applying This to Feature Development

When implementing a new feature, follow this process:

### 11.1 Intake
- Convert requirements to TASKSPEC.md
- Include: objective, deliverables, constraints, assumptions, risk class
- Classify complexity (L0-L4)

### 11.2 Plan
- Define milestones with specific deliverables per milestone
- Identify tools and dependencies
- Define verification approach
- Plan rollback strategy
- Create artifact paths

### 11.3 Implement
- Execute milestones sequentially
- For L3+ work, spawn subagents per SUBAGENT-POLICY:
  - Researcher subagent (tier3) for context gathering
  - Implementer subagent (tier3) for code changes
  - Verifier subagent (tier2/3) for testing
- Update STATE.md and WORKLOG.md as you go
- Record decisions in DECISIONS.md

### 11.4 Verify
- Run tests, syntax checks, integration tests
- Record evidence in `verification/*.log`
- Ensure all deliverables exist and match spec

### 11.5 Repair
- If verification fails, inspect errors
- Attempt materially different workaround (don't just retry)
- Document repair attempts in WORKLOG.md

### 11.6 Review
- Quality/risk review
- Check all required artifacts exist
- Validate tool results
- Multi-critic loop if task is complex
- Write REVIEW.md

### 11.7 Finalize
- Commit changes to branch
- Report outcome (success/partial/blocked)
- Provide rollback steps
- Update STATE.md to reflect completion

---

## 12. Key File Locations

```
/home/claw/clawd/
├── engines/software/
│   ├── ENGINE.md          — Core workflow definition
│   ├── PHASES.md          — 7 phases detailed
│   ├── ROLES.md           — 7 roles detailed
│   ├── QUALITY_GATES.md   — Gate criteria
│   ├── STATE_SCHEMA.json  — State JSON schema
│   └── DEFAULTS.json      — Default configuration
├── bridge/
│   ├── README.md          — Bridge system documentation
│   ├── queue/             — inbox/active/outbox
│   └── state/tasks/       — Per-task artifacts
├── projects/              — Active task projects
├── agents/                — Agent configurations
├── scripts/
│   ├── kernel/            — task_turn.sh, verify_task.sh
│   ├── gui/               — GUI synthetic testing
│   ├── pipeline_quality/  — Pipeline quality scenarios
│   └── experiments/       — A/B testing framework
├── AGENTS.md              — Full operating policy
├── OPERATOR.md            — Execution contract
├── TASK_CONTROLLER.md     — TaskSpec pattern
├── SUBAGENT-POLICY.md     — Complexity rubric + delegation
├── PROMPT_OS.md           — Prompt engineering standards
├── COMPLETION_REVIEW.md   — Review gate protocol
└── CAPABILITY_DISCOVERY.md — Tool/capability discovery
```

---

## 13. Configuration Defaults

From `DEFAULTS.json`:
- `workspace_root`: `/home/claw/clawd`
- `default_model_tier`: `t2`
- `review_mode`: `review-gate-required`
- `freshness_gate`: `true`
- `session_isolation`: `true`

---

*This reference captures the state of the Clawd pipeline as of March 12, 2026. If the pipeline evolves, update this document rather than re-reading the full codebase.*
