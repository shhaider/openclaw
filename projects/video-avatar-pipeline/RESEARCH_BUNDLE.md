# RESEARCH_BUNDLE.md — Video Avatar Pipeline
**Generated:** 2026-03-13  
**Status:** Research complete, ready for PLAN execution

---

## 1. Voice Cloning — High-Fidelity Stack (2025–2026)

### Hosted APIs

| Service | Quality | Cloning latency | Cost | Notes |
|---------|---------|-----------------|------|-------|
| **ElevenLabs** | Best-in-class | ~5s sample | $5/mo starter; ~$0.30/1k chars at scale | Industry benchmark; zero-shot cloning; Professional Voice Clone tier available [S: https://www.saasworthy.com/product/elevenlabs-io/pricing] |
| **PlayHT** | High | ~10s | $0.006/char API | Good multilingual |
| **Resemble.AI** | High | real-time | $0.006/char | Emotion control, watermarking built-in |
| **OpenAI TTS** | Good | instant | $0.015/1k chars | No cloning; fixed voices only |

### Open-Source Models (2025–2026 leaders)

| Model | Architecture | Clone sample | Quality notes | Ref |
|-------|-------------|-------------|---------------|-----|
| **Fish Speech V1.5** | DualAR transformer | ~10s | Top OSS benchmark 2026 [S: https://www.siliconflow.com/articles/en/best-open-source-models-for-voice-cloning] | MIT |
| **CosyVoice2 (0.5B)** | Flow-matching | ~5s | CER 0.81% with RL; multilingual [S: https://www.communeify.com/en/blog/alibaba-cosyvoice-3-opensource-0-5b-tts-voice-cloning/] | Apache |
| **IndexTTS-2** | — | ~10-30s | Strong quality, heavier [S: https://www.siliconflow.com/articles/en/best-open-source-models-for-voice-cloning] | OSS |
| **F5-TTS v1** | Flow-matching | ~10s | Better long-form stability than AR baselines; updated 2025-03-12 [S: https://github.com/SWivid/F5-TTS] | MIT |
| **XTTS-v2 (Coqui)** | Tortoise-derived | ~6s | Multilingual, widely deployed, well-documented [S: https://www.kdnuggets.com/top-5-text-to-speech-open-source-models] | CPML |
| **GPT-SoVITS** | — | ~5s | Community favorite; fine-tuning workflow [S: https://nerdynav.com/open-source-ai-voice/] | MIT |

**Recommendation:** For OSS, **Fish Speech V1.5** or **F5-TTS v1** for English/multilingual; **CosyVoice2** if Mandarin is needed. For hosted, **ElevenLabs** is the quality leader.

---

## 2. Talking-Head Avatar / Video Generation

### Hosted APIs

| Service | Approach | Quality | Cost | Notes |
|---------|----------|---------|------|-------|
| **HeyGen** | Custom avatar training | Top-tier | API from $5; 1 credit ≈ 1 min video; Avatar IV = 6 credits/min [S: https://help.heygen.com/en/articles/10060327-heygen-api-liveavatar-pricing-subscriptions-explained] | G2 #1 fastest-growing 2025; streaming/interactive avatar support |
| **Synthesia** | Pre-built + custom | High consistency | ~$30/mo+ | Better LSE-D scores on measured delivery [S: https://www.reddit.com/r/AiReviewInsiderHQ/comments/1oe0hkz/synthesia_vs_heygen_2025_avatar_realism_lipsync/] |
| **D-ID** | Photo → video | Moderate | Pay-per-use | Good for still-image avatars |

### Open-Source Models

| Model | Approach | Speed | Quality | Use case |
|-------|----------|-------|---------|----------|
| **LivePortrait** | Keypoint-based facial animation | **12.8ms/frame** on RTX 4090 [S: https://liveportrait.github.io/] | Premium; expression control | Best for single-image -> animated avatar |
| **MuseTalk** | Latent inpainting lip sync | **30+ FPS** on GPU [S: https://dev.to/anhducmata/ai-powered-conversational-avatar-system-tools-best-practices-oe0] | High quality lip sync | Real-time streaming |
| **Wav2Lip** | GAN lip sync | Fast | Good for dubbing existing footage | Mature, widely deployed |
| **SadTalker** | 3D-aware from single image | Moderate | Natural blink + pose [S: https://sadtalker.ai/] | One-image avatar, free/OSS |
| **GeneFace++** | NeRF-based | Slow | 3D-aware, high control | Best realism, slow training |
| **PC-AVS** | Pose-controllable | Moderate | Fine pose control | When gesture control needed |

**Recommended OSS stack:** **LivePortrait** (facial animation) + **MuseTalk** (lip sync) — this combination is validated in production [S: https://github.com/arghyasur1991/LiveTalk-Unity]

---

## 3. Face/Gesture Animation & Controllability

- **LivePortrait** supports: eye blink, head pose, expression coefficients, stitching/retargeting modes. Runs at 12.8ms/frame on RTX 4090 [S: https://liveportrait.github.io/]
- **PC-AVS**: arbitrary pose control via cross-modal attention
- **GeneFace++**: Full 3D head reconstruction + NeRF rendering for maximum realism; training cost is high (~days on A100)
- **ControlNet + AnimateDiff**: 2D diffusion-based; more flexible but slower for video
- **Gesture**: No mature OSS end-to-end gesture system; typically requires separate body pose model (e.g., OpenPose, MediaPipe) and a motion retargeting layer
- **Commercial gesture**: HeyGen does not expose full body gesture control in API; Synthesia has gesture presets

---

## 4. Cost Bands (Order-of-Magnitude)

### Voice Cloning

| Scenario | Cost |
|----------|------|
| ElevenLabs starter (10k chars/mo) | ~$5/mo |
| ElevenLabs production (1M chars/mo) | ~$300/mo [~model estimate; verify at elevenlabs.io/pricing] |
| OSS inference (A10G, ~RTX 3090 equiv) | ~$0.30-0.60/hr cloud GPU; ~unlimited at fixed cost |
| Fine-tuning a voice (OSS) | 1-4 GPU-hours; ~$1-5 on Lambda/RunPod |

### Video Generation (Hosted)

| Scenario | Cost |
|----------|------|
| HeyGen 1 min video (standard) | ~1 credit; API plan ~$5 entry [S: https://www.heygen.com/api-pricing] |
| HeyGen Avatar IV (high quality) | ~6 credits/min |
| 100 videos × 1 min | ~$50-200 depending on tier |

### Video Generation (OSS on GPU)

| Setup | Cost |
|-------|------|
| RunPod A10G spot | ~$0.69/hr; generate ~10-30 min video/hr |
| RTX 4090 owned hardware | ~$0 marginal |
| A100 cloud for GeneFace++ training | ~$3-4/hr; 12-48hr = $36-200 |

---

## 5. OSS vs Hosted APIs — Pros/Cons

### Hosted APIs (ElevenLabs, HeyGen, D-ID, Synthesia)

**Pros:**
- Zero infra; immediate start
- Production-grade uptime/SLAs
- Regular model updates automatic
- No GPU overhead

**Cons:**
- Per-use cost scales with volume
- Data leaves your infrastructure (privacy/IP concerns)
- TOS restrictions on deepfakes/consent
- Rate limits and API availability risk
- Vendor lock-in

### Open-Source (F5-TTS, LivePortrait, MuseTalk, XTTS-v2)

**Pros:**
- Full control over data
- Fixed GPU cost (no per-generation fees at scale)
- Customizable: fine-tune on specific voices/faces
- No vendor TOS restrictions (within license)
- Can run air-gapped

**Cons:**
- Infra overhead: GPU provisioning, scaling, maintenance
- Model quality often lags commercial by 3-12 months
- Safety controls must be built in-house
- Integration complexity

**Verdict:** Hybrid approach recommended — use hosted APIs for MVP/testing; migrate hot paths to OSS at volume (breakeven typically ~$500-2000/mo depending on generation volume).

---

## 6. Safety: Watermarking, Disclosure, Consent, Abuse Prevention

### Watermarking

- **Google SynthID**: Imperceptible watermark surviving trimming/compression/noise. Integrated into Gemini, Lyria, Veo. Text version open-sourced; audio/video still closed [S: https://www.reddit.com/r/Startup_Ideas/comments/1p4uytb/google_opened_synthid_for_text_but_kept_image/]
- **C2PA Content Credentials**: Coalition for Content Provenance and Authenticity. Being fast-tracked to ISO 22144. Cryptographic provenance metadata attached to media [S: https://www.cyber.gov.au/business-government/secure-design/artificial-intelligence/content-credentials-strengthening-multimedia-integrity-in-the-generative-ai-era]
- **Stable Signature / Watermark-OSS options**: Research-grade; not production-ready for audio/video
- **US legislative pressure**: Senate bill introduced requiring digital watermarks on AI-generated content; California AB-3211 on firmware provenance [S: https://www.deloitte.com/us/en/insights/industry/technology/technology-media-and-telecom-predictions/2025/gen-ai-trust-standards.html]

### Disclosure Requirements

- EU AI Act (in force 2024-2025): Requires disclosure when AI-generated content could deceive; deepfakes must be labeled
- US: No federal mandate yet but FTC has taken enforcement action
- Platform TOS: YouTube, TikTok, Meta all require AI-generated video disclosure
- Best practice: watermark all outputs + visible "AI-generated" label in UI

### Consent

- Voice: Must have explicit written consent from person being cloned; voice cloning without consent = potential violation of biometric privacy laws (IL BIPA, TX CUBI, EU GDPR)
- Face: Likeness rights apply; consent required for commercial use
- Workflow: require consent checkbox + record keeping before cloning any voice/face

### Abuse Prevention

- Rate limiting and content moderation on generation API
- Deny-list: block cloning of known public figures without explicit permission
- Restrict output sharing (watermark + short-lived signed URLs)
- Audit logs: log all generation requests with user ID, consent record ref, output hash
- No real-time streaming of cloned voice without safety review layer

---

## 7. Key Citations

| Topic | URL |
|-------|-----|
| Fish Speech V1.5 / CosyVoice2 / IndexTTS-2 benchmark | https://www.siliconflow.com/articles/en/best-open-source-models-for-voice-cloning |
| F5-TTS GitHub | https://github.com/SWivid/F5-TTS |
| XTTS-v2 overview | https://www.kdnuggets.com/top-5-text-to-speech-open-source-models |
| LivePortrait project page | https://liveportrait.github.io/ |
| MuseTalk 30fps claim | https://dev.to/anhducmata/ai-powered-conversational-avatar-system-tools-best-practices-oe0 |
| LivePortrait+MuseTalk Unity integration | https://github.com/arghyasur1991/LiveTalk-Unity |
| OSS lip-sync model comparison 2026 | https://www.pixazo.ai/blog/best-open-source-lip-sync-models |
| SadTalker | https://sadtalker.ai/ |
| Synthesia vs HeyGen benchmark 2025 | https://www.reddit.com/r/AiReviewInsiderHQ/comments/1oe0hkz/synthesia_vs_heygen_2025_avatar_realism_lipsync/ |
| HeyGen API pricing | https://help.heygen.com/en/articles/10060327-heygen-api-liveavatar-pricing-subscriptions-explained |
| ElevenLabs pricing | https://www.saasworthy.com/product/elevenlabs-io/pricing |
| SynthID overview | https://deepmind.google/models/synthid/ |
| SynthID audio/video still closed | https://www.reddit.com/r/Startup_Ideas/comments/1p4uytb/google_opened_synthid_for_text_but_kept_image/ |
| C2PA / Content Credentials | https://www.cyber.gov.au/business-government/secure-design/artificial-intelligence/content-credentials-strengthening-multimedia-integrity-in-the-generative-ai-era |
| C2PA ISO fast-track, US legislation | https://www.deloitte.com/us/en/insights/industry/technology/technology-media-and-telecom-predictions/2025/gen-ai-trust-standards.html |
| CISA Deepfake Threats PDF | https://media.defense.gov/2025/Jan/29/2003634788/-1/-1/0/CSI-CONTENT-CREDENTIALS.PDF |
