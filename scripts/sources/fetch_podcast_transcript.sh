#!/usr/bin/env bash
set -euo pipefail

export PATH="$PATH:$HOME/.npm-global/bin:$HOME/.local/bin"

if [[ $# -lt 2 ]]; then
  echo "usage: $0 <query_or_rss_url> <output_dir>" >&2
  exit 2
fi

query="$1"
out="$2"
mkdir -p "$out/raw" "$out/meta" "$out/transcripts"

source_archives_env="${SOURCE_ARCHIVES_ENV_FILE:-/home/claw/.config/source-archives.env}"
openclaw_env="${OPENCLAW_ENV_FILE:-/home/claw/.openclaw/.env}"
if [[ -f "$openclaw_env" ]]; then
  # shellcheck disable=SC1090
  source "$openclaw_env"
fi
if [[ -f "$source_archives_env" ]]; then
  # shellcheck disable=SC1090
  source "$source_archives_env"
fi

attempts='[]'
add() {
  attempts=$(jq --arg s "$1" --arg m "$2" --arg st "$3" --arg a "$4" --arg n "$5" '. + [{step:$s,method:$m,status:$st,artifact:$a,note:$n}]' <<<"$attempts")
}

work="$out/raw/work"
mkdir -p "$work"

feed_xml="$out/raw/feed.xml"
episodes_json="$out/meta/episodes.json"
transcript_text="$out/meta/transcript.txt"
transcript_md="$out/transcripts/podcast_transcript.md"

python3 - <<'PY' "$query" "$feed_xml" "$episodes_json" "$work"
import json, os, re, sys, hashlib, time, urllib.parse
from html import unescape

query = sys.argv[1]
feed_xml = sys.argv[2]
episodes_json = sys.argv[3]
work = sys.argv[4]

podcast_key = os.getenv('PODCASTINDEX_API_KEY', '')
podcast_secret = os.getenv('PODCASTINDEX_API_SECRET', '')

def write_json(path, obj):
    with open(path, 'w', encoding='utf-8') as fh:
        json.dump(obj, fh, indent=2)

def is_url(value):
    return re.match(r'^https?://', value or '', re.I) is not None

def fetch_text(url, headers=None):
    import requests
    resp = requests.get(url, headers=headers or {}, timeout=30)
    resp.raise_for_status()
    return resp.text

def fetch_binary(url, path):
    import requests
    with requests.get(url, stream=True, timeout=60) as resp:
        resp.raise_for_status()
        with open(path, 'wb') as fh:
            for chunk in resp.iter_content(chunk_size=1024 * 64):
                if chunk:
                    fh.write(chunk)

def parse_feed(xml):
    import xml.etree.ElementTree as ET
    episodes = []
    try:
      root = ET.fromstring(xml)
    except Exception:
      return episodes
    ns = {'podcast': 'https://podcastindex.org/namespace/1.0'}
    items = root.findall('.//item')
    for item in items[:10]:
      def txt(tag):
        node = item.find(tag)
        return (node.text or '').strip() if node is not None and node.text else ''
      enclosure = item.find('enclosure')
      transcript = item.find('podcast:transcript', ns)
      description = txt('description')
      content = txt('{http://purl.org/rss/1.0/modules/content/}encoded')
      links = re.findall(r'https?://[^"\'<>\s]+', f'{description} {content}')
      transcript_hint = ''
      for link in links:
        if re.search(r'transcript|captions?|subtitle', link, re.I):
          transcript_hint = link
          break
      episodes.append({
        'title': txt('title'),
        'link': txt('link'),
        'guid': txt('guid'),
        'published_at': txt('pubDate'),
        'description': unescape(re.sub(r'<[^>]+>', ' ', description)).strip(),
        'audio_url': enclosure.get('url') if enclosure is not None else '',
        'transcript_url': (transcript.get('url') if transcript is not None else '') or transcript_hint,
        'transcript_type': transcript.get('type') if transcript is not None else ''
      })
    return episodes

def podcastindex_feed_url(term):
    import requests, hashlib, time
    if not (podcast_key and podcast_secret):
      return ''
    ts = str(int(time.time()))
    auth = hashlib.sha1(f'{podcast_key}{podcast_secret}{ts}'.encode()).hexdigest()
    url = 'https://api.podcastindex.org/api/1.0/search/byterm?q=' + urllib.parse.quote(term)
    resp = requests.get(url, headers={
      'X-Auth-Key': podcast_key,
      'X-Auth-Date': ts,
      'Authorization': auth,
      'User-Agent': 'clawd/1.0 (podcast transcript fetch)',
      'Accept': 'application/json'
    }, timeout=30)
    resp.raise_for_status()
    data = resp.json()
    for feed in data.get('feeds', []):
      feed_url = feed.get('url') or feed.get('originalUrl') or ''
      if feed_url:
        return feed_url
    return ''

def itunes_feed_url(term):
    import requests
    url = 'https://itunes.apple.com/search'
    resp = requests.get(url, params={
        'media': 'podcast',
        'entity': 'podcast',
        'limit': 5,
        'term': term
    }, headers={'User-Agent': 'clawd/1.0 (podcast transcript fetch)'}, timeout=30)
    resp.raise_for_status()
    data = resp.json()
    for result in data.get('results', []):
        feed_url = result.get('feedUrl') or ''
        if feed_url:
            return feed_url
    return ''

feed_url = query if is_url(query) else (podcastindex_feed_url(query) or itunes_feed_url(query))
if not feed_url:
    write_json(episodes_json, {'status': 'no_feed', 'episodes': []})
    sys.exit(10)

xml = fetch_text(feed_url)
with open(feed_xml, 'w', encoding='utf-8') as fh:
    fh.write(xml)
episodes = parse_feed(xml)
write_json(episodes_json, {'status': 'ok', 'feed_url': feed_url, 'episodes': episodes})
sys.exit(0 if episodes else 11)
PY
py_status=$?
if [[ $py_status -eq 10 ]]; then
  add "1" "podcast_feed_discovery" "SKIP" "$episodes_json" "no feed URL discovered; PodcastIndex creds may be missing"
elif [[ $py_status -eq 11 ]]; then
  add "1" "podcast_feed_discovery" "PARTIAL" "$episodes_json" "feed fetched but no episodes parsed"
else
  add "1" "podcast_feed_discovery" "PASS" "$episodes_json" "feed fetched and episodes parsed"
fi

transcript_found=0

if [[ -f "$episodes_json" ]] && jq -e '.episodes | length > 0' "$episodes_json" >/dev/null 2>&1; then
  while IFS= read -r episode; do
    title="$(jq -r '.title // "Podcast episode"' <<<"$episode")"
    link="$(jq -r '.link // ""' <<<"$episode")"
    transcript_url="$(jq -r '.transcript_url // ""' <<<"$episode")"
    audio_url="$(jq -r '.audio_url // ""' <<<"$episode")"

    if [[ -n "$transcript_url" && "$transcript_url" != "null" ]]; then
      if python3 - <<'PY' "$transcript_url" "$transcript_text"
import re, sys, requests
from html import unescape
url = sys.argv[1]
out = sys.argv[2]
resp = requests.get(url, timeout=30, headers={'user-agent': 'clawd podcast transcript fetch'})
resp.raise_for_status()
text = resp.text
text = re.sub(r'<script[\s\S]*?</script>', ' ', text, flags=re.I)
text = re.sub(r'<style[\s\S]*?</style>', ' ', text, flags=re.I)
text = re.sub(r'<[^>]+>', ' ', text)
text = unescape(text)
text = re.sub(r'\s+', ' ', text).strip()
if len(text) < 200:
    raise SystemExit(1)
open(out, 'w', encoding='utf-8').write(text + '\n')
PY
      then
        add "2" "official_transcript_url" "PASS" "$transcript_text" "used transcript URL from feed"
        transcript_found=1
        {
          printf '# %s\n\n' "$title"
          printf -- '- source_url: %s\n' "$link"
          printf -- '- transcript_url: %s\n' "$transcript_url"
          printf -- '- source_type: podcast_transcript_archive\n\n'
          cat "$transcript_text"
        } >"$transcript_md"
        break
      else
        add "2" "official_transcript_url" "FAIL" "$transcript_url" "transcript URL fetch/parse failed"
      fi
    fi

    if [[ "$transcript_found" -eq 0 && -n "$audio_url" && "${OPENAI_API_KEY:-}" != "" ]]; then
      audio_dir="$work/audio"
      chunk_dir="$work/chunks"
      mkdir -p "$audio_dir" "$chunk_dir"
      audio_file="$audio_dir/source.mp3"
      if ffmpeg -y -nostdin -i "$audio_url" -ac 1 -ar 16000 -b:a 32k -t "${PODCAST_TRANSCRIBE_MAX_SECONDS:-1800}" "$audio_file" >/dev/null 2>&1; then
        add "3" "audio_capture" "PASS" "$audio_file" "captured bounded podcast audio"
        rm -f "$chunk_dir"/chunk-*.mp3
        if ffmpeg -y -nostdin -i "$audio_file" -f segment -segment_time "${PODCAST_TRANSCRIBE_CHUNK_SECONDS:-600}" -c copy "$chunk_dir/chunk-%03d.mp3" >/dev/null 2>&1; then
          add "4" "audio_chunking" "PASS" "$chunk_dir" "audio chunked for transcription"
          python3 - <<'PY' "$chunk_dir" "$transcript_text"
import json, os, sys, requests
chunk_dir = sys.argv[1]
out = sys.argv[2]
api_key = os.environ['OPENAI_API_KEY']
parts = []
for name in sorted(os.listdir(chunk_dir)):
    if not name.endswith('.mp3'):
        continue
    path = os.path.join(chunk_dir, name)
    with open(path, 'rb') as fh:
        resp = requests.post(
            'https://api.openai.com/v1/audio/transcriptions',
            headers={'Authorization': f'Bearer {api_key}'},
            data={'model': 'whisper-1', 'language': os.getenv('PODCAST_TRANSCRIBE_LANGUAGE', 'en')},
            files={'file': (name, fh, 'audio/mpeg')},
            timeout=300
        )
    resp.raise_for_status()
    text = (resp.json().get('text') or '').strip()
    if text:
        parts.append(text)
full = '\n\n'.join(parts).strip()
if len(full) < 200:
    raise SystemExit(1)
open(out, 'w', encoding='utf-8').write(full + '\n')
PY
          if [[ -s "$transcript_text" ]]; then
            add "5" "whisper_transcribe" "PASS" "$transcript_text" "transcribed podcast audio with Whisper"
            transcript_found=1
            {
              printf '# %s\n\n' "$title"
              printf -- '- source_url: %s\n' "$link"
              printf -- '- audio_url: %s\n' "$audio_url"
              printf -- '- source_type: podcast_audio_transcript\n\n'
              cat "$transcript_text"
            } >"$transcript_md"
            break
          else
            add "5" "whisper_transcribe" "FAIL" "$chunk_dir" "whisper returned no useful transcript"
          fi
        else
          add "4" "audio_chunking" "FAIL" "$chunk_dir" "ffmpeg chunking failed"
        fi
      else
        add "3" "audio_capture" "FAIL" "$audio_url" "ffmpeg could not capture podcast audio"
      fi
    elif [[ "$transcript_found" -eq 0 && -n "$audio_url" ]]; then
      add "3" "audio_capture" "SKIP" "$audio_url" "OPENAI_API_KEY missing for audio transcription"
    fi
  done < <(jq -c '.episodes[]' "$episodes_json")
fi

if [[ "$transcript_found" -eq 1 ]]; then
  status="PASS"
  note="podcast transcript captured"
else
  status="FAIL"
  note="no podcast transcript captured"
fi

jq -n --arg query "$query" --arg status "$status" --arg note "$note" --arg transcript "$transcript_md" --argjson attempts "$attempts" '{
  query: $query,
  status: $status,
  note: $note,
  transcript_artifact: $transcript,
  attempts: $attempts
}' > "$out/meta/status.json"

echo "$out/meta/status.json"
