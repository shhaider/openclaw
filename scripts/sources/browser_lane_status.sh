#!/usr/bin/env bash
set -euo pipefail

echo "pinchtab_bin=$(command -v pinchtab || true)"
echo "pinchtab_dir=$([ -d /home/claw/.pinchtab ] && echo present || echo missing)"
if command -v pinchtab >/dev/null 2>&1; then
  pinchtab --version || true
  pinchtab health || true
fi

echo "playwright_node_status"
npx -y playwright --version || true

echo "playwright_py_status"
/home/claw/clawd/.venvs/scrapling/bin/python - <<'PY' 2>/dev/null || true
try:
  import playwright
  print('playwright_py=present')
except Exception:
  print('playwright_py=missing')
PY
