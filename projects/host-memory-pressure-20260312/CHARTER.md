# PROJECT CHARTER

## Goal
- Resolve the 2026-03-12 host memory-pressure incident safely and document the result.

## Scope In
- Incident review.
- Root and attached-disk health checks.
- Memory and swap inspection.
- Reversible user-service restarts.
- Incident documentation and rollback notes.

## Scope Out
- Destructive cleanup.
- Production data relocation.
- Remote systems or external actions.
- Secret handling beyond local presence checks.

## Success Definition
- Root and attached-disk health are confirmed.
- Swap pressure is reduced below the incident stop threshold, ideally below the warning line if safely possible.
- Exact changes and remaining attention are documented.
