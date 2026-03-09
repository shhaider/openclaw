#!/usr/bin/env bash
set -euo pipefail
slug="${1:-}"
[ -n "$slug" ] || { echo "usage: $0 <slug>" >&2; exit 2; }
base="/home/claw/clawd/projects/$slug"
/home/claw/clawd/scripts/kernel/run_review_gate.sh "$base"
if [ ! -f "$base/CONTENT_FACT_LEDGER.md" ]; then
  echo "MISSING_FACT_LEDGER"
  exit 1
fi
/home/claw/clawd/scripts/kernel/post_turn_freshness_check.sh "$base"
