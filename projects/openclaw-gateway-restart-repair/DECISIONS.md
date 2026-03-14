# DECISIONS

| Date | Decision | Reason | Impact | Rollback |
|------|----------|--------|--------|----------|
| 2026-03-13 | Use a systemd drop-in override instead of editing the generated unit directly | Preserves the fix across OpenClaw service rewrites while changing only the shutdown semantics | Gateway restarts now terminate the full service cgroup rather than leaving browser children behind | Remove the drop-in, reload systemd, restart the service |
