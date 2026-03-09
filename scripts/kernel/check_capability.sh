#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "usage: $0 <capability_group>" >&2
  exit 2
fi

group="$1"
prereqs="/home/claw/clawd/state/stage3c_prereqs.json"

if [ ! -f "$prereqs" ]; then
  echo "BLOCKED: stage3c_prereqs.json missing"
  exit 3
fi

if ! jq -e --arg g "$group" '.[$g]' "$prereqs" >/dev/null; then
  echo "UNKNOWN_CAPABILITY_GROUP: $group"
  exit 4
fi

available=$(jq -r --arg g "$group" '.[$g].available' "$prereqs")
blocker=$(jq -r --arg g "$group" '.[$g].blocker // ""' "$prereqs")
best=$(jq -r --arg g "$group" '.[$g].best_path // ""' "$prereqs")
fallback=$(jq -r --arg g "$group" '.[$g].fallback_path // ""' "$prereqs")

if [ "$available" = "true" ]; then
  echo "AVAILABLE"
  echo "best_path=$best"
  echo "fallback_path=$fallback"
  exit 0
fi

echo "BLOCKED"
echo "blocker=$blocker"
echo "best_path=$best"
echo "fallback_path=$fallback"
exit 1
