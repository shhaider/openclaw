# SUMMARY.md — Video Avatar Pipeline
**Generated:** 2026-03-13 | **For:** LLM watchdog verification

---

## 10 Key Research Findings

1. **Top OSS voice models (2026):** Fish Speech V1.5, CosyVoice2-0.5B, and IndexTTS-2 lead benchmarks; F5-TTS v1 (flow-matching) is best for long-form stability. [S: siliconflow.com, github.com/SWivid/F5-TTS]

2. **Hosted voice leader:** ElevenLabs dominates quality benchmarks; starts ~$5/mo; zero-shot cloning from ~5-10s sample. [S: saasworthy.com]

3. **Best OSS talking-head combo:** LivePortrait (12.8ms/frame on RTX 4090) + MuseTalk (30+ FPS lip sync) is the validated production OSS stack. [S: liveportrait.github.io, dev.to/anhducmata]

4. **Hosted video leader:** HeyGen is G2 #1 fastest-growing 2025; API from $5; 1 credit ≈ 1 min standard video; Avatar IV = 6 credits/min. [S: heygen.com]

5. **Cost crossover:** Hosted APIs (ElevenLabs + HeyGen) cost ~$1,500-2,000/mo at 1,000+ video/mo scale — OSS on GPU becomes cheaper above this threshold.

6. **Watermarking landscape:** Google SynthID text is open-source; audio/video watermarking is still closed (as of Nov 2025). C2PA Content Credentials are being fast-tracked to ISO 22144. [S: deepmind.google, cyber.gov.au]

7. **Regulatory pressure:** US Senate introduced AI watermarking bill; CA AB-3211 proposed for firmware provenance; EU AI Act requires disclosure of AI-generated content. [S: deloitte.com Dec 2025]

8. **Safety requirements:** Voice/face cloning requires explicit consent; covered by IL BIPA, TX CUBI, EU GDPR [~model]; all generated outputs must be watermarked and logged.

9. **Recommended MVP path:** Start with ElevenLabs (voice) + HeyGen API (video) for fast validation; migrate to OSS (F5-TTS + LivePortrait + MuseTalk) at scale once quality validated.

10. **Open spec-gate items:** Must clarify target persona type, real-time vs async latency requirement, multilingual scope, and consent flow model before dispatching build teams.

---

## Files in this project directory

- `RESEARCH_BUNDLE.md` — Full technical research with tables and citations
- `SOURCE_DOSSIER.md` — Provenance record, quality assessment, and gaps
- `PLAN.md` — Phased build plan with cost projections and risk table
- `SUMMARY.md` — This file
