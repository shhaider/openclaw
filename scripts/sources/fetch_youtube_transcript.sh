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
node_bin="${NODE_BIN:-node}"
proxy_helper="${YOUTUBE_PROXY_HELPER:-/home/claw/clawd/scripts/sources/resolve_transcript_proxy_config.js}"
browser_helper="${YOUTUBE_BROWSER_HELPER:-/home/claw/clawd/scripts/sources/youtube_browser_extract.js}"
source_archives_env="${SOURCE_ARCHIVES_ENV_FILE:-/home/claw/.config/source-archives.env}"

preserve_if_set() {
  local name="$1"
  if [[ -n "${!name+x}" ]]; then
    printf '%s' "${!name}"
  fi
}

restore_if_preserved() {
  local name="$1"
  local value="$2"
  if [[ -n "$value" ]]; then
    export "$name=$value"
  fi
}

preserved_webshare_proxy_username="$(preserve_if_set WEBSHARE_PROXY_USERNAME)"
preserved_webshare_proxy_password="$(preserve_if_set WEBSHARE_PROXY_PASSWORD)"
preserved_webshare_proxy_host="$(preserve_if_set WEBSHARE_PROXY_HOST)"
preserved_webshare_transcript_proxy_username="$(preserve_if_set WEBSHARE_TRANSCRIPT_PROXY_USERNAME)"
preserved_webshare_transcript_proxy_password="$(preserve_if_set WEBSHARE_TRANSCRIPT_PROXY_PASSWORD)"
preserved_webshare_transcript_proxy_host="$(preserve_if_set WEBSHARE_TRANSCRIPT_PROXY_HOST)"
preserved_webshare_transcript_proxy_port="$(preserve_if_set WEBSHARE_TRANSCRIPT_PROXY_PORT)"
preserved_webshare_proxy_countries="$(preserve_if_set WEBSHARE_PROXY_COUNTRIES)"
preserved_webshare_proxy_country_codes="$(preserve_if_set WEBSHARE_PROXY_COUNTRY_CODES)"
preserved_webshare_transcript_proxy_countries="$(preserve_if_set WEBSHARE_TRANSCRIPT_PROXY_COUNTRIES)"
preserved_webshare_proxy_retries="$(preserve_if_set WEBSHARE_PROXY_RETRIES_WHEN_BLOCKED)"
preserved_webshare_transcript_proxy_retries="$(preserve_if_set WEBSHARE_TRANSCRIPT_PROXY_RETRIES_WHEN_BLOCKED)"
preserved_youtube_residential_proxy_url="$(preserve_if_set YOUTUBE_RESIDENTIAL_PROXY_URL)"
preserved_youtube_residential_proxy_url_template="$(preserve_if_set YOUTUBE_RESIDENTIAL_PROXY_URL_TEMPLATE)"
preserved_webshare_proxy_username_template="$(preserve_if_set WEBSHARE_PROXY_USERNAME_TEMPLATE)"
preserved_webshare_transcript_proxy_username_template="$(preserve_if_set WEBSHARE_TRANSCRIPT_PROXY_USERNAME_TEMPLATE)"
preserved_webshare_proxy_session_ids="$(preserve_if_set WEBSHARE_PROXY_SESSION_IDS)"
preserved_webshare_transcript_proxy_session_ids="$(preserve_if_set WEBSHARE_TRANSCRIPT_PROXY_SESSION_IDS)"

if [[ -f "$source_archives_env" ]]; then
  # shellcheck disable=SC1090
  source "$source_archives_env"
fi

restore_if_preserved WEBSHARE_PROXY_USERNAME "$preserved_webshare_proxy_username"
restore_if_preserved WEBSHARE_PROXY_PASSWORD "$preserved_webshare_proxy_password"
restore_if_preserved WEBSHARE_PROXY_HOST "$preserved_webshare_proxy_host"
restore_if_preserved WEBSHARE_TRANSCRIPT_PROXY_USERNAME "$preserved_webshare_transcript_proxy_username"
restore_if_preserved WEBSHARE_TRANSCRIPT_PROXY_PASSWORD "$preserved_webshare_transcript_proxy_password"
restore_if_preserved WEBSHARE_TRANSCRIPT_PROXY_HOST "$preserved_webshare_transcript_proxy_host"
restore_if_preserved WEBSHARE_TRANSCRIPT_PROXY_PORT "$preserved_webshare_transcript_proxy_port"
restore_if_preserved WEBSHARE_PROXY_COUNTRIES "$preserved_webshare_proxy_countries"
restore_if_preserved WEBSHARE_PROXY_COUNTRY_CODES "$preserved_webshare_proxy_country_codes"
restore_if_preserved WEBSHARE_TRANSCRIPT_PROXY_COUNTRIES "$preserved_webshare_transcript_proxy_countries"
restore_if_preserved WEBSHARE_PROXY_RETRIES_WHEN_BLOCKED "$preserved_webshare_proxy_retries"
restore_if_preserved WEBSHARE_TRANSCRIPT_PROXY_RETRIES_WHEN_BLOCKED "$preserved_webshare_transcript_proxy_retries"
restore_if_preserved YOUTUBE_RESIDENTIAL_PROXY_URL "$preserved_youtube_residential_proxy_url"
restore_if_preserved YOUTUBE_RESIDENTIAL_PROXY_URL_TEMPLATE "$preserved_youtube_residential_proxy_url_template"
restore_if_preserved WEBSHARE_PROXY_USERNAME_TEMPLATE "$preserved_webshare_proxy_username_template"
restore_if_preserved WEBSHARE_TRANSCRIPT_PROXY_USERNAME_TEMPLATE "$preserved_webshare_transcript_proxy_username_template"
restore_if_preserved WEBSHARE_PROXY_SESSION_IDS "$preserved_webshare_proxy_session_ids"
restore_if_preserved WEBSHARE_TRANSCRIPT_PROXY_SESSION_IDS "$preserved_webshare_transcript_proxy_session_ids"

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

json_string() {
  python3 -c 'import json,sys; print(json.dumps(sys.argv[1]))' "$1"
}

uri_encode() {
  jq -nr --arg value "$1" '$value|@uri'
}

proxy_config_json=""
if [[ -f "$proxy_helper" ]]; then
  proxy_config_json="$("$node_bin" "$proxy_helper" 2>"$out/meta/proxy_resolve.err" || true)"
  proxy_config_json="$(printf '%s' "$proxy_config_json" | tr -d '\r' | tail -n 1)"
fi

proxy_user="${WEBSHARE_TRANSCRIPT_PROXY_USERNAME:-${WEBSHARE_PROXY_USERNAME:-}}"
proxy_password="${WEBSHARE_TRANSCRIPT_PROXY_PASSWORD:-${WEBSHARE_PROXY_PASSWORD:-}}"
proxy_host="${WEBSHARE_TRANSCRIPT_PROXY_HOST:-${WEBSHARE_PROXY_HOST:-p.webshare.io}}"
transcript_proxy_port="${WEBSHARE_TRANSCRIPT_PROXY_PORT:-${WEBSHARE_PROXY_PORT:-80}}"
proxy_countries="${WEBSHARE_TRANSCRIPT_PROXY_COUNTRIES:-${WEBSHARE_PROXY_COUNTRIES:-${WEBSHARE_PROXY_COUNTRY_CODES:-}}}"
proxy_retries_when_blocked="${WEBSHARE_TRANSCRIPT_PROXY_RETRIES_WHEN_BLOCKED:-${WEBSHARE_PROXY_RETRIES_WHEN_BLOCKED:-2}}"
explicit_proxy_url="${YOUTUBE_RESIDENTIAL_PROXY_URL:-}"
proxy_url="$explicit_proxy_url"
proxy_url_template="${YOUTUBE_RESIDENTIAL_PROXY_URL_TEMPLATE:-}"
proxy_username_template="${WEBSHARE_TRANSCRIPT_PROXY_USERNAME_TEMPLATE:-${WEBSHARE_PROXY_USERNAME_TEMPLATE:-${WEBSHARE_TRANSCRIPT_PROXY_USERNAME:-${WEBSHARE_PROXY_USERNAME:-}}}}"
proxy_session_ids="${WEBSHARE_TRANSCRIPT_PROXY_SESSION_IDS:-${WEBSHARE_PROXY_SESSION_IDS:-}}"
proxy_hosts_raw="${WEBSHARE_PROXY_HOSTS:-}"
proxy_ports_raw="${WEBSHARE_PROXY_PORTS:-}"
transcript_api_timeout_seconds="${YOUTUBE_TRANSCRIPT_API_TIMEOUT_SECONDS:-75}"

if [[ -n "$proxy_config_json" && "$proxy_config_json" != "null" ]]; then
  resolved_user="$(jq -r '.proxyUser // empty' <<<"$proxy_config_json" 2>/dev/null || true)"
  resolved_password="$(jq -r '.proxyPassword // empty' <<<"$proxy_config_json" 2>/dev/null || true)"
  resolved_host="$(jq -r '.proxyHost // empty' <<<"$proxy_config_json" 2>/dev/null || true)"
  resolved_port="$(jq -r '.proxyPort // empty' <<<"$proxy_config_json" 2>/dev/null || true)"
  resolved_url="$(jq -r '.proxyUrl // empty' <<<"$proxy_config_json" 2>/dev/null || true)"
  [[ -n "$proxy_user" ]] || proxy_user="$resolved_user"
  [[ -n "$proxy_password" ]] || proxy_password="$resolved_password"
  [[ -n "$resolved_host" ]] && proxy_host="$resolved_host"
  if [[ -z "${WEBSHARE_TRANSCRIPT_PROXY_PORT:-}" && -n "$resolved_port" ]]; then
    transcript_proxy_port="$resolved_port"
  fi
  [[ -n "$proxy_url" ]] || proxy_url="$resolved_url"
fi

if [[ -z "$proxy_url" && -n "$proxy_user" && -n "$proxy_password" ]]; then
  encoded_user="$(uri_encode "$proxy_user")"
  encoded_password="$(uri_encode "$proxy_password")"
  proxy_url="http://${encoded_user}:${encoded_password}@${proxy_host}:${transcript_proxy_port}"
fi

export WEBSHARE_PROXY_USERNAME_RESOLVED="$proxy_user"
export WEBSHARE_PROXY_PASSWORD_RESOLVED="$proxy_password"
export WEBSHARE_PROXY_HOST_RESOLVED="$proxy_host"
export WEBSHARE_TRANSCRIPT_PROXY_PORT_RESOLVED="$transcript_proxy_port"
export WEBSHARE_PROXY_COUNTRIES_RESOLVED="$proxy_countries"
export WEBSHARE_PROXY_RETRIES_WHEN_BLOCKED_RESOLVED="$proxy_retries_when_blocked"

transcript_obtained=0
proxy_env_configured=0
if [[ -n "$proxy_url" ]]; then
  export HTTPS_PROXY="$proxy_url"
  export HTTP_PROXY="$proxy_url"
  export ALL_PROXY="$proxy_url"
  export SCRAPING_PROXY_URL="$proxy_url"
  proxy_env_configured=1
fi

proxy_variants='[]'
add_proxy_variant() {
  local candidate="$1"
  if [[ -z "$candidate" ]]; then
    return 0
  fi
  proxy_variants="$(jq --arg v "$candidate" 'if any(.[]; . == $v) then . else . + [$v] end' <<<"$proxy_variants")"
}

endpoint_variants='[]'
add_endpoint_variant() {
  local host="$1"
  local port="$2"
  [[ -n "$host" ]] || return 0
  [[ -n "$port" ]] || return 0
  endpoint_variants="$(jq --arg host "$host" --arg port "$port" '
    if any(.[]; .host == $host and .port == $port) then . else . + [{host:$host, port:$port}] end
  ' <<<"$endpoint_variants")"
}

if [[ -n "$proxy_hosts_raw" ]]; then
  IFS=',' read -r -a _proxy_hosts <<<"$proxy_hosts_raw"
  for host_entry in "${_proxy_hosts[@]}"; do
    host_entry="$(printf '%s' "$host_entry" | xargs)"
    add_endpoint_variant "$host_entry" "$transcript_proxy_port"
  done
fi
if [[ -n "$proxy_ports_raw" ]]; then
  IFS=',' read -r -a _proxy_ports <<<"$proxy_ports_raw"
  for port_entry in "${_proxy_ports[@]}"; do
    port_entry="$(printf '%s' "$port_entry" | xargs)"
    add_endpoint_variant "$proxy_host" "$port_entry"
  done
fi
add_endpoint_variant "$proxy_host" "$transcript_proxy_port"
add_endpoint_variant "$proxy_host" "${WEBSHARE_PROXY_PORT:-}"
add_endpoint_variant "p.webshare.io" "80"
add_endpoint_variant "p.webshare.io" "10000"
if [[ -n "$proxy_url_template" && "$proxy_url_template" == *"{session}"* && -n "$proxy_session_ids" ]]; then
  IFS=',' read -r -a _session_ids <<<"$proxy_session_ids"
  for session_id in "${_session_ids[@]}"; do
    session_id="$(printf '%s' "$session_id" | xargs)"
    [[ -n "$session_id" ]] || continue
    add_proxy_variant "${proxy_url_template//\{session\}/$session_id}"
  done
fi

if [[ -n "$proxy_username_template" && "$proxy_username_template" == *"{session}"* && -n "$proxy_session_ids" && -n "$proxy_password" ]]; then
  IFS=',' read -r -a _session_ids <<<"$proxy_session_ids"
  while IFS= read -r endpoint; do
    variant_host="$(jq -r '.host' <<<"$endpoint")"
    variant_port="$(jq -r '.port' <<<"$endpoint")"
    for session_id in "${_session_ids[@]}"; do
      session_id="$(printf '%s' "$session_id" | xargs)"
      [[ -n "$session_id" ]] || continue
      templated_user="${proxy_username_template//\{session\}/$session_id}"
      encoded_user="$(uri_encode "$templated_user")"
      encoded_password="$(uri_encode "$proxy_password")"
      add_proxy_variant "http://${encoded_user}:${encoded_password}@${variant_host}:${variant_port}"
    done
  done < <(jq -c '.[]' <<<"$endpoint_variants")
elif [[ -n "$proxy_user" && -n "$proxy_password" ]]; then
  encoded_user="$(uri_encode "$proxy_user")"
  encoded_password="$(uri_encode "$proxy_password")"
  while IFS= read -r endpoint; do
    variant_host="$(jq -r '.host' <<<"$endpoint")"
    variant_port="$(jq -r '.port' <<<"$endpoint")"
    add_proxy_variant "http://${encoded_user}:${encoded_password}@${variant_host}:${variant_port}"
  done < <(jq -c '.[]' <<<"$endpoint_variants")
fi

add_proxy_variant "$proxy_url"

run_ytdlp_with_variants() {
  local mode="$1"
  shift
  local log_file="$1"
  shift
  local artifact="$1"
  shift
  local note_prefix="$1"
  shift
  local -a variants=()
  mapfile -t variants < <(jq -r '.[]' <<<"$proxy_variants")

  if [[ "${#variants[@]}" -eq 0 ]]; then
    if "$@" >"$log_file" 2>&1; then
      printf 'PASS|%s|%s without proxy\n' "$artifact" "$note_prefix"
      return 0
    fi
    printf 'FAIL|%s|%s without proxy\n' "$artifact" "$note_prefix"
    return 1
  fi

  local variant_log="$out/meta/${mode}_proxy_variants.log"
  : >"$variant_log"
  local variant_count=0
  for variant in "${variants[@]}"; do
    variant_count=$((variant_count + 1))
    safe_variant="$(python3 - "$variant" <<'PY'
import sys, urllib.parse
value = sys.argv[1]
try:
    parsed = urllib.parse.urlparse(value)
    host = parsed.hostname or ''
    port = parsed.port or ''
    print(f"{parsed.scheme}://<redacted>@{host}:{port}")
except Exception:
    print("<invalid>")
PY
)"
    printf 'variant_%s=%s\n' "$variant_count" "$safe_variant" >>"$variant_log"
    if "$@" --proxy "$variant" >"$log_file" 2>&1; then
      printf 'PASS|%s|%s after %s variant(s)\n' "$artifact" "$note_prefix" "$variant_count"
      return 0
    fi
    cat "$log_file" >>"$variant_log"
    printf '\n---\n' >>"$variant_log"
  done

  printf 'FAIL|%s|%s after %s variant(s)\n' "$artifact" "$note_prefix" "$variant_count"
  return 1
}

# rung 1: youtube-transcript-api
if python3 -c 'import youtube_transcript_api' >/dev/null 2>&1; then
  py_out="$out/raw/youtube_transcript_api.json"
  transcript_api_variants_log="$out/meta/youtube_transcript_api_variants.log"
  : >"$transcript_api_variants_log"
  transcript_api_success=0
  transcript_api_attempts=0
  if [[ -n "$proxy_user" && -n "$proxy_password" ]]; then
    while IFS= read -r endpoint; do
      endpoint_host="$(jq -r '.host' <<<"$endpoint")"
      endpoint_port="$(jq -r '.port' <<<"$endpoint")"
      [[ -n "$endpoint_host" && -n "$endpoint_port" ]] || continue
      transcript_api_attempts=$((transcript_api_attempts + 1))
      export WEBSHARE_PROXY_HOST_RESOLVED="$endpoint_host"
      export WEBSHARE_TRANSCRIPT_PROXY_PORT_RESOLVED="$endpoint_port"
      if timeout "${transcript_api_timeout_seconds}s" python3 - <<PY > "$py_out" 2>"$out/meta/youtube_transcript_api.err"
import json
import os
from youtube_transcript_api import YouTubeTranscriptApi
from youtube_transcript_api.proxies import WebshareProxyConfig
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

proxy_username = os.getenv("WEBSHARE_PROXY_USERNAME_RESOLVED", "")
proxy_password = os.getenv("WEBSHARE_PROXY_PASSWORD_RESOLVED", "")
proxy_host = os.getenv("WEBSHARE_PROXY_HOST_RESOLVED", "p.webshare.io")
proxy_port = int(os.getenv("WEBSHARE_TRANSCRIPT_PROXY_PORT_RESOLVED", "80") or "80")
country_text = os.getenv("WEBSHARE_PROXY_COUNTRIES_RESOLVED", "")
filter_ip_locations = [item.strip() for item in country_text.split(",") if item.strip()]
retries_when_blocked = int(os.getenv("WEBSHARE_PROXY_RETRIES_WHEN_BLOCKED_RESOLVED", "10") or "10")

kwargs = {}
if proxy_username and proxy_password:
    kwargs["proxy_config"] = WebshareProxyConfig(
        proxy_username=proxy_username,
        proxy_password=proxy_password,
        filter_ip_locations=filter_ip_locations or None,
        retries_when_blocked=retries_when_blocked,
        domain_name=proxy_host,
        proxy_port=proxy_port,
    )

payload = None
api = YouTubeTranscriptApi(**kwargs)
if hasattr(api, "fetch"):
    payload = api.fetch(vid)
elif hasattr(YouTubeTranscriptApi, "get_transcript"):
    payload = YouTubeTranscriptApi.get_transcript(vid)
else:
    if hasattr(api, "list"):
        tr = api.list(vid).find_transcript(["en"]).fetch()
        payload = tr
    else:
        raise RuntimeError("unsupported youtube_transcript_api interface")

print(json.dumps(normalize(payload), ensure_ascii=False))
PY
      then
        transcript_obtained=1
        transcript_api_success=1
        add_attempt "1" "youtube_transcript_api" "PASS" "$py_out" "transcript fetched via WebshareProxyConfig on ${endpoint_host}:${endpoint_port} after ${transcript_api_attempts} endpoint(s)"
        break
      fi
      {
        printf 'endpoint_%s=%s:%s\n' "$transcript_api_attempts" "$endpoint_host" "$endpoint_port"
        sed -n '1,120p' "$out/meta/youtube_transcript_api.err"
        printf '\n---\n'
      } >>"$transcript_api_variants_log"
      if rg -q '407 Proxy Authentication Required|404 Not Found|Connection refused' "$out/meta/youtube_transcript_api.err" 2>/dev/null; then
        break
      fi
    done < <(jq -c '.[]' <<<"$endpoint_variants")
  else
    if timeout "${transcript_api_timeout_seconds}s" python3 - <<PY > "$py_out" 2>"$out/meta/youtube_transcript_api.err"
import json
import os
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
api = YouTubeTranscriptApi()
if hasattr(api, "fetch"):
    payload = api.fetch(vid)
elif hasattr(api, "list"):
    payload = api.list(vid).find_transcript(["en"]).fetch()
elif hasattr(YouTubeTranscriptApi, "get_transcript"):
    payload = YouTubeTranscriptApi.get_transcript(vid)
else:
    raise RuntimeError("unsupported youtube_transcript_api interface")
print(json.dumps(normalize(payload), ensure_ascii=False))
PY
    then
      transcript_obtained=1
      transcript_api_success=1
      add_attempt "1" "youtube_transcript_api" "PASS" "$py_out" "transcript fetched without proxy credentials"
    fi
  fi

  if [[ $transcript_api_success -eq 0 ]]; then
    if [[ -n "$proxy_user" && -n "$proxy_password" ]]; then
      add_attempt "1" "youtube_transcript_api" "FAIL" "$py_out" "library fetch failed across ${transcript_api_attempts} endpoint(s)"
    else
      add_attempt "1" "youtube_transcript_api" "FAIL" "$py_out" "library fetch failed"
    fi
  fi
else
  add_attempt "1" "youtube_transcript_api" "SKIP" "" "python module missing"
fi

# rung 2: yt-dlp subtitles
if [[ $transcript_obtained -eq 1 ]]; then
  add_attempt "2" "yt_dlp_subtitles" "SKIP" "" "transcript already captured by youtube_transcript_api"
elif command -v yt-dlp >/dev/null 2>&1; then
  subdir="$out/raw/yt_dlp_subs"
  mkdir -p "$subdir"
  result="$(run_ytdlp_with_variants "yt_dlp_subs" "$out/meta/yt_dlp_subs.log" "$subdir" "subtitle extraction attempted" yt-dlp --skip-download --no-check-formats --write-auto-sub --write-sub --sub-langs "en.*" --extractor-args "youtube:player_client=web,android" -o "$subdir/%(id)s.%(ext)s" "$input" || true)"
  result_status="${result%%|*}"
  result="${result#*|}"
  result_artifact="${result%%|*}"
  result_note="${result#*|}"
  if [[ "$result_status" == "PASS" ]]; then
    transcript_obtained=1
    add_attempt "2" "yt_dlp_subtitles" "PASS" "$result_artifact" "$result_note"
  else
    add_attempt "2" "yt_dlp_subtitles" "FAIL" "$result_artifact" "$result_note"
  fi
else
  add_attempt "2" "yt_dlp_subtitles" "SKIP" "" "yt-dlp missing"
fi

# rung 3: yt-dlp audio + transcription fallback (placeholder)
if [[ $transcript_obtained -eq 1 ]]; then
  add_attempt "3" "yt_dlp_audio_fallback" "SKIP" "" "transcript already captured by earlier rung"
elif command -v yt-dlp >/dev/null 2>&1 && command -v ffmpeg >/dev/null 2>&1; then
  audio="$out/raw/audio.m4a"
  result="$(run_ytdlp_with_variants "yt_dlp_audio" "$out/meta/yt_dlp_audio.log" "$audio" "audio fetch attempted" yt-dlp -f "bestaudio/best" --extractor-args "youtube:player_client=web,android" -o "$audio" "$input" || true)"
  result_status="${result%%|*}"
  result="${result#*|}"
  result_artifact="${result%%|*}"
  result_note="${result#*|}"
  if [[ "$result_status" == "PASS" ]]; then
    add_attempt "3" "yt_dlp_audio_fallback" "PASS" "$result_artifact" "$result_note"
  else
    add_attempt "3" "yt_dlp_audio_fallback" "FAIL" "$result_artifact" "$result_note"
  fi
else
  add_attempt "3" "yt_dlp_audio_fallback" "SKIP" "" "yt-dlp/ffmpeg missing"
fi

# rung 4: browser lane (Webshare -> HyperBrowser via research_browser)
browser_json="$out/raw/browser_fetch.json"
if [[ $transcript_obtained -eq 1 ]]; then
  add_attempt "4" "browser_playwright" "SKIP" "" "transcript already captured by earlier rung"
elif [[ -f "$browser_helper" ]]; then
  if "$node_bin" "$browser_helper" "$input" >"$browser_json" 2>"$out/meta/browser_fetch.err"; then
    browser_text="$(jq -r '(.transcript // .content // .metadata.content // "")' "$browser_json" 2>/dev/null || true)"
    if [[ -n "${browser_text// }" ]]; then
      transcript_obtained=1
      add_attempt "4" "browser_playwright" "PASS" "$browser_json" "browser-backed extraction returned content"
    else
      add_attempt "4" "browser_playwright" "FAIL" "$browser_json" "browser-backed extraction returned no content"
    fi
  else
    add_attempt "4" "browser_playwright" "FAIL" "$browser_json" "browser-backed extraction failed"
  fi
else
  add_attempt "4" "browser_playwright" "SKIP" "" "browser helper unavailable"
fi

# rung 5: YouTube Data API metadata sidecar
if [ -n "${YOUTUBE_API_KEY:-}" ]; then
  meta_file="$out/raw/youtube_api_metadata.json"
  if curl -fsS "https://www.googleapis.com/youtube/v3/videos?part=snippet,contentDetails,liveStreamingDetails&id=$video_id&key=${YOUTUBE_API_KEY}" -o "$meta_file"; then
    add_attempt "5" "youtube_data_api" "PASS" "$meta_file" "metadata fetched"
  else
    add_attempt "5" "youtube_data_api" "FAIL" "$meta_file" "metadata fetch failed"
  fi
else
  add_attempt "5" "youtube_data_api" "SKIP" "" "YOUTUBE_API_KEY missing"
fi

# rung 6: gemini-video-watch
if command -v gemini-video-watch >/dev/null 2>&1; then
  add_attempt "6" "gemini_video_watch" "PARTIAL" "" "binary present; not executed in lightweight smoke"
else
  add_attempt "6" "gemini_video_watch" "SKIP" "" "binary missing"
fi

# rung 7: scrapling
if python3 -c 'import scrapling' >/dev/null 2>&1; then
  add_attempt "7" "scrapling" "PARTIAL" "" "scrapling importable"
else
  add_attempt "7" "scrapling" "SKIP" "" "scrapling unavailable"
fi

# rung 8: vpn/proxy
if [[ $proxy_env_configured -eq 1 ]] || [ -n "${SCRAPING_PROXY_URL:-}" ] || [ -n "${HTTPS_PROXY:-}" ] || [ -n "${HTTP_PROXY:-}" ]; then
  add_attempt "8" "vpn_proxy_lane" "PASS" "" "proxy env configured and exported"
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
