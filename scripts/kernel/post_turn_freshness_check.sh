#!/usr/bin/env bash
set -euo pipefail
if [ $# -lt 1 ]; then
  echo "usage: $0 <project_dir>" >&2
  exit 2
fi
project_dir="$1"
marker="$project_dir/.turn_started_at"
if [ ! -f "$marker" ]; then
  echo "MISSING_TURN_MARKER"
  exit 1
fi
# Require at least one non-scaffold artifact newer than marker.
if find "$project_dir" -type f -newer "$marker" \
  ! -name 'TASKSPEC.md' \
  ! -name 'CHARTER.md' \
  ! -name 'PLAN.md' \
  ! -name 'STATE.md' \
  ! -name 'DECISIONS.md' \
  ! -name 'WORKLOG.md' \
  ! -name 'REVIEW.md' \
  ! -name 'SOURCE_DOSSIER.md' \
  ! -name 'RESEARCH_BUNDLE.md' \
  ! -name 'TRANSCRIPT_BUNDLE.md' \
  ! -name '.source_task_guard.json' \
  ! -name '.turn_started_at' \
  ! -name 'provenance_repair_note.txt' | grep -q .; then
  echo "FRESHNESS_PASS"
  exit 0
fi

echo "FRESHNESS_FAIL"
exit 1
