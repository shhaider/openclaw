#!/usr/bin/env bash
set -euo pipefail
slug="${1:-task}"
clean_slug="$(echo "$slug" | tr -cs 'a-zA-Z0-9._-' '_' | sed 's/^_\+//; s/_\+$//')"
[ -n "$clean_slug" ] || clean_slug="task"
printf 'task:%s:%s:%04d\n' "$clean_slug" "$(date +%Y%m%d%H%M%S)" "$((RANDOM%10000))"
