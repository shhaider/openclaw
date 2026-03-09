#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "usage: $0 <project_dir> [module_id:owner ...]" >&2
  exit 2
fi

project_dir="$1"
shift || true
mkdir -p "$project_dir/modules"

dispatch_file="$project_dir/DISPATCH.md"
{
  echo "# DISPATCH"
  echo
  echo "generated_at: $(date -Is)"
  echo
  echo "## Assignments"
} > "$dispatch_file"

for pair in "$@"; do
  module_id="${pair%%:*}"
  owner="${pair#*:}"
  [ "$module_id" = "$owner" ] && owner="unassigned"
  contract="$project_dir/modules/${module_id}_CONTRACT.md"
  if [ ! -f "$contract" ]; then
    cp /home/claw/clawd/templates/MODULE_CONTRACT.md "$contract"
    {
      echo
      echo "module_id: $module_id"
      echo "owner: $owner"
    } >> "$contract"
  fi
  echo "- $module_id -> $owner ($contract)" >> "$dispatch_file"
done

echo "$dispatch_file"
