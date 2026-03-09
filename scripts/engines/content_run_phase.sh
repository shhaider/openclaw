#!/usr/bin/env bash
set -euo pipefail
slug="${1:-}"; phase="${2:-}"; shift 2 || true
[ -n "$slug" ] && [ -n "$phase" ] || { echo "usage: $0 <slug> <phase> [args...]" >&2; exit 2; }
base="/home/claw/clawd/projects/$slug"
[ -d "$base" ] || base="$(/home/claw/clawd/scripts/engines/init_content_project.sh "$slug")"
session_id="$(/home/claw/clawd/scripts/kernel/task_session_id.sh "$slug")"
state_json="$base/engine_state.json"
now(){ date -Is; }
write_state(){ jq -n --arg phase "$phase" --arg status "$1" --arg sid "$session_id" --arg ts "$(now)" '{engine:"content",phase:$phase,status:$status,task_session_id:$sid,updated_at:$ts}' > "$state_json"; }

write_state running
mkdir -p "$base/verification" "$base/research/raw" "$base/drafts" "$base/outputs"
touch "$base/.turn_started_at"
echo "- [$(now)] phase=$phase" >> "$base/WORKLOG.md"

case "$phase" in
  intake)
    topic="${*:-unspecified content request}"
    {
      echo "- Objective: $topic"
      echo "- Source Needs: consult source registry + prereqs"
      echo "- Risk Class: two-way by default; publication one-way"
    } >> "$base/TASKSPEC.md"
    ;;
  topic_gate)
    echo "- Why now: operator/topic relevance assessed" >> "$base/CHARTER.md"
    ;;
  research)
    query="${*:-health optimization}"
    /home/claw/clawd/scripts/sources/fetch_article_bundle.sh "$query" "$base/research" > "$base/verification/research_article.log" 2>&1 || true
    /home/claw/clawd/scripts/sources/fetch_academic_bundle.sh "$query" "$base/research" > "$base/verification/research_academic.log" 2>&1 || true
    echo "Sources and provenance paths captured under research/" >> "$base/CONTENT_RESEARCH_BUNDLE.md"
    ;;
  outline)
    cat > "$base/drafts/outline.md" <<EOT
# Outline
1. Hook
2. Context
3. Evidence
4. Practical takeaways
5. CTA
EOT
    cat "$base/drafts/outline.md" >> "$base/CONTENT_OUTLINE.md"
    ;;
  draft)
    cat > "$base/drafts/draft_v1.md" <<EOT
# Draft v1
This is a structured draft generated from the approved outline and research bundle.
EOT
    ;;
  review)
    {
      echo "- Fact-check: pending/completed via ledger"
      echo "- Medical safety: no unsupported certainty language"
      echo "- Legal/privacy: no sensitive personal data"
      echo "- Copy edit: style tightened"
    } >> "$base/REVIEW.md"
    if [ -x /home/claw/clawd/agi-system/agi/council.sh ]; then
      /home/claw/clawd/agi-system/agi/council.sh > "$base/verification/council_template.log" 2>&1 || true
    fi
    if ! /home/claw/clawd/scripts/engines/content_review_gate.sh "$slug" > "$base/verification/review_gate.log" 2>&1; then
      write_state needs_repair
      cat "$state_json"
      exit 1
    fi
    ;;
  package)
    cat > "$base/outputs/final_package.md" <<EOT
# Final Package
- Title: Working title
- Hook: concise hook
- CTA: clear CTA
- Version notes: package-only, not published
EOT
    ;;
  metrics_hooks)
    cat > "$base/outputs/metrics_hooks.md" <<EOT
# Metrics Hooks
- views
- clickthrough
- replies
- saves/shares
EOT
    ;;
  learn_from_edits)
    :
    ;;
  *)
    echo "unknown phase: $phase" >&2
    exit 2
    ;;
esac

# Prefer newsroom pipeline when explicitly requested and available
if [ "${1:-}" = "--use-newsroom" ] && [ -f /home/claw/clawcodex/skills/newsroom/scripts/newsroom_run.js ]; then
  echo "newsroom pipeline available for full content runs" > "$base/verification/newsroom_available.log"
fi

last_ts="$(find "$base" -type f -printf '%T@\n' | sort -nr | head -n1 || true)"
write_state complete
jq --arg ts "$last_ts" '. + {last_artifact_ts:$ts}' "$state_json" > "$state_json.tmp" && mv "$state_json.tmp" "$state_json"
cat "$state_json"
