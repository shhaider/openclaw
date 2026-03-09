#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 2 ]; then
  echo "usage: $0 <youtube_url_or_id> <output_dir>" >&2
  exit 2
fi

input="$1"
out="$2"
mkdir -p "$out/raw" "$out/meta"
status="$out/meta/status.json"

video_id="$input"
if [[ "$input" =~ v=([A-Za-z0-9_-]{11}) ]]; then
  video_id="${BASH_REMATCH[1]}"
elif [[ "$input" =~ youtu\.be/([A-Za-z0-9_-]{11}) ]]; then
  video_id="${BASH_REMATCH[1]}"
fi

attempts='[]'
add_attempt() {
  local rung="$1" method="$2" status_v="$3" artifact="$4" note="$5"
  attempts=$(jq --arg r "$rung" --arg m "$method" --arg s "$status_v" --arg a "$artifact" --arg n "$note" '. + [{rung:$r,method:$m,status:$s,artifact:$a,note:$n}]' <<<"$attempts")
}

# rung 1: YouTube Data API metadata
if [ -n "${YOUTUBE_API_KEY:-}" ]; then
  meta_file="$out/raw/youtube_api_metadata.json"
  if curl -fsS "https://www.googleapis.com/youtube/v3/videos?part=snippet,contentDetails,liveStreamingDetails&id=$video_id&key=${YOUTUBE_API_KEY}" -o "$meta_file"; then
    add_attempt "1" "youtube_data_api" "PASS" "$meta_file" "metadata fetched"
  else
    add_attempt "1" "youtube_data_api" "FAIL" "$meta_file" "metadata fetch failed"
  fi
else
  add_attempt "1" "youtube_data_api" "SKIP" "" "YOUTUBE_API_KEY missing"
fi

# rung 2: youtube-transcript-api
if python3 -c 'import youtube_transcript_api' >/dev/null 2>&1; then
  py_out="$out/raw/youtube_transcript_api.json"
  if python3 - <<PY > "$py_out" 2>"$out/meta/youtube_transcript_api.err"
import json
from youtube_transcript_api import YouTubeTranscriptApi
vid = "$video_id"
def normalize(items):
    out = []
    for item in items:
        if isinstance(item, dict):
            out.append({
                "text": item.get("text"),
                "start": item.get("start"),
                "duration": item.get("duration"),
            })
        else:
            out.append({
                "text": getattr(item, "text", None),
                "start": getattr(item, "start", None),
                "duration": getattr(item, "duration", None),
            })
    return out

payload = None
if hasattr(YouTubeTranscriptApi, "get_transcript"):
    payload = YouTubeTranscriptApi.get_transcript(vid)
else:
    api = YouTubeTranscriptApi()
    if hasattr(api, "fetch"):
        payload = api.fetch(vid)
    elif hasattr(api, "list"):
        # Compatibility path for older client interfaces.
        tr = api.list(vid).find_transcript(["en"]).fetch()
        payload = tr
    else:
        raise RuntimeError("unsupported youtube_transcript_api interface")

print(json.dumps(normalize(payload), ensure_ascii=False))
PY
  then
    add_attempt "2" "youtube_transcript_api" "PASS" "$py_out" "transcript fetched"
  else
    add_attempt "2" "youtube_transcript_api" "FAIL" "$py_out" "library fetch failed"
  fi
else
  add_attempt "2" "youtube_transcript_api" "SKIP" "" "python module missing"
fi

# rung 3: yt-dlp subtitles
if command -v yt-dlp >/dev/null 2>&1; then
  subdir="$out/raw/yt_dlp_subs"
  mkdir -p "$subdir"
  if yt-dlp --skip-download --no-check-formats --write-auto-sub --write-sub --sub-langs "en.*" --extractor-args "youtube:player_client=web,android" -o "$subdir/%(id)s.%(ext)s" "$input" >"$out/meta/yt_dlp_subs.log" 2>&1; then
    add_attempt "3" "yt_dlp_subtitles" "PASS" "$subdir" "subtitle extraction attempted"
  else
    add_attempt "3" "yt_dlp_subtitles" "FAIL" "$subdir" "yt-dlp subtitle rung failed"
  fi
else
  add_attempt "3" "yt_dlp_subtitles" "SKIP" "" "yt-dlp missing"
fi

# rung 4: yt-dlp audio + transcription fallback (placeholder)
if command -v yt-dlp >/dev/null 2>&1 && command -v ffmpeg >/dev/null 2>&1; then
  audio="$out/raw/audio.m4a"
  if yt-dlp -f "bestaudio/best" --extractor-args "youtube:player_client=web,android" -o "$audio" "$input" >"$out/meta/yt_dlp_audio.log" 2>&1; then
    add_attempt "4" "yt_dlp_audio_fallback" "PASS" "$audio" "audio fetched; transcription tool not auto-invoked"
  else
    add_attempt "4" "yt_dlp_audio_fallback" "FAIL" "$audio" "audio fetch failed"
  fi
else
  add_attempt "4" "yt_dlp_audio_fallback" "SKIP" "" "yt-dlp/ffmpeg missing"
fi

# rung 5: gemini-video-watch
if command -v gemini-video-watch >/dev/null 2>&1; then
  add_attempt "5" "gemini_video_watch" "PARTIAL" "" "binary present; not executed in lightweight smoke"
else
  add_attempt "5" "gemini_video_watch" "SKIP" "" "binary missing"
fi

# rung 6: browser lane
if command -v playwright >/dev/null 2>&1 || npx -y playwright --version >/dev/null 2>&1; then
  add_attempt "6" "browser_playwright" "PARTIAL" "" "playwright callable"
else
  add_attempt "6" "browser_playwright" "SKIP" "" "playwright unavailable"
fi

# rung 7: scrapling
if python3 -c 'import scrapling' >/dev/null 2>&1; then
  add_attempt "7" "scrapling" "PARTIAL" "" "scrapling importable"
else
  add_attempt "7" "scrapling" "SKIP" "" "scrapling unavailable"
fi

# rung 8: vpn/proxy
if [ -n "${SCRAPING_PROXY_URL:-}" ] || [ -n "${HTTPS_PROXY:-}" ] || [ -n "${HTTP_PROXY:-}" ]; then
  add_attempt "8" "vpn_proxy_lane" "PARTIAL" "" "proxy env present"
else
  add_attempt "8" "vpn_proxy_lane" "SKIP" "" "no proxy/vpn env detected"
fi

# rung 9: pinchtab
if command -v pinchtab >/dev/null 2>&1 || [ -d /home/claw/.pinchtab ]; then
  add_attempt "9" "pinchtab_lane" "PARTIAL" "" "pinchtab detected"
else
  add_attempt "9" "pinchtab_lane" "SKIP" "" "pinchtab not detected"
fi

jq -n --arg input "$input" --arg video_id "$video_id" --argjson attempts "$attempts" '{input:$input,video_id:$video_id,attempts:$attempts}' > "$status"
echo "$status"
