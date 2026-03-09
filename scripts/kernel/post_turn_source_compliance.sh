#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "usage: $0 <project_dir>" >&2
  exit 2
fi

project_dir="$1"
missing=0

required=(TASKSPEC.md CHARTER.md PLAN.md STATE.md WORKLOG.md)
for f in "${required[@]}"; do
  if [ ! -f "$project_dir/$f" ]; then
    echo "MISSING:$f"
    missing=1
  fi
done

if [ ! -f "$project_dir/SOURCE_DOSSIER.md" ] && [ ! -f "$project_dir/RESEARCH_BUNDLE.md" ]; then
  echo "MISSING:SOURCE_DOSSIER_OR_RESEARCH_BUNDLE"
  missing=1
fi

if ! find "$project_dir" -maxdepth 4 -type f \( -iname '*provenance*' -o -name 'status.json' \) | grep -q .; then
  echo "MISSING:PROVENANCE"
  missing=1
fi

if [ "$missing" -ne 0 ]; then
  echo "NONCOMPLIANT"
  exit 1
fi

echo "COMPLIANT"
