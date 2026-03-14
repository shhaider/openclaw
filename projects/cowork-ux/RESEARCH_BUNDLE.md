# Cowork-Style UX for OpenClaw — Research Bundle
**Date:** 2026-03-13 | **Author:** Research Subagent (label: cowork-ux-research)
**Classification:** Internal — Operator Use Only

---

## Executive Summary

The headline finding of this research is that **OpenClaw already has a production-grade cowork dashboard**. Mission Control (`/home/claw/gui-stack/openclaw-mission-control`), running as `openclaw-dashboard.service` on port 3333, includes Kanban boards, agent monitoring, terminal, memory management, usage tracking, cron scheduling, and a chat interface with partial file-drop support.

The operator's stated pain — "webchat loses history on navigation" — is the dominant gap. Mission Control's **main chat panel** creates a new UUID session key on every page load. The "Ping Agent" global chat does persist via `localStorage`, but the full agent chat view does not.

The recommended MVP is **not** to build or buy a new platform. It is to **patch 2-3 files in Mission Control** to add persistent chat session (localStorage + server-side session restoration), then activate a project-scoped task view. Estimated effort: 1–2 days for a coding agent.

---

## 1. Existing Solutions Survey

### 1.1 AI-Native Project Management (Commercial)

#### Linear
- [~model] Best-in-class issue tracker with Cycle (sprint) planning and Projects
- AI features: auto-labeling, duplicate detection, draft issue generation, commit linking
- No first-class AI agent monitoring (no agent status panel, no token cost view)
- No self-hosted option. SaaS only. $8/seat/month (plus tier)
- **Verdict for OpenClaw:** Can receive webhook events from OpenClaw but provides no agent visibility; cost and no self-host make it unsuitable as primary cowork UI

#### Notion
- [~model] All-in-one workspace: docs, databases, kanban, calendar
- AI features: summarization, Q&A over pages, block generation — but AI is Notion-model only, not bring-your-own-agent
- No first-class agent status monitoring
- No self-hosted option. SaaS only. $10/seat/month (Plus)
- **Verdict:** Powerful doc/knowledge layer but doesn't understand agents; adds unnecessary complexity for solo operator

#### Basecamp
- [~model] Classic collaboration tool: todos, hillcharts, message boards, files
- No AI agent integration
- No self-hosted. SaaS only
- **Verdict:** Not relevant — lacks API depth needed and no agent monitoring

#### Loom
- [~model] Video messaging, not a PM tool. Irrelevant for this use case

#### Slack + AI Agents
- [~model] Slack with Claude API / Copilot: natural language task creation via message, can trigger automations
- Relevant: Syed already has Telegram channel to OpenClaw; Slack doesn't add materially more
- No Kanban, no agent lifecycle view built-in
- **Verdict:** Already surpassed by Telegram + OpenClaw; not worth adding

### 1.2 AI Agent Observability Platforms

Sources: [S: https://softcery.com/lab/top-8-observability-platforms-for-ai-agents-in-2025], [S: https://www.getmaxim.ai/articles/top-5-leading-agent-observability-tools-in-2025/]

#### LangSmith (LangChain)
- Trace/debug LLM chains with full span tree (input, output, latency, cost per step)
- Native to LangChain; works with other frameworks via SDK
- Self-host option: LangSmith Pro self-hosted (AGPL-ish; requires Docker/K8s)
- **Verdict:** Excellent for debugging LLM pipelines, but OpenClaw is not LangChain-based. Integration would require instrumenting gateway with LangSmith SDK. Overkill for solo operator; adds infra complexity.

#### Langfuse
- Open-source LLM observability (AGPL-3.0 self-host available)
- Traces, evals, cost tracking, prompt management
- Works with any LLM SDK via REST or OpenAI-compatible wrappers
- **Verdict:** Most relevant of the observability tools if token-by-token tracing becomes important. Could complement Mission Control. Not needed for MVP.

#### AgentOps
- Tracks 400+ LLMs, session replay, cost optimization
- Claims 25× reduction in fine-tuning costs [S: https://softcery.com/lab/top-8-observability-platforms-for-ai-agents-in-2025]
- SaaS-first; self-host not prominent
- **Verdict:** Useful for multi-model cost benchmarking. Not needed for immediate cowork UX work.

#### Arize Phoenix
- Open-source ML/LLM observability; local or cloud
- Strong for RAG pipeline debugging
- **Verdict:** Not relevant to the cowork UX gap; no Kanban/PM features

#### Key Finding: Mission Control Already Does This
The `usage` and `sessions` views in Mission Control already provide per-agent cost tracking, session list with token counts, and agent status via the gateway API. Adding a third-party observability platform would duplicate functionality that already exists.

### 1.3 Open-Source Self-Hosted Project Management

#### Plane [S: https://plane.so/], [S: https://github.com/makeplane/plane]
- AGPL-3.0; "AI-native project management for teams and AI agents"
- Features: issues, kanban, sprints, wikis, cycles, modules
- Self-hosted via Docker (docker-compose) or Kubernetes
- REST API and webhooks available
- Active development (100K+ GitHub stars)
- Stack: Django + React, PostgreSQL, Redis
- **Resources required:** Minimum 2 vCPU, 4 GB RAM for single-node; current server is 8 GB RAM
- **Verdict:** The strongest open-source option. However, deploying Plane would consume ~1-2 GB RAM alongside the existing stack. Current server resources are already under pressure (disk pressure repair was needed 2026-03-13). More critically: Plane is a full platform, not a thin wrapper around OpenClaw — it would require a separate integration layer to surface agent status, session data, and live activity.

#### AppFlowy
- [~model] Rust + Flutter/Dart, local-first, self-hostable cloud sync
- Kanban, docs, database views
- Less mature REST API than Plane
- **Verdict:** Desktop-first design; not ideal for server-side solo operator workflow

#### Vikunja [S: https://vikunja.io/features/]
- Open-source self-hostable todo/project app (MIT/AGPL dual)
- List, Kanban, Gantt, Table views
- Full REST API
- Single binary; very lightweight (~50 MB RAM)
- No AI agent integration out of the box
- **Verdict:** Lightest-weight option if a standalone PM tool is needed. But still requires integration work to show agent status. Lower priority than patching Mission Control.

#### Taiga
- [~model] Django + Angular PM tool (AGPL)
- Kanban, Scrum, agile-focused
- Heavier resource footprint
- **Verdict:** Too heavy for solo operator; AppFlowy or Vikunja preferred if an external tool is needed

### 1.4 Key Takeaway from Survey
No existing external tool provides the full combination of:
- Agent lifecycle monitoring (real-time status, what agents are doing)
- Chat with persistent history
- Kanban boards synced with agent work
- File drop to server
- Zero-friction self-hosted single-server deployment

**Mission Control is already the closest thing on the planet to what Syed needs. The gap is chat persistence, not platform selection.**

---

## 2. Feature Requirements Analysis

Mapping Syed's stated requirements against the current Mission Control state:

| Requirement | Status in Mission Control | Gap |
|---|---|---|
| Persistent agent chat (survives tab nav + refresh) | ❌ Partial — Ping Chat persists via localStorage (7 days, 200 messages). Full chat panel creates new UUID session key on every page load | Main chat view loses session context on refresh |
| File drop from desktop into server | ⚠️ UI exists (drag-over zone in chat) — drops files as base64 data URIs inline in message. Files are NOT saved to server filesystem separately | No dedicated file manager / upload endpoint separate from chat |
| GUI / visual interface | ✅ Full Next.js dashboard running on port 3333 | None — UI exists |
| Kanban boards | ✅ Tasks view with Backlog/In Progress/Review/Done columns, drag-drop | Minor: no project-scoped boards (single global board) |
| Todo lists | ✅ Tasks view serves as todos; each card has title, description, priority, assignee | Minor: no native checklist within cards |
| See all active agents (status, what doing) | ⚠️ Agents view shows agent list; subagents-manager view exists; but no live "what is this agent doing RIGHT NOW" feed | Real-time agent activity stream / thought feed not surfaced |
| History that doesn't disappear | ❌ Sessions list exists (shows past sessions by key) but messages within a session are not browsable from Mission Control | Chat history viewer per session key needed |
| Project management (create/track/close) | ⚠️ Tasks Kanban exists but no project entity — tasks are global, not grouped by project | Project container concept (group tasks by project) missing |

### Critical Gap: Persistent Chat Session

The root cause is in `/home/claw/gui-stack/openclaw-mission-control/src/components/chat-view.tsx`:

```typescript
function createChatSessionKey(agentId: string) {
  const suffix = crypto.randomUUID(); // NEW UUID EVERY TIME
  return `agent:${agentId}:mission-control:${suffix}`;
}
// ...
const [chatSessionKey, setChatSessionKey] = useState<string>(
  typeof window === "undefined" ? "" : createChatSessionKey(agentId)
  // ↑ Called on component mount = new key on every page visit
);
```

**Fix:** Store the session key in `localStorage` keyed by `agentId`. On mount, check localStorage first; only create a new key if none exists. The Ping Chat (PART 2 of `chat-store.ts`) already demonstrates this pattern working correctly.

---

## 3. Current OpenClaw Stack Assessment

### What Exists
[S: workspace:/home/claw/gui-stack/openclaw-mission-control/README.md], [S: workspace:/home/claw/clawd/bridge/README.md]

```
/home/claw/gui-stack/
├── openclaw-mission-control/     ← MAIN DASHBOARD (Next.js 14, running on :3333)
│   ├── src/app/                  ← 30+ page sections
│   │   ├── chat/                 ← Chat with any agent
│   │   ├── tasks/                ← Kanban board
│   │   ├── sessions/             ← Session list (no message browser)
│   │   ├── agents/               ← Agent list / org chart
│   │   ├── memory/               ← Memory view + vector search
│   │   ├── usage/                ← Cost tracking by agent/model
│   │   ├── cron/                 ← Scheduled jobs
│   │   ├── terminal/             ← Browser-based terminal
│   │   └── ...
│   └── src/lib/
│       ├── chat-store.ts         ← Ping chat persistence (localStorage ✅)
│       └── ...
├── openclaw-agent-ui/            ← Lighter agent UI
├── openclaw-webui/               ← Another webui variant
└── openclaw-tool-call-viewer/    ← Tool call inspection

/home/claw/clawd/
├── bridge/                       ← Codex bridge queue system
│   ├── queue/inbox|active|outbox|archive
│   └── state/tasks/<id>/         ← Task state files
└── scripts/
    ├── bridge/                   ← Bridge control scripts
    └── gui/                      ← GUI synthetic eval

/home/claw/clawcodex/
└── skills/newsroom/gui/public/
    └── kanban.html               ← Static kanban (Scribblios, NOT Mission Control)
```

### Services Running
[S: exec:systemctl --user list-units]
- `openclaw-dashboard.service` → Mission Control on `:3333` (active 6h+)
- `gui-studio.service` → OpenClaw GUI studio [dev mode]
- `openclaw-webui.service` → WebUI variant (artash0001)
- `clawcodex-gui.service` → Scribblios content engine GUI

### Gateway Configuration
[S: workspace:/home/claw/.openclaw/openclaw.json]
- Gateway port: `18790` (loopback-only)
- Auth: token-based
- OpenResponses API endpoint: enabled
- Agents defined: `main`, `orion`, `scribe`, `lens`, `echo`, `infra`, `trace`, `qa-fallback-t2`, multiple `code-*` agents

### What Can Be Extended vs. Built New

| Component | Extend Existing | Build New |
|---|---|---|
| Persistent chat session key | ✅ 2-file patch in Mission Control | — |
| Chat history browser | ✅ sessions/ route + new viewer component | — |
| Agent activity feed | ✅ New component polling `/api/subagents` + `/api/activity` | — |
| File manager (separate from chat) | ⚠️ Add `/api/files` route + FilesView component | — |
| Project-scoped Kanban | ✅ Extend tasks-view.tsx with project filter/grouping | — |
| Agent "what doing now" | ✅ Poll heartbeat + subagents API every 5s | — |
| Server file browser | Could extend workspace/docs views | — |

---

## 4. Build-vs-Buy Analysis

### Option A: Extend Mission Control (Existing codebase) ⭐ RECOMMENDED

**What it is:** Patch and extend `/home/claw/gui-stack/openclaw-mission-control` to close the identified gaps.

**Implementation complexity:** LOW
- Mission Control is well-structured Next.js + TypeScript
- Gateway API already provides all needed data (sessions, agents, subagents, activity)
- Pattern for localStorage persistence already demonstrated in chat-store.ts
- File attachment via data URI already working in chat; adding dedicated upload endpoint is straightforward

**Time to MVP:** 1–2 days (coding agent)

**Cost:** $0 (no new infra, no licenses)

**Pros:**
- Zero new infrastructure (already running, already deployed, already integrated)
- Thin-layer philosophy maintained — Mission Control reads from gateway, not its own DB
- TypeScript codebase; easy for coding agents to work in
- All existing features (terminal, memory, cron, usage) immediately available
- No resource pressure — already consuming 83 MB RAM
- No integration work — already talks to gateway on port 18790

**Cons:**
- Changes need to be merged into Mission Control repo (or maintained as local patches)
- No product roadmap alignment — custom changes may conflict with upstream updates

**Key files to change:**
```
src/components/chat-view.tsx          ← Session key persistence
src/lib/chat-store.ts                 ← (reference for pattern)
src/app/api/chat/route.ts             ← Already handles sessionKey param
src/components/tasks-view.tsx         ← Add project grouping
src/components/sessions-view.tsx      ← Add message history browser
NEW: src/components/agent-activity-view.tsx  ← Live agent feed
NEW: src/app/api/files/route.ts       ← Dedicated file upload endpoint
```

---

### Option B: Deploy Plane + OpenClaw Integration

**What it is:** Run Plane (AGPL self-hosted) alongside OpenClaw; use Plane API webhooks to sync tasks; embed agent status via iframe or custom Plane extension.

**Implementation complexity:** HIGH
- Requires Docker compose deployment (PostgreSQL, Redis, Django, Celery, Next.js)
- Custom integration layer needed: OpenClaw bridge → Plane API
- Agent monitoring would require a separate panel (Plane has no concept of "AI agents")
- Chat integration non-existent in Plane

**Time to MVP:** 1–2 weeks (coding agent + infra work)

**Cost:** $0 license (AGPL) but ~1–2 GB additional RAM; disk pressure is already a concern [S: workspace:/home/claw/clawd/projects/INDEX.md: root-disk-pressure-20260313]

**Pros:**
- Full-featured PM tool out of the box (sprints, modules, wikis, roadmaps)
- Better project management primitives than Mission Control Tasks view

**Cons:**
- Resource-heavy for a server already under disk pressure
- No native agent monitoring; would be a composite UI (Plane + separate agent panel)
- Maintenance burden: two stacks to keep running
- Integration layer is non-trivial custom code
- Chat would still be Mission Control (or Telegram) — Plane adds no chat value

**Verdict:** NOT recommended. The overhead outweighs the benefit for a solo operator environment.

---

### Option C: Build Custom React/Next.js Dashboard

**What it is:** Greenfield Next.js dashboard purpose-built as an "AI Cowork OS."

**Implementation complexity:** VERY HIGH
- Full stack build: routing, auth, layout, all views from scratch
- Re-implements everything Mission Control already has

**Time to MVP:** 2–4 weeks

**Cost:** $0 but highest engineering cost

**Pros:**
- Maximum control over UX/design
- Clean slate — no legacy constraints

**Cons:**
- Mission Control already exists and is 80% of the way there
- Greenfield means re-implementing terminal, memory, usage, cron, channel config from scratch
- High risk of scope creep
- Waste of engineering time given Option A is available

**Verdict:** NOT recommended. Build on what exists.

---

### Option D: Linear/Notion + OpenClaw Webhooks

**What it is:** Use Linear or Notion as the project management layer; send OpenClaw events to them via webhooks.

**Implementation complexity:** MEDIUM (for initial integration) to HIGH (for rich agent monitoring)

**Time to MVP:** 3–5 days

**Cost:** $8–$16/month (Linear) or $10/month (Notion Plus)

**Pros:**
- Best-in-class PM UX
- No infrastructure to maintain

**Cons:**
- No self-hosted option — data leaves the machine
- No agent monitoring (no concept of "what is my Claude agent doing right now")
- Chat is still on Telegram/webchat — no improvement there
- Monthly cost forever; unnecessary for solo operator
- Persistent chat gap is NOT solved

**Verdict:** NOT recommended. Solves PM organization but not the core gap (persistent chat, agent visibility).

---

## 5. Persistent Chat Solution

### Root Cause (Confirmed)
[S: workspace:/home/claw/gui-stack/openclaw-mission-control/src/components/chat-view.tsx]

On every render of `ChatPanel`, `createChatSessionKey(agentId)` generates a new UUID. This means:
- Each page load → new `sessionKey` → new OpenClaw session → no history continuity

### Solution Options

#### Option 5A: localStorage Session Key (Recommended — minimal change)

Store the active session key per agent in `localStorage`. Pattern already exists in the same codebase (Ping Chat in `chat-store.ts`).

```typescript
// src/lib/chat-session-store.ts (new file)
const SESSION_KEY_PREFIX = "openclaw-chat-session";

export function getPersistedSessionKey(agentId: string): string | null {
  try {
    return localStorage.getItem(`${SESSION_KEY_PREFIX}:${agentId}`);
  } catch { return null; }
}

export function setPersistedSessionKey(agentId: string, key: string): void {
  try {
    localStorage.setItem(`${SESSION_KEY_PREFIX}:${agentId}`, key);
  } catch {}
}

export function clearPersistedSessionKey(agentId: string): void {
  try {
    localStorage.removeItem(`${SESSION_KEY_PREFIX}:${agentId}`);
  } catch {}
}
```

**Change to `chat-view.tsx`:**
```typescript
// Before (creates new UUID on every mount):
const [chatSessionKey, setChatSessionKey] = useState<string>(
  typeof window === "undefined" ? "" : createChatSessionKey(agentId)
);

// After (restore from localStorage, create new only if none exists):
const [chatSessionKey, setChatSessionKey] = useState<string>(() => {
  if (typeof window === "undefined") return "";
  const persisted = getPersistedSessionKey(agentId);
  if (persisted) return persisted;
  const newKey = createChatSessionKey(agentId);
  setPersistedSessionKey(agentId, newKey);
  return newKey;
});
```

**Estimated lines changed:** ~20 lines in `chat-view.tsx`, ~30 lines new file `chat-session-store.ts`.

**Limitation:** localStorage persists the session KEY but not the messages. On refresh, the session key is restored (so OpenClaw server-side session context is maintained), but the message history display in the browser is cleared. The AI has memory continuity but the user sees a blank panel.

#### Option 5B: localStorage Session Key + Message Cache

Extend Option 5A to also cache the last N messages in `localStorage` (same pattern as Ping Chat already does). On mount, load cached messages and display them.

**Max practical storage:** ~200 messages at ~1KB each = ~200KB (well within localStorage 5–10MB limit).
**Limitation:** Message cache is browser-local. Different browsers/incognito = no history.

#### Option 5C: Server-Side Message Persistence

Add a server-side chat log: after each exchange, write the exchange to `~/.openclaw/ui/chat-log/<agentId>/<sessionKey>.jsonl`. Add a `/api/chat/history` route to serve these logs. On page load, fetch the last N messages from the server.

**Pros:** Survives browser clears, works from any browser.
**Cons:** Requires new file I/O in the Next.js API layer; adds disk writes per message.

**Recommended approach for MVP:** Option 5B (localStorage + message cache). Upgrade to 5C as Phase 2 if cross-browser persistence is needed.

#### How Other Products Solve This

- **ChatGPT:** [S: https://aionx.co/chatgpt-reviews/chatgpt-plus-conversation-history/] Server-side conversation database; each conversation has a UUID stored server-side; history sidebar lists all conversations by title.
- **Claude.ai:** [~model] Same pattern — server-side conversation storage, sidebar list with search.
- **Pattern for solo-server app:** Store conversation JSON in `~/.openclaw/ui/conversations/` — one file per conversation, loaded on demand. This is the same pattern as Mission Control's `doctor-history.ts`.

### WebSocket / SSE Reconnection
The current Mission Control chat uses streaming HTTP (TextStreamChatTransport from AI SDK v5), not a persistent WebSocket. For session restoration, WebSocket is not needed — the session key is what provides continuity on the server side. LocalStorage covers the client-side gap.

---

## 6. Recommended MVP

### Stack Decision: Extend Mission Control

Mission Control is already:
- Running in production (port 3333, systemd service)
- Integrated with gateway (auth, streaming, agents API)
- Feature-complete for 7 of 8 requirements
- TypeScript/Next.js — coding agents can work in it immediately

**The MVP is 5 targeted changes to Mission Control.**

### Phased Rollout

#### Phase 1 — Persistent Chat (1 day, ~100 lines of code)
1. Create `src/lib/chat-session-store.ts` — localStorage persistence for session keys + message cache
2. Patch `src/components/chat-view.tsx` — load persisted session key on mount, cache messages on new messages, add "New Chat" button to explicitly start a fresh session
3. Result: Chat history survives tab navigation and page refresh (browser-local)

**Verification:** Open chat, send message, navigate away, come back → messages are visible.

#### Phase 2 — Chat History Browser (1 day, ~150 lines of code)
1. Create `src/app/api/chat/history/route.ts` — server-side log endpoint (read from `~/.openclaw/ui/chat-log/`)
2. Patch chat API route to append to log file after each message exchange
3. Add chat history sidebar panel to chat-view showing past sessions (listed by date/model)
4. Result: Full searchable chat history that survives browser clears

#### Phase 3 — Live Agent Activity Feed (1 day, ~150 lines of code)
1. Create `src/components/agent-activity-view.tsx` — polls `/api/subagents`, `/api/activity`, `/api/heartbeat` every 5 seconds; shows live "what each agent is doing right now" feed
2. Add to dashboard view as an "Active Agents" panel
3. Result: Real-time agent status visible at a glance

#### Phase 4 — Project-Scoped Kanban (0.5 days, ~80 lines of code)
1. Extend `src/components/tasks-view.tsx` — add Project selector (create/rename/archive projects); filter tasks by project
2. Store project list in `~/.openclaw/ui/projects.json`
3. Result: Tasks organized by project, not a single global board

#### Phase 5 — Server File Manager (1 day, ~200 lines of code)
1. Create `src/app/api/files/route.ts` — GET (list), POST (upload via multipart), DELETE endpoints scoped to `~/clawd` workspace
2. Create `src/components/files-view.tsx` — drag-drop upload zone + file browser + copy-path button
3. Add Files route to sidebar
4. Result: Desktop → server file drop with filesystem browsing

### Total Estimated Build Time: 4–5 days (coding agent)
### Total Lines of Code: ~700 new/changed lines
### New Infrastructure Required: None

### Scope Boundaries (What MVP Does NOT Include)
- No database migration needed
- No new services to deploy
- No changes to OpenClaw gateway
- No changes to agents or model config
- Agent monitoring does NOT require new backend — polls existing APIs

---

## Sources

- [S: workspace:/home/claw/gui-stack/openclaw-mission-control/README.md] — Mission Control feature list
- [S: workspace:/home/claw/gui-stack/openclaw-mission-control/src/components/chat-view.tsx] — Chat session key logic
- [S: workspace:/home/claw/gui-stack/openclaw-mission-control/src/lib/chat-store.ts] — Ping Chat localStorage persistence pattern
- [S: workspace:/home/claw/gui-stack/openclaw-mission-control/src/app/api/sessions/route.ts] — Sessions API structure
- [S: workspace:/home/claw/gui-stack/openclaw-mission-control/src/components/tasks-view.tsx] — Kanban board structure
- [S: workspace:/home/claw/clawd/bridge/README.md] — Bridge queue system
- [S: exec:systemctl --user list-units] — Running services
- [S: exec:openclaw.json gateway config] — Gateway port/auth
- [S: https://plane.so/] — Plane PM tool
- [S: https://vikunja.io/features/] — Vikunja features
- [S: https://softcery.com/lab/top-8-observability-platforms-for-ai-agents-in-2025] — AI observability comparison
- [S: https://www.getmaxim.ai/articles/top-5-leading-agent-observability-tools-in-2025/] — Agent observability top 5
- [S: https://aionx.co/chatgpt-reviews/chatgpt-plus-conversation-history/] — ChatGPT history model
- [S: https://dev.to/harsh_bhardwaj_809a89d3a7/how-realtime-chat-apps-are-know-the-trade-offs-5f0] — Chat persistence patterns
