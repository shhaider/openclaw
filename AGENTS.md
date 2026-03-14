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
8. All sessions read `GLOBAL_LEARNINGS.md` — lessons that apply to everything.
9. All sessions read `/home/claw/clawd/projects/INDEX.md` — prevents orphan specs/todos.
10. All sessions read `/home/claw/clawd/COMMITMENTS.md` — promises must have wake mechanisms.

## Long Message Parse-First Policy
For any message containing 5+ distinct topics, questions, or action items:
1. BEFORE replying, parse the message into a numbered todo list
2. Write it to `/home/claw/clawd/projects/msg-<MSGID>-todos.md` (use message_id from metadata if available, else timestamp)
3. Structure it as: ANSWER NOW | DO NOW | BUILD/DESIGN | ROADMAP UPDATES | PROCESS CHANGES
4. Reference the file in the reply so the user knows everything was captured
5. Work through items in priority order — immediate questions first, then actions, then project items
This prevents items in long messages from being missed or silently dropped.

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

**Scribblios Research Default (operator preference):**
- For big project planning research (architecture decisions, multi-week builds, vendor/benchmark comparisons), route the research through Scribblios when feasible.
- Compare Scribblios research output vs a standard LLM deep-research pass; if quality is not materially better, treat it as a Scribblios deficiency and file a task to improve Scribblios.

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

## Control Plane Isolation (Mandatory)
For cron, watchdog, orchestration, and other background autonomy jobs:
- Keep required control-plane jobs enabled. Do not disable them as the first response to live-session slowdown.
- Classify scheduled jobs before editing them: internal control-plane/background jobs are not the same as explicit user-facing scheduled automation.
- First isolate the control plane: no background job may bind to, reuse, summarize into, or write into `agent:main:main`.
- Internal control-plane/background jobs must use isolated sessions, light context, `delivery.mode: "none"`, and no explicit session key or label targeting the live scratchpad.
- User-facing scheduled automation requires explicit operator intent and clearly declared delivery/transcript behavior before creation.
- User-visible findings flow only through `/home/claw/clawd/watchdog-relay.md` and `/home/claw/.openclaw/workspace/runtime/control_state.json`, never directly into the live transcript.
- If a background audit needs to inspect the live transcript, it must do so read-only via session files or history tools and must never post its audit output back into that transcript.
- When the live direct session degrades: preserve the control plane, rotate or reset the live session, tighten compaction/reset/retention settings, and record machine-readable recovery state before considering any disablement.
- Telegram and WebChat intentionally share one direct scratchpad. Do not split DM scope unless the operator explicitly requests it.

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

## Anti-Hallucination Policy

### Tier 0 — Inline Epistemic Tagging (always on)
See SOUL.md § Epistemic Discipline. Every factual claim requires [S: source] or [~model].
Action claims require artifact proof before being stated as complete.

### Tier 1 — Self-Audit Pass (always on for factual responses)
Before sending any response that contains factual assertions:
1. Mentally enumerate every factual claim in the draft.
2. For each claim: is it sourced from a tool call in THIS session, or is it model knowledge?
3. If any important claim is model-knowledge only and the question is accuracy-sensitive: run `web_search` before sending, then cite the result.
4. Tag remaining unverified claims with `[~model]`.
This is not optional — do it silently before every factual reply.

### Tier 2 — Async Verification Watchdog
After sending any response with factual claims (especially statistics, version numbers, named facts, citations, or action-completion claims):
- Load skill: `skills/factcheck/SKILL.md`
- Spawn a Tier 2 watchdog subagent using the template in `skills/factcheck/prompts/tier2_watchdog.md`
- The watchdog independently searches for evidence for each claim (does NOT trust my citations — verifies them separately)
- Watchdog posts a verification report to Telegram (chat 6313999288) when done
- If the watchdog is silent, all claims passed. If it posts, read and acknowledge.
Trigger: any response with 2+ factual claims, or any response where a cited source was used.

### Tier 4 — Background Research Verifier (non-blocking, on-demand)
For important factual questions where accuracy matters:
1. Give an immediate COMPLETE best-effort answer (not a stub — a real, useful answer).
2. Immediately spawn a Tier 4 research subagent using `skills/factcheck/prompts/tier4_research.md`, passing both the question AND the immediate answer.
3. The subagent researches independently and posts to Telegram ONLY if it finds substantial differences from the immediate answer. Silent if confirmed.
4. Tell user: "📚 Running background verification — will flag if I find something substantially different."
Trigger: user uses `/research` prefix, or question involves current events / important factual decisions.

### Tier 5 — Verified Pipeline (non-blocking, on-demand)
For high-stakes factual outputs (reports, research summaries, decisions with real consequences):
1. Give an immediate COMPLETE best-effort answer (not a stub — a real, useful answer).
2. Spawn a Tier 5 pipeline subagent using `skills/factcheck/prompts/tier5_pipeline.md`, passing the question AND immediate answer.
3. Pipeline runs Researcher → Writer → Critic, then posts to Telegram ONLY if it finds substantial differences. Silent if confirmed.
4. Tell user: "🔬 Running full verification pipeline — will flag if findings differ substantially."
Trigger: user uses `/deep` prefix, or output will be acted on in an important context.
