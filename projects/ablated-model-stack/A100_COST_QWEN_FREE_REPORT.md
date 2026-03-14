# A100 Hosting Cost & Qwen Free/Abliterated API Report

_Generated: 2026-03-13 | Sources retrieved this session_

---

## Part 1: A100 Monthly Hosting Cost for Qwen3-235B-A22B Inference

### GPU RAM Requirements

Qwen3-235B-A22B is a **sparse MoE model** (235B total params, 22B active per forward pass, 128 experts with top-8 routing). Despite the "only 22B active" framing, the **full weight matrix must reside in VRAM** for inference.

| Precision | VRAM Needed | Minimum Hardware |
|-----------|-------------|------------------|
| BF16 (full) | ~470 GB | 6–8× A100 80GB |
| FP8 quantized | ~235 GB | 3–4× A100 80GB (tight); 4× recommended |
| Q4 (GGUF/llama.cpp) | ~112 GB | 2× A100 80GB (with KV cache overhead, 3× safer) |

The official HuggingFace launch card for `Qwen3-235B-A22B-Instruct-2507` specifies `--tensor-parallel-size 8` with 8-GPU vLLM deployments. [S: https://huggingface.co/Qwen/Qwen3-235B-A22B-Instruct-2507]. vLLM documentation for the VL variant (same base architecture) explicitly states "minimum 8 GPUs, each with at least 80 GB" for full-precision deployments. [S: https://docs.vllm.ai/projects/recipes/en/latest/Qwen/Qwen3-VL.html]. For Q3 quantization, ~112 GB has been validated in community runs. [S: https://www.hardware-corner.net/guides/qwen3-hardware-requirements/]

**Practical minimum for self-hosting: 4× A100 80GB (FP8) or 8× A100 80GB (BF16/full throughput).**

---

### Dedicated GPU Cloud Pricing (per A100 80GB unit, on-demand)

| Provider | $/hr (A100 80GB) | Notes |
|----------|-----------------|-------|
| **RunPod** | ~$1.89–$1.99/hr | Community cloud on-demand [S: https://flexprice.io/blog/runprod-pricing-guide-with-gpu-costs] |
| **Lambda Labs** | ~$1.79/hr | On-demand, billed per-minute [S: https://getdeploying.com/lambda-labs] |
| **Vast.ai** | ~$0.78–$1.20/hr | Marketplace (prices fluctuate by supply) [S: https://www.thundercompute.com/blog/lambda-labs-vs-thunder-compute] |

**Note:** RunPod also lists a higher GPU pricing tier at $1.99/hr for secure cloud A100s [S: https://www.runpod.io/gpu-pricing]. Vast.ai's marketplace nature means spot interruptions are possible.

---

### Monthly Cost Scenarios (8× A100 80GB for full BF16)

| Scenario | Hours/Month | RunPod (~$15.92/hr) | Lambda (~$14.32/hr) | Vast.ai (~$9.60/hr est.) |
|----------|-------------|---------------------|---------------------|--------------------------|
| 8h/day | 240 hrs | **~$3,821** | **~$3,437** | **~$2,304** |
| 24/7 | 720 hrs | **~$11,462** | **~$10,310** | **~$6,912** |

_4× A100 FP8 (half the rig): divide above by ~2._

---

### On-Demand API vs. Dedicated: Together.ai & Replicate

**Together.ai** offers the model as serverless inference:
- `Qwen3-235B-A22B-FP8` (throughput): **$0.60/1M input, $0.65/1M output** [S: https://aiagentslist.com/agents/together-ai]
- `Qwen3-235B-A22B-Thinking-2507`: **$0.65/1M input, $3.00/1M output** [S: https://www.together.ai/models/qwen3-235b-a22b-thinking-2507]

**OpenRouter** (aggregates providers): **$0.455/1M input, $1.82/1M output** [S: https://openrouter.ai/qwen/qwen3-235b-a22b]

**Replicate**: No confirmed Qwen3-235B listing found at time of research [~model — verify at replicate.com/explore].

**Verdict:** For moderate use, serverless API wins overwhelmingly. At Together.ai's $0.60/1M rate, you'd need to process ~**6.4 billion input tokens/month** just to break even against a dedicated 8× A100 rig running 8h/day on RunPod. Dedicated hosting only makes economic sense at very high sustained throughput or when data privacy/latency require it.

---

## Part 2: Qwen Free Tiers on OpenRouter — Abliterated Versions?

### Free Qwen3 Models on OpenRouter (as of 2026-03-13)

From the current OpenRouter free model catalog [S: https://costgoat.com/pricing/openrouter-free-models]:

| Model ID | Context | Notes |
|----------|---------|-------|
| `qwen/qwen3-coder:free` | 262K | Coder variant (~480B MoE) |
| `qwen/qwen3-next-80b-a3b-instruct:free` | 262K | Next-gen 80B MoE |
| `qwen/qwen3-4b:free` | 41K | Compact 4B dense |

**Free tier rate limits:** 20 requests/minute, 50 requests/day (recently reduced from 200). [S: https://news.aibase.com/news/16952]

No free Qwen3-235B-A22B `:free` variant is currently listed. The 235B model exists only as paid on OpenRouter ($0.455/1M input).

---

### Abliterated/Uncensored Versions: Availability

**None of the above OpenRouter free models are labelled abliterated or uncensored.** OpenRouter does not host or label abliterated model variants.

**Where abliterated Qwen3/3.5 does exist:**

| Source | Model | Access |
|--------|-------|--------|
| Ollama | `huihui_ai/qwen3.5-abliterated` | Self-hosted only [S: https://ollama.com/huihui_ai/qwen3.5-abliterated] |
| Ollama | `huihui_ai/qwen3-abliterated` | Self-hosted only [S: https://ollama.com/huihui_ai/qwen3-abliterated] |
| HuggingFace | `huihui-ai/Qwen3-8B-abliterated` | GGUF download, self-host [S: https://huggingface.co/huihui-ai/Qwen3-8B-abliterated] |
| HuggingFace | `DavidAU/Qwen3-0.6B-heretic-abliterated-uncensored` | GGUF download [S: https://huggingface.co/DavidAU/Qwen3-0.6B-heretic-abliterated-uncensored] |

**No API provider (Together.ai, Replicate, Fireworks, OpenRouter) currently offers an abliterated Qwen3 or Qwen3.5 variant at scale.** All abliterated builds are community-maintained for local/Ollama use and are sub-235B in size.

For at-scale abliterated inference, the only current path is **self-hosted via Ollama or vLLM** using the huihui-ai HuggingFace weights, which requires the dedicated GPU setup described in Part 1.

---

_Report word count: ~700 | All factual claims sourced from live web retrieval in this session._
