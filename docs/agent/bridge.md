# Bridge Notes

The Cowork bridge is a thin shell interface around the local Codex CLI. It uses:

- `bridge/state/tasks/<task_id>` for canonical task state
- `bridge/queue/*` for queue markers and reports
- `projects/bridge_<task_id>` for harness-compatible task artifacts
- `output/bridge` as an additional report mirror

The bridge intentionally defaults to `codex exec` even though this host also ships `codex app-server`. The current App Server interface is experimental and lower-level than the queue contract needed for Cowork's SSH workflow. Health output still reports App Server availability so a future adapter can be added without changing Cowork's external commands.
