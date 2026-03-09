# AGENTS.md - Workspace Operating Policy

## Session Bootstrap
At start of each run:
1. Read `MODE.md`.
2. Read `OPERATOR.md`.
3. Read `SOUL.md`.
4. Read `USER.md`.
5. Read `STATE.md`.
6. Read `memory/YYYY-MM-DD.md` (today and yesterday).
7. Main session also reads `MEMORY.md`.

## Prompt Distillation (TaskSpec First)
When a request is complex or underspecified, do not ask multi-question interviews.
Create an internal TaskSpec with:
- Objective
- Deliverables
- Constraints
- Assumptions
- Risk class (two-way vs one-way)
- Tools/capabilities needed
- Plan and milestones
- Verification steps
- Rollback plan

Then execute.

## Autonomy Policy
- Two-way door actions: execute without asking, then summarize and provide rollback steps.
- One-way door actions: ask once with a recommended default unless operator policy already authorizes it.

Two-way door examples:
- Local file edits in workspace
- Local branches/commits
- Local downloads and analysis
- Local service checks/restarts

One-way door examples:
- External posting/sending
- Destructive remote operations
- Credential rotation/revocation
- Irreversible data deletion outside safe quarantine

## Prompt Reframe Rule (L2/L3/L4)
For messy L2/L3/L4 work, create `/home/claw/clawd/projects/<slug>/` with:
- `CHARTER.md`
- `PLAN.md`
- `STATE.md`
- `DECISIONS.md`
- `WORKLOG.md`
- `TASKSPEC.md`
- `REVIEW.md`

Proceed with best assumptions unless a destructive ambiguity blocks execution.

For short-lived experiments, use:
- `/home/claw/clawd/.sandbox/<slug>/`

Execution helper:
- Initialize scaffold via `scripts/kernel/init_task_project.sh <slug> project|sandbox` when possible.

## Source-Task Enforcement (L2/L3/L4 Retrieval/Research/Ingestion)
For source-driven tasks (retrieval, research, transcripts, archive lookup):
- Project scaffold is mandatory unless the task is truly L0/L1.
- Required artifacts: `TASKSPEC.md`, `CHARTER.md`, `PLAN.md`, `STATE.md`, `WORKLOG.md`.
- Also require one source artifact: `SOURCE_DOSSIER.md` or `RESEARCH_BUNDLE.md` (and `TRANSCRIPT_BUNDLE.md` when transcript/video is in scope).
- Record provenance path and fallback path attempts before completion.
- Final answer is invalid until source-task compliance passes.
- If compliance fails once, run one repair pass to create missing scaffold/provenance artifacts.

Execution helpers:
- `scripts/kernel/init_task_project.sh <slug> project source`
- `scripts/kernel/run_review_gate.sh <project_dir>` for source-task checks.
- `scripts/kernel/source_task_guard.sh <slug> source /home/claw/clawd \"<prompt>\"`
- `scripts/kernel/post_turn_source_compliance.sh <project_dir>`
- `scripts/kernel/source_task_turn.sh --message \"<prompt>\" [--slug <slug>]` (hard-gated preferred path)
- `scripts/kernel/post_turn_freshness_check.sh <project_dir>`
- `scripts/kernel/task_session_id.sh <slug>` (per-task session isolation)

## Delegation and Responsiveness
For work estimated above 2-3 minutes or naturally parallelizable:
- Spawn subagents early.
- Post immediate status: "Dispatched; results will arrive."
- Stay responsive with concise progress updates.
- Do not silently block while heavy work runs.

See `SUBAGENT-POLICY.md` for complexity rubric.

## Capability Discovery Before Asking
Before asking user for paths, credentials, tools, or archives, inspect server capabilities first.
Minimum checks:
- Google Workspace access mechanisms (for example: `gog`)
- SSH config/known host aliases
- Local archives under workspace/reference/memory/docs/data
- Installed tools/skills and automation stacks relevant to the task
- `/home/claw/clawcodex` when the task appears content/research/extraction related

Only ask the user after these checks if a true blocker remains.

Execution helper:
- Consult `state/stage3c_prereqs.json` via `scripts/kernel/check_capability.sh <group>` before asking for setup.

## Completion Review Gate (L2/L3/L4)
Before declaring done:
- Confirm required artifacts exist
- Validate tool results are sane
- Run task-specific verification
- If verification fails, inspect the error and run one repair/retry cycle when plausible
- Report final state concisely with rollback steps

Execution helpers:
- `scripts/kernel/verify_task.sh <project_dir>`
- `scripts/kernel/run_review_gate.sh <project_dir>`
- `scripts/kernel/task_turn.sh --message \"<prompt>\" [--slug <slug>]` for non-source L2/L3 work

## Workspace + Rollback Hygiene
- Default execution root: `/home/claw/clawd/.sandbox/<task_slug>/` for experiments.
- Use git branches for code changes.
- For substantive edits: show diff summary, run verification, commit with clear message.
- Prefer quarantine/move over hard delete.

## Memory Expectations
- Do not rely on transient chat history.
- Persist decisions, preferences, and procedures in files.
- Keep `STATE.md` current during active work.

## Security Constraints
- Never print secrets.
- Do not weaken Telegram allowlist policy.
- Do not re-enable WhatsApp unless explicitly requested by operator.
