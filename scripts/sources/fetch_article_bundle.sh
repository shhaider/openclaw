#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 2 ]; then
  echo "usage: $0 <query_or_url> <output_dir>" >&2
  exit 2
fi

query="$1"
out="$2"
mkdir -p "$out/raw" "$out/meta"
attempts='[]'
add() { attempts=$(jq --arg m "$1" --arg s "$2" --arg a "$3" --arg n "$4" '. + [{method:$m,status:$s,artifact:$a,note:$n}]' <<<"$attempts"); }

if [[ "$query" =~ ^https?:// ]]; then
  html="$out/raw/page.html"
  if curl -fsS "$query" -o "$html"; then
    add "direct_http" "PASS" "$html" "url fetched"
  else
    add "direct_http" "FAIL" "$html" "url fetch failed"
  fi
else
  add "direct_http" "SKIP" "" "query is not url"
fi

if [ -n "${NEWSAPI_AI_TOKEN:-}" ]; then
  add "newsapi_ai" "PARTIAL" "" "token present; query endpoint not invoked in lightweight wrapper"
else
  add "newsapi_ai" "SKIP" "" "NEWSAPI_AI_TOKEN missing"
fi

if [ -n "${GOOGLE_SEARCH_API_KEY:-}" ] || [ -n "${SERPAPI_API_KEY:-}" ]; then
  add "search_api" "PARTIAL" "" "search auth present"
else
  add "search_api" "SKIP" "" "search API auth missing"
fi

jq -n --arg query "$query" --argjson attempts "$attempts" '{query:$query,attempts:$attempts}' > "$out/meta/status.json"
echo "$out/meta/status.json"
