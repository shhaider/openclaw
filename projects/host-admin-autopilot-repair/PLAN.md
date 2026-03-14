# Plan

1. Fix root disk pressure by relocating low-risk heavy paths to the attached drive with symlinks.
2. Build host-admin remediation, Telegram alert, and Codex wake scripts.
3. Repoint the broken user-level autopilot unit/timer to the new script and attach an env file.
4. Run smoke tests with fake binaries, then real Codex and Telegram smoke checks.
5. Verify service/timer health and record outputs.
