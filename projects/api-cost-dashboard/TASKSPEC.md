# TASKSPEC: API Cost Dashboard

**Created:** 2026-03-13  
**Status:** SPEC — ready for implementation  
**Codebase audited:** `/home/claw/clawcodex/skills/newsroom`

---

## Objective

Build a real-time API cost monitoring dashboard in the Scribblios admin panel. Track OpenRouter LLM spend per-project and per-user, alert on daily budget overruns, surface which agents/stages cost the most.

---

## Part 1: API Audit

Full audit of all external API calls in `skills/newsroom/`, categorized by cost and commercial use terms.

### PAID — We Pay Per Use

| Service | Files | Usage | Estimated Cost |
|---------|-------|-------|---------------|
| **OpenRouter / LiteLLM** | `lib/util.js` (callGatewayLLM), `content_v2/phase_handlers.js`, `voicevault/lib/llm_call.js`, `agents/*.js`, `gui/server.js` (Scribbli) | ALL LLM calls — drafting, editing, research, fact-check, Scribbli chat | ~$0.01–$2.00/run depending on models |
| **Hyperbrowser** | `lib/browser_fetch.js` → `api.hyperbrowser.ai/api/scrape` | JS-rendered page scraping (paywall bypass) | ~$0.005–$0.02/scrape |
| **Webshare Proxy** | `lib/browser_fetch.js` → `proxy.webshare.io/api` | Paid proxy pool for scraping | $$/bandwidth |
| **NewsAPI.ai** | `content_v2/source_lanes/newsapi.js` | News search | Tiered: ~$150/mo+ |
| **2Captcha / captcha_solver** | `lib/scraping/lib/captcha/captcha_solver.js` | CAPTCHA solving for scraping | ~$0.001/solve |
| **VoiceVault Embeddings** | `voicevault/lib/embeddings.js` | User voice style embeddings (if using OpenAI embeddings) | Depends on embedding provider |

### FREE_COMMERCIAL_OK — Free, Commercial Use Permitted

| Service | Files | Usage | Notes |
|---------|-------|-------|-------|
| **PubMed E-Utils (NIH)** | `connectors/pubmed/lib/eutils_client.js`, `content_v2/source_lanes/pubmed.js` | Medical research search | NCBI public API, free with polite email header, commercial OK |
| **OpenAlex** | `connectors/openalex/`, `content_v2/source_lanes/openalex.js` | Academic paper search/author lookup | MIT-licensed, free for any use |
| **Crossref** | `content_v2/source_lanes/crossref.js` | DOI/citation lookup | Free, commercial OK with `mailto:` header |
| **Wikimedia REST API** | `content_v2/source_lanes/wikimedia_local.js`, `wikimedia_kg/` | Wikipedia/Wikidata data | CC-BY-SA — content has attribution requirements but API is free |
| **Wayback Machine** | `lib/scraping/lib/archives/wayback_client.js` → `archive.org` | Archived page retrieval | Free, commercial OK |
| **Open Library** | `content_v2/source_lanes/openlibrary.js` | Book metadata | CC0/public domain |
| **GDELT** | `trends/connectors/gdelt.js` | Global news event database | Free, public domain |
| **PodcastIndex** | `trends/connectors/podcastindex.js` | Podcast directory | Free API |
| **RSS feeds** | `trends/connectors/rss.js`, `trends/connectors/rss_podcasts.js` | RSS/Atom | Free, subject to individual site ToS |

### FREE_NO_COMMERCIAL — Free But NOT For Commercial Use

| Service | Files | Usage | Risk Note |
|---------|-------|-------|-----------|
| **Semantic Scholar** | `credibility/lib/signals_semanticscholar.js`, `connectors/semanticscholar/lib/client.js` | Paper credibility signals, citation counts | **API ToS restricts commercial use without agreement.** Do NOT expose raw S2 data to end users. Use only internally for credibility scoring. |
| **YouTube Transcripts** | `content_v2/source_lanes/youtube_transcript.js`, `trends/connectors/youtube.js` | Video transcript extraction | **YouTube ToS § 5.B prohibits scraping/commercial use of transcripts without permission.** Use only as internal research input; do NOT republish or surface raw transcript text to users. |
| **Google Cache** | `lib/scraping/lib/archives/google_cache_client.js` | Cached page retrieval | **Google ToS prohibits systematic scraping of cache.** Use as last-resort fallback only; don't expose to users. |

### ⚠️ COMPLIANCE NOTE

Services marked `FREE_NO_COMMERCIAL` must:
1. NOT be presented to users as data sources in published output
2. NOT have their raw data shared with users (internal scoring/enrichment only)
3. Be reviewed by legal before any feature that makes their use visible in the product

---

## Part 2: Cost Monitoring Dashboard Spec

### Existing Infrastructure (leverage this!)

`content_v2/cost_tracker.js` **already exists** and provides:
- `trackLLMCall()` — writes to `manifest.cost_ledger[]` per step
- `getCrossRunStats(runsRoot)` — aggregates across all runs: total cost, cost by model, cost by step
- `checkBudget()` — enforced per-run and per-step limits
- `formatCostSummary()` — markdown table of per-step costs
- MODEL_PRICING map already has real 2026 pricing

This is the data source. The dashboard consumes it.

---

### Dashboard Architecture

```
[cost_tracker.js] → [manifest.json cost_ledger]
        ↓
[server.js new API endpoints] → [admin dashboard tab in app.js/public/]
        ↓
[Real-time SSE or polling] → [Chart.js or SVG cost display]
```

---

### New Server Endpoints (`gui/server.js`)

#### `GET /api/admin/costs/summary`
Returns platform-wide cost summary. Admin only.

```json
{
  "today": {
    "total_usd": 1.42,
    "runs": 8,
    "users": {
      "hussain": 0.85,
      "alice": 0.57
    }
  },
  "this_week": { "total_usd": 9.31, "runs": 52 },
  "this_month": { "total_usd": 37.20, "runs": 212 },
  "top_agents": [
    { "step": "reasoning_check", "cost_usd": 8.20, "pct": 22 },
    { "step": "draft", "cost_usd": 7.10, "pct": 19 },
    ...
  ],
  "by_model": {
    "anthropic/claude-sonnet-4.6": 12.40,
    "google/gemini-2.5-flash-lite": 0.31
  },
  "budget_alerts": [],
  "daily_limit_usd": 20.0
}
```

Implementation: iterate all users' runs dirs, call `getCrossRunStats()`, aggregate by user and date.

#### `GET /api/admin/costs/by-user`
Returns per-user cost breakdown. Admin only.

```json
{
  "users": [
    { "username": "hussain", "today": 0.85, "week": 5.20, "month": 22.10, "runs": 45, "avg_per_run": 0.49 },
    ...
  ]
}
```

#### `GET /api/admin/costs/by-project`
Returns per-project cost with top expensive projects.

#### `GET /api/admin/costs/alerts`
Returns active budget alerts (daily/run limit breaches).

```json
{
  "alerts": [
    { "type": "daily_limit", "current_usd": 18.50, "limit_usd": 20.0, "pct": 92.5, "ts": "..." },
    { "type": "user_daily", "username": "alice", "current_usd": 4.80, "limit_usd": 5.0, "pct": 96 }
  ]
}
```

#### `GET /api/admin/costs/stream` (SSE)
Streams real-time cost events as new LLM calls complete. Use Server-Sent Events.

```
data: {"event":"llm_call","username":"alice","project":"content_v2_123","step":"reasoning_check","model":"google/gemini-2.5-flash","cost_usd":0.0042,"ts":"..."}
```

---

### Dashboard UI (`gui/public/` — new `costs_dashboard.html` or inject into `app.js` admin section)

#### Layout

```
┌─────────────────────────────────────────────────────────────┐
│  💰 API Cost Monitor                    🔴 ALERT: 92% daily │
├─────────────────┬────────────────────┬──────────────────────┤
│  TODAY          │  THIS WEEK         │  THIS MONTH          │
│  $1.42          │  $9.31             │  $37.20              │
│  8 runs         │  52 runs           │  212 runs            │
│  $0.18/run avg  │  $0.18/run avg     │  $0.18/run avg       │
├─────────────────┴────────────────────┴──────────────────────┤
│  REAL-TIME FEED                    [live dot] Last: 3s ago  │
│  > alice - reasoning_check - $0.0042 - gemini-2.5-flash    │
│  > hussain - draft - $0.0087 - deepseek-chat-v3            │
├──────────────────────────────┬──────────────────────────────┤
│  TOP AGENTS (by cost)        │  BY MODEL                    │
│  reasoning_check  22% ████   │  claude-sonnet-4.6  $12.40  │
│  draft            19% ███    │  deepseek-chat-v3   $8.20   │
│  voice_pass       12% ██     │  gemini-2.5-flash   $4.10   │
│  fact_checker     10% ██     │  gemini-flash-lite  $0.31   │
├──────────────────────────────┴──────────────────────────────┤
│  PER-USER COSTS                                             │
│  Username     Today    Week    Month   Runs   Avg/Run       │
│  hussain      $0.85    $5.20   $22.10  45     $0.49        │
│  alice        $0.57    $4.11   $15.10  40     $0.38        │
├─────────────────────────────────────────────────────────────┤
│  BUDGET CONFIG    Daily Limit: [$20.00]  Per-Run: [$0.50]  │
│                   Per-User Daily: [$5.00]  [Save]           │
└─────────────────────────────────────────────────────────────┘
```

#### Tech Stack
- Vanilla JS + Chart.js (already likely in public/)
- Server-Sent Events for live feed
- Polling fallback (5s interval) if SSE not supported
- No external dependencies

---

### Budget Alert System

#### Alert Thresholds (configurable in newsroom.config.json)

```json
"cost_monitoring": {
  "daily_limit_usd": 20.0,
  "per_user_daily_usd": 5.0,
  "per_run_usd": 0.50,
  "alert_threshold_pct": 80,
  "telegram_alerts": true,
  "telegram_chat_id": "6313999288"
}
```

#### Alert Triggers

1. **Daily platform spend hits 80%** → Telegram: "⚠️ Daily budget 80% used ($16/$20)"
2. **Daily platform spend hits 100%** → Telegram: "🚨 Daily budget EXCEEDED" + optional auto-pause
3. **Single user hits per-user daily limit** → Telegram: "User alice hit daily limit $5"
4. **Single run costs > per_run_usd** → Telegram: "Project X run cost $0.87 (limit $0.50)"

#### Alert Dedup
- Each alert type fires at most once per hour (stored in memory or small .json file).

---

### Non-VIP Cost Tracking Extension

When fallback-llm is implemented (see fallback-llm/TASKSPEC.md), add to cost summary:
- `non_vip_runs`: count of runs using platform key
- `non_vip_total_usd`: amount spent on behalf of non-VIP users
- Per-user VIP flag in the dashboard table

---

## Implementation Files

| File | Change |
|------|--------|
| `gui/server.js` | Add `/api/admin/costs/*` endpoints, SSE stream |
| `gui/public/app.js` | Add cost dashboard tab to admin panel |
| `gui/public/costs_panel.js` | New file: cost dashboard component |
| `content_v2/cost_tracker.js` | Add cross-user aggregation, add Telegram alert hooks |
| `config/newsroom.config.json` | Add `cost_monitoring` config section |

---

## Acceptance Criteria

- [ ] Admin can see today/week/month spend at a glance
- [ ] Real-time feed shows LLM calls as they happen (< 2s delay)
- [ ] Per-user costs visible in table
- [ ] Top 5 most expensive pipeline stages shown
- [ ] Daily limit breach triggers Telegram alert
- [ ] Budget thresholds configurable without code deploy
- [ ] Dashboard accessible only to admin role
- [ ] Non-VIP vs VIP spend separated once fallback-llm is live
