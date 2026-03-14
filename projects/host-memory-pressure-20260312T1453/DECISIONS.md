# DECISIONS

| Date | Decision | Reason | Impact | Rollback |
|------|----------|--------|--------|----------|
| 2026-03-12 | Treat the incident as memory/swap pressure rather than storage pressure | `/` was 61% used and the attached volume 36% used, both well below incident thresholds | Avoided unnecessary relocation work and focused on runtime pressure | None needed |
| 2026-03-12 | Restart `openclaw-gateway.service` first | It was the heaviest long-lived user service, and its port had no active client sessions at the time of inspection | Reduced gateway RSS/swap modestly with minimal blast radius | `systemctl --user restart openclaw-gateway.service` |
| 2026-03-12 | Use `swapoff/swapon` only after confirming passwordless local sudo and sufficient headroom | Swap remained above the incident threshold after the gateway restart | Cleared residual stale swap without changing application data | `sudo swapon /swapfile` or reboot in a maintenance window if swap activation ever failed |
