#!/usr/bin/env bash
set -euo pipefail
engine="${1:-}"; slug="${2:-}"
[ -n "$engine" ] && [ -n "$slug" ] || { echo "usage: $0 <engine> <slug>" >&2; exit 2; }
base="/home/claw/clawd/projects/$slug"
[ -f "$base/engine_state.json" ] || { echo "missing state: $base/engine_state.json" >&2; exit 1; }
echo "engine=$engine slug=$slug"
jq . "$base/engine_state.json"
echo "next_hint: inspect PLAN.md and REVIEW.md then run engine_dispatch for next phase"
