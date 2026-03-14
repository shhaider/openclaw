# PLAN

## Milestones
- [x] M1: Read incident and capture current root, attached-drive, and memory/swap baseline
- [x] M2: Identify the dominant memory/swap sources and safe relocation candidates
- [x] M3: Apply the smallest reversible remediation that clears the incident
- [x] M4: Verify thresholds and write incident notes

## Task Graph
- task_id:
  - owner: main
  - depends_on:
  - output: current health snapshot and repair plan
- task_id: inspect-services
  - owner: main
  - depends_on: task_id
  - output: idle/heavy service list with memory and swap attribution
- task_id: inspect-home
  - owner: delegated explorer
  - depends_on: task_id
  - output: heavy home artifacts and relocation safety notes
- task_id: remediate
  - owner: main
  - depends_on: inspect-services
  - output: gateway restart and, if still needed, swap reset
- task_id: report
  - owner: main
  - depends_on: remediate
  - output: project artifacts and incident summary

## Executed Remediation
- `systemctl --user restart openclaw-gateway.service`
- `sudo swapoff /swapfile && sudo swapon /swapfile`

## Outcome
- No data was moved to the attached drive because storage was not the active constraint.
- After stabilization, available memory rose above the incident warning line and swap fell below it.

## Verification Commands
- VERIFY_CMD: df -h / /mnt/HC_Volume_104749342
- VERIFY_CMD: free -m
- VERIFY_CMD: swapon --show
- VERIFY_CMD: systemctl --user show openclaw-gateway.service -p ActiveEnterTimestamp -p ExecMainPID -p MemoryCurrent -p MemorySwapCurrent
- VERIFY_CMD: ss -tpn '( sport = :3000 or sport = :3333 or sport = :4010 or sport = :5173 or sport = :13000 or sport = :18790 )'

## Rollback Commands
- ROLLBACK_CMD: systemctl --user restart openclaw-gateway.service
- ROLLBACK_CMD: sudo swapon /swapfile
