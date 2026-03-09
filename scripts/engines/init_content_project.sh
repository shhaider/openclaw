#!/usr/bin/env bash
set -euo pipefail
slug="${1:-}"
[ -n "$slug" ] || { echo "usage: $0 <slug>" >&2; exit 2; }
base="$(/home/claw/clawd/scripts/kernel/init_task_project.sh "$slug" project source)"
mkdir -p "$base/outputs" "$base/research" "$base/drafts" "$base/review"
cp -f /home/claw/clawd/templates/engines/CONTENT_TASKSPEC.md "$base/TASKSPEC.md"
cp -f /home/claw/clawd/templates/engines/CONTENT_CHARTER.md "$base/CHARTER.md"
cp -f /home/claw/clawd/templates/engines/CONTENT_PLAN.md "$base/PLAN.md"
cp -f /home/claw/clawd/templates/engines/CONTENT_STATE.md "$base/STATE.md"
cp -f /home/claw/clawd/templates/engines/CONTENT_DECISIONS.md "$base/DECISIONS.md"
cp -f /home/claw/clawd/templates/engines/CONTENT_WORKLOG.md "$base/WORKLOG.md"
cp -f /home/claw/clawd/templates/engines/CONTENT_RESEARCH_BUNDLE.md "$base/CONTENT_RESEARCH_BUNDLE.md"
cp -f /home/claw/clawd/templates/engines/CONTENT_OUTLINE.md "$base/CONTENT_OUTLINE.md"
cp -f /home/claw/clawd/templates/engines/CONTENT_FACT_LEDGER.md "$base/CONTENT_FACT_LEDGER.md"
cp -f /home/claw/clawd/templates/engines/CONTENT_EDIT_NOTES.md "$base/CONTENT_EDIT_NOTES.md"
cp -f /home/claw/clawd/templates/engines/CONTENT_REVIEW.md "$base/REVIEW.md"
echo "$base"
