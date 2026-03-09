#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 2 ]; then
  echo "usage: $0 <slug> <project_dir>" >&2
  exit 2
fi

slug="$1"
project_dir="$2"
root="/home/claw/clawd"

# Re-seed missing artifacts deterministically.
"$root/scripts/kernel/init_task_project.sh" "$slug" project source >/dev/null
mkdir -p "$project_dir/verification"

if [ ! -f "$project_dir/SOURCE_DOSSIER.md" ]; then
  cp -a "$root/templates/SOURCE_DOSSIER.md" "$project_dir/SOURCE_DOSSIER.md"
fi

cat > "$project_dir/verification/provenance_repair_note.txt" <<NOTE
source_task_repair_applied: $(date -Is)
reason: missing source scaffold/provenance artifacts
NOTE

echo "REPAIR_APPLIED:$project_dir"
