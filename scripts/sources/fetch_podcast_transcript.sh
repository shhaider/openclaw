#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 2 ]; then
  echo "usage: $0 <query_or_rss_url> <output_dir>" >&2
  exit 2
fi

query="$1"
out="$2"
mkdir -p "$out/raw" "$out/meta"
attempts='[]'
add() { attempts=$(jq --arg s "$1" --arg m "$2" --arg st "$3" --arg a "$4" --arg n "$5" '. + [{step:$s,method:$m,status:$st,artifact:$a,note:$n}]' <<<"$attempts"); }

# 1. PodcastIndex discovery
if [ -n "${PODCASTINDEX_API_KEY:-}" ] && [ -n "${PODCASTINDEX_API_SECRET:-}" ]; then
  add "1" "podcastindex_discovery" "PARTIAL" "" "auth vars present; full signed request omitted in lightweight wrapper"
else
  add "1" "podcastindex_discovery" "SKIP" "" "podcastindex auth missing"
fi

# 2/3 RSS discovery
if [[ "$query" =~ ^https?:// ]]; then
  rss="$out/raw/feed.xml"
  if curl -fsS "$query" -o "$rss"; then
    add "3" "rss_fetch" "PASS" "$rss" "rss fetched"
  else
    add "3" "rss_fetch" "FAIL" "$rss" "rss fetch failed"
  fi
else
  add "3" "rss_fetch" "SKIP" "" "query is not url"
fi

# transcript hints in rss/show notes
if [ -f "$out/raw/feed.xml" ]; then
  hints="$out/raw/transcript_hints.txt"
  rg -n -i "transcript|caption|subtitle" "$out/raw/feed.xml" > "$hints" || true
  add "5" "rss_transcript_hints" "PARTIAL" "$hints" "hints extracted"
else
  add "5" "rss_transcript_hints" "SKIP" "" "no rss payload"
fi

# browser fallback availability
if npx -y playwright --version >/dev/null 2>&1; then
  add "7" "browser_playwright" "PARTIAL" "" "playwright callable"
else
  add "7" "browser_playwright" "SKIP" "" "playwright unavailable"
fi

jq -n --arg query "$query" --argjson attempts "$attempts" '{query:$query,attempts:$attempts}' > "$out/meta/status.json"
echo "$out/meta/status.json"
