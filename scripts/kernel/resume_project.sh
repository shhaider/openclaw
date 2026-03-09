#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "usage: $0 <project_dir>" >&2
  exit 2
fi

project_dir="$1"

echo "PROJECT: $project_dir"
echo ""
echo "--- STATE ---"
[ -f "$project_dir/STATE.md" ] && sed -n '1,120p' "$project_dir/STATE.md" || echo "STATE.md missing"

echo ""
echo "--- NEXT OPEN PLAN ITEMS ---"
if [ -f "$project_dir/PLAN.md" ]; then
  grep -n "^- \[ \]" "$project_dir/PLAN.md" || echo "no open checklist items"
else
  echo "PLAN.md missing"
fi
