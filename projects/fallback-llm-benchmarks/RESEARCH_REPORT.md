# Fallback LLM Research Report — March 2026

**Produced:** 2026-03-13  
**Scope:** Economical near-frontier models for non-VIP fallback routing on OpenRouter  
**Purpose:** Validate/revise Tier1/Tier2/Tier3 selections from prior TASKSPEC  
**Critical finding:** Prior spec T3 pricing was wrong and T1 has a significantly cheaper replacement.

---

## TL;DR — Revised Recommendations

| Tier | Model | OpenRouter ID | Input/1M | Output/1M | vs. Prior Spec |
|------|-------|--------------|----------|-----------|---------------|
| **T1** | Mistral Small 3.2 | `mistralai/mistral-small-3.2-24b-instruct` | **$0.06** | **$0.18** | ✅ SWITCH — 40–70% cheaper than old T1 |
| **T2** | DeepSeek V3.2 | `deepseek/deepseek-v3.2` | **$0.26** | **$0.38** | ✅ KEEP — confirmed S-tier, price down slightly |
| **T3** | Qwen3 235B Thinking-2507 | `qwen/qwen3-235b-a22b-thinking-2507` | **$0.11** | **$0.60** | 🚨 SWITCH — Gemini 2.5 Flash output 4× more expensive now |

**Estimated cost per article run: ~$0.016** (vs. ~$0.018 prior estimate — and avoiding ~$0.0226 if Gemini 2.5 Flash was used at current rates)

---

## Candidate Model Comparison Table

All prices sourced from OpenRouter model pages (cited below) as of 2026-03-13.

| Model | OpenRouter ID | Input/1M | Output/1M | Context | Benchmark Tier | Notes |
|-------|--------------|----------|-----------|---------|---------------|-------|
| GPT-5 Nano | `openai/gpt-5-nano` | $0.05 | $0.40 | 400K | B | Cheapest OpenAI; moderate quality |
| **Mistral Small 3.2** | `mistralai/mistral-small-3.2-24b-instruct` | **$0.06** | **$0.18** | 131K | B+ | Best cheap T1 for instruction tasks |
| Gemini 2.0 Flash Lite | `google/gemini-2.0-flash-lite-001` | $0.075 | $0.30 | 1M | B | Massive context; prior T1 candidate |
| **Llama 4 Scout** | `meta-llama/llama-4-scout` | **$0.08** | **$0.30** | 327K | B+ | MoE 17B active/109B total; MMLU-Pro 74.3 |
| Qwen3 30B A3B | `qwen/qwen3-30b-a3b` | $0.08 | $0.28 | 131K | B+ | Cheap MoE; strong multilingual |
| Gemini 2.5 Flash Lite | `google/gemini-2.5-flash-lite` | $0.10 | $0.40 | 1M | B+ | Reasoning-capable, large context |
| **Qwen3 235B Thinking-2507** | `qwen/qwen3-235b-a22b-thinking-2507` | **$0.11** | **$0.60** | 262K | **S** | Thinking model; frontier reasoning at T1 input price |
| Gemini 3.1 Flash Lite Preview | `google/gemini-3.1-flash-lite-preview` | $0.25 | $1.50 | 1M | A | Preview (unstable); mid-tier |
| **DeepSeek V3.2** | `deepseek/deepseek-v3.2` | **$0.26** | **$0.38** | 163K | **S** | MIT license; MMLU-Pro 85, GPQA 79.9 |
| DeepSeek V3 (original) | `deepseek/deepseek-chat` | $0.32 | $0.89 | 163K | A | Older; V3.2 strictly better |
| Gemini 2.5 Flash | `google/gemini-2.5-flash` | $0.30 | **$2.50** | 1M | A+ | ⚠️ Output 4× more expensive than old spec assumed |
| Llama 4 Maverick | `meta-llama/llama-4-maverick` | $0.15 | $0.60 | 1M | A | Arena ~1400; writing quality < DeepSeek V3 |
| Gemini 3 Flash Preview | `google/gemini-3-flash-preview` | $0.50 | $3.00 | 1M | A+ | Preview (unstable); near-Pro reasoning |
| Kimi K2 | `moonshotai/kimi-k2` | $0.55 | $2.20 | 131K | S | Top-tier but expensive for fallback |

---

## Benchmark Summaries

### DeepSeek V3.2 (685B MoE) — **T2 Recommendation ✅**
- **MMLU-Pro:** 85.0 | **GPQA Diamond:** 79.9 | **AIME 2025:** 89.3 | **Chatbot Arena:** 1421 | **SWE-bench:** 67.8
- "S-tier ranking on the Open LLM Leaderboard alongside Qwen3 235B" [S: https://tech-insider.org/deepseek-vs-chatgpt/]
- Chatbot Arena 1421 — 3rd highest on the open-source leaderboard after GLM-5 and Kimi K2.5 [S: https://vertu.com/lifestyle/open-source-llm-leaderboard-2026-rankings-benchmarks-the-best-models-right-now/]
- MIT License — fully commercially usable
- Context: 163K tokens, price: $0.26/$0.38 [S: https://openrouter.ai/deepseek/deepseek-v3.2]

### Mistral Small 3.2 (24B) — **T1 Recommendation ✅**
- MMLU ~81%, HumanEval+ 92.9%, MBPP Pass@5 78.3%
- "Significantly improves accuracy on WildBench and Arena Hard vs 3.1, reduces infinite generations, gains in tool use and structured output" [S: https://openrouter.ai/mistralai/mistral-small-3.2-24b-instruct]
- "Better at adhering to precise instructions and reduces likelihood of infinite or repetitive generations" [S: https://venturebeat.com/ai/mistral-just-updated-its-open-source-small-model-from-3-1-to-3-2-heres-why]
- Price: $0.06/$0.18 [S: https://openrouter.ai/mistralai/mistral-small-3.2-24b-instruct]
- Context: 131K tokens
- Released: Dec 2025 (active, not preview)

### Qwen3 235B A22B Thinking-2507 — **T3 Recommendation ✅**
- A thinking/reasoning variant of the S-tier Qwen3 235B model
- Base Qwen3 235B: strong competitor to DeepSeek V3.2 on reasoning, coding, math
- Thinking-2507 variant optimized for complex reasoning tasks (chain-of-thought)
- Price: $0.11/$0.60, 262K context [S: https://openrouter.ai/qwen/qwen3-235b-a22b-thinking-2507]
- "DeepSeek-V3.2 and Qwen3-235B are the most capable open-weight LLMs that can realistically be self-hosted while staying competitive with the above in many workloads" [S: https://atoms.dev/blog/2025-llm-review-gpt-5-2-gemini-3-pro-claude-4-5]

### Llama 4 Scout — **T1 Honorable Mention**
- MMLU-Pro: 74.3 | GPQA Diamond: 57.2 — "outperforming every other open-weight model on both" at launch [S: https://www.datacamp.com/blog/llama-4]
- Arena Elo ~1417 at launch vs. GPT-4o, Gemini 2.0 Flash [S: https://www.analyticsvidhya.com/blog/2025/04/meta-llama-4/]
- **Caveat:** Writing quality concerns raised vs. DeepSeek V3 — "quality cannot be compared to DeepSeek V3" at lower context [S: https://www.reddit.com/r/LocalLLaMA/comments/1jwsw03/llama_4_maverick_vs_deepseek_v3_0324_a_few/]
- Price: $0.08/$0.30, 327K context [S: https://openrouter.ai/meta-llama/llama-4-scout]
- **Best for:** Long-context tasks needing 327K+ tokens at T1 price (not default T1 but a good fallback for oversize inputs)

### Gemini 2.5 Flash — ⚠️ PRICE ALERT
- **Old spec price:** $0.15 input / $0.60 output
- **Current price:** $0.30 input / **$2.50 output** (4× increase in output cost)
- Sources: [S: https://openrouter.ai/google/gemini-2.5-flash], [S: https://costgoat.com/pricing/openrouter]
- Still a strong model (1M context, thinking levels, strong reasoning) but no longer economical for T3 use in a pipeline that generates substantial output
- **At 3k output tokens for T3 stages, Gemini 2.5 Flash now costs $0.0075 output alone** vs. Qwen3 Thinking-2507's $0.0018 — 4× more expensive

---

## Tier Recommendations with Justification

### Tier 1 — `mistralai/mistral-small-3.2-24b-instruct` @ $0.06/$0.18

**Use cases:** topic_gate, research/source classification, source_ledger, packaging  
**Why this wins T1:**
- Cheapest capable instruction model on OpenRouter: $0.06/$0.18 beats old T1 by 40–70%
- Strong instruction following, low repetition rate — critical for bulk classify/summarize tasks
- Not a thinking model — fast latency
- 131K context sufficient for all T1 tasks
- Stable release (not preview)

**Fallback option for long-context T1:** `meta-llama/llama-4-scout` ($0.08/$0.30, 327K ctx)  
Use when a T1 task has an oversize input > 100K tokens.

### Tier 2 — `deepseek/deepseek-v3.2` @ $0.26/$0.38

**Use cases:** outline, section_cards, draft, creative_edit, voice_pass, structural_edit, copy_edit, cold_read passes, scribbli_chat  
**Why this wins T2:**
- S-tier quality (GPQA 79.9, Arena 1421) at mid-tier price
- Best output price in its quality band: $0.38/M output is remarkably cheap
- MIT licensed — no licensing restrictions for pipeline use
- Confirmed production-stable via OpenRouter (not preview)
- 163K context sufficient for article writing pipeline
- Writing quality is a standout advantage — "essentially on par with V3.1-Terminus"

**Alternative if DeepSeek V3.2 hits rate limits:** `meta-llama/llama-4-maverick` ($0.15/$0.60) — lower quality but still A-tier

### Tier 3 — `qwen/qwen3-235b-a22b-thinking-2507` @ $0.11/$0.60

**Use cases:** reasoning_check, fact_checker, medical_safety, legal_privacy  
**Why this wins T3:**
- Input cost ($0.11) is CHEAPER than the old T3 (Gemini 2.5 Flash was $0.15 → now $0.30)
- Output cost ($0.60) matches old spec assumption — but Gemini 2.5 Flash is now $2.50 output
- Dedicated thinking/reasoning model — native chain-of-thought for fact/safety checks
- 262K context window — can ingest full articles for review
- Qwen3 235B is co-S-tier with DeepSeek V3.2 on reasoning benchmarks
- More stable than Gemini 3 Flash Preview (which is still in preview)

**Alternative for T3 if highest quality needed:** `google/gemini-3-flash-preview` ($0.50/$3.00) — only for absolute highest-stakes passes (medical_safety, legal_privacy when there's genuine risk)

---

## Stability, Rate Limits, and Context Window Notes

| Model | Status | Rate Limits (OpenRouter) | Context Window | Reliability Notes |
|-------|--------|------------------------|----------------|------------------|
| Mistral Small 3.2 | GA (Dec 2025) | Standard OpenRouter | 131K | Stable, non-preview |
| DeepSeek V3.2 | GA (Dec 2025) | Multiple providers | 163K | Highest-traffic model; multiple provider routing |
| Qwen3 235B Thinking-2507 | GA (Jul 2025) | Standard OpenRouter | 262K | Stable; July 2025 release, mature |
| Llama 4 Scout | GA (Apr 2025) | Standard OpenRouter | 327K | Stable; writing quality caveat |
| Gemini 2.5 Flash | GA | Multiple providers | 1M | GA but price increased significantly |
| Gemini 3 Flash Preview | Preview | Preview limits | 1M | NOT recommended for production; preview = can change |

**Note on DeepSeek:** Multiple providers on OpenRouter (DeepInfra, Fireworks, etc.) provide automatic failover. DeepSeek V3.2 has the most redundant routing of any model in this tier.

**Note on context limits:** For the article pipeline, the largest single-pass context need is the draft stage (long article + research). DeepSeek V3.2's 163K is sufficient unless articles + context consistently exceed ~100K tokens. If they do, Llama 4 Maverick (1M context) is the T2 alternative.

---

## What Changed vs. Prior Spec

| Change | Old Spec | New Finding | Impact |
|--------|----------|-------------|--------|
| **T1 model** | `google/gemini-2.5-flash-lite` @ $0.075/$0.30 | `mistralai/mistral-small-3.2-24b-instruct` @ $0.06/$0.18 | ~40% cheaper; better instruction following |
| **T1 price** | $0.075/$0.30 (was actually Gemini 2.0 Flash Lite price) | Gemini 2.5 Flash Lite is $0.10/$0.40; Mistral Small 3.2 is $0.06/$0.18 | Prior spec had a model/price mismatch |
| **T2 model** | `deepseek/deepseek-chat-v3` @ $0.28/$0.42 | `deepseek/deepseek-v3.2` @ $0.26/$0.38 | Same model family; V3.2 is newer+cheaper; ID needs updating in config |
| **T3 model** | `google/gemini-2.5-flash` @ $0.15/$0.60 | `qwen/qwen3-235b-a22b-thinking-2507` @ $0.11/$0.60 | 🚨 Gemini 2.5 Flash output is now **$2.50/M** — prior spec price was wrong or based on old preview pricing; Qwen3 Thinking is both cheaper AND a dedicated reasoning model |
| **T3 output cost assumption** | $0.60/M | $2.50/M (Gemini 2.5 Flash current) | Prior spec estimated $0.003 for T3 stages; real cost would have been ~$0.0096 |
| **New entrant** | Not in spec | Llama 4 Scout @ $0.08/$0.30 with 327K context | Good T1 fallback for oversize inputs |
| **Estimated per-run cost** | ~$0.018 | ~$0.016 (new tiers); would have been ~$0.023 with Gemini 2.5 Flash at real prices | Revised tiers save ~30% vs. what the old T3 would have actually cost |

---

## Revised Model IDs for Config

```json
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
    "note": "Fallback for T1 tasks with input > 100K tokens"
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
    "note": "Fallback if DeepSeek V3.2 rate-limits"
  },
  "tier3": {
    "model": "qwen/qwen3-235b-a22b-thinking-2507",
    "max_tokens": 8192,
    "price_input_per_million": 0.11,
    "price_output_per_million": 0.60,
    "context_window": 262144
  }
}
```

---

## Revised Cost Estimate Per Non-VIP Article Run

Assuming ~50k tokens in, ~20k out across all pipeline stages:

| Tier | Stage % | In tokens | Out tokens | In cost | Out cost | Subtotal |
|------|---------|-----------|------------|---------|----------|---------|
| T1 (Mistral Small 3.2) | 30% | 15k | 6k | $0.0009 | $0.0011 | **$0.0020** |
| T2 (DeepSeek V3.2) | 55% | 27k | 11k | $0.0070 | $0.0042 | **$0.0112** |
| T3 (Qwen3 235B Thinking) | 15% | 7k | 3k | $0.0008 | $0.0018 | **$0.0026** |
| **Total** | | | | | | **~$0.016** |

**Well within $0.15 per-run budget.** Note: thinking tokens for T3 (Qwen3 uses extended CoT internally) may add overhead — monitor actual token counts on first runs.

---

## Sources

| Claim | Source URL |
|-------|-----------|
| DeepSeek V3.2 price $0.26/$0.38 | https://openrouter.ai/deepseek/deepseek-v3.2 |
| Gemini 2.5 Flash price $0.30/$2.50 | https://openrouter.ai/google/gemini-2.5-flash |
| Gemini 2.5 Flash Lite price $0.10/$0.40 | https://openrouter.ai/google/gemini-2.5-flash-lite |
| Gemini 2.0 Flash Lite price $0.075/$0.30 | https://openrouter.ai/google/gemini-2.0-flash-lite-001 |
| Mistral Small 3.2 price $0.06/$0.18 | https://openrouter.ai/mistralai/mistral-small-3.2-24b-instruct |
| Llama 4 Scout price $0.08/$0.30 | https://openrouter.ai/meta-llama/llama-4-scout |
| Llama 4 Maverick price $0.15/$0.60 | https://openrouter.ai/meta-llama/llama-4-maverick |
| Qwen3 235B A22B price $0.455/$1.82 | https://openrouter.ai/qwen/qwen3-235b-a22b |
| Qwen3 235B A22B Thinking-2507 price $0.11/$0.60 | https://openrouter.ai/qwen/qwen3-235b-a22b-thinking-2507 |
| Gemini 3 Flash Preview price $0.50/$3.00 | https://openrouter.ai/google/gemini-3-flash-preview |
| Gemini 3.1 Flash Lite Preview price $0.25/$1.50 | https://openrouter.ai/google/gemini-3.1-flash-lite-preview |
| Qwen3 30B A3B price $0.08/$0.28 | https://openrouter.ai/qwen/qwen3-30b-a3b |
| DeepSeek V3.2 S-tier benchmarks (GPQA 79.9, Arena 1421) | https://vertu.com/lifestyle/open-source-llm-leaderboard-2026-rankings-benchmarks-the-best-models-right-now/ |
| Benchmark table (Arena Elo, MMLU-Pro, GPQA for multiple models) | https://onyx.app/llm-leaderboard |
| Llama 4 Scout MMLU-Pro 74.3, GPQA 57.2 | https://www.datacamp.com/blog/llama-4 |
| Llama 4 Maverick Arena ~1400 | https://medium.com/@jatingargiitk/llama-4-models-architecture-benchmarks-more-4f297d6dc0fb |
| Mistral Small 3.2 WildBench/Arena Hard improvements | https://openrouter.ai/mistralai/mistral-small-3.2-24b-instruct |
| Mistral Small 3 MMLU 81% | https://mistral.ai/news/mistral-small-3 |
| Qwen3 vs DeepSeek V3.2 competitive positioning | https://atoms.dev/blog/2025-llm-review-gpt-5-2-gemini-3-pro-claude-4-5 |
| DeepSeek V3.2 "S-tier with Qwen3 235B" | https://tech-insider.org/deepseek-vs-chatgpt/ |
| OpenRouter pricing overview (Mar 2026) | https://costgoat.com/pricing/openrouter |
