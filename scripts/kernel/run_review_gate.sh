#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "usage: $0 <project_dir>" >&2
  exit 2
fi

project_dir="$1"
required=(TASKSPEC.md CHARTER.md PLAN.md STATE.md DECISIONS.md WORKLOG.md REVIEW.md)
missing=0

for f in "${required[@]}"; do
  if [ ! -f "$project_dir/$f" ]; then
    echo "MISSING_ARTIFACT: $f"
    missing=1
  fi
done

if ! find "$project_dir/verification" -type f -name '*.log' -print -quit >/dev/null 2>&1; then
  echo "MISSING_VERIFICATION_OUTPUTS"
  missing=1
fi

if [ "$missing" -ne 0 ]; then
  echo "REPAIR_NEEDED"
  exit 1
fi

echo "REVIEW_GATE_PASS"
