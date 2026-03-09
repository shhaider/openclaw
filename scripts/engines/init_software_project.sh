#!/usr/bin/env bash
set -euo pipefail
slug="${1:-}"
[ -n "$slug" ] || { echo "usage: $0 <slug>" >&2; exit 2; }
base="$(/home/claw/clawd/scripts/kernel/init_task_project.sh "$slug" project standard)"
mkdir -p "$base/outputs" "$base/src" "$base/tests"
cp -f /home/claw/clawd/templates/engines/SOFTWARE_TASKSPEC.md "$base/TASKSPEC.md"
cp -f /home/claw/clawd/templates/engines/SOFTWARE_CHARTER.md "$base/CHARTER.md"
cp -f /home/claw/clawd/templates/engines/SOFTWARE_PLAN.md "$base/PLAN.md"
cp -f /home/claw/clawd/templates/engines/SOFTWARE_STATE.md "$base/STATE.md"
cp -f /home/claw/clawd/templates/engines/SOFTWARE_DECISIONS.md "$base/DECISIONS.md"
cp -f /home/claw/clawd/templates/engines/SOFTWARE_WORKLOG.md "$base/WORKLOG.md"
cp -f /home/claw/clawd/templates/engines/SOFTWARE_REVIEW.md "$base/REVIEW.md"
echo "$base"
