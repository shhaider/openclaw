# PLAN — Cowork Dashboard Build Plan
**Project:** cowork-ux
**Date:** 2026-03-13
**Owner:** Operator (Syed)
**Executing:** Team 5 (Coding Agent)

---

## TL;DR

Mission Control is already the cowork dashboard. We're patching 5 gaps, not building a new product. Total: 4–5 days of coding agent time across 5 sequential phases.

---

## Phases at a Glance

| Phase | Goal | Effort | Value |
|---|---|---|---|
| **P1** | Persistent chat session | 1 day | 🔥 Critical — eliminates #1 pain point immediately |
| **P2** | Server-side chat history log + browser | 1 day | 🔥 High — conversations survive browser clear |
| **P3** | Live agent activity feed | 1 day | ⚡ High — see what all agents are doing at a glance |
| **P4** | Project-scoped Kanban | 0.5 day | ⚡ Medium — organize tasks by project |
| **P5** | Server file manager | 1 day | ⚡ Medium — drop files from desktop to server |

---

## Phase 1: Persistent Chat (Day 1)

**Problem:** Chat session key resets on every page visit. Navigating away loses history.

**Solution:** Store session key in `localStorage` per agent. Restore on mount. Cache last 150 messages.

**Files:**
```
NEW  src/lib/chat-session-store.ts   (~60 lines)
MOD  src/components/chat-view.tsx    (~40 lines changed)
```

**Steps:**
1. Create `chat-session-store.ts` with `getPersistedSessionKey`, `setPersistedSessionKey`, `clearPersistedSessionKey`, `getCachedMessages`, `appendCachedMessage`, `clearCachedMessages`
2. Patch `chat-view.tsx` `useState` initialization to call `getPersistedSessionKey(agentId)` first
3. Patch `handleNewChat` to call `clearPersistedSessionKey` + `clearCachedMessages`
4. Add `appendCachedMessage` calls in `onFinish` callback and send handler
5. Add mount effect to restore cached messages when `messages.length === 0`
6. Build + restart service + manual verify

**Gate check:** Navigate chat → tasks → back to chat. Messages visible. F5 refresh. Messages visible.

---

## Phase 2: Server-Side Chat History (Day 2)

**Problem:** localStorage doesn't survive browser data clear; no searchable history.

**Solution:** Server-side `.jsonl` log per session in `~/.openclaw/ui/chat-log/`. History browser panel in chat view.

**Files:**
```
NEW  src/app/api/chat/history/route.ts        (~80 lines)
NEW  src/app/api/chat/history/sessions/route.ts (~40 lines — list session files)
MOD  src/app/api/chat/route.ts                (~15 lines — fire-and-forget log writes)
MOD  src/components/chat-view.tsx             (~100 lines — history sidebar panel)
```

**Steps:**
1. Create history API route (POST to append, GET by session key, GET sessions list)
2. In chat route, after gateway response, append user message + assistant response to log file (non-blocking)
3. Add collapsible "History" sidebar to chat view listing past session dates
4. Clicking a past session loads messages into read-only overlay panel
5. Build + restart + verify

**Gate check:** Clear browser localStorage, reload. Send message — should log to disk. Open History panel — should show current session. Clear localStorage, reload — session key from last time (restored from server? Note: P2 adds server-side write but P1's localStorage restore still needed for key lookup. Combined: if localStorage is cleared, show empty chat but history is accessible in History panel.)

---

## Phase 3: Live Agent Activity Feed (Day 3)

**Problem:** No visibility into what active agents are doing at a glance.

**Solution:** Polling component on dashboard showing each agent's current status, active session, and last action.

**Files:**
```
NEW  src/components/agent-activity-view.tsx   (~180 lines)
MOD  src/components/dashboard-view.tsx        (~20 lines — add panel)
```

**Steps:**
1. Create `agent-activity-view.tsx` with `useAgentActivity` polling hook (5s interval)
2. Fetch `/api/agents` + `/api/subagents` in parallel; merge into unified status list
3. Render as card list: agent name, emoji, status dot (active/idle/error), elapsed time, session key truncated, last event
4. Add to dashboard view in a 2-column layout with existing health stats
5. Build + restart + verify

**Gate check:** With an active subagent running, dashboard should show it as "active" with elapsed time. After agent finishes, shows "idle". Gateway offline → graceful empty state with offline message.

---

## Phase 4: Project-Scoped Kanban (Day 4 — half day)

**Problem:** All tasks are in one global board; no way to scope work by project.

**Solution:** Add project concept to tasks view. Tasks belong to a project; board filters by project.

**Files:**
```
NEW  src/app/api/projects/route.ts          (~100 lines)
MOD  src/components/tasks-view.tsx          (~120 lines — project selector, filter, badges)
```

**Steps:**
1. Create projects API (CRUD, stored in `~/.openclaw/ui/projects.json`)
2. Add project selector to tasks view header (dropdown: "All Projects" + per-project)
3. Add `projectId` field to Task type; add "Project" field to task create/edit dialog
4. Filter task rendering by selected project
5. Add color-coded project badge to each Kanban card
6. Build + restart + verify

**Gate check:** Create 2 projects. Assign some tasks to each. Switch project selector — board filters correctly. "All Projects" shows everything.

---

## Phase 5: Server File Manager (Day 4/5)

**Problem:** No way to drag files from desktop to server outside of inline chat attachments.

**Solution:** Dedicated file manager view with drag-drop upload, directory browsing, copy-path.

**Files:**
```
NEW  src/app/api/files/route.ts             (~150 lines)
NEW  src/components/files-view.tsx          (~250 lines)
MOD  src/components/sidebar.tsx             (~10 lines — add Files nav item)
NEW  src/app/files/page.tsx                 (~5 lines — route wrapper)
```

**Steps:**
1. Create files API (list, upload, delete, download) with workspace path containment safety
2. Create files view with left-panel directory tree + main area file list
3. Add drag-drop upload zone (HTML5 drag events → multipart POST)
4. Add copy-path button, preview for text/markdown files
5. Add "Files" item to sidebar navigation
6. Build + restart + verify

**Gate check:** Open Files. Navigate to `/home/claw/clawd/projects/`. Drag a `.md` file from desktop → it appears in directory. Copy path → correct path in clipboard. Cannot navigate outside `/home/claw/clawd`.

---

## Deployment

All phases deploy identically:
```bash
cd /home/claw/gui-stack/openclaw-mission-control
npm run build
systemctl --user restart openclaw-dashboard.service
sleep 8
curl -s http://127.0.0.1:3333/ | head -5
```

No database migrations. No environment variable changes. No new dependencies (all patterns use existing Next.js + fs APIs).

---

## Rollback Plan

Mission Control is served by Next.js. Previous build artifacts are not auto-deleted.

For any phase:
```bash
# Option A: git revert if in a feature branch
cd /home/claw/gui-stack/openclaw-mission-control
git revert HEAD --no-edit
npm run build
systemctl --user restart openclaw-dashboard.service

# Option B: restore previous build from backup
# (create backup before each phase)
cp -r .next .next.backup-phase-N
```

All server-side data written by phases 2–5 is in `~/.openclaw/ui/` — these files can be deleted without affecting the app (it handles missing files gracefully).

---

## Success Metrics

| Metric | Target |
|---|---|
| Chat session persists across navigation | ✅ confirmed by manual test |
| Chat messages visible after F5 refresh | ✅ confirmed |
| Chat history accessible after browser clear | ✅ confirmed (Phase 2) |
| Active agents visible on dashboard | ✅ within 10s of state change |
| File upload completes end-to-end | ✅ file appears in directory |
| Project filtering works on Kanban | ✅ correct subset shown |
| Zero TypeScript errors on build | `npm run build` exit 0 |
| Dashboard loads in < 3 seconds | Lighthouse / browser timing |

---

## Open Questions (Resolved)

> **Q: Build new dashboard or extend Mission Control?**
> **A:** Extend. Mission Control is already running production on :3333 with full OpenClaw integration. Building new would take 3–4× longer.

> **Q: PostgreSQL/Redis needed for chat history?**
> **A:** No. File-based JSONL per session is sufficient for a solo operator. Matches Mission Control's existing pattern (doctor-history.ts uses same approach).

> **Q: Should we integrate Plane or Vikunja for PM?**
> **A:** No. Resource overhead and integration cost not justified when Mission Control's Kanban covers the use case. Revisit if team scales beyond 1 operator.
