# OpenClaw Runtime Inventory
_Generated: 2026-03-14 UTC_

---

## 1. Node / npm Versions

| Runtime | Version |
|---------|---------|
| Node.js | v22.22.0 |
| npm     | 10.9.4  |
| pnpm    | 10.30.1 (global npm) |

**Node engine requirement (package.json):** `>=22.12.0` ✅

---

## 2. OpenClaw Version + Build Info

| Field     | Value |
|-----------|-------|
| Version   | `2026.3.8` |
| Commit    | `3caab9260cb0a0064e6a37b2de3bedc8a547e599` |
| Built at  | `2026-03-09T07:44:19.373Z` |
| CLI (`openclaw --version`) | `2026.3.1` _(installed CLI; dev package is 2026.3.8)_ |
| Package name | `openclaw` |
| License  | MIT |
| Package manager (dev) | pnpm@10.23.0 |

> **Note:** `openclaw --version` reports `2026.3.1` (from globally installed npm package), while the dev source at `/home/claw/openclaw-dev/package.json` is `2026.3.8`. The npm-global install (`~/.npm-global`) also shows `2026.3.8` — the CLI binary may be pointing to an older copy.

---

## 3. Extension List

Source: `/home/claw/openclaw-dev/extensions/` (matches `/home/claw/openclaw-live-dev/extensions/`)

| Extension |
|-----------|
| acpx |
| bluebubbles |
| copilot-proxy |
| device-pair |
| diagnostics-otel |
| diffs |
| discord |
| feishu |
| google-antigravity-auth |
| google-gemini-cli-auth |
| googlechat |
| imessage |
| irc |
| line |
| llm-task |
| lobster |
| matrix |
| mattermost |
| memory-core |
| memory-lancedb |
| minimax-portal-auth |
| msteams |
| nextcloud-talk |
| nostr |
| open-prose |
| phone-control |
| qwen-portal-auth |
| shared |
| signal |
| slack |
| synology-chat |
| talk-voice |
| telegram |
| test-utils |
| thread-ownership |
| tlon |
| twitch |
| voice-call |
| whatsapp |
| zalo |
| zalouser |

**Total: 41 extensions**

---

## 4. Installed OpenClaw Skills

Source: `~/.npm-global/lib/node_modules/openclaw/skills/`

| Skill |
|-------|
| 1password |
| apple-notes |
| apple-reminders |
| bear-notes |
| blogwatcher |
| blucli |
| bluebubbles |
| camsnap |
| canvas |
| clawhub |
| coding-agent |
| discord |
| eightctl |
| gemini |
| gh-issues |
| gifgrep |
| github |
| gog |
| goplaces |
| healthcheck |
| himalaya |
| imsg |
| mcporter |
| model-usage |
| nano-banana-pro |
| nano-pdf |
| notion |
| obsidian |
| openai-image-gen |
| openai-whisper |
| openai-whisper-api |
| openhue |
| oracle |
| ordercli |
| peekaboo |
| sag |
| session-logs |
| sherpa-onnx-tts |
| skill-creator |
| slack |
| songsee |
| sonoscli |
| spotify-player |
| summarize |
| things-mac |
| tmux |
| trello |
| video-frames |
| voice-call |
| wacli |
| weather |
| xurl |

**Total: 52 skills**

---

## 5. Key Global npm Packages

Source: `npm ls -g --depth=0` (prefix: `~/.npm-global`)

| Package | Version |
|---------|---------|
| @autonia/gog | 0.1.0 |
| @lancedb/lancedb | 0.26.2 |
| @letta-ai/letta-code | 0.18.2 |
| @openai/codex | 0.114.0 |
| @steipete/oracle | 0.8.6 |
| @xray2016/openclaw-mem0 | 1.0.5 |
| clawhub | 0.7.0 |
| eslint | 10.0.3 |
| localclaw | _(local link)_ |
| mem0ai | 2.2.4 |
| openclaw | 2026.3.8 |
| pinchtab | 0.7.6 |
| pnpm | 10.30.1 |
| prettier | 3.8.1 |

---

## 6. openclaw.json Config Keys

Source: `/home/claw/.openclaw/openclaw.json`

Top-level keys present (secrets masked):
`agents`, `auth`, `channels`, `commands`, `cron`, `env`, `gateway`, `hooks`, `messages`, `meta`, `models`, `plugins`, `secrets`, `session`, `talk`, `tools`, `wizard`
