# Worklog

- 2026-03-12T06:13:00Z: Root disk reduced from 96% to 70% by relocating `~/.cache/huggingface`, `~/.local/share/pnpm`, and `~/.venvs/media-archive-stack` to the attached drive with symlinks.
- 2026-03-12T06:15:00Z: Confirmed `openclaw` CLI and `codex` CLI are the live entrypoints; legacy workspace `tools/` path is dead.
- 2026-03-12T06:20:00Z: Installed replacement host-admin scripts and repointed `server-admin-autopilot.service` / `.timer`.
- 2026-03-12T06:24:00Z: Verified real Telegram alert delivery through `openclaw message send`.
- 2026-03-12T06:26:00Z: Verified bounded real Codex wake path with attached-drive hint and clean live systemd run.
