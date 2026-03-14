# TASKSPEC: Kanban + Mission Control in Super Admin

**Created:** 2026-03-13  
**Status:** SPEC — ready for implementation  
**Codebase audited:** `gui/server.js`, `gui/public/app.js`, `gui/public/kanban.html`

---

## Objective

Embed the Kanban board and add a new "Mission Control" panel into the Scribblios super admin area. Add a second sub-panel: "OpenClaw Status" showing orchestrator log and worker status. Gate on a new `super_admin` role.

---

## Current Admin Implementation

### Role system (server.js)
- Roles stored in `gui/users.json`: `role: 'admin'` or `role: 'user'` or `role: 'editor'`
- Auth guard: `req.session.user.role !== 'admin'`
- `requireRole('admin', 'editor', 'user')` helper
- **No `super_admin` role exists yet** — needs to be added

### Existing admin routes
```
GET  /api/admin/users          → list users
PUT  /api/admin/users/:u       → update user (role/status)
DELETE /api/admin/users/:u     → delete user
POST /api/admin/users/:u/reset-password
GET  /api/admin/stats          → user/pipeline counts
```

### Existing admin panel in app.js
- `loadAdminPanel()` at line 3476: renders stats cards + user management table
- Panel is rendered inside `#admin-stats` and `#admin-users-list` elements
- Accessible when user role === 'admin' in the Settings tab

### Kanban
- File: `gui/public/kanban.html` — 285 lines, standalone self-contained HTML
- Full dark-themed Kanban board with column filtering
- Reads from `/api/projects` to get projects, or uses hardcoded demo data (need to verify)

---

## Super Admin Role Design

### Add `super_admin` role

Super admin is a higher privilege than `admin`:
- Can do everything admin can
- PLUS: Mission Control tab (Kanban + OpenClaw Status)
- PLUS: Can grant/revoke admin role (admins cannot do this)
- PLUS: Can edit model tier configs

### Implementation

**`gui/server.js`** — Update role checks:
```js
// Helper: check if super_admin
function isSuperAdmin(req) {
  return req.session?.user?.role === 'super_admin';
}

// Helper: allow both admin roles
function isAnyAdmin(req) {
  return ['admin', 'super_admin'].includes(req.session?.user?.role);
}
```

Migrate existing admin route guards:
```js
// Before:
if (!req.session?.user || req.session.user.role !== 'admin') ...

// After:
if (!req.session?.user || !isAnyAdmin(req)) ...
```

New super-admin-only routes:
```js
app.get('/api/super-admin/orchestrator-log', (req, res) => {
  if (!isSuperAdmin(req)) return res.status(403).json({ error: 'Super admin only' });
  // Read last 20 lines of ORCHESTRATOR_LOG.md
});

app.get('/api/super-admin/worker-status', (req, res) => {
  if (!isSuperAdmin(req)) return res.status(403).json({ error: 'Super admin only' });
  // Parse worker/team status from ORCHESTRATOR_LOG.md or state files
});
```

**Default super_admin user:** `hussain` should be upgraded to `super_admin` (the owner/operator). Do this in the `ensureUsersFile()` initialization logic.

---

## UI: Mission Control Tab

### Where it goes

The Settings tab has sub-panels already (`showSettingsPanel(id)` in app.js). The admin panel is one of these panels. We add two more panels visible only to super_admin.

**Tab structure in Settings:**
```
Settings
├── General           (all users)
├── Pipeline          (all users)
├── API Keys          (all users)
├── Voice & Style     (all users)
├── User Management   (admin + super_admin)
├── 📋 Kanban         (super_admin only) ← NEW
└── 🖥 OpenClaw       (super_admin only) ← NEW
```

In `populateSettings()` (app.js line ~2457), conditionally show Mission Control tabs:
```js
if (this.user?.role === 'super_admin') {
  // Add Kanban and OpenClaw tabs
}
```

---

## Panel 1: Kanban Board Embed

### Embed Strategy: iframe (recommended)

Reason: kanban.html is a self-contained standalone document with its own styles, scripts, and event handlers. Embedding as iframe avoids CSS/JS conflicts with the main app.

```html
<div id="panel-kanban" class="settings-panel" style="display:none">
  <h3 class="panel-title">📋 Kanban — Mission Control</h3>
  <iframe 
    src="/kanban.html" 
    style="width:100%; height:calc(100vh - 180px); border:none; border-radius:8px;"
    id="kanban-frame"
  ></iframe>
</div>
```

**Security note:** The iframe loads `/kanban.html` which is already served from the same origin — no CORS issues, session cookies shared.

### Kanban API Integration

The kanban.html currently uses demo/static data (or reads from localStorage). It needs to fetch from `/api/projects` to show real project state.

**Changes to kanban.html:**
```js
// In kanban.html's loadData() or init():
async function fetchProjects() {
  const res = await fetch('/api/projects');
  if (!res.ok) return;
  const { projects } = await res.json();
  // Map pipeline steps to Kanban columns:
  // pending/queued → "To Do"
  // running → "In Progress"  
  // needs_review / gate_* → "Review"
  // complete → "Done"
  // failed/stopped → "Blocked"
  renderKanban(mapProjectsToCards(projects));
}
```

**Kanban columns mapping:**
| Column | Project statuses |
|--------|-----------------|
| 📥 Backlog | `draft`, `pending` |
| 🚀 In Progress | `running` |
| 👁 Review | `needs_review`, `paused`, gate steps |
| ✅ Done | `complete` |
| 🚫 Blocked | `failed`, `stopped` |

---

## Panel 2: OpenClaw Status

```html
<div id="panel-openclaw" class="settings-panel" style="display:none">
  <h3 class="panel-title">🖥 OpenClaw Status</h3>
  
  <!-- Orchestrator Log -->
  <div class="status-section">
    <div class="status-header">
      <span>ORCHESTRATOR LOG</span>
      <span id="oc-log-ts" class="muted">–</span>
      <button onclick="app.refreshOpenClawStatus()">↻ Refresh</button>
    </div>
    <pre id="oc-log" class="log-box">Loading...</pre>
  </div>
  
  <!-- Worker Status -->
  <div class="status-section" style="margin-top:16px">
    <div class="status-header">WORKER TEAMS</div>
    <table id="oc-workers" class="worker-table">
      <thead>
        <tr><th>Team</th><th>Last Task</th><th>Status</th><th>Updated</th></tr>
      </thead>
      <tbody><!-- populated by JS --></tbody>
    </table>
  </div>
</div>
```

### Server Endpoints for OpenClaw Status

#### `GET /api/super-admin/orchestrator-log`

```js
app.get('/api/super-admin/orchestrator-log', (req, res) => {
  if (!isSuperAdmin(req)) return res.status(403).json({ error: 'Super admin only' });
  
  // Possible log locations (try in order):
  const logPaths = [
    '/home/claw/clawd/ORCHESTRATOR_LOG.md',
    '/home/claw/.openclaw/ORCHESTRATOR_LOG.md',
    '/home/claw/clawd/state/ORCHESTRATOR_LOG.md'
  ];
  
  for (const p of logPaths) {
    if (fs.existsSync(p)) {
      const content = fs.readFileSync(p, 'utf8');
      const lines = content.trim().split('\n');
      const last20 = lines.slice(-20).join('\n');
      return res.json({ log: last20, path: p, lines: lines.length, ts: new Date().toISOString() });
    }
  }
  
  // Fallback: check for .openclaw agent state
  res.json({ log: 'ORCHESTRATOR_LOG.md not found. Check /home/claw/clawd/ for log location.', ts: new Date().toISOString() });
});
```

#### `GET /api/super-admin/worker-status`

```js
app.get('/api/super-admin/worker-status', (req, res) => {
  if (!isSuperAdmin(req)) return res.status(403).json({ error: 'Super admin only' });
  
  // Parse worker status from openclaw agents state
  const agentsStateDir = '/home/claw/.openclaw/agents';
  const workers = [];
  
  if (fs.existsSync(agentsStateDir)) {
    try {
      const agentDirs = fs.readdirSync(agentsStateDir);
      for (const agentId of agentDirs) {
        const statePath = path.join(agentsStateDir, agentId, 'state.json');
        if (fs.existsSync(statePath)) {
          try {
            const state = JSON.parse(fs.readFileSync(statePath, 'utf8'));
            workers.push({
              name: state.name || agentId,
              last_task: (state.last_task || state.current_task || 'idle').slice(0, 80),
              status: state.status || 'unknown',
              updated: state.updated_at || state.last_active || null
            });
          } catch {}
        }
      }
    } catch {}
  }
  
  // Also parse from ORCHESTRATOR_LOG.md if workers array is empty
  // Look for patterns like: "[TEAM: writer] status: idle, last: ..."
  
  res.json({ workers, ts: new Date().toISOString() });
});
```

### Worker Status Table Format

One row per team/worker:
```
| Team           | Last Task                  | Status    | Updated    |
|----------------|---------------------------|-----------|------------|
| trend_scout_a  | Collected 12 health items  | ✅ idle   | 2 min ago  |
| drafting_agent | Draft: metabolic health    | 🟡 running | 30s ago   |
| fact_checker   | Checking citations         | 🟡 running | 45s ago   |
| copy_editor    | —                          | ✅ idle   | 5 min ago  |
```

Status indicators:
- `running` → 🟡 Running
- `idle` / `complete` → ✅ Idle
- `failed` / `error` → 🔴 Error
- `unknown` → ⚪ Unknown

---

## Implementation Files

| File | Change |
|------|--------|
| `gui/server.js` | Add `isSuperAdmin()`, `isAnyAdmin()` helpers; migrate role guards; add `/api/super-admin/*` routes; upgrade hussain to super_admin in `ensureUsersFile()` |
| `gui/public/app.js` | Add `panel-kanban` and `panel-openclaw` to settings tabs; add `refreshOpenClawStatus()` method; conditionally show tabs for super_admin |
| `gui/public/kanban.html` | Add `fetchProjects()` to pull real data from `/api/projects`; map pipeline statuses to Kanban columns |
| `gui/public/openclaw_status.js` | New file (optional): extracted OpenClaw status panel component |

---

## Acceptance Criteria

- [ ] New `super_admin` role exists; hussain auto-upgraded on server start
- [ ] All existing admin functionality works for both `admin` and `super_admin` roles
- [ ] Mission Control tabs only visible to `super_admin` in Settings
- [ ] Kanban iframe loads at `/kanban.html` within the Settings panel
- [ ] Kanban fetches real project data from `/api/projects`
- [ ] OpenClaw Status panel shows last 20 lines of ORCHESTRATOR_LOG.md
- [ ] Worker status table shows 1 row per team with name/last task/status
- [ ] Refresh button on OpenClaw Status updates both panels
- [ ] All new routes return 403 for non-super_admin users
- [ ] No layout breakage in main app

---

## Rollback

1. Remove `super_admin` from role checks in server.js — all admin functionality unaffected
2. Remove the two new `showSettingsPanel()` entries in app.js
3. Remove `/api/super-admin/*` routes
4. kanban.html remains unchanged and still works standalone at `/kanban.html`
