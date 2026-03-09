#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 3 ]; then
  echo "usage: $0 <slug> <task_type> <working_root> [prompt_or_file]" >&2
  exit 2
fi

slug="$1"
task_type="$2"
working_root="$3"
prompt_input="${4:-}"

if [ -z "$working_root" ]; then
  working_root="/home/claw/clawd"
fi

if [ ! -d "$working_root" ]; then
  echo "WORKING_ROOT_MISSING: $working_root" >&2
  exit 3
fi

prompt_text="$prompt_input"
if [ -n "$prompt_input" ] && [ -f "$prompt_input" ]; then
  prompt_text="$(cat "$prompt_input")"
fi

is_source="false"
if [ "$task_type" = "source" ] || [ "$task_type" = "transcript" ]; then
  is_source="true"
fi

if [ "$is_source" = "false" ] && [ -n "$prompt_text" ]; then
  if echo "$prompt_text" | rg -qi '(find|fetch|latest|transcript|research|audit|analy[sz]e|source|quotes|citations|bundle|dossier|youtube|podcast|article|archive|repo)'; then
    is_source="true"
  fi
fi

if [ "$is_source" != "true" ]; then
  echo "SOURCE_TASK=false"
  exit 0
fi

project_dir="$($working_root/scripts/kernel/init_task_project.sh "$slug" project source)"
mkdir -p "$project_dir/verification"
date -Is > "$project_dir/.turn_started_at"
cat > "$project_dir/.source_task_guard.json" <<JSON
{
  "source_task": true,
  "slug": "$slug",
  "task_type": "$task_type",
  "created_at": "$(date -Is)",
  "turn_id": "$(date +%s)-$RANDOM"
}
JSON

echo "SOURCE_TASK=true"
echo "PROJECT_DIR=$project_dir"
