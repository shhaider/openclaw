#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 2 ]; then
  echo "usage: $0 <person_name> <output_dir>" >&2
  exit 2
fi

name="$1"
out="$2"
mkdir -p "$out/raw" "$out/meta"
qenc=$(python3 - <<PY
import urllib.parse
print(urllib.parse.quote("$name"))
PY
)
attempts='[]'
add() { attempts=$(jq --arg m "$1" --arg s "$2" --arg a "$3" --arg n "$4" '. + [{method:$m,status:$s,artifact:$a,note:$n}]' <<<"$attempts"); }

if curl -fsS "https://en.wikipedia.org/w/api.php?action=query&list=search&srsearch=$qenc&format=json" -o "$out/raw/wikipedia_search.json"; then
  add "wikipedia" "PASS" "$out/raw/wikipedia_search.json" "wikipedia search ok"
else
  add "wikipedia" "FAIL" "$out/raw/wikipedia_search.json" "wikipedia search failed"
fi

if curl -fsS "https://www.wikidata.org/w/api.php?action=wbsearchentities&search=$qenc&language=en&format=json" -o "$out/raw/wikidata_search.json"; then
  add "wikidata" "PASS" "$out/raw/wikidata_search.json" "wikidata search ok"
else
  add "wikidata" "FAIL" "$out/raw/wikidata_search.json" "wikidata search failed"
fi

if curl -fsS "https://pub.orcid.org/v3.0/expanded-search/?q=family-name:$qenc" -H 'Accept: application/json' -o "$out/raw/orcid_search.json"; then
  add "orcid" "PASS" "$out/raw/orcid_search.json" "orcid search ok"
else
  add "orcid" "FAIL" "$out/raw/orcid_search.json" "orcid search failed"
fi

jq -n --arg name "$name" --argjson attempts "$attempts" '{name:$name,attempts:$attempts}' > "$out/meta/status.json"
echo "$out/meta/status.json"
