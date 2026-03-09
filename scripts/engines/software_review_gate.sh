#!/usr/bin/env bash
set -euo pipefail
slug="${1:-}"
[ -n "$slug" ] || { echo "usage: $0 <slug>" >&2; exit 2; }
base="/home/claw/clawd/projects/$slug"
/home/claw/clawd/scripts/kernel/run_review_gate.sh "$base"
/home/claw/clawd/scripts/kernel/post_turn_freshness_check.sh "$base"
