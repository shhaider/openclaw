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

if ! find "$project_dir/verification" -type f -name '*.log' | grep -q .; then
  echo "MISSING_VERIFICATION_OUTPUTS"
  missing=1
fi

if find "$project_dir/verification" -type f -name '*.log' -print0 2>/dev/null | xargs -0 rg -q "NO_VERIFY_COMMANDS" 2>/dev/null; then
  echo "MISSING_VERIFY_COMMANDS"
  missing=1
fi

is_source_task="false"
if [ -f "$project_dir/TASKSPEC.md" ] && rg -qi 'Source Task:\s*(yes|true|source)' "$project_dir/TASKSPEC.md"; then
  is_source_task="true"
fi
if [ -f "$project_dir/SOURCE_DOSSIER.md" ] || [ -f "$project_dir/RESEARCH_BUNDLE.md" ] || [ -f "$project_dir/TRANSCRIPT_BUNDLE.md" ]; then
  is_source_task="true"
fi

if [ "$is_source_task" = "true" ]; then
  if [ ! -f "$project_dir/SOURCE_DOSSIER.md" ] && [ ! -f "$project_dir/RESEARCH_BUNDLE.md" ]; then
    echo "MISSING_SOURCE_ARTIFACT"
    missing=1
  fi
  if ! find "$project_dir" -maxdepth 4 -type f \( -iname '*provenance*' -o -name 'status.json' \) | grep -q .; then
    echo "MISSING_SOURCE_PROVENANCE"
    missing=1
  fi
fi

if [ "$missing" -ne 0 ]; then
  echo "REPAIR_NEEDED"
  exit 1
fi

echo "REVIEW_GATE_PASS"
