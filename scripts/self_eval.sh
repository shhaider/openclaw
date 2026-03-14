#!/usr/bin/env bash
# self_eval.sh — Lightweight post-task self-evaluation hook
# Usage: self_eval.sh <task_id> <task_slug> <summary>
#
# Calls oracle LLM to rate completeness (0-10), correctness_confidence (0-10),
# and identify potential_issues (list of strings).
# Writes SELF_EVAL.json to /home/claw/clawd/bridge/logs/tasks/<task_id>/
# If completeness < 7 or correctness_confidence < 6, appends REVIEW_NEEDED
# to /home/claw/clawd/watchdog-relay.md
#
# Designed to be lightweight: max 1 LLM call, target <30s runtime.

set -euo pipefail
export PATH="/home/claw/.npm-global/bin:/home/claw/.local/bin:$PATH"

TASK_ID="${1:-}"
TASK_SLUG="${2:-}"
SUMMARY="${3:-}"

if [ -z "$TASK_ID" ] || [ -z "$TASK_SLUG" ] || [ -z "$SUMMARY" ]; then
  echo "Usage: $0 <task_id> <task_slug> <summary>" >&2
  exit 1
fi

LOGS_BASE="/home/claw/clawd/bridge/logs/tasks"
TASK_LOG_DIR="$LOGS_BASE/$TASK_ID"
SELF_EVAL_OUT="$TASK_LOG_DIR/SELF_EVAL.json"
WATCHDOG_RELAY="/home/claw/clawd/watchdog-relay.md"
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%MZ")

mkdir -p "$TASK_LOG_DIR"

# --- Build the eval prompt ---
EVAL_PROMPT="You are a strict quality-gate evaluator for an AI coding agent team (Scribblios/SoftSpot).
A worker just completed task '${TASK_SLUG}' (id: ${TASK_ID}).

Worker summary:
---
${SUMMARY}
---

Rate the output on 3 axes and respond ONLY with valid JSON (no markdown, no code fences):
{
  \"task_id\": \"${TASK_ID}\",
  \"task_slug\": \"${TASK_SLUG}\",
  \"evaluated_at\": \"${TIMESTAMP}\",
  \"completeness\": <integer 0-10>,
  \"correctness_confidence\": <integer 0-10>,
  \"potential_issues\": [\"<issue1>\", \"<issue2>\"],
  \"review_needed\": <true|false>,
  \"eval_notes\": \"<one-sentence rationale>\"
}

Scoring guide:
- completeness: 10 = all deliverables present and verified; 0 = nothing produced
- correctness_confidence: 10 = high confidence output is correct; 0 = likely wrong
- potential_issues: list any concerns (empty list [] if none)
- review_needed: true if completeness < 7 OR correctness_confidence < 6, else false

Be honest and conservative. If the summary is vague or missing artifacts, score low."

# --- Call LLM (oracle with fast model, timeout 25s) ---
RAW_JSON=""
if command -v oracle >/dev/null 2>&1; then
  RAW_JSON=$(timeout 25 oracle \
    --model gpt-5.2-instant \
    --prompt "$EVAL_PROMPT" 2>/dev/null || echo "")
fi

# Fallback: if oracle fails or not available, generate a minimal conservative eval
if [ -z "$RAW_JSON" ] || ! echo "$RAW_JSON" | jq . >/dev/null 2>&1; then
  RAW_JSON=$(cat <<EOF
{
  "task_id": "${TASK_ID}",
  "task_slug": "${TASK_SLUG}",
  "evaluated_at": "${TIMESTAMP}",
  "completeness": 5,
  "correctness_confidence": 5,
  "potential_issues": ["LLM eval unavailable — conservative fallback scores applied"],
  "review_needed": true,
  "eval_notes": "Self-eval LLM call failed; fallback scores set; manual review recommended."
}
EOF
)
fi

# Ensure required fields are present; patch if missing
RAW_JSON=$(echo "$RAW_JSON" | jq \
  --arg tid "$TASK_ID" \
  --arg slug "$TASK_SLUG" \
  --arg ts "$TIMESTAMP" \
  '{
    task_id: (.task_id // $tid),
    task_slug: (.task_slug // $slug),
    evaluated_at: (.evaluated_at // $ts),
    completeness: (.completeness // 5),
    correctness_confidence: (.correctness_confidence // 5),
    potential_issues: (.potential_issues // ["unknown"]),
    review_needed: (.review_needed // true),
    eval_notes: (.eval_notes // "")
  }')

# Write SELF_EVAL.json
echo "$RAW_JSON" > "$SELF_EVAL_OUT"
echo "[self_eval] wrote $SELF_EVAL_OUT" >&2

# --- Check thresholds and append REVIEW_NEEDED if required ---
COMPLETENESS=$(echo "$RAW_JSON" | jq '.completeness')
CORRECTNESS=$(echo "$RAW_JSON" | jq '.correctness_confidence')
REVIEW_NEEDED=$(echo "$RAW_JSON" | jq '.review_needed')
EVAL_NOTES=$(echo "$RAW_JSON" | jq -r '.eval_notes')

if [ "$REVIEW_NEEDED" = "true" ] || \
   [ "$COMPLETENESS" -lt 7 ] 2>/dev/null || \
   [ "$CORRECTNESS" -lt 6 ] 2>/dev/null; then

  ISSUES=$(echo "$RAW_JSON" | jq -r '.potential_issues | join("; ")')
  echo "[$TIMESTAMP] [SELF-EVAL] [REVIEW_NEEDED] task=$TASK_ID slug=$TASK_SLUG completeness=$COMPLETENESS correctness=$CORRECTNESS issues=\"$ISSUES\" notes=\"$EVAL_NOTES\"" \
    >> "$WATCHDOG_RELAY"
  echo "[self_eval] REVIEW_NEEDED appended to watchdog-relay.md" >&2
else
  echo "[$TIMESTAMP] [SELF-EVAL] [OK] task=$TASK_ID slug=$TASK_SLUG completeness=$COMPLETENESS correctness=$CORRECTNESS" \
    >> "$WATCHDOG_RELAY"
  echo "[self_eval] eval OK — no review needed" >&2
fi

exit 0
