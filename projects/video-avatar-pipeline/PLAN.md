# PLAN.md — Video Avatar Pipeline
**Generated:** 2026-03-13  
**Status:** Draft; awaiting scope confirmation before team dispatch

---

## Objective

Build a public-facing video avatar pipeline that:
1. Clones a user's (or consented persona's) voice from a short audio sample
2. Generates a talking-head video synced to arbitrary text input
3. Supports controllable facial expressions and head pose
4. Applies safety controls: consent gating, watermarking, audit logs
5. Exposes a clean API/UX for end-to-end generation

---

## Phases

### Phase 0: Foundation & Consent Infrastructure (1-2 weeks)
- [ ] Consent recording service: DB table `voice_consents(user_id, timestamp, consent_text_version, audio_sample_hash)`
- [ ] Face likeness consent form with e-signature
- [ ] Storage for raw voice/face samples (encrypted at rest)
- [ ] Audit log service: `generation_log(request_id, user_id, consent_ref, model, output_hash, timestamp)`

### Phase 1: Voice MVP (2-3 weeks)
- [ ] **Option A (Hosted):** Integrate ElevenLabs API — `POST /v1/text-to-speech/:voice_id`
  - Voice clone: upload 1-min sample → `POST /v1/voices/add`
  - Pros: immediate, high quality; Cons: $5+ /mo, data leaves infra
- [ ] **Option B (OSS):** Deploy F5-TTS or Fish Speech V1.5 on GPU instance
  - Containerize with CUDA 12.x; expose FastAPI endpoint
  - GPU: A10G (~$0.69/hr spot on RunPod/Lambda)
- [ ] Evaluate: generate 20 test samples from same input → MOS scoring
- [ ] Accept threshold: WER < 3%, clone naturalness MOS > 3.8/5

### Phase 2: Avatar MVP (3-4 weeks)
- [ ] **Option A (Hosted):** HeyGen API integration
  - Upload photo/video avatar → `POST /v2/video/generate`
  - 1 credit/min standard; good for demo
- [ ] **Option B (OSS):** LivePortrait + MuseTalk pipeline
  - LivePortrait for expression/pose; MuseTalk for lip sync
  - Input: source face image + audio → output: MP4
  - Target: 30 FPS realtime on A10G
- [ ] End-to-end test: text → TTS audio → avatar video

### Phase 3: Expression & Controllability (2-3 weeks)
- [ ] LivePortrait expression presets (neutral, smile, surprise, concerned)
- [ ] Head pose parameters: yaw [-30°, 30°], pitch [-15°, 15°]
- [ ] API: `POST /generate { text, voice_id, expression, head_pose }`
- [ ] Optional: MediaPipe gesture capture for gesture retargeting

### Phase 4: Safety Layer (2 weeks, overlapping Phase 2-3)
- [ ] Watermarking: evaluate C2PA metadata injection (c2pa-python library)
- [ ] "AI-generated" overlay option for UI
- [ ] Consent gate: hard block if no active consent record
- [ ] Rate limiting: max 50 generations/user/day, 5/minute
- [ ] Output: short-lived signed URL (24hr expiry) — no permanent storage without explicit request

### Phase 5: Production Hardening (2 weeks)
- [ ] GPU auto-scaling (Kubernetes + KEDA or Modal.com serverless GPU)
- [ ] Queue: RabbitMQ or Redis for async generation jobs
- [ ] Monitoring: generation latency p50/p95, error rate, cost tracking
- [ ] SLA target: <60s end-to-end for 30s video

---

## Recommended Stack

| Component | MVP Choice | Scale Choice |
|-----------|-----------|-------------|
| Voice cloning | ElevenLabs API | Fish Speech V1.5 or F5-TTS v1 (self-hosted) |
| Talking head | HeyGen API | LivePortrait + MuseTalk (self-hosted, RTX 4090 or A10G) |
| Watermarking | C2PA metadata (c2pa-python) | + SynthID when text API available |
| Consent DB | PostgreSQL | PostgreSQL + audit log stream |
| API layer | FastAPI + Python | FastAPI + Celery + Redis |
| Storage | S3-compatible | S3 + KMS encryption |
| GPU infra | RunPod/Lambda spot | Kubernetes + KEDA on-demand GPU nodes |

---

## Cost Projections

| Scale | Monthly cost (hosted) | Monthly cost (OSS) |
|-------|----------------------|-------------------|
| 100 videos × 1 min | ~$200 (HeyGen) + ~$30 (ElevenLabs) | ~$50-100 GPU time |
| 1,000 videos × 1 min | ~$1,500 (HeyGen) + ~$300 (ElevenLabs) | ~$300-500 GPU time |
| 10,000 videos | OSS breakeven; infra overhead dominates | ~$1,500-3,000 GPU + ops |

**Crossover point:** ~$1,500-2,000/mo spend → OSS migration pays off.

---

## Risks

| Risk | Mitigation |
|------|-----------|
| Voice cloning without consent | Hard consent gate; legal review per jurisdiction |
| Deepfake misuse | Watermark all outputs; audit trail; rate limits |
| EU AI Act compliance | Disclose AI-generated; label all video outputs |
| Quality degradation in OSS | Regular benchmark vs ElevenLabs/HeyGen; fallback to hosted |
| GPU supply/cost volatility | Multi-provider: RunPod + Lambda + AWS spot |

---

## Open Questions (Spec-Gate Blockers)

1. **Target persona:** Is this for a single brand avatar, user-generated avatars, or both?
2. **Real-time vs async:** Does the pipeline need to stream (<2s latency) or can it be async (30-60s)?
3. **Languages:** English-only or multilingual from day 1?
4. **Distribution:** Where will generated videos be used? (Platform TOS requirements vary)
5. **Consent flow:** Self-serve (user clones own voice/face) or admin-gated?

These must be answered before dispatching build teams.
