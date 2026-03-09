#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "usage: $0 <source_id> [registry_json]" >&2
  exit 2
fi

source_id="$1"
registry="${2:-/home/claw/clawd/state/source_registry.json}"

python3 - "$source_id" "$registry" <<'PY'
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path

source_id = sys.argv[1]
registry_path = Path(sys.argv[2])
auth_profiles_path = Path('/home/claw/.openclaw/agents/main/agent/auth-profiles.json')
env_file_path = Path('/home/claw/.openclaw/.env')
secrets_path = Path('/home/claw/.openclaw/secrets.json')
ssh_config_path = Path('/home/claw/.ssh/config')
project_env_files = [
    Path('/home/claw/clawcodex/.env'),
    Path('/home/claw/clawcodex/.env.local'),
    Path('/home/claw/clawd/.env'),
]

if not registry_path.exists():
    print(f'registry_missing: {registry_path}')
    sys.exit(3)

registry = json.loads(registry_path.read_text(encoding='utf-8'))
entry = None
for s in registry.get('sources', []):
    if s.get('source_id') == source_id:
        entry = s
        break
if not entry:
    print(f'unknown_source_id: {source_id}')
    sys.exit(4)

profiles = {}
if auth_profiles_path.exists():
    try:
        profiles = json.loads(auth_profiles_path.read_text(encoding='utf-8')).get('profiles', {})
    except Exception:
        profiles = {}

env_names = set()
if env_file_path.exists():
    for line in env_file_path.read_text(encoding='utf-8').splitlines():
        line = line.strip()
        if not line or line.startswith('#') or '=' not in line:
            continue
        k, v = line.split('=', 1)
        if v.strip():
            env_names.add(k.strip())

env_names |= {k for k, v in os.environ.items() if isinstance(v, str) and v}
for p in project_env_files:
    if not p.exists():
        continue
    try:
        for line in p.read_text(encoding='utf-8', errors='ignore').splitlines():
            line = line.strip()
            if not line or line.startswith('#') or '=' not in line:
                continue
            k, v = line.split('=', 1)
            if v.strip():
                env_names.add(k.strip())
    except Exception:
        pass

secrets_paths = []
if secrets_path.exists():
    try:
        raw = json.loads(secrets_path.read_text(encoding='utf-8'))
        def walk(obj, prefix=''):
            if isinstance(obj, dict):
                for k, v in obj.items():
                    p = f'{prefix}.{k}' if prefix else k
                    secrets_paths.append(p)
                    walk(v, p)
            elif isinstance(obj, list):
                for i, v in enumerate(obj):
                    walk(v, f'{prefix}[{i}]')
        walk(raw)
    except Exception:
        pass

provider_hint = {
    'google_workspace_gog': ['google'],
    'youtube_data_api': ['google'],
    'youtube_gemini_video_watch': ['google'],
    'x_twitter_query': ['twitter'],
    'x_twitter_api': ['twitter'],
    'openrouter': ['openrouter'],
}
hints = provider_hint.get(source_id, [])
if not hints:
    sid = source_id.lower()
    if 'google' in sid or 'youtube' in sid:
        hints = ['google']
    elif 'x_' in sid or 'twitter' in sid:
        hints = ['x', 'twitter']

profile_ref_hits = []
if hints:
    for pid, p in profiles.items():
        provider = str((p.get('provider') or p.get('source', {}).get('provider') or '')).lower()
        if not any(h in provider for h in hints):
            continue
        has_ref = any(k in p for k in ('keyRef', 'tokenRef'))
        if has_ref or p.get('type') == 'oauth':
            profile_ref_hits.append(pid)

auth_env_names = entry.get('auth_env_names') or []
auth_env_present = [n for n in auth_env_names if n in env_names]

helper_hits = []
for cmd in ('gog', 'pinchtab', 'yt-dlp'):
    if shutil.which(cmd):
        helper_hits.append(cmd)

if ssh_config_path.exists():
    txt = ssh_config_path.read_text(encoding='utf-8', errors='ignore')
    if 'macbook-tailnet' in txt:
        helper_hits.append('ssh:macbook-tailnet')
        if source_id == 'google_workspace_gog':
            try:
                probe = subprocess.run(
                    ['ssh', '-o', 'BatchMode=yes', '-o', 'ConnectTimeout=6', 'macbook-tailnet',
                     'test -f \"$HOME/Library/Application Support/gogcli/credentials.json\" && echo gogcli_credentials=present || echo gogcli_credentials=missing'],
                    text=True, capture_output=True, timeout=8
                )
                if 'gogcli_credentials=present' in (probe.stdout or ''):
                    helper_hits.append('ssh:macbook:gogcli_credentials')
            except Exception:
                pass

secret_hint_hits = []
for p in secrets_paths:
    lp = p.lower()
    if any(h in lp for h in hints):
        secret_hint_hits.append(p)

print(f"source_id={source_id}")
print(f"status={entry.get('current_status')}")
print(f"present={entry.get('present')}")
print(f"auth_env_names={','.join(auth_env_names) if auth_env_names else '-'}")
print(f"auth_env_present={','.join(auth_env_present) if auth_env_present else '-'}")
print(f"profile_ref_hits={','.join(profile_ref_hits) if profile_ref_hits else '-'}")
print(f"secret_hint_hits={len(secret_hint_hits)}")
print(f"helper_hits={','.join(helper_hits) if helper_hits else '-'}")

auth_method = str(entry.get('auth_method') or '').lower()

if auth_method in ('none', 'local_service', 'ssh_key'):
    auth_state = 'AUTH_SIGNAL_NOT_REQUIRED'
elif profile_ref_hits or auth_env_present:
    auth_state = 'AUTH_SIGNAL_PRESENT'
elif secret_hint_hits:
    auth_state = 'AUTH_SIGNAL_INDIRECT'
elif source_id == 'x_twitter_api' and str(entry.get('current_status')).upper() == 'PASS' and bool(entry.get('smoke_tested')):
    auth_state = 'AUTH_SIGNAL_PROBE_CONFIRMED'
elif source_id == 'google_workspace_gog' and 'ssh:macbook:gogcli_credentials' in helper_hits:
    auth_state = 'AUTH_SIGNAL_PRESENT_WITH_REMOTE_LANE'
else:
    auth_state = 'AUTH_SIGNAL_MISSING'
print(f"corrected_auth_state={auth_state}")
PY
