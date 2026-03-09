#!/usr/bin/env bash
set -euo pipefail
slug="${1:-stage3d_edits_smoke_$(date +%Y%m%d_%H%M%S)}"
base="/home/claw/clawd/projects/$slug"
mkdir -p "$base"
cat > "$base/original_draft.md" <<TXT
Intermittent fasting might help some people.
TXT
cat > "$base/user_edit.md" <<TXT
Intermittent fasting can improve metabolic flexibility for some people when combined with sleep consistency and resistance training.
TXT
/home/claw/clawd/scripts/engines/diff_user_edits.py --original "$base/original_draft.md" --edited "$base/user_edit.md" --out "$base/LEARNINGS.md"
[ -s "$base/LEARNINGS.md" ]
echo "$slug"
