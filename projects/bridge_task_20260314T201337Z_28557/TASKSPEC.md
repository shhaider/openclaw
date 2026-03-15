# TASKSPEC

Objective: openclaw-gateway is down. Run: systemctl --user status openclaw-gateway.service && journalctl --user -u openclaw-gateway.service -n 50 --no-pager. Diagnose and fix it. Verify with: curl -s http://127.0.0.1:18790/

Deliverables:
- Update the task project and staging repo only as needed for this bounded cycle.
- Return a JSON report matching /home/claw/clawd/bridge/schemas/result.schema.json.

Constraints:

- Stay inside /home/claw/clawd.
- Do not make host-level or production changes.

Verification:
- Run verification before reporting complete, blocked, or failed.
- Use /home/claw/clawd/scripts/kernel/verify_task.sh and /home/claw/clawd/scripts/kernel/run_review_gate.sh when practical.
- If the cycle is read-only, treat project artifact refresh as optional context hygiene rather than a blocker.

Rollback:
- Prefer reversible local edits only.
