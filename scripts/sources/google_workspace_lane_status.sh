#!/usr/bin/env bash
set -euo pipefail

echo "local_gog_bin=$(command -v gog || true)"
echo "local_gcloud_bin=$(command -v gcloud || true)"

auth_profile_signal=$(python3 - <<'PY'
import json
p='/home/claw/.openclaw/agents/main/agent/auth-profiles.json'
try:
    d=json.load(open(p))
except Exception:
    print('missing')
    raise SystemExit(0)
profiles=d.get('profiles',{})
keys=[k for k,v in profiles.items() if 'google' in str((v.get('provider') or '')).lower()]
print('present' if keys else 'missing')
PY
)
echo "openclaw_google_auth_profile_signal=${auth_profile_signal}"

if ssh -o BatchMode=yes -o ConnectTimeout=6 macbook-tailnet 'echo ok' >/dev/null 2>&1; then
  echo "ssh_macbook_tailnet=reachable"
  ssh -o BatchMode=yes -o ConnectTimeout=6 macbook-tailnet '
    set -e
    test -f "$HOME/Library/Application Support/gogcli/credentials.json" && echo "remote_gogcli_credentials=present" || echo "remote_gogcli_credentials=missing"
    command -v gog >/dev/null 2>&1 && echo "remote_gog_bin=present" || echo "remote_gog_bin=missing"
    command -v gcloud >/dev/null 2>&1 && echo "remote_gcloud_bin=present" || echo "remote_gcloud_bin=missing"
  '
else
  echo "ssh_macbook_tailnet=unreachable"
fi
