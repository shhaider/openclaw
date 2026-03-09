# Software Quality Gates
- Required artifacts exist: TASKSPEC/CHARTER/PLAN/STATE/DECISIONS/WORKLOG/REVIEW.
- Verification evidence exists for this run (`verification/*.log` and/or output files).
- Syntax/build/test checks pass when applicable.
- Security/safety check performed for high-risk surfaces.
- Final summary includes: files changed, commands run, verification run, rollback.
- Freshness gate: artifacts must be newer than run start marker.
