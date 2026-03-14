# TASKSPEC: Chat Agent (Scribbli) Upgrade

**Created:** 2026-03-13  
**Status:** SPEC — ready for implementation  
**Research method:** grep + git log + server.js deep-read

---

## Part 1: What Already Exists

### Scribbli Agent — Current State

Scribbli is a **fully implemented chat agent** at `/api/scribbli/chat` (server.js line ~2765).

**Commit history confirms:**
```
fc8f7fa68  Add quality monitor, auto-scan on completion, upgrade Scribbli to full Jarvis-level agent with 23 tools
1676c13ed  feat: live stream viewer + Scribbli agent
c0976ec09  fix(gateway): stream chat events for agent runs
```

#### Current Capabilities (23 Tools)

| Tool | Function |
|------|----------|
| `read_artifact` | Read any project artifact (research, outline, draft, final, etc.) |
| `read_agent_prompt` | Read any agent's system prompt (`.md` file) |
| `edit_agent_prompt` | LLM-assisted edit of agent prompts with automatic backup |
| `rollback_agent_prompt` | Revert an agent prompt to previous backup |
| `list_agent_prompts` | List all available agent `.md` files |
| `read_project_status` | Get project manifest summary |
| `search_project_files` | Search across all project files by keyword |
| `remember` | Store a key-value in per-user persistent memory |
| `recall` | Retrieve stored memory value |
| `list_memories` | List all stored memory keys |
| `create_article` | Spawn a new article project with full options |
| `list_projects` | List all user's projects with status/step |
| `resume_pipeline` | Resume a paused/stopped pipeline |
| `stop_pipeline` | Stop a running pipeline |
| `scan_quality` | Run quality monitor on a project |
| `quality_dashboard` | Scan all projects, return score summary |
| `read_config` | Read config keys from content_v2/config.yaml |
| `update_config` | Update safe config keys |
| `read_user_profile` | Get all stored user memories |
| `update_user_profile` | Update a user profile field |
| `read_system_logs` | Read recent journalctl/server logs |
| `get_pipeline_steps` | List all 26 pipeline step names |
| (artifact edit) | Edit artifacts via LLM with rollback logging |

#### Architecture
- **Memory:** Per-user key-value store (`scribbli_memory/{userId}.json`)
- **Conversation history:** Per-user-per-project JSONL (`scribbli_conversations/{userId}/{projectId}.jsonl`), capped at 500KB, last 20 messages in context
- **System prompt:** Dynamic: `agents/scribbli.md` + user memory + project context appended
- **LLM:** Calls local proxy (port 4020) with `model: 'tier2'`, up to 3 tool-call iterations
- **Backups:** Agent prompt edits backed up to `agents/.backups/` with rollback log

#### Also exists: `/api/chat` with 6 specialized sub-agents
- navigator, editor, researcher, architect, voice, analyst
- Auto-detected by keyword in message
- More lightweight — single-turn, no tool calls, no memory

---

## Part 2: Gap Analysis vs. Vision

### User Vision for Scribbli
1. **Full UI control** — "edit any artifact, control any panel"
2. **Edit any artifact** — read/write any pipeline output file
3. **Email integration with approval workflow** — "draft email → send → track approval"
4. **Per-user self-learning** — "remember user's preferences and writing patterns over time"
5. **Edit agent prompts with versioning** — view/edit/rollback agent system prompts

### Gap Assessment

| Feature | Status | Gap |
|---------|--------|-----|
| Edit any artifact | ✅ `read_artifact` exists; edit via `edit_agent_prompt` pattern | ❌ No `edit_artifact` tool — can read but not write project files |
| View/edit agent prompts | ✅ `read_agent_prompt`, `edit_agent_prompt`, `rollback_agent_prompt` | ✅ Working with backup + rollback |
| Prompt versioning | ✅ Timestamped backups in `.backups/` + rollback_log.jsonl | ❌ No version list/diff viewer exposed as tool |
| Per-user memory | ✅ `remember` / `recall` / `list_memories` | ❌ No auto-learning loop — Scribbli must be told to remember explicitly |
| Project control | ✅ `create_article`, `resume_pipeline`, `stop_pipeline` | ❌ No `approve_step` tool (for human-in-loop gate steps) |
| UI control | ❌ Cannot push state changes to the browser UI | ❌ Major gap — Scribbli replies in text, no reactive UI hooks |
| Email integration | ❌ Does not exist | ❌ Full gap |
| Self-learning | ❌ Passive only (explicit `remember` calls) | ❌ No automatic preference detection |

---

## Part 3: Upgrade Spec

### Priority 1 — Artifact Edit Tool

**New tool: `edit_artifact`**

Write/overwrite any project artifact with LLM-assisted editing.

```js
case 'edit_artifact': {
  const { type, instructions, full_replace } = call.args;
  // Same typeMap as read_artifact
  // If full_replace: true → overwrite entirely with provided content
  // If instructions: use LLM to make surgical edit (same pattern as edit_agent_prompt)
  // Backup previous version to projDir/artifacts_backups/
  // Log edit to rollback_log
}
```

**Versioning for artifacts:** Mirror the agent prompt versioning pattern.
- Pre-edit: copy to `{projDir}/artifact_versions/{type}_{ts}.bak`
- New tool: `list_artifact_versions` — shows backup files for a given artifact type
- New tool: `rollback_artifact` — restores a previous version

---

### Priority 2 — Approve Step Tool

Scribbli can now approve gate steps without the user clicking in the UI.

**New tool: `approve_pipeline_step`**

```js
case 'approve_pipeline_step': {
  const pid = call.args?.project_id || projectId;
  // Call existing POST /api/projects/:id/approve-step
  // Allow optional skip_to_step
  results.push({ tool: call.tool, success: true, summary: 'Approved step for ' + pid });
}
```

---

### Priority 3 — Auto-Learning Loop

After each Scribbli conversation turn, automatically extract and store user preferences.

**In `/api/scribbli/chat` handler, after sending reply:**

```js
// Background auto-learn pass (non-blocking)
setImmediate(async () => {
  if (conversation turn > 3) { // Only after meaningful exchanges
    const learnPayload = JSON.stringify({
      model: 'tier1', // Use cheap model for this
      messages: [{
        role: 'system',
        content: 'Extract durable user preferences from this exchange. Return JSON array of {"key": "...", "value": "..."} observations about: writing style preferences, common topics, workflow patterns, tool preferences. Return [] if nothing notable. Max 3 items. Only persist things that would still be useful weeks later.'
      }, {
        role: 'user',
        content: 'Recent exchange:\nUser: ' + message + '\nAssistant: ' + reply
      }]
    });
    // Call LLM, parse JSON, call saveScribbliMemory() for each item
    // Silently discard any errors
  }
});
```

---

### Priority 4 — Email Integration with Approval Workflow

**New tool: `draft_email`**

For creator-to-audience or creator-to-collaborator emails. Uses project context.

```js
case 'draft_email': {
  const { to, subject, type, project_id } = call.args;
  // type: 'newsletter', 'pitch', 'collaboration_request', 'feedback_request'
  // Reads project final artifact for context
  // Returns draft object: { subject, body, tone_notes }
  // Saves to projDir/outbox/email_drafts/{ts}.json
}
```

**New tool: `send_email_for_approval`**

```js
case 'send_email_for_approval': {
  // Save email draft to outbox
  // Show in UI as "pending approval" badge
  // Require explicit user confirmation in UI before nodemailer send
  // (nodemailer already installed in gui/node_modules/nodemailer)
}
```

**Approval Workflow:**
1. Scribbli drafts email → stored in `outbox/pending/`
2. UI shows "1 email awaiting approval" badge
3. User clicks Approve → `POST /api/scribbli/email/:id/approve` → sends via nodemailer
4. Or user clicks Edit → opens inline editor → re-approve
5. User clicks Reject → moves to `outbox/rejected/`

**New server endpoints:**
```
GET  /api/scribbli/emails/pending     → list pending emails
POST /api/scribbli/emails/:id/approve → send via nodemailer
POST /api/scribbli/emails/:id/reject  → discard
GET  /api/scribbli/emails/:id         → view draft content
```

---

### Priority 5 — UI Reactive Hooks

Allow Scribbli to push commands back to the frontend that trigger UI changes.

**Concept:** Scribbli returns an optional `ui_actions` array alongside `reply`.

```json
{
  "reply": "I've opened your draft for editing.",
  "ui_actions": [
    { "action": "open_project", "project_id": "content_v2_123" },
    { "action": "scroll_to_step", "step": "draft" },
    { "action": "open_artifact", "type": "draft" }
  ]
}
```

**Server:** `/api/scribbli/chat` response adds `ui_actions` from `parsed.ui_actions || []`

**Client (app.js):** After receiving chat response:
```js
if (data.ui_actions) {
  for (const action of data.ui_actions) {
    if (action.action === 'open_project') app.openProject(action.project_id);
    if (action.action === 'scroll_to_step') app.scrollToStep(action.step);
    if (action.action === 'open_artifact') app.openArtifact(action.type);
    if (action.action === 'open_tab') app.openTab(action.tab);
    if (action.action === 'show_notification') app.toast(action.message, action.type || 'info');
  }
}
```

**In agents/scribbli.md** — Add ui_actions to the tool catalog:
```
If you want to navigate the user's UI, include "ui_actions" in your JSON:
- open_project: navigate to a specific project
- scroll_to_step: scroll the pipeline view to a step
- open_artifact: open an artifact viewer
- open_tab: switch to a named tab (settings, archives, etc.)
- show_notification: display a toast message
```

---

### Priority 6 — Agent Prompt Version Viewer

**New tool: `list_prompt_versions`**

```js
case 'list_prompt_versions': {
  const filename = call.args?.filename;
  const backupDir = path.join(AGENTS_DIR, '.backups');
  const versions = fs.readdirSync(backupDir)
    .filter(f => f.startsWith(filename + '.'))
    .sort().reverse()
    .map(f => {
      const ts = f.replace(filename + '.', '').replace('.bak', '');
      return { backup_file: f, timestamp: ts };
    });
  results.push({ tool: call.tool, success: true, versions, summary: versions.length + ' versions of ' + filename });
}
```

**New tool: `diff_prompt_versions`**

Compares two versions (current vs. backup) and returns a character diff.

---

## Part 4: Scribbli System Prompt Improvements

Update `agents/scribbli.md` to:

1. Include UI actions catalog
2. Clarify it can suggest to user when approval is needed
3. Add guidance on when to use auto-learn (observe, don't interrupt)
4. Add guidance on email workflow
5. Be explicit: "You are the user's **creative operating system** — you control their workspace"

---

## Summary: What's Missing vs. What Exists

| Capability | Exists | Needs Building |
|-----------|--------|---------------|
| Read any artifact | ✅ | — |
| Edit any artifact | ❌ | `edit_artifact` + `rollback_artifact` tools |
| Read/edit agent prompts | ✅ | — |
| Agent prompt versioning | ✅ basic | `list_prompt_versions`, `diff_prompt_versions` |
| Per-user memory | ✅ explicit | Auto-learning loop |
| UI control | ❌ | `ui_actions` response field + client handlers |
| Email drafting | ❌ | `draft_email` tool + approval workflow |
| Approve pipeline gate | ❌ | `approve_pipeline_step` tool |
| Conversation history | ✅ | — |
| Project control | ✅ | — |

---

## Implementation Files

| File | Change |
|------|--------|
| `gui/server.js` — `executeScribbliTools()` | Add: `edit_artifact`, `rollback_artifact`, `list_artifact_versions`, `approve_pipeline_step`, `draft_email`, `send_email_for_approval`, `list_prompt_versions`, `diff_prompt_versions` |
| `gui/server.js` — `/api/scribbli/chat` handler | Add auto-learn background pass; pass `ui_actions` through |
| `gui/server.js` | Add email endpoints: `GET/POST /api/scribbli/emails/*` |
| `gui/public/app.js` | Handle `ui_actions` in chat response; add email approval UI badge |
| `agents/scribbli.md` | Update with UI actions, email workflow, auto-learn guidance |

---

## Acceptance Criteria

- [ ] Scribbli can read AND write any artifact (with rollback)
- [ ] Scribbli can approve gate steps programmatically
- [ ] After each chat turn, auto-learn silently captures preferences if notable
- [ ] Scribbli can draft emails and submit for approval
- [ ] Email approval UI shows pending badge; user must click Approve before send
- [ ] UI actions work: open_project, scroll_to_step, show_notification
- [ ] Agent prompt version list/diff accessible via chat
- [ ] All new tools documented in scribbli.md system prompt
- [ ] No regression in existing 23 tools
