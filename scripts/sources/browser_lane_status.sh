#!/usr/bin/env bash
set -euo pipefail

echo "pinchtab_bin=$(command -v pinchtab || true)"
echo "pinchtab_dir=$([ -d /home/claw/.pinchtab ] && echo present || echo missing)"
if command -v pinchtab >/dev/null 2>&1; then
  pinchtab --version || true
fi

echo "playwright_status"
npx -y playwright --version || true
