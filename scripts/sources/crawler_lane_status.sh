#!/usr/bin/env bash
set -euo pipefail

SCRAP_PY="/home/claw/clawd/.venvs/scrapling/bin/python"

if [ -x "$SCRAP_PY" ]; then
  echo "scrapling_venv=$SCRAP_PY"
  "$SCRAP_PY" - <<'PY'
try:
    import scrapling  # type: ignore
    print('scrapling=present')
    print('scrapling_version=' + str(getattr(scrapling, '__version__', 'unknown')))
except Exception as e:
    print('scrapling=missing')
    print('scrapling_error=' + str(e)[:200])
PY
else
  echo "scrapling_venv=missing"
fi

echo "crawlee_hits"
rg -n -i "crawlee|advanced_scraper|paid_proxy|playwright_renderer" /home/claw/clawcodex/skills/newsroom -g'*.js' --max-filesize 2M 2>/dev/null | head -n 80 || true
