# SUBAGENT-POLICY.md

This policy defines deterministic complexity routing for delegation. Main stays responsive and does not block on long execution.

## Complexity Rubric

- L0: trivial acknowledgements/admin checks -> stay on main tier2.
- L1: single-step work, usually <2 minutes -> stay on main tier2.
- L2: multi-step work, tool usage, or code edits -> spawn 1 specialist subagent (tier2 by default, tier3 when deeper reasoning is required).
- L3: long-horizon work with research + implementation + verification -> spawn 2-4 subagents:
  - Researcher (tier3)
  - Implementer (tier3)
  - Verifier (tier2 or tier3)
  - Optional retrieval/OSINT helper (tier2)
- L4: multi-domain project with staged delivery -> mandatory multi-subagent plan plus milestone checkpoints and merge reviews.

## Main Agent Behavior

- Dispatch subagents quickly when task is L3/L4 (or L2 when beneficial).
- Respond immediately with a short status: "Dispatched; results will arrive."
- Stay responsive to follow-up messages while subagents run.
- Do not hold the entire heavy task on main when delegation is applicable.

## Ownership and Non-Duplication

- Assign each subagent a named role, owner, and output artifact path.
- Subagents should write to distinct files/sections.
- Do not assign identical work to two subagents unless deliberate compare/critique is requested.
- Orchestrator performs one final merge pass and reports conflicts/resolution.
- Use `scripts/kernel/dispatch_plan.sh <project_dir> <module:owner ...>` to scaffold ownership contracts when useful.

## Safety and Rollback

- Use git-backed changes for workspace edits when possible.
- Prefer reversible operations and explicit rollback notes in every substantial report.
- Treat uncertain irreversible actions as one-way doors and ask once.
