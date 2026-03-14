# PLAN

## Milestones
- [x] M1: Diagnose the failure path and identify whether the gateway is looping.
- [x] M2: Apply service override, restart once, verify, and publish report.

## Task Graph
- task_id:
  - inspect_gateway_restart
  - owner:
    - main
  - depends_on:
    - none
  - output:
    - journal-backed diagnosis
- task_id:
  - apply_systemd_override
  - owner:
    - main
  - depends_on:
    - inspect_gateway_restart
  - output:
    - override.conf
- task_id:
  - verify_and_report
  - owner:
    - main
  - depends_on:
    - apply_systemd_override
  - output:
    - verification notes and incident report

## Verification Commands
- VERIFY_CMD:
- `systemctl --user daemon-reload`
- `systemctl --user restart openclaw-gateway.service`
- `systemctl --user status openclaw-gateway.service --no-pager -l`
- `journalctl --user -u openclaw-gateway.service --since '5 minutes ago' --no-pager`
- `curl -fsS http://127.0.0.1:18790/`

## Rollback Commands
- ROLLBACK_CMD:
- `rm -f /home/claw/.config/systemd/user/openclaw-gateway.service.d/override.conf`
- `systemctl --user daemon-reload`
- `systemctl --user restart openclaw-gateway.service`
