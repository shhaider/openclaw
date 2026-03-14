# PROJECT CHARTER

## Goal
- Resolve the `2026-03-12` host memory-pressure incident safely from local host scope, without deleting data or changing production application state blindly.

## Scope In
- Incident file review
- Root and attached-drive health verification
- User-level service inspection and reversible restarts
- Controlled swap refresh if required
- Incident reporting and rollback notes

## Scope Out
- Remote systems or external APIs
- Destructive data deletion
- Production data migration
- Service configuration changes unrelated to the incident

## Constraints
- Never disclose secrets
- Prefer reversible changes
- Favor attached-drive relocation over deletion when storage pressure is the issue
- Limit changes to local host state and user-level services

## Success Definition
- Root and attached-drive health are verified as non-issues for this incident
- Swap and available memory both settle below/above the incident warning thresholds respectively
- Exact changes and rollback steps are recorded

## Risks
- Restarting an actively used local service could cause avoidable interruption
- `swapoff/swapon` could transiently increase RAM pressure before the host stabilizes
- A live LLM workload could keep memory pressure elevated even after swap is refreshed
