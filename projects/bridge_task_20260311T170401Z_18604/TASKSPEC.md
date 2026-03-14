# TASKSPEC

Objective: Inspect the bridge config and return a discovery-only summary.

Deliverables:
- Update the task project and staging repo only as needed for this bounded cycle.
- Return a JSON report matching /home/claw/clawd/bridge/schemas/result.schema.json.

Constraints:
- Do not modify product code.
- Stay inside /home/claw/clawd.
- Do not make host-level or production changes.

Verification:
- Run verification before reporting complete, blocked, or failed.
- Use /home/claw/clawd/scripts/kernel/verify_task.sh and /home/claw/clawd/scripts/kernel/run_review_gate.sh when practical.

Rollback:
- Prefer reversible local edits only.
