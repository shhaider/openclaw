#!/usr/bin/env bash
set -euo pipefail
slug="${1:-}"; note="${2:-}"
[ -n "$slug" ] && [ -n "$note" ] || { echo "usage: $0 <slug> <note>" >&2; exit 2; }
base="/home/claw/clawd/projects/$slug"
mkdir -p "$base"
echo "- [$(date -Is)] $note" >> "$base/LEARNINGS.md"
echo "$base/LEARNINGS.md"
