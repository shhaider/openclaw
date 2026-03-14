# TASKSPEC

Objective: Set up two new autonomous evaluation-and-improvement lanes in the staging-only clawcodex worker: (1) GUI synthetic user testing lane, (2) Synthetic content-pipeline artifact-quality loop. These must integrate with the existing autonomous harness, benchmark suite, bridge, project_memory, project_tasks, context packs, stage contracts, specialist pipeline, and staging safety boundaries. Do not replace the current system. Extend it conservatively. Work on the current branch, not main.

Deliverables:
- Update the task project and staging repo only as needed for this bounded cycle.
- Return a JSON report matching /home/claw/clawd/bridge/schemas/result.schema.json.

Constraints:
- staging only — no production path writes
- do not replace the current system — extend it conservatively
- work on the current git branch, not main
- all experiment results must be diffable back to baseline
- no silent baseline replacement
- no uncontrolled parallel writes to same files
- bounded experimentation — no endless prompt/logic thrashing
- prefer reportable comparisons over hidden heuristics
- Stay inside /home/claw/clawd.
- Do not make host-level or production changes.

Verification:
- Run verification before reporting complete, blocked, or failed.
- Use /home/claw/clawd/scripts/kernel/verify_task.sh and /home/claw/clawd/scripts/kernel/run_review_gate.sh when practical.
- If the cycle is read-only, treat project artifact refresh as optional context hygiene rather than a blocker.

Rollback:
- Prefer reversible local edits only.
