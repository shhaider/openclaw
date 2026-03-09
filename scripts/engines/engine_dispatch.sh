#!/usr/bin/env bash
set -euo pipefail
engine="${1:-}"; slug="${2:-}"; phase="${3:-}"; shift 3 || true
case "$engine" in
  software) exec /home/claw/clawd/scripts/engines/software_run_phase.sh "$slug" "$phase" "$@" ;;
  content) exec /home/claw/clawd/scripts/engines/content_run_phase.sh "$slug" "$phase" "$@" ;;
  *) echo "usage: $0 <software|content> <slug> <phase> [args...]" >&2; exit 2 ;;
esac
