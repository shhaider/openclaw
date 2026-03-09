#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "usage: $0 <source_id> [registry_json]" >&2
  exit 2
fi

source_id="$1"
registry="${2:-/home/claw/clawd/state/source_registry.json}"

if [ ! -f "$registry" ]; then
  echo "registry_missing: $registry"
  exit 3
fi

if ! jq -e --arg id "$source_id" '.sources[] | select(.source_id==$id)' "$registry" >/dev/null; then
  echo "unknown_source_id: $source_id"
  exit 4
fi

jq -r --arg id "$source_id" '.sources[] | select(.source_id==$id) | "source_id=\(.source_id)\nstatus=\(.current_status)\npresent=\(.present)\nauthenticated=\(.authenticated)\npreferred=\(.preferred_usage)\nfallback=\(.fallback_usage)"' "$registry"
