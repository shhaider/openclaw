# Decisions

- Use user-level systemd timer/service rather than cron.
- Keep host-admin runtime/logs/state on `/mnt/HC_Volume_104749342/openclaw-data/host-admin-codex`.
- Use `openclaw message send --channel telegram` for alerts.
- Use `codex exec` directly for host repair wakeups, with an explicit attached-drive hint in the prompt.
