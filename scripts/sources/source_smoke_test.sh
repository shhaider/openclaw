#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 3 ]; then
  echo "usage: $0 <source_family> <query_or_url> <output_dir>" >&2
  exit 2
fi

family="$1"
query="$2"
out="$3"
mkdir -p "$out"

case "$family" in
  youtube)
    /home/claw/clawd/scripts/sources/fetch_youtube_transcript.sh "$query" "$out"
    ;;
  podcast)
    /home/claw/clawd/scripts/sources/fetch_podcast_transcript.sh "$query" "$out"
    ;;
  article)
    /home/claw/clawd/scripts/sources/fetch_article_bundle.sh "$query" "$out"
    ;;
  academic)
    /home/claw/clawd/scripts/sources/fetch_academic_bundle.sh "$query" "$out"
    ;;
  profile)
    /home/claw/clawd/scripts/sources/fetch_profile_bundle.sh "$query" "$out"
    ;;
  *)
    echo "unsupported_family=$family" > "$out/status.txt"
    exit 1
    ;;
esac
