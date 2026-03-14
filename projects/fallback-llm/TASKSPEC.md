# TASKSPEC: Non-VIP Fallback LLM Pathway

**Created:** 2026-03-13  
**Status:** SPEC — ready for implementation  
**Source research:** [S: https://www.tldl.io/resources/llm-api-pricing-2026], [S: https://www.teamday.ai/blog/top-ai-models-openrouter-2026]

---

## Objective

Design a system where non-VIP users who don't bring their own OpenRouter API key are served by the platform's own OpenRouter key, using a tiered set of economical near-frontier models. VIP users (own key) retain full model choice.

---

## Context: Current Architecture

- `skills/newsroom/lib/util.js` — `callGatewayLLM()` is the single LLM call entrypoint. Uses `gatewayBaseUrl` + OPENROUTER_API_KEY (or LITELLM_API_KEY).
- `MODEL_MAP` in util.js currently maps `tier1 → 'tier1'`, `tier2 → 'tier2'`, `tier3 → 'tier3'` (symbolic only). The LiteLLM proxy on port 4020 does actual name resolution.
- `newsroom.config.json`: `"model": "tier1"` and `"gatewayBaseUrl": "http://127.0.0.1:4020/v1"`
- Per-user API keys stored in `gui/.apikeys.{username}.json`. Admin key copied to all beta users at login.
- `content_v2/cost_tracker.js` already has real pricing: Gemini 2.5 Flash Lite, DeepSeek Chat V3, etc.

---

## Model Tier Research (March 2026 Pricing — REVISED)

Sources: OpenRouter model pages (live), onyx.app/llm-leaderboard, vertu.com open-source leaderboard, costgoat.com (updated 2026-03-13).  
Full research: `/home/claw/clawd/projects/fallback-llm-benchmarks/RESEARCH_REPORT.md`

> ⚠️ **CRITICAL UPDATE:** Prior T3 pricing was based on old Gemini 2.5 Flash preview rates. Current Gemini 2.5 Flash output cost is **$2.50/M** (was assumed $0.60/M — 4× increase). T3 model has been replaced.

### Tier 1 — Cheapest (simple/bulk tasks)
| Model | OpenRouter ID | Input/1M | Output/1M | Notes |
|-------|--------------|----------|-----------|-------|
| **Mistral Small 3.2** | `mistralai/mistral-small-3.2-24b-instruct` | **$0.06** | **$0.18** | Best instruction following; low repetition; Dec 2025 GA |
| Llama 4 Scout | `meta-llama/llama-4-scout` | $0.08 | $0.30 | 327K context; T1 fallback for oversize inputs |
| Gemini 2.5 Flash Lite | `google/gemini-2.5-flash-lite` | $0.10 | $0.40 | 1M context; prior T1 — still valid but not cheapest |

**Recommended T1:** `mistralai/mistral-small-3.2-24b-instruct` — $0.06/$0.18  
**T1 long-context fallback (>100K input):** `meta-llama/llama-4-scout` — $0.08/$0.30

### Tier 2 — Mid-tier (main pipeline workhorse)
| Model | OpenRouter ID | Input/1M | Output/1M | Notes |
|-------|--------------|----------|-----------|-------|
| **DeepSeek V3.2** | `deepseek/deepseek-v3.2` | **$0.26** | **$0.38** | S-tier quality (GPQA 79.9, Arena 1421); MIT license |
| Llama 4 Maverick | `meta-llama/llama-4-maverick` | $0.15 | $0.60 | A-tier; 1M context; fallback if DeepSeek rate-limits |

**Recommended T2:** `deepseek/deepseek-v3.2` — $0.26/$0.38  
Note: The old ID `deepseek/deepseek-chat-v3` is now outdated — use `deepseek/deepseek-v3.2`

### Tier 3 — Near-Frontier (reasoning checks, critic passes)
| Model | OpenRouter ID | Input/1M | Output/1M | Notes |
|-------|--------------|----------|-----------|-------|
| **Qwen3 235B Thinking-2507** | `qwen/qwen3-235b-a22b-thinking-2507` | **$0.11** | **$0.60** | Native thinking model; S-tier reasoning; 262K context |
| Gemini 3 Flash Preview | `google/gemini-3-flash-preview` | $0.50 | $3.00 | Near-Pro reasoning — for absolute highest-risk passes only |
| ~~Gemini 2.5 Flash~~ | ~~`google/gemini-2.5-flash`~~ | ~~$0.30~~ | ~~**$2.50**~~ | ❌ Output price 4× higher than spec assumed — not economical |

**Recommended T3:** `qwen/qwen3-235b-a22b-thinking-2507` — $0.11/$0.60 (cheaper input AND output vs. old T3 assumption)

---

## Per-User Key Resolution Logic

```
function resolveApiKeyForUser(userId, req):
  1. Load user's .apikeys.{username}.json
  2. If user has own 'openrouter' key → use user key, allow any model (VIP mode)
  3. Else → use platform OPENROUTER_API_KEY, force model to fallback tier
```

### VIP vs. Non-VIP Behavior

| Condition | API Key Used | Model Choice | Tiers Available |
|-----------|-------------|--------------|-----------------|
| User has own OpenRouter key | User's key | Full (any model) | Any |
| User has no key | Platform OPENROUTER_API_KEY | Restricted to fallback tier | T1/T2/T3 only |
| Admin account | Platform key | Full choice | Any |

**Implementation note:** Non-VIP users should never see the platform API key. It's injected server-side only.

---

## Per-Agent Configurability

Each pipeline agent step in `content_v2/phase_handlers.js` calls `callGatewayLLM()` with a `model:` option. The mapping should be:

| Pipeline Stage | Default Tier | Rationale |
|---------------|-------------|-----------|
| `topic_gate` | T1 | Simple classification |
| `research` (source gathering) | T1 | Bulk summarize/classify sources |
| `source_ledger` | T1 | Format/normalize |
| `outline` | T2 | Requires solid reasoning |
| `section_cards` | T2 | Creative planning |
| `draft` | T2 | Main writing pass |
| `creative_edit` | T2 | Quality edit |
| `voice_pass` | T2 | Stylistic |
| `structural_edit` | T2 | Logic/flow |
| `reasoning_check` | T3 | Needs near-frontier reasoning |
| `copy_edit` | T2 | Language quality |
| `cold_read_s1/s2/s3` | T2 | Quality assessment |
| `fact_checker` | T3 | Critical accuracy |
| `medical_safety` | T3 | Risk assessment — must be good |
| `legal_privacy` | T3 | Risk assessment |
| `packaging` | T1 | Format output |
| Scribbli chat | T2 | Conversational agent |

---

## Config Structure

### In `newsroom.config.json` (add new section):

```json
"fallback_llm": {
  "enabled": true,
  "platform_key_env": "OPENROUTER_API_KEY",
  "model_tiers": {
    "tier1": {
      "model": "mistralai/mistral-small-3.2-24b-instruct",
      "max_tokens": 4096,
      "price_input_per_million": 0.06,
      "price_output_per_million": 0.18,
      "context_window": 131072
    },
    "tier1_longctx": {
      "model": "meta-llama/llama-4-scout",
      "max_tokens": 4096,
      "price_input_per_million": 0.08,
      "price_output_per_million": 0.30,
      "context_window": 327680,
      "_note": "T1 fallback for tasks with input > 100K tokens"
    },
    "tier2": {
      "model": "deepseek/deepseek-v3.2",
      "max_tokens": 8192,
      "price_input_per_million": 0.26,
      "price_output_per_million": 0.38,
      "context_window": 163840
    },
    "tier2_fallback": {
      "model": "meta-llama/llama-4-maverick",
      "max_tokens": 8192,
      "price_input_per_million": 0.15,
      "price_output_per_million": 0.60,
      "context_window": 1048576,
      "_note": "T2 fallback if DeepSeek V3.2 rate-limits"
    },
    "tier3": {
      "model": "qwen/qwen3-235b-a22b-thinking-2507",
      "max_tokens": 8192,
      "price_input_per_million": 0.11,
      "price_output_per_million": 0.60,
      "context_window": 262144
    }
  },
  "per_agent_tiers": {
    "topic_gate": "tier1",
    "research": "tier1",
    "source_ledger": "tier1",
    "outline": "tier2",
    "section_cards": "tier2",
    "draft": "tier2",
    "creative_edit": "tier2",
    "voice_pass": "tier2",
    "frame_pass": "tier2",
    "structural_edit": "tier2",
    "reasoning_check": "tier3",
    "copy_edit": "tier2",
    "cold_read_s1": "tier2",
    "cold_read_s2": "tier2",
    "cold_read_s3": "tier2",
    "fact_checker": "tier3",
    "medical_safety": "tier3",
    "legal_privacy": "tier3",
    "packaging": "tier1",
    "scribbli_chat": "tier2"
  },
  "cost_limits": {
    "non_vip_per_run_usd": 0.15,
    "non_vip_per_day_usd": 2.00,
    "alert_threshold_pct": 80
  }
}
```

### In `lib/util.js` — update `MODEL_MAP`:

```js
// BEFORE loading config, MODEL_MAP is symbolic. After config loads, populate real names:
function loadFallbackTierModels(config) {
  const tiers = config.fallback_llm?.model_tiers || {};
  return {
    tier1: tiers.tier1?.model || 'mistralai/mistral-small-3.2-24b-instruct',
    tier1_longctx: tiers.tier1_longctx?.model || 'meta-llama/llama-4-scout',
    tier2: tiers.tier2?.model || 'deepseek/deepseek-v3.2',
    tier2_fallback: tiers.tier2_fallback?.model || 'meta-llama/llama-4-maverick',
    tier3: tiers.tier3?.model || 'qwen/qwen3-235b-a22b-thinking-2507'
  };
}
```

---

## Implementation Files to Touch

### Primary changes:

1. **`skills/newsroom/lib/util.js`**
   - `resolveModelName()`: After loading config, resolve `tier1`/`tier2`/`tier3` to real model names from `fallback_llm.model_tiers`
   - `callGatewayLLM()`: Add per-user key resolution. Accept `userId` in opts. Check user's `.apikeys.json` for own openrouter key. If not present, use platform key + force fallback tier model.
   - New export: `resolveLLMCredentials(userId, requestedModel)` → `{ api_key, model, is_vip }`

2. **`skills/newsroom/gui/server.js`**
   - All pipeline start endpoints (`/api/projects/:id/run`, `/api/projects/:id/resume`): Pass `userId` into pipeline opts so util.js can resolve credentials.
   - `/api/scribbli/chat`: Pass userId when calling LLM.

3. **`skills/newsroom/content_v2/phase_handlers.js`**
   - Each phase that calls `callGatewayLLM()`: Pass `stage` (already done in some) AND `userId` in opts.
   - Engine/router: Accept `userId` in run options, thread it through all phase handler calls.

4. **`skills/newsroom/content_v2/engine.js`** (or `router.js`)
   - Accept `userId` in run options.
   - Pass to all phase_handlers calls.

5. **`skills/newsroom/config/newsroom.config.json`**
   - Add `fallback_llm` section with tier definitions.

### Secondary (config UI):

6. **`skills/newsroom/gui/server.js`** — Admin UI for editing tier model assignments without code deploys.
7. **`skills/newsroom/gui/public/app.js`** — Show "VIP mode" indicator in UI if user has own key.

---

## 3-Day Model Review Automation

### Cron Design

Run every 3 days. Spawns a research subagent via OpenClaw.

**Cron entry** (in OpenClaw crontab or system cron):
```
0 9 */3 * * cd /home/claw/clawd && node scripts/model_review_check.js
```

### Script: `scripts/model_review_check.js`

```
1. Load current tier model assignments from newsroom.config.json
2. Spawn openclaw oracle with prompt:
   "Research: what are the current top economical LLM models on OpenRouter as of today?
    Compare to these current choices: [tier1: X at $Y, tier2: X at $Y, tier3: X at $Y].
    Is there a better option for any tier (>20% cheaper OR >10% quality improvement on standard benchmarks)?
    Output JSON: { recommendation: 'switch|no_change', tiers: { tier1: {...}, tier2: {...} }, reasoning: '...' }"
3. If recommendation === 'switch':
   - Format a Telegram message with diff table
   - Post to chat 6313999288
   - Include: current model, proposed model, estimated savings per 1000 runs, source URLs
4. If no_change: silent (no notification)
5. Write report to /home/claw/clawd/projects/fallback-llm/model_review_{date}.json regardless
```

### Report Format (Telegram):

```
🤖 Model Review — {date}
Recommendation: SWITCH TIER2

Current:  deepseek/deepseek-chat-v3 ($0.28/$0.42)
Proposed: qwen/qwen3-235b-a22b ($0.13/$0.60)
Savings:  ~54% on input tokens

Reason: Qwen3 now matches DeepSeek V3 quality on MMLU/HumanEval at lower input price.
Source: [URL]

To apply: edit newsroom.config.json → fallback_llm.model_tiers.tier2.model
```

---

## Acceptance Criteria

- [ ] Non-VIP user runs a pipeline → platform key used, all models resolved to fallback tier
- [ ] VIP user (own key) runs a pipeline → their key used, their model choice preserved
- [ ] Per-agent tier config is respected (reasoning_check gets T3 even for non-VIP)
- [ ] Cost limits enforced for non-VIP (`cost_limits.non_vip_per_run_usd`)
- [ ] Admin can update tier model assignments in config without code deploy
- [ ] 3-day cron posts to Telegram only when a better model is found
- [ ] No platform API key ever transmitted to client/browser

---

## Estimated Cost for Non-VIP Run (REVISED 2026-03-13)

Assuming average article run (~50k tokens in, ~20k out):
- T1 stages (30%): ~15k in / 6k out @ $0.06/$0.18 = ~$0.002
- T2 stages (55%): ~27k in / 11k out @ $0.26/$0.38 = ~$0.011
- T3 stages (15%): ~7k in / 3k out @ $0.11/$0.60 = ~$0.003

**Estimated total: ~$0.016/run** — well within a $0.15 per-run limit.

> **Note:** Prior estimate was $0.018 but used incorrect Gemini 2.5 Flash pricing for T3. At actual current Gemini 2.5 Flash prices ($0.30/$2.50 output), the old spec would have cost ~$0.023/run. New tiers save ~30% and deliver a dedicated thinking model at T3.

Research citations and full model comparison: `/home/claw/clawd/projects/fallback-llm-benchmarks/RESEARCH_REPORT.md`
