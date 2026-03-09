#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "usage: $0 <project_dir>" >&2
  exit 2
fi

project_dir="$1"
verify_dir="$project_dir/verification/$(date +%Y%m%d_%H%M%S)"
mkdir -p "$verify_dir"

collect_cmds() {
  local file="$1"
  [ -f "$file" ] || return 0
  awk -F'VERIFY_CMD:' '/VERIFY_CMD:/ {sub(/^[[:space:]]+/,"",$2); if(length($2)>0) print $2}' "$file"
}

mapfile -t cmds < <( { collect_cmds "$project_dir/PLAN.md"; collect_cmds "$project_dir/REVIEW.md"; } | sed '/^$/d' )

if [ ${#cmds[@]} -eq 0 ]; then
  echo "NO_VERIFY_COMMANDS" | tee "$verify_dir/summary.txt"
  echo "NO_VERIFY_COMMANDS" > "$verify_dir/cmd_0.log"
  exit 0
fi

i=0
for cmd in "${cmds[@]}"; do
  i=$((i+1))
  out="$verify_dir/cmd_${i}.log"
  {
    echo "CMD: $cmd"
    bash -lc "$cmd"
  } > "$out" 2>&1 || true
done

echo "verification_logs=$verify_dir" | tee "$verify_dir/summary.txt"
