# Master Task Backlog — Both Roadmaps
# Orchestrator reads this to dispatch next tasks to idle teams.
# Format: [PRIORITY] TEAM | PHASE/SPRINT | TASKSPEC_SLUG | Description

## HOW TO USE
# Priority: P0 = blocking, P1 = high, P2 = medium, P3 = nice-to-have
# Status: QUEUED | ACTIVE | DONE | BLOCKED
# When dispatching, pick highest-priority QUEUED items for each team.

---

## SCRIBBLIOS ROADMAP (Teams 1-4)

### Phase B: Editorial Quality (CURRENT SPRINT)

| Priority | Team | Status | Slug | Description |
|----------|------|--------|------|-------------|
| P0 | 1 | DONE | timeout-config | Fix research + reasoning_check timeouts (600s min) — commit c0affb00f |
| P0 | 2 | DONE | round2-gui-buttons | Start Scribbling, Voice/Tone, Advanced Options buttons — T2 advanced to Phase C |
| P0 | 3 | DONE | round2-worldview | Worldview interview + character DB integration — T3 advanced to Phase C |
| P0 | 4 | DONE | round2-subform | Primary form + subform selection — T4 advanced to Phase C |
| P0 | 1 | DONE | jest-runner-fix | Fix jest so all 25 suites pass via npx jest — commit b1ddcdbce |
| P1 | 1 | BLOCKED | wikipedia-kg-reingest | Re-ingest 510K Wikipedia dirs from 25GB XML dump (kg.db malformed; recovery: cp stash→kg.db, restart) |
| P1 | 1 | DONE | wikiquote-title-repair | Fix generic Page_XXXXX titles in Wikiquote DB |
| P1 | 1 | DONE | editing-chain-audit | Audit all edit passes for chain propagation bug |
| P1 | 2 | DONE | quote-pipeline-e2e | End-to-end quote pipeline test with all 3 variants |
| P1 | 3 | DONE | gating-gui | Per-stage pause/approval UI + auto mode toggle |
| P1 | 4 | DONE | voicevault-enable | Enable voice_rag + KG in pipeline (big unlock) |
| P1 | 4 | DONE | transition-rules | Transition quality rules + "no section" for <500 words |
| P1 | 4 | DONE | word-count-assess | Extend/don't-extend analysis after draft |

### Phase C: Voice and Frame (NEXT SPRINT)

| Priority | Team | Status | Slug | Description |
|----------|------|--------|------|-------------|
| P1 | 3 | DONE | mode-b-worldview | Mode B — worldview document pipeline integration — commit 41adf0da4 |
| P1 | 3 | DONE | frame-pass | Phase 6b — Frame Pass with contrarian guard — commit 23b36703d |
| P1 | 2 | DONE | mode-c-voice | Mode C — worldview + voice profile combined — commit 9ab45936c |
| P1 | 4 | DONE | evaluator-3stage | Multi-stage Evaluator (3 stages, up to 6 calls) |
| P2 | 2 | DONE | variant-system | Re-run different forms on same source material — commit d7d3fd49c |
| P2 | 4 | DONE | preview-mode | Apply tone changes to one section as preview — commit cc81df4ae |

### Phase D: Scale and Polish

| Priority | Team | Status | Slug | Description |
|----------|------|--------|------|-------------|
| P2 | 1 | QUEUED | parallelization | Parallel research + section-level passes |
| P2 | 2 | DONE | researcher-subagents | Researcher sub-agents for parallel source lanes — commit 7b8ad3ef2 |
| P2 | 4 | DONE | longform-pipeline | Parts, compression, cross-part passes — commit e98cb8dac |
| P2 | 1 | QUEUED | cost-circuit-breaker | Cost tracking + auto-pause at ceiling |
| P3 | 3 | QUEUED | complexity-profiles | Light/standard/heavy/auto complexity profiles |

### Phase E: Book Mode
| Priority | Team | Status | Slug | Description |
|----------|------|--------|------|-------------|
| P3 | 4 | QUEUED | book-planning | Book Plan + chapter outlines + act structure |
| P3 | 3 | QUEUED | cross-chapter-passes | Arc, thread, transitions, pacing, voice across chapters |
| P3 | 2 | QUEUED | book-cold-read | Hybrid book Cold Read (summary + flagged chapters) |
| P3 | 1 | QUEUED | sliding-window | Chapter summary compression |

### Phase F: Self-Improvement (Ongoing)
| Priority | Team | Status | Slug | Description |
|----------|------|--------|------|-------------|
| P2 | ALL | QUEUED | learning-loop | Quality dashboard + patch testing + adaptive config |
| P2 | 3 | QUEUED | supervisor-hr | HR agent for user feedback → prompt rewriting |
| P2 | 1 | QUEUED | prompt-versioning | Agent prompt versioning + rollback |

---

## OPENCLAW ROADMAP (Team 5)

### Sprint 0 — Mobilization (CURRENT)
| Priority | Team | Status | Slug | Description |
|----------|------|--------|------|-------------|
| P0 | 5 | DONE | fix-bridge-worker-bug | Fix BRIDGE_QUEUE_DIR unbound variable |
| P0 | 5 | DONE | oc-ss-1-skeleton | Create SoftSpot extension skeleton with team registry |
| P0 | 5 | DONE | oc-1-runtime-inventory | Build runtime and version inventory |
| P0 | 5 | DONE | oc-2-integration-inventory | Build integration and channel inventory |

### Sprint 1 — Truth Surface
| Priority | Team | Status | Slug | Description |
|----------|------|--------|------|-------------|
| P1 | 5 | DONE | oc-3-workflow-matrix | Working-vs-broken workflow matrix — WORKFLOW_MATRIX.md committed |
| P1 | 5 | QUEUED | oc-4-status-command | Publish truthful status command |
| P1 | 5 | QUEUED | oc-5-smoke-suite | Baseline smoke suite |
| P1 | 5 | QUEUED | oc-10-pin-runtime | Pin runtime versions |
| P1 | 5 | QUEUED | oc-11-config-schema-gate | Add config schema gate |

### Sprint 2 — Config Stability
| Priority | Team | Status | Slug | Description |
|----------|------|--------|------|-------------|
| P1 | 5 | QUEUED | oc-12-atomic-config | Atomic config writes and rollback |
| P1 | 5 | QUEUED | oc-13-serialize-writers | Serialize config writers |
| P1 | 5 | QUEUED | oc-14-harden-watchdog | Harden watchdog and recovery |
| P1 | 5 | QUEUED | oc-20-channel-contract | Canonical owner-channel contract |
| P1 | 5 | QUEUED | oc-ss-2-task-queue | Task queue lifecycle in extension |

### Sprints 3-9 (see OpenClaw Sprint Plan doc)
| Priority | Team | Status | Slug | Description |
|----------|------|--------|------|-------------|
| P2 | 5 | QUEUED | oc-sprint3-memory | Memory lanes + trace artifacts |
| P2 | 5 | QUEUED | oc-sprint4-ledger | Execution ledger + artifact contracts |
| P2 | 5 | QUEUED | oc-sprint5-claims | Claim verifier + utility reviewer |
| P3 | 5 | QUEUED | oc-sprint6-lanes | Department operating lanes |
| P3 | 5 | QUEUED | oc-sprint7-graph | Company knowledge graph |
| P3 | 5 | QUEUED | oc-sprint8-soak | 24h soak harness |
| P3 | 5 | QUEUED | oc-sprint9-company | Full company mode |

---

## ORCHESTRATOR NOTES
- Never dispatch a Phase C task before all P0/P1 Phase B tasks are DONE
- Never dispatch Sprint 2 OpenClaw tasks before Sprint 1 exit gates pass
- VoiceVault (voicevault-enable) is a P1 unlock that upgrades ALL Phase B quality — prioritize it
- phase_handlers.js merge conflicts: coordinate team 1-4 sequentially, not simultaneously
- After each merge: run syntax check on phase_handlers.js, server.js, app.js

---

## OPENCLAW ROADMAP — Sprint 3 additions (from Syed directives 2026-03-13)

| Priority | Team | Status | Slug | Description |
|----------|------|--------|------|-------------|
| P1 | 5 | QUEUED | oc-memory-smoke | Verify LanceDB plugin indexing (smoke test: store+recall) |
| P1 | 5 | QUEUED | oc-memory-categories | Memory categories: episodic/semantic/procedural/entity |
| P1 | 5 | QUEUED | oc-memory-mem0 | Integrate mem0 session-level agent memory layer |
| P1 | 5 | QUEUED | oc-memory-redis | Redis-backed short-term context cache per agent |
| P1 | 5 | QUEUED | oc-memory-hybrid | Hybrid retrieval: BM25 + semantic combined scoring |
| P1 | 5 | QUEUED | oc-playwright | Playwright GUI testing toolchain for Codex workers |
| P2 | 5 | QUEUED | oc-scribblios-repo-access | Scribblios research agent: private repo + server file connector |
| P2 | 5 | QUEUED | oc-factcheck-infra | Factcheck cron infrastructure (Tier2/4/5 as real cron jobs) |
| P2 | 5 | QUEUED | oc-cowork-ux | Cowork-style UX: persistent chat, kanban, file drops, agent dashboard |
| P2 | 5 | QUEUED | oc-context-pruning | Investigate + implement localclaw context pruning tweaks |

## SCRIBBLIOS ROADMAP — additions (from Syed directives 2026-03-13)

| Priority | Team | Status | Slug | Description |
|----------|------|--------|------|-------------|
| P1 | 1 | QUEUED | scrib-professional-templates | Professional report templates (McKinsey-style) in researcher/architect prompts |
| P2 | ALL | QUEUED | scrib-repo-access | Private repo / local server file access for research agent |
| P2 | 4 | QUEUED | scrib-book-length | Book-length pipeline: global outline → section cards → summary passing (promote from P3) |

## DEV TEAM SELF-UPGRADE ROADMAP (new lane — needs dedicated assignment)

| Priority | Team | Status | Slug | Description |
|----------|------|--------|------|-------------|
| P1 | 7 | DONE | devteam-mem0-workers | Add mem0/Redis memory to Codex worker agents (see TASKSPEC) |
| P1 | 7 | DONE | devteam-playwright-codex | Playwright + visual regression for Codex worker GUI testing |
| P1 | 7 | DONE | devteam-worker-kg | Worker knowledge graph: link tasks, learnings, artifacts across sessions |
| P2 | 7 | DONE | devteam-self-eval | Workers self-evaluate output quality + flag for review — self_eval.sh committed |

## PLATFORM/PRODUCT FEATURES (4 specs — dispatch to idle teams)
# User directive: launch all without approval, queue at end of team lanes

| Priority | Team | Status | Slug | Description |
|----------|------|--------|------|-------------|
| P1 | 1 | QUEUED | fallback-llm | Non-VIP user LLM routing via platform OpenRouter key (TASKSPEC ready: /home/claw/clawd/projects/fallback-llm/TASKSPEC.md) |
| P1 | 2 | QUEUED | api-cost-dashboard | Admin panel: per-user/per-project/per-agent cost tracking with Telegram alerts (TASKSPEC: /home/claw/clawd/projects/api-cost-dashboard/TASKSPEC.md) |
| P1 | 3 | QUEUED | admin-mission-control | Admin control panel: user management, system health, pipeline monitoring (TASKSPEC: /home/claw/clawd/projects/admin-mission-control/TASKSPEC.md) |
| P1 | 4 | QUEUED | chat-agent-upgrade | Wire up LLM chat to actually work; add writing profiles to all screens (TASKSPEC: /home/claw/clawd/projects/chat-agent-upgrade/TASKSPEC.md) |

## ORCHESTRATOR NOTES (updated 2026-03-14)
- Team 7 = DEV TEAM SELF-UPGRADE lane. No worker exists yet — needs bootstrap same as Team 5.
- Team 6 remains as orchestrator only.
- scrib-repo-access is a prerequisite for routing research through Scribblios for private codebases.
