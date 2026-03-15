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
| P0 | 1 | ACTIVE | sync-softspot1-devorch | Sync softspot-1-bugs with dev-orchestrator: merge dev-orchestrator into softspot-1-bugs; resolve conflicts (config.js + worldview files + credibility.db); run tests; commit. (dispatched 2026-03-14T08:44Z task softspot1_20260314T084431Z_2091512) |
| P1 | 2 | ACTIVE | routerjs-conflict-merge | Resolve router.js conflict blocking cost-circuit-breaker merge; sync with dev-orchestrator; run tests; commit. (dispatched 2026-03-14T08:44Z task softspot2_20260314T084431Z_2091529) |
| P1 | 3 | ACTIVE | gitignore-worldview-unignore | Reduce merge friction: update .gitignore to unignore tracked worldview profile files under skills/newsroom/content_v2/profiles so they can be staged without git add -f; commit. (dispatched 2026-03-14T08:44Z task softspot3_20260314T084431Z_2091546) |
| P1 | 4 | ACTIVE | configjs-pipeline-unify | Refactor config.js pipeline defaults to a single coherent block (mode_b/mode_c + parallel_* defaults); run tests; commit. (dispatched 2026-03-14T08:44Z task softspot4_20260314T084431Z_2091511) |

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
| P2 | 1 | DONE | parallelization | Parallel research + section-level passes — commit cca927253 |
| P2 | 2 | DONE | researcher-subagents | Researcher sub-agents for parallel source lanes — commit 7b8ad3ef2 |
| P2 | 4 | DONE | longform-pipeline | Parts, compression, cross-part passes — commit e98cb8dac |
| P2 | 1 | DONE | cost-circuit-breaker | Cost tracking + auto-pause at ceiling — commit 9773de23d (21 tests; merge BLOCKED: router.js conflict) |
| P2 | 4 | DONE | scrib-book-length | Book-length pipeline (outline+section cards+summary) — commit 14ebce55a (softspot-4-book-length→dev-orch 20a30a2ba) |
| P3 | 3 | DONE | complexity-profiles | Light/standard/heavy/auto complexity profiles |

### Phase E: Book Mode
| Priority | Team | Status | Slug | Description |
|----------|------|--------|------|-------------|
| P3 | 4 | DONE | book-planning | Book Plan + chapter outlines + act structure — commit 83bda651a |
| P3 | 3 | DONE | cross-chapter-passes | Arc, thread, transitions, pacing, voice across chapters — commit fe6bd98e8 |
| P3 | 2 | DONE | book-cold-read | Hybrid book Cold Read — commit 28c504097 |
| P3 | 1 | DONE | sliding-window | Chapter summary compression — commit 06042dcf4 (22 tests; merged a89983c2d) |

### Phase F: Self-Improvement (Ongoing)
| Priority | Team | Status | Slug | Description |
|----------|------|--------|------|-------------|
| P2 | ALL | DONE | learning-loop | Quality dashboard + patch testing + adaptive config — commit 48aa3924c (15 tests; merged 20a30a2ba) |
| P2 | 3 | DONE | supervisor-hr | HR agent for user feedback → prompt rewriting |
| P2 | 1 | DONE | prompt-versioning | Agent prompt versioning + rollback — commit a38d6ccce (19 tests; merged a89983c2d) |

---

## OPENCLAW ROADMAP (Team 5)

### Sprint 0 — Mobilization (CURRENT)
| Priority | Team | Status | Slug | Description |
|----------|------|--------|------|-------------|
| P0 | 5 | ACTIVE | softspot-upgrade | Upgrade SoftSpot orchestration to remove merge-friction, stabilize dispatch, and reduce operator-visible WARN noise (dispatched 2026-03-14T07:59Z task softspot5_20260314T075915Z_1991374) |
| P0 | 5 | DONE | fix-bridge-worker-bug | Fix BRIDGE_QUEUE_DIR unbound variable |
| P0 | 5 | DONE | oc-ss-1-skeleton | Create SoftSpot extension skeleton with team registry |
| P0 | 5 | DONE | oc-1-runtime-inventory | Build runtime and version inventory |
| P0 | 5 | DONE | oc-2-integration-inventory | Build integration and channel inventory |

### Sprint 1 — Truth Surface
| Priority | Team | Status | Slug | Description |
|----------|------|--------|------|-------------|
| P1 | 5 | DONE | oc-3-workflow-matrix | Working-vs-broken workflow matrix — WORKFLOW_MATRIX.md committed |
| P1 | 5 | DONE | oc-4-status-command | Publish truthful status command — commit c363740c |
| P1 | 5 | DONE | oc-5-smoke-suite | Baseline smoke suite — commit c926820d (7/7 pass; scripts/smoke/run_smoke_suite.sh) |
| P1 | 5 | DONE | oc-10-pin-runtime | Pin runtime versions — commit 387aaae (drift checker verified; all 7 components MATCH) |
| P1 | 5 | DONE | oc-11-config-schema-gate | Add config schema gate — commit 22edb4e (7/7 tests; schema+validate script+docs) |

### Sprint 2 — Config Stability
| Priority | Team | Status | Slug | Description |
|----------|------|--------|------|-------------|
| P1 | 5 | DONE | oc-12-atomic-config | Atomic config writes and rollback — commit b647743 |
| P1 | 5 | DONE | oc-13-serialize-writers | Serialize config writers — commit 595062c |
| P1 | 5 | DONE | oc-14-harden-watchdog | Harden watchdog and recovery — commit fdbb65f (circuit breaker+DLQ+retry+backoff; 10 tests) |
| P1 | 5 | DONE | oc-20-channel-contract | Canonical owner-channel contract — commit 42386b7 |
| P1 | 5 | DONE | oc-ss-2-task-queue | Task queue lifecycle in extension — commit 2b2db61 (15 tests; QUEUED→ACTIVE→DONE/FAILED/EXPIRED; retry+TTL) |

### Sprints 3-9 (see OpenClaw Sprint Plan doc)
| Priority | Team | Status | Slug | Description |
|----------|------|--------|------|-------------|
| P2 | 5 | DONE | oc-sprint3-memory | Memory lanes + trace artifacts — commit 7257f34d4 (54 tests; T1 05:41Z) |
| P2 | 5 | DONE | oc-sprint4-ledger | Execution ledger + artifact contracts — commit a9af6da5d (53 tests; T4 05:41Z) |
| P2 | 5 | DONE | oc-sprint5-claims | Claim verifier + utility reviewer — commit 69b37eb21 (78 tests; T5 05:41Z) |
| P2 | 5 | DONE | oc-factcheck-infra | Factcheck cron infrastructure — commit 3517e49f1 (44 tests; T2 05:41Z) |
| P2 | 5 | DONE | oc-cowork-ux | Cowork UX server + kanban + agent monitor — commit 614de868f (53 tests; T3 05:41Z) |
| P3 | 5 | ACTIVE | oc-sprint6-lanes | Department operating lanes — T1 dispatched 05:56Z |
| P3 | 5 | ACTIVE | oc-sprint7-graph | Company knowledge graph — T2 dispatched 05:56Z |
| P3 | 5 | ACTIVE | oc-sprint8-soak | 24h soak harness — T3 dispatched 05:56Z |
| P3 | 5 | ACTIVE | oc-sprint9-company | Full company mode — T4 dispatched 05:56Z |
| P2 | 2 | ACTIVE | cost-circuit-breaker-merge | Resolve router.js conflict + merge cost-circuit-breaker to dev-orch — T5 dispatched 05:56Z |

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
| P1 | 5 | DONE | oc-memory-smoke | Verify LanceDB plugin indexing — PASS: store+recall verified (5eed02a; @lancedb/lancedb v0.26.2, distance=0.36, score=0.73) |
| P1 | 5 | DONE | oc-memory-categories | Memory categories: episodic/semantic/procedural/entity — commit 7491de3 (34/34 tests; heuristic classifier) |
| P1 | 5 | DONE | oc-memory-mem0 | Integrate mem0 session-level agent memory layer — commit 57e3891c5 (37 tests; mem0_session.js+LanceDB hook) |
| P1 | 5 | DONE | oc-memory-redis | Redis-backed short-term context cache per agent — commit 22807dd |
| P1 | 5 | DONE | oc-memory-hybrid | Hybrid retrieval: BM25 + semantic combined scoring — commit b9e09bc |
| P1 | 5 | DONE | oc-playwright | Playwright GUI testing toolchain — commit 08424ad (config+smoke spec+run script+docs; v1.58.2) |
| P2 | 5 | DONE | oc-scribblios-repo-access | Scribblios research agent: private repo + server file connector — commit f0c2b5f (24 tests; ScribbliosConnector+schema) |
| P2 | 5 | ACTIVE | oc-factcheck-infra | Factcheck cron infrastructure — T2 dispatched 05:41Z (3b0c268d) |
| P2 | 5 | ACTIVE | oc-cowork-ux | Cowork-style UX — T3 dispatched 05:41Z (e075ebbf) |
| P2 | 5 | ACTIVE | oc-context-pruning | Investigate + implement localclaw context pruning tweaks — dispatched 06:43Z (softspot5_20260314T064309Z_1840203) |

## SCRIBBLIOS ROADMAP — additions (from Syed directives 2026-03-13)

| Priority | Team | Status | Slug | Description |
|----------|------|--------|------|-------------|
| P1 | 1 | DONE | scrib-professional-templates | Professional report templates (McKinsey-style) in researcher/architect prompts — commit 088c39d61 (T3 cross-assist) |
| P2 | ALL | DONE | scrib-repo-access | Private repo / local server file access for research agent — commit 28e9f0b3d (23 tests; repo_connector + local_file_connector + librarian integration) |
| P2 | 4 | ACTIVE | scrib-book-length | Book-length pipeline: global outline → section cards → summary passing — subagent 2754455c |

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
| P1 | 1 | ACTIVE | fallback-llm | Non-VIP user LLM routing via platform OpenRouter key — subagent 626ab61e |
| P1 | 2 | ACTIVE | api-cost-dashboard | Admin panel: per-user/per-project/per-agent cost tracking — subagent 21e2adf9 |
| P1 | 3 | DONE | admin-mission-control | Admin control panel: user management, system health, pipeline monitoring (TASKSPEC: /home/claw/clawd/projects/admin-mission-control/TASKSPEC.md) |
| P1 | 4 | ACTIVE | chat-agent-upgrade | Wire up LLM chat + writing profiles — subagent 147b5914 |

## TEAM 7 — DEV SELF-UPGRADE (QUEUED WORK)
# Team 7 is idle; dispatch these P1 tasks from ROADMAP

| Priority | Team | Status | Slug | Description |
|----------|------|--------|------|-------------|
| P1 | 7 | ACTIVE | devteam-orch-worker | Bootstrap Team 7 worker with Codex exec + orchestration hooks (same pattern as Team 5) — dispatched 2026-03-14T17:44Z task softspot7_20260314T174431Z_290001 |
| P1 | 7 | ACTIVE | devteam-scheduler | Implement bounded dev cycle scheduler with MAX_FILES_CHANGED_DEV/MAX_LINES_CHANGED_DEV gates (dispatched 2026-03-14T19:15Z) |
| P1 | 7 | ACTIVE | devteam-self-eval-integration | Integrate existing self_eval.sh into worker flow — dispatch after worker bootstrap (dispatched 2026-03-14T19:15Z) |

## ORCHESTRATOR NOTES (updated 2026-03-14)
- Team 7 = DEV TEAM SELF-UPGRADE lane. Worker bootstrap complete, first task dispatched.
- Team 6 remains as orchestrator only.
- scrib-repo-access is a prerequisite for routing research through Scribblios for private codebases.
