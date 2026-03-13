# Scribblios + OpenClaw Architecture Reference
## For all SoftSpot Teams

### Scribblios Architecture
- **Repo**: /home/claw/clawcodex
- **Branch**: dev-orchestrator (staging), main (production, frozen)
- **GUI**: Express.js on port 3100
  - Frontend: skills/newsroom/gui/public/app.js (~4700 lines)
  - Backend: skills/newsroom/gui/server.js (~5200 lines)
  - HTML: skills/newsroom/gui/public/index.html (~600 lines)
  - CSS: skills/newsroom/gui/public/style.css (~3300 lines)
- **Pipeline**: skills/newsroom/content_v2/
  - manifest.js: 36 stage definitions
  - phase_handlers.js: ~320KB, all handler implementations
  - pipeline_runner.js: orchestration engine
- **Knowledge Graph**: skills/newsroom/wikimedia_kg/ (optional, kg.enabled flag)
- **Voice System**: skills/newsroom/voicevault/ (Phase C, voice_rag config flag)
- **LLM Proxy**: port 4020

### OpenClaw Architecture
- **Repo**: /home/claw/openclaw-dev
- **Project files**: /home/claw/openclaw-dev/docs/project/ (9 files, 156KB)
- **Sprint plan**: Sprint 0-6+ defined with exit gates

### Team Assignments
- Teams 1-4: Scribblios (branch softspot-{1-4}-*)
- Team 5: OpenClaw (branch softspot-claw-dev)
- Team 6: Orchestrator (review, merge, dispatch)

### Critical Files (Handle with Care)
1. phase_handlers.js — THE most critical file. Every team modifies it. Merge conflicts guaranteed.
2. server.js — 78+ API endpoints. Changes require server restart.
3. app.js — All frontend logic. Changes visible after hard refresh.
4. manifest.js — Pipeline stage definitions. Adding/removing stages affects everything.
