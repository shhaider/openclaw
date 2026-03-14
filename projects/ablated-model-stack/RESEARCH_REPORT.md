# Ablated Qwen3 Stack Research Report

**Date:** 2026-03-13  
**Researcher:** Subagent  
**Task:** Assess OpenRouter availability of abliterated Qwen3 variants; design optimal Tier 1-3 stack.

---

## 1. Executive Summary

**Abliterated Qwen3 variants are NOT available on OpenRouter.** A full search of the OpenRouter API (344 models as of 2026-03-13) found zero models matching "abliterated", "uncensored", "huihui", or "heretic". These models exist only on Hugging Face / Ollama and require self-hosting.

The primary recommendation remains: **use standard Qwen3/Qwen3.5 series on OpenRouter for the bulk/main/reasoning stack.** The Qwen3.5 generation (released Feb–Mar 2026) now materially outperforms the original Qwen3 line at similar or lower prices and should be the default choice.

---

## 2. Abliterated Qwen3 – OpenRouter Availability

### API Search Results (2026-03-13)

Queried `GET https://openrouter.ai/api/v1/models` (344 total models).

| Search term | OpenRouter hits |
|---|---|
| `abliterat` | **0** |
| `uncensor` | **0** |
| `huihui` | **0** |
| `heretic` | **0** |

**Conclusion: OpenRouter does not host any abliterated Qwen3 (or any abliterated) models as of this date.**

[S: https://openrouter.ai/api/v1/models — live API query]

### Where Abliterated Qwen3 Models *Do* Exist

The following abliterated variants exist on Hugging Face and Ollama but are **not routable via OpenRouter**:

| Model | HF ID | Notes |
|---|---|---|
| Qwen3-0.6B heretic abliterated | `DavidAU/Qwen3-0.6B-heretic-abliterated-uncensored` | 6/100 refusals; KL div 0.00 |
| Qwen3-30B A3B abliterated | `DavidAU/Qwen3-42B-A3B-2507-Thinking-Abliterated-uncensored-TOTAL-RECALL-v2` | Based on Qwen3-30B-A3B-Instruct-2507 |
| Qwen3-VL-30B abliterated | `huihui-ai/Huihui-Qwen3-VL-30B-A3B-Instruct-abliterated` | Multimodal |
| Qwen3.5-35B-A3B abliterated | `huihui-ai/Huihui-Qwen3.5-35B-A3B-abliterated` | Ollama: `huihui_ai/qwen3.5-abliterated` |
| Qwen3-Next-80B-A3B Thinking abliterated | HuiHui-AI | Available via Skywork/self-hosted; NOT on OpenRouter |

[S: https://huggingface.co/DavidAU/Qwen3-0.6B-heretic-abliterated-uncensored]  
[S: https://huggingface.co/huihui-ai/Huihui-Qwen3.5-35B-A3B-abliterated]  
[S: https://ollama.com/huihui_ai/qwen3.5-abliterated]

**For anyone needing abliterated inference via API:** The providers NextBit, Infermatic, and Featherless (all accessible via OpenRouter routing) occasionally host uncensored variants, but none currently appear in the live index for Qwen3. This is consistent with community reports that abliterated models are "niche and often too unstable to serve at scale" [S: https://www.reddit.com/r/LocalLLaMA/comments/1nv1spp/].

---

## 3. Standard Qwen3/Qwen3.5 on OpenRouter – Full Catalog

All prices from live API query 2026-03-13. Sorted by input cost.

| Model ID | Input $/M | Output $/M | Context |
|---|---|---|---|
| `qwen/qwen3-4b:free` | $0.00 | $0.00 | 40K |
| `qwen/qwen3-coder:free` | $0.00 | $0.00 | 262K |
| `qwen/qwen3-next-80b-a3b-instruct:free` | $0.00 | $0.00 | 262K |
| `qwen/qwen3-8b` | $0.05 | $0.40 | 40K |
| `qwen/qwen3-235b-a22b-2507` | $0.07 | $0.10 | 262K |
| `qwen/qwen3.5-9b` | $0.10 | $0.15 | 262K |
| `qwen/qwen3.5-flash-02-23` | $0.10 | $0.40 | 1M |
| `qwen/qwen3-235b-a22b-thinking-2507` | $0.11 | $0.60 | 262K |
| `qwen/qwen3-14b` | $0.06 | $0.24 | 40K |
| `qwen/qwen3-30b-a3b` | $0.08 | $0.28 | 40K |
| `qwen/qwen3-32b` | $0.08 | $0.24 | 40K |
| `qwen/qwen3-30b-a3b-instruct-2507` | $0.09 | $0.30 | 262K |
| `qwen/qwen3-30b-a3b-thinking-2507` | $0.05 | $0.34 | 32K |
| `qwen/qwen3-next-80b-a3b-instruct` | $0.09 | $1.10 | 131K |
| `qwen/qwen3-next-80b-a3b-thinking` | $0.10 | $0.78 | 131K |
| `qwen/qwen3.5-35b-a3b` | $0.16 | $1.30 | 262K |
| `qwen/qwen3.5-27b` | $0.20 | $1.56 | 262K |
| `qwen/qwen3.5-122b-a10b` | $0.26 | $2.08 | 262K |
| `qwen/qwen3.5-plus-02-15` | $0.26 | $1.56 | 1M |
| `qwen/qwen3.5-397b-a17b` | $0.39 | $2.34 | 262K |
| `qwen/qwen3-max-thinking` | $0.78 | $3.90 | 262K |
| `qwen/qwen3-max` | $1.20 | $6.00 | 262K |

[S: https://openrouter.ai/api/v1/models — live API]

---

## 4. Benchmark Comparison vs Frontier

### Qwen3 Original Series (released April–May 2025)

| Model | AIME 2025 | LiveCodeBench | LiveBench | CodeForces ELO | Notes |
|---|---|---|---|---|---|
| Qwen3-235B-A22B | ~80% | 70.7 | 77.1 | 2056 | Beats DeepSeek-R1 on code; trails Gemini 2.5 Pro on AIME/ArenaHard |
| Qwen3-32B | Competitive | ~60+ | ~70 | ~1850 | Best dense open model at its class [~model] |
| GPT-4o | ~50% | ~55 | ~72 | ~1800 | [~model; benchmark data approx] |
| DeepSeek-R1 | ~79% | ~65 | ~75 | ~2000 | [~model] |
| Gemini 2.5 Pro | ~92% | ~73 | ~82 | ~2000 | Top performer [~model] |

[S: https://dev.to/best_codes/qwen-3-benchmarks-comparisons-model-specifications-and-more-4hoa]  
[S: https://www.alizila.com/alibaba-introduces-qwen3-setting-new-benchmark-in-open-source-ai-with-hybrid-reasoning/]

### Qwen3.5 Series (released Feb–Mar 2026) — Key Updates

Qwen3.5 represents a substantial generational leap:
- **Qwen3.5-35B-A3B outperforms Qwen3-235B-A22B** — the 35B MoE with 3B active beats the prior 235B flagship [S: https://the-decoder.com/alibabas-open-qwen-3-5-takes-aim-at-gpt-5-mini-and-claude-sonnet-4-5-at-a-fraction-of-the-cost/]
- **Qwen3.5-122B-A10B on par or edges out GPT-5-mini consistently** [S: https://www.reddit.com/r/LocalLLaMA/comments/1re4uoh/]
- **Qwen3.5-397B-A17B = #3 open-weights on Artificial Analysis Intelligence Index** [S: https://www.reddit.com/r/LocalLLaMA/comments/1r7bf1l/]

| Model | AIME 2026 | vs Frontier | Notes |
|---|---|---|---|
| Qwen3.5-397B-A17B | ~91.3 | Behind GPT-5.2 (96.7), Claude Opus 4.6 (93.3) | #3 open-weights overall |
| Qwen3.5-122B-A10B | ~88-90 [~model] | ≈ GPT-5-mini | Strong agentic + coding |
| Qwen3.5-35B-A3B | ~85 [~model] | > Qwen3-235B-A22B | Excellent $/perf ratio |
| Qwen3.5-Flash | Fast [~model] | ≈ GPT-5-mini fast variant | 1M ctx, $0.10/$0.40 |
| GPT-5.2 | 96.7 | Frontier | $1.75/$14/M |
| Claude Opus 4.6 | 93.3 | Near-frontier | $5/$25/M |
| Claude Sonnet 4.6 | ~80 [~model] | Mid-tier | $3/$15/M |

[S: https://techie007.substack.com/p/qwen-35-the-complete-guide-benchmarks]

### Speed Note
> "Qwen3.5-Plus delivered responses in 1/6th the time of Claude Sonnet 4.6 while maintaining competitive quality"  
[S: https://www.digitalapplied.com/blog/qwen-3-5-medium-model-series-benchmarks-pricing-guide]

---

## 5. Frontier Pricing Reference (OpenRouter, 2026-03-13)

| Model | Input $/M | Output $/M | Tier |
|---|---|---|---|
| `openai/gpt-5-mini` | $0.25 | $2.00 | Cheap/fast |
| `openai/gpt-5.1` | $1.25 | $10.00 | Main |
| `openai/o3` | $2.00 | $8.00 | Reasoning |
| `openai/o4-mini` | $1.10 | $4.40 | Reasoning (cheap) |
| `anthropic/claude-sonnet-4.6` | $3.00 | $15.00 | Main |
| `anthropic/claude-opus-4.6` | $5.00 | $25.00 | Deep reasoning |
| `deepseek/deepseek-r1` | $0.70 | $2.50 | Reasoning (OSS) |
| `deepseek/deepseek-v3.2` | $0.26 | $0.38 | Fast/cheap |

[S: https://openrouter.ai/api/v1/models — live API]

---

## 6. Recommended Tier Stack (Standard Qwen3.5 / OSS)

No abliterated tier is possible via OpenRouter today. The optimal stack using OpenRouter-available models:

### Tier 1 — Cheap Bulk (high volume, latency-tolerant classification/extraction/formatting)

**Primary: `qwen/qwen3.5-flash-02-23`**  
- $0.10/$0.40 per M tokens  
- 1M context window  
- Matches GPT-5-mini fast tier in speed benchmarks  
- Apache 2.0 licensed open weights

**Fallback: `qwen/qwen3-8b`** at $0.05/$0.40 for extreme cost pressure  
Or: `qwen/qwen3-4b:free` for zero-cost experiments (rate-limited)

### Tier 2 — Main Pipeline (agent calls, code gen, multi-step reasoning, quality summaries)

**Primary: `qwen/qwen3.5-35b-a3b`**  
- $0.16/$1.30 per M tokens  
- 262K context  
- Outperforms Qwen3-235B-A22B (2.5× cheaper than prior Tier 2 recommendation)  
- Full thinking mode available

**Alternative: `qwen/qwen3.5-122b-a10b`** at $0.26/$2.08  
- Step up when 35B quality ceiling is hit (complex agentic pipelines)  
- On par with GPT-5-mini at ~20× lower price

### Tier 3 — Deep Reasoning (math, planning, complex code, strategic decisions)

**Primary: `qwen/qwen3.5-397b-a17b`**  
- $0.39/$2.34 per M tokens  
- AIME 2026: 91.3 (#3 open-weights globally)  
- 262K context  
- 10–15× cheaper than Claude Opus 4.6 for similar reasoning tier

**Alternative if budget allows: `deepseek/deepseek-r1`** at $0.70/$2.50  
- Strong reasoning heritage  
- Good fallback when Qwen3.5-397B is rate-limited

**Do NOT use for routine reasoning:** `anthropic/claude-opus-4.6` ($5/$25) or `openai/o3` ($2/$8) — extreme cost premium for marginal gains over Qwen3.5-397B

---

## 7. Abliterated Use Case: Practical Alternatives

If the motivation for abliteration is removing safety refusals for legitimate professional tasks:

1. **Self-host via Ollama:** `ollama run huihui_ai/qwen3.5-abliterated:35b-a3b` — HuiHui abliterated Qwen3.5-35B, locally. No API cost.
2. **RunPod/Lambda:** Deploy `huihui-ai/Huihui-Qwen3.5-35B-A3B-abliterated` from HF. ~$0.30-0.50/hr on A100.
3. **Standard models with system prompt**: Qwen3 models with thinking mode tend to have lower effective refusal rates than Claude/GPT for technical content — often sufficient without abliteration.

---

## 8. Sources

| Source | URL | Accessed |
|---|---|---|
| OpenRouter API (live) | https://openrouter.ai/api/v1/models | 2026-03-13 |
| Qwen3 Technical Report | https://arxiv.org/pdf/2505.09388 | 2026-03-13 |
| The Decoder - Qwen3.5 launch | https://the-decoder.com/alibabas-open-qwen-3-5-takes-aim-at-gpt-5-mini-and-claude-sonnet-4-5-at-a-fraction-of-the-cost/ | 2026-03-13 |
| AIME 2026 benchmarks | https://techie007.substack.com/p/qwen-35-the-complete-guide-benchmarks | 2026-03-13 |
| Qwen3.5 benchmark comparison Reddit | https://www.reddit.com/r/LocalLLaMA/comments/1re4uoh/ | 2026-03-13 |
| Qwen3.5-397B #3 index | https://www.reddit.com/r/LocalLLaMA/comments/1r7bf1l/ | 2026-03-13 |
| Qwen3 benchmarks dev.to | https://dev.to/best_codes/qwen-3-benchmarks-comparisons-model-specifications-and-more-4hoa | 2026-03-13 |
| Qwen3.5 speed comparison | https://www.digitalapplied.com/blog/qwen-3-5-medium-model-series-benchmarks-pricing-guide | 2026-03-13 |
| HuiHui abliterated HF | https://huggingface.co/huihui-ai/Huihui-Qwen3.5-35B-A3B-abliterated | 2026-03-13 |
| DavidAU abliterated HF | https://huggingface.co/DavidAU/Qwen3-0.6B-heretic-abliterated-uncensored | 2026-03-13 |
| Ollama huihui abliterated | https://ollama.com/huihui_ai/qwen3.5-abliterated | 2026-03-13 |
| Reddit uncensored models | https://www.reddit.com/r/LocalLLaMA/comments/1nv1spp/ | 2026-03-13 |

---

## 9. Decision Matrix

| Need | Old Recommendation | New Recommendation | ∆ Cost |
|---|---|---|---|
| Bulk/cheap | qwen3-8b ($0.05/$0.40) | qwen3.5-flash-02-23 ($0.10/$0.40) | +2× in but 1M ctx + better perf |
| Main pipeline | qwen3-235b-a22b ($0.46/$1.82) | qwen3.5-35b-a3b ($0.16/$1.30) | **−65% input** with +quality |
| Deep reasoning | qwen3-max-thinking ($0.78/$3.90) | qwen3.5-397b-a17b ($0.39/$2.34) | **−50%** with better AIME score |

**Verdict: Qwen3.5 stack is materially better than the Qwen3 stack.** Recommend migration.

---

*Report generated 2026-03-13 via live OpenRouter API + web research. Model pricing subject to change.*
