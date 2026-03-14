# SOURCE_DOSSIER.md — Video Avatar Pipeline
**Generated:** 2026-03-13  
**Purpose:** Provenance record for all sources cited in RESEARCH_BUNDLE.md

---

## Primary Sources Retrieved This Session

### Voice Cloning

| # | Source | URL | Type | Retrieval date | Key claim |
|---|--------|-----|------|----------------|-----------|
| V1 | SiliconFlow OSS TTS Guide | https://www.siliconflow.com/articles/en/best-open-source-models-for-voice-cloning | Web search result | 2026-03-13 | Fish Speech V1.5, CosyVoice2-0.5B, IndexTTS-2 are top 2026 OSS picks |
| V2 | F5-TTS GitHub | https://github.com/SWivid/F5-TTS | Web search result | 2026-03-13 | F5-TTS v1 updated 2025-03-12; flow-matching, long-form stability |
| V3 | CosyVoice3 blog | https://www.communeify.com/en/blog/alibaba-cosyvoice-3-opensource-0-5b-tts-voice-cloning/ | Web search result | 2026-03-13 | CER 1.21% standard, 0.81% with RL; vs F5-TTS 1.52% CER |
| V4 | KDNuggets XTTS-v2 | https://www.kdnuggets.com/top-5-text-to-speech-open-source-models | Web search result | 2026-03-13 | XTTS-v2 powers Coqui; Tortoise-derived; multilingual |
| V5 | Nerdynav OSS TTS | https://nerdynav.com/open-source-ai-voice/ | Web search result | 2026-03-13 | Clone times: GPT-SoVITS 5s, XTTS v2 6s, F5-TTS 10s |
| V6 | ElevenLabs SaaSworthy pricing | https://www.saasworthy.com/product/elevenlabs-io/pricing | Web search result | 2026-03-13 | Starts at $5/mo; updated March 2026 |
| V7 | Flexprice ElevenLabs breakdown | https://flexprice.io/blog/elevenlabs-pricing-breakdown | Web search result | 2026-03-13 | Fixed monthly quotas; tiered overage pricing |
| V8 | Inferless TTS comparison | https://www.inferless.com/learn/comparing-different-text-to-speech---tts--models-part-2 | Web search result | 2026-03-13 | 12 OSS models compared; Zonos noted for controllability |
| V9 | Instavar voice clone benchmark | https://instavar.com/blog/ai-production-stack/Voice_Cloning_Finetuning_Benchmark_Picks | Web search result | 2026-03-13 | F5-TTS flow-matching outperforms AR baselines on long-form |

### Talking-Head / Video Generation

| # | Source | URL | Type | Retrieval date | Key claim |
|---|--------|-----|------|----------------|-----------|
| T1 | LivePortrait project page | https://liveportrait.github.io/ | Web search result | 2026-03-13 | 12.8ms/frame on RTX 4090; open-source at KwaiVGI/LivePortrait |
| T2 | DEV.to avatar system article | https://dev.to/anhducmata/ai-powered-conversational-avatar-system-tools-best-practices-oe0 | Web search result | 2026-03-13 | MuseTalk 30+ FPS; Wav2Lip alternatives for local |
| T3 | Pixazo lip-sync OSS guide | https://www.pixazo.ai/blog/best-open-source-lip-sync-models | Web search result | 2026-03-13 | 8 model comparison; Wav2Lip for dubbing, LivePortrait for avatar, GeneFace++ for 3D |
| T4 | LiveTalk-Unity GitHub | https://github.com/arghyasur1991/LiveTalk-Unity | Web search result | 2026-03-13 | LivePortrait + MuseTalk dual pipeline; ONNX; real-time |
| T5 | Reddit Synthesia vs HeyGen | https://www.reddit.com/r/AiReviewInsiderHQ/comments/1oe0hkz/synthesia_vs_heygen_2025_avatar_realism_lipsync/ | Web search result | 2026-03-13 | Oct 2025; Synthesia wins LSE-D; HeyGen stronger animated prosody |
| T6 | SadTalker website | https://sadtalker.ai/ | Web search result | 2026-03-13 | Free, OSS; lip-sync + eye blink + head pose |
| T7 | HeyGen API pricing help | https://help.heygen.com/en/articles/10060327-heygen-api-liveavatar-pricing-subscriptions-explained | Web search result | 2026-03-13 | 1 credit = 1 min standard; Avatar IV = 6 credits/min |
| T8 | HeyGen API landing | https://www.heygen.com/api-pricing | Web search result | 2026-03-13 | Starts from $5 |
| T9 | HeyGen pricing plans | https://www.heygen.com/pricing | Web search result | 2026-03-13 | G2 #1 fastest-growing 2025 |

### Safety / Watermarking

| # | Source | URL | Type | Retrieval date | Key claim |
|---|--------|-----|------|----------------|-----------|
| S1 | Google DeepMind SynthID | https://deepmind.google/models/synthid/ | Web search result | 2026-03-13 | Watermarks audio via Lyria + NotebookLM |
| S2 | SynthID text/video blog | https://deepmind.google/blog/watermarking-ai-generated-text-and-video-with-synthid/ | Web search result | 2026-03-13 | SynthID video watermarks all frames; text open-sourced May 2024 |
| S3 | Reddit: SynthID text OSS, audio closed | https://www.reddit.com/r/Startup_Ideas/comments/1p4uytb/google_opened_synthid_for_text_but_kept_image/ | Web search result | 2026-03-13 | Nov 2025; image/audio/video still closed-source |
| S4 | DataCamp SynthID guide | https://www.datacamp.com/tutorial/synthid | Web search result | 2026-03-13 | Survives trimming, noise, compression, cropping; integrated into Gemini/Imagen/Lyria/Veo |
| S5 | ACSC/CISA Content Credentials | https://www.cyber.gov.au/business-government/secure-design/artificial-intelligence/content-credentials-strengthening-multimedia-integrity-in-the-generative-ai-era | Web search result | 2026-03-13 | C2PA fast-tracked to ISO 22144; government recommended |
| S6 | CISA deepfake PDF | https://media.defense.gov/2025/Jan/29/2003634788/-1/-1/0/CSI-CONTENT-CREDENTIALS.PDF | Web search result | 2026-03-13 | Jan 2025; US DoD content credentials guidance |
| S7 | Deloitte deepfake / legislation | https://www.deloitte.com/us/en/insights/industry/technology/technology-media-and-telecom-predictions/2025/gen-ai-trust-standards.html | Web search result | 2026-03-13 | Dec 2025; US Senate bill for AI watermarks; CA AB-3211 |
| S8 | Medium AI watermarks guide | https://medium.com/@adnanmasood/ai-watermarks-explained-how-hidden-signatures-fight-deepfakes-e3a657d73e90 | Web search result | 2026-03-13 | Sep 2025; SynthID, Stable Signature, C2PA overview |
| S9 | World Privacy Forum C2PA | https://worldprivacyforum.org/posts/privacy-identity-and-trust-in-c2pa/ | Web search result | 2026-03-13 | C2PA spec 2.1; ITU standards collaboration |

---

## Source Quality Assessment

- **High confidence (direct primary):** LivePortrait project page, F5-TTS GitHub, HeyGen API docs, Google DeepMind SynthID, CISA PDF, Google developer docs
- **Medium confidence (reputable secondary):** Deloitte, DataCamp, ACSC/cyber.gov.au, KDNuggets, SiliconFlow
- **Lower confidence (community/aggregator):** Reddit discussions, nerdynav.com, Pixazo blog — used for directional signals only, not hard specifications

---

## Gaps / Items Requiring Verification

1. ElevenLabs exact per-character API pricing at scale — check `elevenlabs.io/pricing/api` directly
2. HeyGen Enterprise pricing — not publicly listed; requires sales contact
3. GeneFace++ training time on specific hardware — cited as days; verify with actual benchmarks
4. C2PA ISO 22144 status — described as "fast-tracked"; confirm actual ratification date
5. Consent law coverage by jurisdiction — IL BIPA, TX CUBI, EU GDPR cited from [~model]; verify with legal counsel
