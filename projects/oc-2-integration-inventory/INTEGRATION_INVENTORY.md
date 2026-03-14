# Integration & Channel Inventory — OpenClaw
**Generated:** 2026-03-14T00:44 UTC  
**Source:** `/home/claw/.openclaw/openclaw.json`, secrets.json, jobs.json, control_state.json  
**Version:** OpenClaw 2026.3.8 (lastTouchedAt: 2026-03-13T22:49:09Z)

---

## 1. Channel Plugins

| Channel | Status | Config Keys Present | Notes |
|---------|--------|---------------------|-------|
| **telegram** | ACTIVE | enabled, dmPolicy, allowFrom, groupAllowFrom, streaming, network | DM allowlist: [6313999288]; groupPolicy: disabled; streaming: partial |
| discord | CONFIGURED (not active) | extension installed only | No entry in `.channels` config |
| slack | CONFIGURED (not active) | extension installed only | No entry in `.channels` config |
| whatsapp | CONFIGURED (not active) | extension installed only | No entry in `.channels` config |
| imessage / bluebubbles | CONFIGURED (not active) | extension installed only | No entry in `.channels` config |
| matrix | CONFIGURED (not active) | extension installed only | No entry in `.channels` config |
| msteams | CONFIGURED (not active) | extension installed only | No entry in `.channels` config |
| signal | CONFIGURED (not active) | extension installed only | No entry in `.channels` config |
| line | CONFIGURED (not active) | extension installed only | No entry in `.channels` config |
| irc | CONFIGURED (not active) | extension installed only | No entry in `.channels` config |
| mattermost | CONFIGURED (not active) | extension installed only | No entry in `.channels` config |
| nextcloud-talk | CONFIGURED (not active) | extension installed only | No entry in `.channels` config |
| tlon | CONFIGURED (not active) | extension installed only | No entry in `.channels` config |
| twitch | CONFIGURED (not active) | extension installed only | No entry in `.channels` config |
| nostr | CONFIGURED (not active) | extension installed only | No entry in `.channels` config |
| googlechat | CONFIGURED (not active) | extension installed only | No entry in `.channels` config |
| zalo | CONFIGURED (not active) | extension installed only | No entry in `.channels` config |
| synology-chat | CONFIGURED (not active) | extension installed only | No entry in `.channels` config |

---

## 2. Cron / Scheduled Jobs

All jobs target `agentId: main`, `sessionTarget: isolated`, `delivery.mode: none`.

| Job Name | Status | Schedule | Last Run Status | Interval / Expression |
|----------|--------|----------|-----------------|-----------------------|
| softspot-orchestration-cycle | ACTIVE | every | ok | every 15m (900,000 ms) |
| softspot-health-watchdog | ACTIVE | every | ok | every 15m (900,000 ms) |
| commitments-llm-watchdog | ACTIVE | every | ok | every 15m (900,000 ms) |
| softspot-roadmap-tracker | ACTIVE | cron | (never run) | `0 9 * * *` UTC daily |
| weekly-tier45-review | ACTIVE | cron | (never run) | `0 12 * * 1` UTC Monday noon |
| md-reference-watchdog | ACTIVE | cron | (never run) | `0 */6 * * *` UTC every 6h |
| commitments-watchdog | ACTIVE | cron | (never run) | `15 */6 * * *` UTC every 6h |
| commitment-message-audit | ACTIVE | cron | (never run) | `30 */6 * * *` UTC every 6h |

**Control state (from runtime/control_state.json):**
- `softspot-orchestration-cycle`: running (started 00:41:33Z)
- `softspot-health-watchdog`: ok (last: warn — BRIDGE_QUEUE_DIR unbound var in team5)
- `commitments-llm-watchdog`: ok
- `commitments-watchdog`: ok
- `md-reference-watchdog`: ok
- `commitment-message-audit`: warn (unnecessary question detected at 23:03Z)

---

## 3. Installed Extensions (live-dev path: `/home/claw/openclaw-live-dev/extensions/`)

These are loaded via `plugins.load.paths`. Only `memory-lancedb` has an active entry in `plugins.entries`.

| Extension | Package Name | Active Entry | Notes |
|-----------|-------------|--------------|-------|
| acpx | @openclaw/acpx | No | ACP runtime / coding agent harness |
| bluebubbles | @openclaw/bluebubbles | No | iMessage via BlueBubbles |
| copilot-proxy | @openclaw/copilot-proxy | No | GitHub Copilot proxy |
| device-pair | (no package.json) | No | Device pairing |
| diagnostics-otel | @openclaw/diagnostics-otel | No | OpenTelemetry diagnostics |
| diffs | @openclaw/diffs | No | Diff viewer |
| discord | @openclaw/discord | No | Discord channel |
| feishu | @openclaw/feishu | No | Feishu / Lark |
| google-antigravity-auth | (no package.json) | No | Google auth extension |
| googlechat | @openclaw/googlechat | No | Google Chat |
| google-gemini-cli-auth | @openclaw/google-gemini-cli-auth | No | Gemini CLI auth |
| imessage | @openclaw/imessage | No | iMessage native |
| irc | @openclaw/irc | No | IRC |
| line | @openclaw/line | No | Line messenger |
| llm-task | @openclaw/llm-task | No | LLM task runner |
| lobster | @openclaw/lobster | No | Lobster extension |
| matrix | @openclaw/matrix | No | Matrix protocol |
| mattermost | @openclaw/mattermost | No | Mattermost |
| memory-core | @openclaw/memory-core | No | Memory core |
| **memory-lancedb** | @openclaw/memory-lancedb | **Yes (enabled)** | LanceDB vector memory; autoCapture+autoRecall; embedding: text-embedding-3-small via OpenAI |
| minimax-portal-auth | @openclaw/minimax-portal-auth | No | MiniMax portal auth |
| msteams | @openclaw/msteams | No | Microsoft Teams |
| nextcloud-talk | @openclaw/nextcloud-talk | No | Nextcloud Talk |
| nostr | @openclaw/nostr | No | Nostr protocol |
| open-prose | @openclaw/open-prose | No | OpenProse writing agent |
| phone-control | (no package.json) | No | Phone control |
| qwen-portal-auth | (no package.json) | No | Qwen portal auth |
| shared | (no package.json) | No | Shared utilities |
| signal | @openclaw/signal | No | Signal |
| slack | @openclaw/slack | No | Slack |
| synology-chat | @openclaw/synology-chat | No | Synology Chat |
| talk-voice | (no package.json) | No | Voice/TTS subsystem |
| telegram | @openclaw/telegram | No (channel config) | Active as channel |
| test-utils | (no package.json) | No | Test utilities |
| thread-ownership | (no package.json) | No | Thread ownership tracking |
| tlon | @openclaw/tlon | No | Tlon/Urbit |
| twitch | @openclaw/twitch | No | Twitch |
| voice-call | @openclaw/voice-call | No | Voice call |
| whatsapp | @openclaw/whatsapp | No | WhatsApp |
| zalo | @openclaw/zalo | No | Zalo |
| zalouser | @openclaw/zalouser | No | Zalo user extension |

---

## 4. External API Integrations

### 4.1 LLM Providers

| Provider | Status | Auth Mode | Secrets Key Present | Notes |
|----------|--------|-----------|---------------------|-------|
| **Anthropic** | ACTIVE | api_key (token) | Yes (`authProfiles/anthropic/token`, 108 chars) | Primary model: claude-sonnet-4-6 |
| **OpenAI (direct)** | CONFIGURED | token | Yes (`env/OPENAI_API_KEY`, 51 chars) | Used for embeddings; direct model list empty |
| **OpenAI Codex** | ACTIVE | oauth | OAuth profile set | Models: gpt-5.1-codex-mini, gpt-5.2, gpt-5.3-codex |
| **LiteLLM (local proxy)** | ACTIVE | api_key | Yes (`models/providers/litellm/apiKey`, 18 chars) | Local: http://127.0.0.1:4010; Models: tier1/tier2/tier3 + gpt-4o-mini; running (returns 401 for unauthed) |
| **OpenRouter** | ACTIVE | api_key | Yes (`authProfiles/openrouter/key`, 73 chars; `env/OPENROUTER_API_KEY`, 73 chars) | Models: gpt-4o-mini, gpt-5.2, gpt-5.2-pro |
| **Ollama** | CONFIGURED (not active) | api_key | Yes (`authProfiles/ollama/key`, 12 chars) | Profile configured; no models listed |
| **Google (Gemini)** | CONFIGURED | api_key | Yes (`authProfiles/google/defaultKey` + manualKey`, 39 chars each; `env/GEMINI_API_KEY`, 39 chars) | Configured via google-gemini-cli-auth extension |
| **Perplexity** | CONFIGURED | — | UNKNOWN | Model configured: `perplexity/sonar-pro`; key lookup path not found in secrets.json |

### 4.2 Voice / TTS

| Provider | Status | Secrets Key Present | Notes |
|----------|--------|---------------------|-------|
| **ElevenLabs** | ACTIVE | Yes (`talk/providers/elevenlabs/apiKey`, 93 chars) | Configured under `.talk.providers.elevenlabs` |
| **Default TTS** | ACTIVE | Yes (`talk/apiKey`, 72 chars) | Generic talk API key; used as default TTS |

### 4.3 Memory / Embedding

| Integration | Status | Notes |
|-------------|--------|-------|
| **LanceDB (memory-lancedb)** | ACTIVE | Vector store; autoCapture+autoRecall enabled |
| **OpenAI text-embedding-3-small** | ACTIVE | Used by memory-lancedb for embeddings; key via `${OPENAI_API_KEY}` |

### 4.4 Google Workspace

| Integration | Status | Notes |
|-------------|--------|-------|
| **Google OAuth (gog)** | CONFIGURED | `client_id` + `client_secret` present in `/home/claw/.openclaw/gog/credentials.json`; API keys present in secrets (`authProfiles/google/defaultKey`); access token freshness unknown |

### 4.5 Web Search

| Integration | Status | Notes |
|-------------|--------|-------|
| **Perplexity (sonar-pro)** | CONFIGURED | Model set in `tools.web.search.perplexity`; API key presence UNKNOWN (not found in secrets.json) |
| **Brave Search** | UNKNOWN | Used as tool in session; key not visible in openclaw.json |

---

## 5. Configured Agents

| Agent ID | Primary Model | Status |
|----------|--------------|--------|
| main | anthropic/claude-sonnet-4-6 | ACTIVE |
| orion | anthropic/claude-sonnet-4-6 | CONFIGURED |
| lens | anthropic/claude-sonnet-4-6 | CONFIGURED |
| trace | anthropic/claude-opus-4-6 | CONFIGURED |
| infra | openai-codex/gpt-5.2 | CONFIGURED |
| scribe | anthropic/claude-haiku-4-5 | CONFIGURED |
| echo | litellm/tier1 | CONFIGURED |
| code-anthropic-t1 | anthropic/claude-haiku-4-5 | CONFIGURED |
| code-anthropic-t2 | anthropic/claude-sonnet-4-6 | CONFIGURED |
| code-anthropic-t3 | anthropic/claude-opus-4-6 | CONFIGURED |
| code-openai-t1 | openai-codex/gpt-5.1-codex-mini | CONFIGURED |
| code-openai-t2 | openai-codex/gpt-5.2 | CONFIGURED |
| code-openai-t3 | openai-codex/gpt-5.3-codex | CONFIGURED |
| code-litellm-t1 | litellm/tier1 | CONFIGURED |
| code-litellm-t2 | litellm/tier2 | CONFIGURED |
| code-litellm-t3 | litellm/tier3 | CONFIGURED |

---

## 6. Node / Paired Device Connections

| Device | Status | Notes |
|--------|--------|-------|
| (none) | MISSING | `paired.json` exists but contains null values; `pending.json` is empty `{}` |

---

## 7. Webhook / HTTP Endpoints

| Endpoint | Status | Notes |
|----------|--------|-------|
| Gateway HTTP server | ACTIVE | Port 18790, loopback bind only (local mode) |
| `/responses` endpoint | ACTIVE | `gateway.http.endpoints.responses.enabled: true` |
| Tailscale | MISSING | `tailscale.mode: "off"` |
| External inbound webhooks | UNKNOWN | No external-facing webhook URLs visible in config |

---

## 8. Installed Skills (npm: `openclaw/skills/`)

| Skill | Purpose |
|-------|---------|
| 1password | 1Password integration |
| apple-notes / apple-reminders / bear-notes | macOS notes |
| blogwatcher | Blog monitoring |
| blucli / bluebubbles | Bluetooth / iMessage |
| camsnap | Camera snapshot |
| canvas | Canvas rendering |
| clawhub | Skill marketplace |
| coding-agent | Coding agent delegation |
| discord | Discord skill |
| eightctl | Eight Sleep control |
| gemini | Gemini AI |
| gh-issues / github | GitHub |
| gifgrep | GIF search |
| gog | Google Workspace CLI |
| goplaces | Google Places |
| healthcheck | Security audit |
| himalaya | Email client |
| imsg | iMessage |
| mcporter | Minecraft |
| model-usage | Model usage tracking |
| nano-banana-pro / nano-pdf | Gemini image/PDF |
| notion | Notion |
| obsidian | Obsidian notes |
| openai-image-gen | DALL-E image gen |
| openai-whisper / openai-whisper-api | Whisper transcription |
| openhue | Philips Hue |
| oracle | Oracle prompt bundler |
| ordercli | Order management |
| peekaboo | Screen capture (macOS) |
| sag | Sub-agent management |
| session-logs | Session log search |
| sherpa-onnx-tts | Local TTS |
| skill-creator | Skill authoring |
| slack | Slack skill |
| songsee / sonoscli / spotify-player | Music control |
| summarize | Summarization |
| things-mac | Things 3 (macOS) |
| tmux | tmux session control |
| trello | Trello |
| video-frames | Video frame extraction |
| voice-call | Voice call |
| wacli | WhatsApp CLI |
| weather | Weather lookup |
| xurl | URL tools |

---

## 9. Summary Status Matrix

| Category | Active | Configured (not active) | Missing/Unknown |
|----------|--------|------------------------|-----------------|
| Channels | 1 (Telegram) | 17 (Discord, Slack, WhatsApp, etc.) | 0 |
| Cron Jobs | 8 (all enabled) | 0 | 0 |
| Extensions (live-dev) | 1 (memory-lancedb) | 39 | 0 |
| LLM Providers | 4 (Anthropic, OpenAI Codex, LiteLLM, OpenRouter) | 2 (Ollama, Google/Gemini) | 0 |
| Voice/TTS | 2 (ElevenLabs, default TTS) | 0 | 0 |
| Memory | 1 (LanceDB) | 0 | 0 |
| Google Workspace | 0 | 1 (credentials present) | 0 |
| Web Search | 0 | 1 (Perplexity model set) | 1 (Brave key unknown) |
| Paired Nodes | 0 | 0 | MISSING (empty) |
| HTTP Endpoints | 2 (gateway + /responses) | 0 | Tailscale: off |
