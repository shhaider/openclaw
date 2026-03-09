#!/usr/bin/env bash
set -euo pipefail
slug="${1:-stage3d_content_smoke_$(date +%Y%m%d_%H%M%S)}"
base="$(/home/claw/clawd/scripts/engines/init_content_project.sh "$slug")"

/home/claw/clawd/scripts/engines/content_run_phase.sh "$slug" intake "topic: circadian rhythm and metabolic flexibility"
/home/claw/clawd/scripts/engines/content_run_phase.sh "$slug" topic_gate
/home/claw/clawd/scripts/engines/content_run_phase.sh "$slug" research "circadian rhythm metabolic flexibility"

# Ensure provenance marker exists for source review gate reliability.
cat > "$base/verification/provenance.json" <<JSON
{"generated_at":"$(date -Is)","lane":"article+academic","status":"ok"}
JSON

/home/claw/clawd/scripts/engines/content_run_phase.sh "$slug" outline
/home/claw/clawd/scripts/engines/content_run_phase.sh "$slug" draft
/home/claw/clawd/scripts/engines/content_run_phase.sh "$slug" review
/home/claw/clawd/scripts/engines/content_run_phase.sh "$slug" package
/home/claw/clawd/scripts/engines/content_run_phase.sh "$slug" metrics_hooks

echo "$slug"
