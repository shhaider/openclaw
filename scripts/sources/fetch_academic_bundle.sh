#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 2 ]; then
  echo "usage: $0 <query> <output_dir>" >&2
  exit 2
fi

query="$1"
out="$2"
mkdir -p "$out/raw" "$out/meta"
qenc=$(python3 - <<PY
import urllib.parse
print(urllib.parse.quote("$query"))
PY
)
attempts='[]'
add() { attempts=$(jq --arg m "$1" --arg s "$2" --arg a "$3" --arg n "$4" '. + [{method:$m,status:$s,artifact:$a,note:$n}]' <<<"$attempts"); }

# OpenAlex (no auth required for basic)
if curl -fsS "https://api.openalex.org/works?search=$qenc&per-page=3" -o "$out/raw/openalex.json"; then
  add "openalex" "PASS" "$out/raw/openalex.json" "openalex query ok"
else
  add "openalex" "FAIL" "$out/raw/openalex.json" "openalex query failed"
fi

# Crossref
if curl -fsS "https://api.crossref.org/works?query.bibliographic=$qenc&rows=3" -o "$out/raw/crossref.json"; then
  add "crossref" "PASS" "$out/raw/crossref.json" "crossref query ok"
else
  add "crossref" "FAIL" "$out/raw/crossref.json" "crossref query failed"
fi

# PubMed esearch
if curl -fsS "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/esearch.fcgi?db=pubmed&retmode=json&term=$qenc&retmax=3" -o "$out/raw/pubmed_esearch.json"; then
  add "pubmed" "PASS" "$out/raw/pubmed_esearch.json" "pubmed esearch ok"
else
  add "pubmed" "FAIL" "$out/raw/pubmed_esearch.json" "pubmed esearch failed"
fi

# Semantic Scholar
if curl -fsS "https://api.semanticscholar.org/graph/v1/paper/search?query=$qenc&limit=3&fields=title,year" -o "$out/raw/semantic_scholar.json"; then
  add "semantic_scholar" "PASS" "$out/raw/semantic_scholar.json" "semantic scholar query ok"
else
  add "semantic_scholar" "FAIL" "$out/raw/semantic_scholar.json" "semantic scholar query failed"
fi

jq -n --arg query "$query" --argjson attempts "$attempts" '{query:$query,attempts:$attempts}' > "$out/meta/status.json"
echo "$out/meta/status.json"
