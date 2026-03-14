# STATE.md — oc-3-workflow-matrix

**Status:** DONE  
**Completed:** 2026-03-14T02:20 UTC  
**Task:** Sprint 1 / oc-3 — OpenClaw workflow working-vs-broken matrix  
**Output:** WORKFLOW_MATRIX.md (this directory)

## What was audited
- Telegram channel config + session evidence
- Webchat sessions
- Google Workspace (gog CLI + credentials)
- All 8 cron jobs (config + run history)
- LiteLLM proxy (port 4010 process + health endpoint)
- OpenClaw extensions (38 installed, 4 in allow list)
- Memory/LanceDB (config + data files)
- Bridge/team workers (PIDs for all 7 softspot teams)

## Key findings
- **9 WORKING** workflows
- **5 BROKEN** (softspot health watchdog cron + 4 idle team workers)
- **3 UNTESTED** (voice-call, 2 never-run crons)
- **4 PARTIAL** (webchat, gog, LiteLLM, some extensions)
