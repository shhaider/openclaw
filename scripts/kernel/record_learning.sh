#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 2 ]; then
  echo "usage: $0 <project_slug> <learning_text>" >&2
  exit 2
fi

slug="$1"
shift
text="$*"
log="/home/claw/clawd/state/learnings.log"

mkdir -p /home/claw/clawd/state
printf '%s\t%s\t%s\n' "$(date -Is)" "$slug" "$text" >> "$log"
echo "$log"
