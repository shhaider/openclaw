# Full Directive Audit — 2026-03-13
# Mined from session history

## First message of the day (15:32 UTC):
> "can we build a dependent or independent fact check layer for everything you say..."

---

## DIRECTIVES — IN ORDER

### Block 1: Factcheck + Verification (15:32-15:42 UTC)
1. Build a fact-check layer: options from simple (prompt hardening) to complex (full pipeline)
2. Implement epistemic citation tagging in responses [S:] vs [~model]
3. Implement Tier 0 (inline tagging) + Tier 1 (self-audit) immediately
4. Implement Tier 2 async watchdog — PROVES claims true, not just flags them
5. Implement Tier 4 (research-first, non-blocking) — immediate answer + background check, post ONLY if different
6. Implement Tier 5 (3-pass pipeline: Researcher→Writer→Critic), non-blocking, post only if different

### Block 2: Team evaluation + autonomous ops (15:42 UTC)
7. Evaluate all teams (1-6): what they're doing, what's been merged, what's on roadmap
8. Evaluate Team 5 roadmap specifically, give informed opinion
9. Design plan for me to take over all ops autonomously
10. Keep everything running until both roadmaps (Scribblios + OpenClaw) are done

### Block 3: Long messages + many items (17:15 UTC)
11. Team 1: unblock from wiki KG wait, dispatch new tasks
12. Design wiki KG background automation with monitor cron
13. Build comprehensive GUI testing suite (Playwright E2E) for Codex
14. Design 12-phase testing suite — EXHAUSTIVE ~12,000 words, step-by-step, spec-level
15. Design automated merge gate (test→dev→test→prod)
16. Parse every long message into todos BEFORE replying (msg-MSGID-todos.md)
17. Implement Tier 4/5 correctly: immediate answer + background diff, post only if different
18. Reconcile Scribblios phases with what's actually done vs planned
19. Add OpenClaw memory upgrade to early priority (Sprint 2 or earlier)
20. Reassign Team 6 away from orchestrator role
21. Check Kanban board, add new teams, verify it works
22. Add blocker escalation system

### Block 4: More system improvements (17:15 UTC continued)
23. Fix "I'll do it later without a cron" failure mode — commitment protocol with wakes
24. Create promise/commitment watchdog
25. Non-VIP fallback LLM pathway — research economical models via OpenRouter
26. 3-day model review cron
27. Categorize all API calls (paid vs free vs FREE_NO_COMMERCIAL)
28. Build API cost dashboard (OpenRouter spend visibility)
29. Embed Kanban + Mission Control in Scribblios super admin (FULL iframe, not tiny summary)
30. Test Scribbli agent exhaustively — I doubt it works
31. Find all foreign language research APIs (Russian, Japanese, German, Chinese) and integrate
32. Auto-translate foreign research to English
33. Research localization policy: prefer user's language/country first, use foreign if additive
34. Do exhaustive audit: every feature that exists but isn't wired up
35. Prioritize: Scribbli agent, Mission Control/Kanban, Fallback LLM (research first then implement)

### Block 5: Markdown orphan prevention (17:15 UTC continued)
36. All new markdown files must be reachable from read-every-turn reference tree
37. Create watchdog that detects unreferenced markdown and auto-links
38. LLM call triggered whenever a file is created to verify it's linked

### Block 6: New teams requested (17:15 UTC)
39. Spin up new team for video avatar pipeline (faceless + avatar videos)
40. Spin up new team for email management system
41. Video avatar: public-facing; email: read-only, no delete/send without approval
42. Start video/email research NOW without waiting for clarifications

### Block 7: SaaS/LMS/CMS + course creation (18:28-18:43 UTC)
43. Evaluate: OSS LMS vs build our own; OSS CMS vs build our own (SaaS-ready vs reliable)
44. Course creation feature: suggest courses from existing content, rank by audience interest
45. Course outputs: written, audio, video, slides, handouts, visuals
46. VIP clarification: VIPs are family, can use all my APIs; easier with own account

### Block 8: OpenClaw memory + profiles + content types (18:43-19:10 UTC)
47. OpenClaw memory: add LanceDB Pro (or equivalent), semantic search, vector DB — early priority
48. Enable LanceDB memory plugin NOW if it's available
49. Research: LanceDB vs LanceDB Pro vs LanceDB Cloud/Enterprise
50. Did localclaw context pruning tweaks get implemented?
51. New team: Google Workspace integration (Drive/Docs/Sheets/Gmail/Meet transcripts)
52. New team: Marketing system (Scribblios as marketing team)
53. Content types: primary dropdown (tweets, articles, books, professional) + subtype dropdown
54. Forms outlines: actual visible/editable outlines for character ladder, narrative reveal, etc.
55. Profiles: users can save setting combos; profiles have own voice subtype branches
56. Review pressflow.ai for inspiration on onboarding workflow

### Block 9: Research routing + book mode (19:36-20:05 UTC)
57. ALL research → Scribblios first (project planning, architecture, vendor comparisons)
58. Compare Scribblios output vs standard LLM deep-research; report differences
59. Keep eye on Scribblios stability for project research; escalate crashes
60. Run today's research (video avatar, email, KG, ablated stack) through Scribblios NOW
61. Set word count to industry standard for comprehensive analysis (McKinsey-style)
62. Book-length Scribblios: global outline + section cards + summary passing between sections
63. Professional report templates in researcher/architect prompts
64. User registration onboarding: enter website → research LLM quick pass → competitor scan → wow + topics
65. ALL L2+ coding → SoftSpot Codex dev team (spin up if urgent)
66. LLM watchdog meta-rule: anything user complains about → add to watchdog checks
67. Watchdogs don't message user directly — write to watchdog-relay.md, orchestration relays

### Block 10: Qwen3.5 + Avatar + Gmail (20:05-21:10 UTC)
68. Research Qwen3 abliterated/free on OpenRouter (confirmed: none available)
69. Research Qwen3.5 vs Qwen3 — new recommended stack (done: Qwen3.5 materially better)
70. Video avatar research: synthetic vs deepfake pricing (done — 3 options delivered)
71. A100 monthly cost for Qwen3.5-b inference
72. Start Gmail / Google Workspace project NOW — no waiting
73. Catalogue Google Workspace: emails, docs, Drive, Meet transcripts, websites, funnels
74. Ingest into searchable DB; build company KG
75. Run all project research through Scribblios
76. Single point of contact: no system messages or subagent messages to user
77. Watchdogs tell ME, I tell user
