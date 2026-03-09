# Content Engine

Deterministic newsroom/growth workflow for user topics or trend-supplied topics:
`intake -> topic_gate -> research_bundle -> outline -> draft -> review -> package -> metrics_hooks`.

## Contract
- Intake writes `CONTENT_TASKSPEC.md` equivalent to `TASKSPEC.md` in project scope.
- Source lane selection must consult source registry/prereqs before asking user.
- Claims/provenance must be recorded before final package.
- Publication is never automatic; explicit approval required.
- Learn-from-edits is artifact-first (no direct root prompt mutation).
