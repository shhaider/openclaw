# TASKSPEC — Cowork Dashboard Upgrade
**Project:** cowork-ux
**Target Team:** Team 5 (Coding Agent)
**Date:** 2026-03-13
**Priority:** High
**Estimated Effort:** 4–5 coding-agent days

---

## Objective

Close the identified gaps in OpenClaw Mission Control to deliver a complete "AI cowork" experience: persistent chat, chat history, live agent activity feed, project-scoped Kanban, and server-side file management.

**Mission Control is already running at `localhost:3333`. No new services, databases, or infrastructure are required.**

---

## Deliverables

| # | Deliverable | Phase |
|---|---|---|
| D1 | Persistent chat session key + message cache (localStorage) | 1 |
| D2 | Server-side chat history log + history browser panel | 2 |
| D3 | Live agent activity feed component on dashboard | 3 |
| D4 | Project-scoped Kanban boards | 4 |
| D5 | Server file manager (upload, browse, copy path) | 5 |

---

## Working Directory

```
/home/claw/gui-stack/openclaw-mission-control/
```

Service: `openclaw-dashboard.service` (systemd user service)
Port: `3333`
Stack: Next.js 14, TypeScript, Tailwind, shadcn/ui, Lucide icons

---

## Phase 1: Persistent Chat Session

### Problem
`src/components/chat-view.tsx` calls `createChatSessionKey(agentId)` (returns new UUID) on every component mount. This breaks session continuity across tab navigation and page refresh.

### Files to Change

#### NEW: `src/lib/chat-session-store.ts`

```typescript
/**
 * Persistent chat session store.
 * - Stores active session key per agentId in localStorage
 * - Caches last MAX_CACHED_MESSAGES messages per agentId
 * - Messages older than MAX_AGE_MS are pruned on load
 */

const SESSION_KEY_PREFIX = "openclaw-chat-session-key";
const MESSAGES_KEY_PREFIX = "openclaw-chat-messages";
const MAX_CACHED_MESSAGES = 150;
const MAX_AGE_MS = 14 * 24 * 60 * 60 * 1000; // 14 days

export type CachedMessage = {
  id: string;
  role: "user" | "assistant";
  content: string;
  timestamp: number;
};

// ── Session key ──────────────────────────────────────

export function getPersistedSessionKey(agentId: string): string | null {
  if (typeof window === "undefined") return null;
  try { return localStorage.getItem(`${SESSION_KEY_PREFIX}:${agentId}`); }
  catch { return null; }
}

export function setPersistedSessionKey(agentId: string, key: string): void {
  if (typeof window === "undefined") return;
  try { localStorage.setItem(`${SESSION_KEY_PREFIX}:${agentId}`, key); }
  catch {}
}

export function clearPersistedSessionKey(agentId: string): void {
  if (typeof window === "undefined") return;
  try { localStorage.removeItem(`${SESSION_KEY_PREFIX}:${agentId}`); }
  catch {}
}

// ── Message cache ────────────────────────────────────

export function getCachedMessages(agentId: string): CachedMessage[] {
  if (typeof window === "undefined") return [];
  try {
    const raw = localStorage.getItem(`${MESSAGES_KEY_PREFIX}:${agentId}`);
    if (!raw) return [];
    const parsed = JSON.parse(raw) as CachedMessage[];
    const cutoff = Date.now() - MAX_AGE_MS;
    return parsed.filter((m) => m.timestamp > cutoff);
  } catch { return []; }
}

export function appendCachedMessage(agentId: string, msg: CachedMessage): void {
  if (typeof window === "undefined") return;
  try {
    const current = getCachedMessages(agentId);
    current.push(msg);
    const trimmed = current.slice(-MAX_CACHED_MESSAGES);
    localStorage.setItem(`${MESSAGES_KEY_PREFIX}:${agentId}`, JSON.stringify(trimmed));
  } catch {}
}

export function clearCachedMessages(agentId: string): void {
  if (typeof window === "undefined") return;
  try { localStorage.removeItem(`${MESSAGES_KEY_PREFIX}:${agentId}`); }
  catch {}
}
```

#### MODIFY: `src/components/chat-view.tsx`

**Change 1 — Session key initialization (inside ChatPanel component):**
Replace:
```typescript
const [chatSessionKey, setChatSessionKey] = useState<string>(
  typeof window === "undefined" ? "" : createChatSessionKey(agentId)
);
```
With:
```typescript
const [chatSessionKey, setChatSessionKey] = useState<string>(() => {
  if (typeof window === "undefined") return "";
  const persisted = getPersistedSessionKey(agentId);
  if (persisted) return persisted;
  const newKey = createChatSessionKey(agentId);
  setPersistedSessionKey(agentId, newKey);
  return newKey;
});
```

**Change 2 — "New Chat" button handler:**
Replace the existing "New Chat" / clear handler to also clear localStorage:
```typescript
const handleNewChat = useCallback(() => {
  clearPersistedSessionKey(agentId);
  clearCachedMessages(agentId);
  const newKey = createChatSessionKey(agentId);
  setPersistedSessionKey(agentId, newKey);
  setChatSessionKey(newKey);
  setMessages([]);
}, [agentId, setMessages]);
```

**Change 3 — Message caching:**
In the `onFinish` callback of `useChat`, append the final assistant message to the cache. Also append user messages in the submit handler.

**Change 4 — Restore cached messages on mount:**
```typescript
useEffect(() => {
  const cached = getCachedMessages(agentId);
  if (cached.length > 0 && messages.length === 0) {
    // Map cached messages to UIMessage format and set
    // (only restore if no messages currently loaded)
  }
}, [agentId]);
```

### Acceptance Criteria
- [ ] Open chat with agent "main", send 3 messages
- [ ] Navigate to Tasks view, then back to Chat
- [ ] Messages are still visible and session key unchanged in localStorage
- [ ] Hard refresh (F5) — messages restored from cache, session key same
- [ ] "New Chat" button clears messages and creates new session key
- [ ] Switching to different agent shows that agent's own persisted session

---

## Phase 2: Server-Side Chat History Log

### Files to Add/Change

#### NEW: `src/app/api/chat/history/route.ts`

```typescript
// GET  /api/chat/history?agentId=main&limit=50&offset=0
// POST /api/chat/history  { agentId, sessionKey, role, content, timestamp }

import { join } from "path";
import { getOpenClawHome } from "@/lib/paths";
import { readFile, writeFile, mkdir } from "fs/promises";

function historyDir(agentId: string): string {
  return join(getOpenClawHome(), "ui", "chat-log", agentId);
}

function historyFile(agentId: string, sessionKey: string): string {
  // Sanitize session key for filesystem use
  const safe = sessionKey.replace(/[^a-z0-9_:.-]/gi, "_").slice(0, 120);
  return join(historyDir(agentId), `${safe}.jsonl`);
}

export async function POST(req: Request) {
  const body = await req.json();
  const { agentId, sessionKey, role, content, timestamp } = body;
  if (!agentId || !sessionKey || !role || !content) {
    return Response.json({ error: "missing fields" }, { status: 400 });
  }
  await mkdir(historyDir(agentId), { recursive: true });
  const line = JSON.stringify({ role, content, timestamp: timestamp || Date.now() }) + "\n";
  await writeFile(historyFile(agentId, sessionKey), line, { flag: "a" });
  return Response.json({ ok: true });
}

export async function GET(req: Request) {
  const { searchParams } = new URL(req.url);
  const agentId = searchParams.get("agentId");
  const sessionKey = searchParams.get("sessionKey");
  if (!agentId || !sessionKey) {
    return Response.json({ error: "missing agentId/sessionKey" }, { status: 400 });
  }
  try {
    const raw = await readFile(historyFile(agentId, sessionKey), "utf-8");
    const messages = raw.trim().split("\n").filter(Boolean).map((l) => JSON.parse(l));
    return Response.json({ messages });
  } catch {
    return Response.json({ messages: [] });
  }
}
```

#### MODIFY: `src/app/api/chat/route.ts`
After successful message exchange, fire-and-forget a POST to `/api/chat/history` with the assistant's response.

#### NEW: History sidebar in `src/components/chat-view.tsx`
Add a collapsible "History" panel that:
1. Lists past session files for the current agentId (fetched from new GET `/api/chat/history/sessions?agentId=main`)
2. Clicking a past session loads its messages into the chat view (read-only mode or resumable)

### Acceptance Criteria
- [ ] Each assistant response is appended to `~/.openclaw/ui/chat-log/<agentId>/<sessionKey>.jsonl`
- [ ] History panel in chat sidebar shows past session dates
- [ ] Clicking past session shows the conversation messages
- [ ] Hard disk persistence — messages survive browser clear

---

## Phase 3: Live Agent Activity Feed

### Files to Add

#### NEW: `src/components/agent-activity-view.tsx`

A panel component showing:
- List of all known agents with current status (idle/active/running)
- For active agents: last activity description, current session key, token count, elapsed time
- Color-coded status dots (green = active, grey = idle, red = error)
- Auto-refreshes every 5 seconds via polling

Data sources (all already exist as API routes in Mission Control):
- `/api/agents` — agent list
- `/api/subagents` — active subagent tree
- `/api/activity` — recent activity events (if available)
- `/api/heartbeat` — health/heartbeat data

```typescript
// Polling hook
function useAgentActivity(intervalMs = 5000) {
  const [agents, setAgents] = useState<AgentStatus[]>([]);
  useEffect(() => {
    const fetch = () => {
      // parallel fetch agents + subagents
    };
    fetch();
    const id = setInterval(fetch, intervalMs);
    return () => clearInterval(id);
  }, [intervalMs]);
  return agents;
}
```

#### MODIFY: `src/components/dashboard-view.tsx`
Add `<AgentActivityView />` panel to the dashboard, replacing or extending existing agent summary card.

### Acceptance Criteria
- [ ] Dashboard shows agent list with status dots
- [ ] Running agents show elapsed time and current session
- [ ] Status updates within 5–10 seconds of agent starting/stopping
- [ ] Panel does not crash if gateway is offline (graceful empty state)

---

## Phase 4: Project-Scoped Kanban

### Files to Change

#### NEW: `src/app/api/projects/route.ts`

CRUD for project list stored in `~/.openclaw/ui/projects.json`:
```json
{
  "projects": [
    { "id": "proj_001", "name": "Cowork Dashboard", "color": "#6366f1", "status": "active", "createdAt": 1234567890 },
    { "id": "proj_002", "name": "Fallback LLM", "color": "#22c55e", "status": "active", "createdAt": 1234567891 }
  ]
}
```

Endpoints: `GET /api/projects`, `POST /api/projects`, `PATCH /api/projects/[id]`, `DELETE /api/projects/[id]`

#### MODIFY: `src/components/tasks-view.tsx`

1. Add project selector dropdown at top of tasks view (All Projects / specific project)
2. When a project is selected, filter tasks to show only tasks with matching `projectId`
3. Add `projectId` field to Task type
4. Add "New Project" button → dialog with name + color picker
5. Add project badge to each Kanban card

Store project assignments in the existing tasks JSON file alongside existing fields.

### Acceptance Criteria
- [ ] Can create a project with name and color
- [ ] Can assign tasks to a project
- [ ] Switching projects filters the Kanban view to that project's tasks
- [ ] "All Projects" view shows all tasks with project badges
- [ ] Projects persist across refresh

---

## Phase 5: Server File Manager

### Files to Add

#### NEW: `src/app/api/files/route.ts`

File operations scoped to `/home/claw/clawd` workspace:
- `GET /api/files?path=/` — list directory contents
- `POST /api/files/upload` — multipart upload, saves to workspace
- `DELETE /api/files?path=/foo/bar.md` — delete file (with safety check: must be within workspace root)
- `GET /api/files/download?path=/foo/bar.md` — serve file for download

Safety constraints:
- Enforce path is within `WORKSPACE_ROOT = /home/claw/clawd`
- Max upload size: 50 MB
- Log all write/delete operations to `~/.openclaw/ui/file-ops.log`

#### NEW: `src/components/files-view.tsx`

- File tree browser (left panel) with collapsible directories
- Main area: file preview for text/markdown files
- Drag-and-drop upload zone (drop files here → uploads to current directory)
- Copy-path button on each file (copies workspace-relative path to clipboard)
- Create directory, rename, delete actions (with confirmation dialog)
- Recent uploads list

#### MODIFY: `src/components/sidebar.tsx`
Add "Files" route to sidebar navigation.

### Acceptance Criteria
- [ ] Can browse workspace directory tree
- [ ] Can drag a file from desktop and drop it into the upload zone
- [ ] File appears in directory listing after upload
- [ ] Copy-path copies correct relative path
- [ ] Cannot upload outside `/home/claw/clawd`

---

## Constraints

1. **No new services** — all changes are within the existing Next.js app
2. **No database** — file-based storage only (`~/.openclaw/ui/`)
3. **No breaking changes** to existing views (terminal, memory, agents, usage, cron)
4. **Backward compatible** — "New Chat" must remain available as explicit escape hatch
5. **Gate check before each phase** — run `npm run build` in `/home/claw/gui-stack/openclaw-mission-control/` and verify zero TypeScript errors before marking phase complete
6. **Service restart** — after each phase, restart `openclaw-dashboard.service` and verify health: `systemctl --user restart openclaw-dashboard.service && sleep 5 && curl -s http://127.0.0.1:3333/`

---

## Risk Register

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| localStorage quota exceeded | Low | Medium | Messages already capped at 150; implement error catch with fallback to in-memory |
| Upstream Mission Control update breaks patches | Medium | Medium | Track changed files in git branch; cherry-pick on update |
| File upload path traversal | Low | High | Strict path containment check in API route |
| Session key collision across browser tabs | Low | Low | localStorage is tab-shared; acceptable for solo operator |
| Gateway offline during history write | Low | Low | History writes are fire-and-forget; chat continues regardless |

---

## Definition of Done

- [ ] All 5 phases completed and verified
- [ ] `npm run build` exits 0 with no TypeScript errors
- [ ] `openclaw-dashboard.service` running and healthy after deployment
- [ ] Manual QA pass: chat persists, history visible, agent feed updating, projects filter, file upload works
- [ ] WORKLOG.md updated with what was done
- [ ] This TASKSPEC updated with completion status
