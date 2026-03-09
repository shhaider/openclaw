#!/usr/bin/env bash
set -euo pipefail

ROOT="/home/claw/clawd"
TPL="$ROOT/templates"

if [ $# -lt 1 ]; then
  echo "usage: $0 <slug> [project|sandbox]" >&2
  exit 2
fi

slug="$1"
mode="${2:-project}"

case "$mode" in
  project) base="$ROOT/projects/$slug" ;;
  sandbox) base="$ROOT/.sandbox/$slug" ;;
  *) echo "invalid mode: $mode (use project|sandbox)" >&2; exit 2 ;;
esac

mkdir -p "$base"

seed() {
  local src="$1" dst="$2"
  if [ -f "$src" ] && [ ! -f "$dst" ]; then
    cp "$src" "$dst"
  fi
}

seed "$TPL/TASKSPEC.md" "$base/TASKSPEC.md"
seed "$TPL/PROJECT_CHARTER.md" "$base/CHARTER.md"
seed "$TPL/PLAN.md" "$base/PLAN.md"
seed "$TPL/STATE.md" "$base/STATE.md"
seed "$TPL/DECISIONS.md" "$base/DECISIONS.md"
seed "$TPL/WORKLOG.md" "$base/WORKLOG.md"
seed "$TPL/REVIEW.md" "$base/REVIEW.md"

mkdir -p "$base/modules" "$base/verification"

echo "last_updated: $(date -Is)" >> "$base/STATE.md"
echo "$base"
