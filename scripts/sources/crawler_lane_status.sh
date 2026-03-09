#!/usr/bin/env bash
set -euo pipefail

echo "scrapling_py_import"
python3 - <<'PY'
try:
    import scrapling  # type: ignore
    print("scrapling=present")
except Exception:
    print("scrapling=missing")
PY

echo "crawlee_hits"
rg -n -i "crawlee|advanced_scraper|paid_proxy|playwright_renderer" /home/claw/clawcodex/skills/newsroom -g'*.js' --max-filesize 2M 2>/dev/null | head -n 80 || true
