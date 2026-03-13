# TASKSPEC: Enable VoiceVault (voice_rag) and Knowledge Graph in Pipeline

## Priority: CRITICAL
## Complexity: L3

## Requirements:
1. Enable voice_rag in configuration (environment variable or config file)
2. Verify VoiceVault database is initialized with user AUTHORITY_HAKIM_SHABAZ_AHMED's corpus (40 docs already imported)
3. Run vv_build_profiles.js to generate style packs from imported corpus
4. Run vv_recluster.js to discover voice subtypes
5. Enable kg.enabled flag so Knowledge Graph is queried during research
6. Verify that voice_pass and voice_edit now use VoiceVault exemplars (not just tone sliders)
7. Verify research stage now queries Wikimedia KG in addition to web search
8. Run a test article and check logs for voice_rag and kg_query invocations

## Files:
- /home/claw/clawcodex/skills/newsroom/voicevault/ (VoiceVault system)
- /home/claw/clawcodex/skills/newsroom/wikimedia_kg/ (Knowledge Graph)
- /home/claw/clawcodex/skills/newsroom/lib/user_style_resolver.js (voice integration)
- /home/claw/clawcodex/skills/newsroom/lib/voice_budget.js (exemplar injection)
- /home/claw/clawcodex/skills/newsroom/content_v2/phase_handlers.js (pipeline handlers)
- Config: look for voice_rag.enabled, kg.enabled flags

## Acceptance Criteria:
- [ ] voice_rag.enabled = true
- [ ] kg.enabled = true
- [ ] VoiceVault profiles built from user corpus
- [ ] Test article run shows voice_rag exemplars in logs
- [ ] Test article run shows KG queries in research logs
