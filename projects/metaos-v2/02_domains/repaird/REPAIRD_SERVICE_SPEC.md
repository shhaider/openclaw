# Repaird Service Specification

**Status**: draft (from RAW THREAD FULL lines 1-280)  
**Date**: 2026-03-14  
**Purpose**: Separate systemd service that acts as "repair orchestrator sidecar" for OpenClaw  
**Critical**: Thread explicitly says repaird must be **separate** from OpenClaw, not embedded

---

## Overview

`repaird` is a **standalone systemd service** that runs on the same server as OpenClaw but is completely isolated from it. When OpenClaw is compromised or broken, repaird continues to operate and can:
- Inspect OpenClaw logs and state
- Restart OpenClaw gateway
- Pause noisy background jobs
- Run the repair loop (diagnose → spec → Codex → review)
- Report progress to user independently

**Key principle**: "diagnosis must not run inside the same polluted scratchpad that is being diagnosed"

---

## Systemd Service Definition

### `/etc/systemd/system/openclaw-repaird.service`

```ini
[Unit]
Description=OpenClaw Repair Orchestrator Sidecar
After=openclaw-gateway.service
Wants=openclaw-gateway.service
Documentation=https://docs.openclaw.ai/metaos/repaird

[Service]
Type=simple
User=claw
Group=claw
WorkingDirectory=/home/claw/clawd
Environment="NODE_ENV=production"
Environment="OPENAI_API_KEY_FILE=/home/claw/.secrets/openai_api_key"

# Start after gateway, but don't block on it
ExecStart=/usr/bin/node --enable-source-maps /home/claw/clawd/src/repaird/main.mjs
ExecReload=/bin/kill -HUP $MAINPID

# Restart policy - always try to recover
Restart=always
RestartSec=10

# Security hardening
NoNewPrivileges=true
ProtectSystem=strict
ProtectHome=true
PrivateTmp=true
ReadWritePaths=/home/claw/.openclaw/workspace
ReadOnlyPaths=/home/claw/clawd/src /home/claw/clawd/scripts

# Resource limits
MemoryMax=512M
CPUQuota=50%

# Logging
StandardOutput=journal
StandardError=journal
LogLevelMax=info

[Install]
WantedBy=multi-user.target
```

### `/etc/systemd/system/openclaw-repaird@.service` (for multiple instances if needed)

```ini
[Unit]
Description=OpenClaw Repair Orchestrator Sidecar (Instance %i)
After=openclaw-gateway.service

[Service]
Type=simple
User=claw
WorkingDirectory=/home/claw/clawd
ExecStart=/usr/bin/node --enable-source-maps /home/claw/clawd/src/repaird/main.mjs --instance %i
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

---

## Architecture

### Process Model

```
+---------------------+
|  openclaw-repaird   |  <- Doctor (isolated, always alive)
+---------------------+
         |
         | reads state/logs
         | writes patches
         v
+---------------------+
| openclaw-gateway    |  <- Patient (can crash, be repaired)
+---------------------+
```

### Communication Channels

1. **Unix socket** for local IPC: `/run/openclaw/repaird.sock`
2. **HTTP endpoint** for health checks: `http://localhost:19002/health`
3. **File-based artifacts**: `~/.openclaw/workspace/incidents/<incident-id>/`
4. **SQLite database**: `~/.openclaw/ledgers/incidents.db`

### Isolation Guarantees

- repaird runs as separate systemd service
- repaird has read access to OpenClaw logs/state
- repaird can restart OpenClaw gateway
- repaird can pause/resume OpenClaw background jobs
- repaird **never** runs inside OpenClaw session memory
- repaird maintains its own conversation state via OpenAI API

---

## State Machine

### Phases (explicit, hard-coded)

```
NORMAL (0)
  |
  | complaint detected (explicit or automatic)
  v
COMPLAINT_DETECTED (1)
  |
  | user_acknowledgment_sent
  v
CONTAINMENT (2)
  |
  | snapshot_created, background_jobs_paused
  v
DIAGNOSIS (3)
  |
  | diagnosis_complete
  v
SPEC_WRITTEN (4)
  |
  | codex_task_submitted
  v
CODEX_RUNNING (5)
  |
  | codex_report_received
  v
CODEX_REPORT_REVIEWED (6)
  |
  | +----------------+----------------+
  | |                |                |
  v                v                v
PATCH_AGAIN    VERIFYING      ESCALATE_TO_HUMAN
(returns to 4)  (7)           (9)
                    |
                    | verification_passes
                    v
                RESOLVED (8)
```

### Phase Implementation

```javascript
// src/repaird/state_machine.mjs
export const PHASES = {
  NORMAL: 0,
  COMPLAINT_DETECTED: 1,
  CONTAINMENT: 2,
  DIAGNOSIS: 3,
  SPEC_WRITTEN: 4,
  CODEX_RUNNING: 5,
  CODEX_REPORT_REVIEWED: 6,
  PATCH_AGAIN: 6, // reuse reviewed, go back to SPEC_WRITTEN
  VERIFYING: 7,
  ESCALATE_TO_HUMAN: 9,
  RESOLVED: 8,
};

export class IncidentStateMachine {
  constructor() {
    this.currentPhase = PHASES.NORMAL;
  }

  canTransition(from, to) {
    const transitions = {
      [PHASES.NORMAL]: [PHASES.COMPLAINT_DETECTED],
      [PHASES.COMPLAINT_DETECTED]: [PHASES.CONTAINMENT],
      [PHASES.CONTAINMENT]: [PHASES.DIAGNOSIS],
      [PHASES.DIAGNOSIS]: [PHASES.SPEC_WRITTEN],
      [PHASES.SPEC_WRITTEN]: [PHASES.CODEX_RUNNING],
      [PHASES.CODEX_RUNNING]: [PHASES.CODEX_REPORT_REVIEWED],
      [PHASES.CODEX_REPORT_REVIEWED]: [
        PHASES.PATCH_AGAIN,
        PHASES.VERIFYING,
        PHASES.ESCALATE_TO_HUMAN,
      ],
      [PHASES.PATCH_AGAIN]: [PHASES.SPEC_WRITTEN],
      [PHASES.VERIFYING]: [PHASES.RESOLVED],
      [PHASES.ESCALATE_TO_HUMAN]: [],
      [PHASES.RESOLVED]: [],
    };
    return transitions[from]?.includes(to) || false;
  }

  async transition(to) {
    if (!this.canTransition(this.currentPhase, to)) {
      throw new Error(
        `Invalid transition from ${this.currentPhase} to ${to}`
      );
    }
    this.currentPhase = to;
    await this.saveState();
  }
}
```

---

## Containment Phase

### Snapshot Checklist

When entering CONTAINMENT phase, repaird must create a snapshot:

```javascript
// src/repaird/containment.mjs
export async function createSnapshot(incidentId) {
  const snapshotDir = `~/.openclaw/workspace/incidents/${incidentId}/snapshot/`;
  
  // 1. System state
  await fs.mkdir(snapshotDir, { recursive: true });
  await writeFile(
    `${snapshotDir}/system.json`,
    JSON.stringify({
      pid: getGatewayPid(),
      uptime: getGatewayUptime(),
      cpu: getCpuUsage(),
      memory: getMemoryUsage(),
      disk: getDiskUsage(),
      timestamp: new Date().toISOString(),
    })
  );

  // 2. OpenClaw config
  await writeFile(
    `${snapshotDir}/config.json`,
    JSON.stringify({
      gateway: readGatewayConfig(),
      plugins: listPlugins(),
      cron: listCronJobs(),
    })
  );

  // 3. Sessions
  await writeFile(
    `${snapshotDir}/sessions.json`,
    JSON.stringify({
      active: listActiveSessions(),
      recent: listRecentSessions(20),
    })
  );

  // 4. Logs (last 1000 lines)
  const logs = await tailGatewayLogs(1000);
  await writeFile(
    `${snapshotDir}/logs_last_1000.txt`,
    logs
  );

  // 5. Control state
  await writeFile(
    `${snapshotDir}/control_state.json`,
    JSON.stringify(readControlState())
  );

  // 6. PID file
  await writeFile(
    `${snapshotDir}/gateway_pid.txt`,
    String(getGatewayPid())
  );

  return snapshotDir;
}
```

### Background Job Pause

```javascript
// src/repaird/job_management.mjs
export async function pauseNonessentialJobs() {
  const jobs = await listCronJobs();
  const nonessential = jobs.filter(j => 
    !['softspot-health-watchdog', 'softspot-orchestration-cycle'].includes(j.name)
  );
  
  for (const job of nonessential) {
    await pauseCronJob(job.id);
    console.log(`Paused job: ${job.name}`);
  }
}

export async function resumePausedJobs() {
  const paused = await listPausedJobs();
  for (const job of paused) {
    await resumeCronJob(job.id);
    console.log(`Resumed job: ${job.name}`);
  }
}
```

---

## Tool/Function List

### The 16 Required Tools

```javascript
// src/repaird/tools.mjs
export const REPAIRD_TOOLS = [
  {
    name: 'get_gateway_health',
    description: 'Check OpenClaw gateway health status',
    parameters: {
      type: 'object',
      properties: {},
    },
    async execute() {
      return {
        pid: getGatewayPid(),
        status: getGatewayStatus(),
        uptime: getGatewayUptime(),
        lastRestart: getLastRestartTime(),
      };
    },
  },
  {
    name: 'tail_gateway_logs',
    description: 'Tail OpenClaw gateway logs',
    parameters: {
      type: 'object',
      properties: {
        lines: { type: 'integer', default: 100, description: 'Number of lines to return' },
        since: { type: 'string', description: 'Start from timestamp (ISO 8601)' },
      },
    },
    async execute({ lines = 100, since }) {
      return tailGatewayLogs(lines, since);
    },
  },
  {
    name: 'read_control_state',
    description: 'Read OpenClaw control state JSON',
    parameters: {
      type: 'object',
      properties: {},
    },
    async execute() {
      return readControlState();
    },
  },
  {
    name: 'list_recent_sessions',
    description: 'List recent OpenClaw sessions',
    parameters: {
      type: 'object',
      properties: {
        limit: { type: 'integer', default: 20 },
        activeOnly: { type: 'boolean', default: false },
      },
    },
    async execute({ limit = 20, activeOnly = false }) {
      return listSessions(limit, activeOnly);
    },
  },
  {
    name: 'read_openclaw_config_subset',
    description: 'Read specific OpenClaw config fields',
    parameters: {
      type: 'object',
      properties: {
        paths: {
          type: 'array',
          items: { type: 'string' },
          description: 'Config paths to read (dot notation)',
        },
      },
    },
    async execute({ paths }) {
      return readConfigPaths(paths);
    },
  },
  {
    name: 'read_jobs_config_subset',
    description: 'Read specific cron job configs',
    parameters: {
      type: 'object',
      properties: {
        jobIds: {
          type: 'array',
          items: { type: 'string' },
          description: 'Job IDs to read',
        },
      },
    },
    async execute({ jobIds }) {
      return readJobConfigs(jobIds);
    },
  },
  {
    name: 'read_recent_codex_reports',
    description: 'Read recent Codex execution reports',
    parameters: {
      type: 'object',
      properties: {
        limit: { type: 'integer', default: 10 },
        incidentId: { type: 'string', description: 'Filter by incident' },
      },
    },
    async execute({ limit = 10, incidentId }) {
      return readCodexReports(limit, incidentId);
    },
  },
  {
    name: 'run_probe',
    description: 'Run diagnostic probe on OpenClaw',
    parameters: {
      type: 'object',
      properties: {
        probeType: { type: 'string', enum: ['timeout', 'memory', 'session_bloat', 'cron_stuck'] },
        duration: { type: 'integer', default: 30000 },
      },
    },
    async execute({ probeType, duration = 30000 }) {
      return runDiagnosticProbe(probeType, duration);
    },
  },
  {
    name: 'submit_codex_task',
    description: 'Submit a task to Codex for execution',
    parameters: {
      type: 'object',
      properties: {
        spec: { type: 'string', description: 'Codex spec text' },
        timeout: { type: 'integer', default: 600000 },
        maxFiles: { type: 'integer', default: 8 },
        maxLines: { type: 'integer', default: 400 },
      },
    },
    async execute({ spec, timeout = 600000, maxFiles = 8, maxLines = 400 }) {
      return submitCodexTask(spec, timeout, maxFiles, maxLines);
    },
  },
  {
    name: 'read_codex_result',
    description: 'Read Codex execution result',
    parameters: {
      type: 'object',
      properties: {
        taskId: { type: 'string' },
      },
    },
    async execute({ taskId }) {
      return readCodexResult(taskId);
    },
  },
  {
    name: 'restart_gateway',
    description: 'Restart OpenClaw gateway service',
    parameters: {
      type: 'object',
      properties: {
        verify: { type: 'boolean', default: true },
        timeout: { type: 'integer', default: 30000 },
      },
    },
    async execute({ verify = true, timeout = 30000 }) {
      await restartGatewayService();
      if (verify) {
        await waitForGatewayUp(timeout);
      }
      return { status: 'restarted' };
    },
  },
  {
    name: 'pause_background_jobs',
    description: 'Pause all background cron jobs',
    parameters: {
      type: 'object',
      properties: {
        exclude: {
          type: 'array',
          items: { type: 'string' },
          description: 'Job names to exclude',
        },
      },
    },
    async execute({ exclude = [] }) {
      return pauseAllJobs(exclude);
    },
  },
  {
    name: 'resume_background_jobs',
    description: 'Resume paused background cron jobs',
    parameters: {
      type: 'object',
      properties: {},
    },
    async execute() {
      return resumeAllJobs();
    },
  },
  {
    name: 'rollback_last_patch',
    description: 'Rollback the last applied patch',
    parameters: {
      type: 'object',
      properties: {
        dryRun: { type: 'boolean', default: false },
      },
    },
    async execute({ dryRun = false }) {
      return rollbackLastPatch(dryRun);
    },
  },
  {
    name: 'open_incident',
    description: 'Open a new incident for tracking',
    parameters: {
      type: 'object',
      properties: {
        complaint: { type: 'string' },
        severity: { type: 'string', enum: ['low', 'medium', 'high', 'critical'] },
        source: { type: 'string' },
      },
      required: ['complaint', 'severity'],
    },
    async execute({ complaint, severity, source }) {
      return openIncident(complaint, severity, source);
    },
  },
  {
    name: 'update_incident_phase',
    description: 'Update the current phase of an incident',
    parameters: {
      type: 'object',
      properties: {
        incidentId: { type: 'string' },
        phase: { type: 'integer' },
        notes: { type: 'string' },
      },
      required: ['incidentId', 'phase'],
    },
    async execute({ incidentId, phase, notes = '' }) {
      return updateIncidentPhase(incidentId, phase, notes);
    },
  },
];
```

---

## OpenAI API Integration

### Using Responses API with Background Mode

```javascript
// src/repaird/openai_integration.mjs
export class OpenAIResponses {
  constructor() {
    this.baseUrl = 'https://api.openai.com/v1/responses';
    this.apiKey = process.env.OPENAI_API_KEY;
  }

  async createTriageSupervisor(complaint, evidence) {
    const response = await fetch(this.baseUrl, {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${this.apiKey}`,
        'Content-Type': 'application/json',
        'OpenAI-Beta': 'responses=v1',
      },
      body: JSON.stringify({
        model: 'gpt-5.2-pro', // or other reasoning model
        input: {
          type: 'function_calling',
          complaint,
          evidence,
          tools: REPAIRD_TOOLS,
        },
        background: true, // critical for long-running diagnosis
        conversation: true, // maintain state across turns
        webhook: {
          url: 'http://localhost:19002/webhook/openai',
          events: ['response.completed', 'response.failed'],
        },
      }),
    });

    return response.json();
  }

  async createSpecWriter(diagnosis) {
    const response = await fetch(this.baseUrl, {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${this.apiKey}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        model: 'gpt-4o',
        input: {
          type: 'text',
          diagnosis,
          instructions: 'Convert diagnosis to Codex-ready patch spec with acceptance criteria and rollback instructions',
        },
        background: false, // specs are shorter
      }),
    });

    return response.json();
  }

  async createReviewer(codexReport, changedFiles, diffs) {
    const response = await fetch(this.baseUrl, {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${this.apiKey}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        model: 'gpt-4o',
        input: {
          type: 'text',
          codexReport,
          changedFiles,
          diffs,
          instructions: 'Review Codex output. Choose exactly one: ACCEPT_AND_VERIFY, PATCH_AGAIN, ROLLBACK, or ESCALATE_TO_HUMAN. If PATCH_AGAIN, include next_codex_instruction and why_previous_patch_was_insufficient.',
        },
        background: false,
      }),
    });

    return response.json();
  }
}
```

---

## Incident File Layout

### Exact Directory Structure

```
~/.openclaw/workspace/incidents/<incident-id>/
├── complaint.md                    # Original user complaint
├── snapshot/
│   ├── system.json                 # System state (PID, uptime, CPU, memory)
│   ├── config.json                 # OpenClaw config snapshot
│   ├── sessions.json               # Active/recent sessions
│   ├── logs_last_1000.txt          # Last 1000 log lines
│   ├── control_state.json          # control_state.json snapshot
│   └── gateway_pid.txt             # Gateway PID at time of incident
├── diagnosis_v1.json               # Triage supervisor output (round 1)
├── diagnosis_v2.json               # Triage supervisor output (round 2, if PATCH_AGAIN)
├── spec_v1.md                      # Spec Writer output (round 1)
├── spec_v2.md                      # Spec Writer output (round 2, if PATCH_AGAIN)
├── codex_run_1.json                # Codex execution result (round 1)
├── codex_run_2.json                # Codex execution result (round 2, if PATCH_AGAIN)
├── review_1.md                     # Reviewer output (round 1)
├── review_2.md                     # Reviewer output (round 2, if PATCH_AGAIN)
├── verify.json                     # Verification results
└── resolution.md                   # Final resolution notes
```

### Filenaming Conventions

- `diagnosis_v{n}.json` - v1, v2, v3... for each Triage round
- `spec_v{n}.md` - v1, v2, v3... for each Spec Writer round
- `codex_run_{n}.json` - run_1, run_2, run_3... for each Codex execution
- `review_{n}.md` - review_1, review_2, review_3... for each Reviewer round

---

## Reviewer Output Format

### After Every Codex Report

The reviewer must produce exactly one of these 4 decision types:

#### 1. ACCEPT_AND_VERIFY

```json
{
  "decision": "ACCEPT_AND_VERIFY",
  "confidence": 0.85,
  "verification_plan": [
    "Run all unit tests in modified files",
    "Check gateway health endpoint",
    "Verify no new errors in logs",
    "Test original complaint scenario"
  ],
  "rollback_steps": [
    "git checkout HEAD~1",
    "restart openclaw-gateway.service"
  ],
  "notes": "Fix appears complete. Proceeding to verification phase."
}
```

#### 2. PATCH_AGAIN (REQUIRED FIELDS)

```json
{
  "decision": "PATCH_AGAIN",
  "confidence": 0.70,
  "next_codex_instruction": "Add missing timeout handling for session bloat detection. Specifically, implement the timeout_ledger table and cron cleanup job as described in spec_v1.md section 3.2.",
  "why_previous_patch_was_insufficient": "The previous patch implemented the core logic but missed the timeout tracking component, which is required for proper session lifecycle management.",
  "acceptance_checks_for_next_round": [
    "New sessions timeout after 24h of inactivity",
    "timeout_ledger table exists and is populated",
    "Daily cleanup cron job runs successfully"
  ],
  "notes": "Core fix was good, but incomplete. Need to add timeout tracking."
}
```

#### 3. ROLLBACK

```json
{
  "decision": "ROLLBACK",
  "confidence": 0.95,
  "reason": "Patch introduced new bug: gateway crashes on restart",
  "rollback_command": "openclaw rollback last",
  "next_steps": [
    "Pause investigation",
    "Notify user of rollback",
    "Collect crash logs",
    "Re-evaluate diagnosis"
  ],
  "notes": "Critical regression detected. Rolling back immediately."
}
```

#### 4. ESCALATE_TO_HUMAN

```json
{
  "decision": "ESCALATE_TO_HUMAN",
  "confidence": 0.90,
  "reason": "Root cause unclear after 3 repair rounds",
  "summary": "Complaint: session bloat. Rounds attempted: 3. Latest diagnosis: memory leak in session manager. Evidence inconclusive.",
  "recommendations": [
    "Manual investigation of session.gc() implementation",
    "Check for external session storage (Redis/DB)",
    "Review recent code changes to session module"
  ],
  "artifacts_to_review": [
    "~/.openclaw/workspace/incidents/INC-2026-03-14-001/diagnosis_v3.json",
    "~/.openclaw/workspace/incidents/INC-2026-03-14-001/codex_run_3.json"
  ],
  "notes": "Need human intervention. Exhausted automated repair options."
}
```

---

## Trigger Specification

### Explicit Triggers

User commands that immediately open an incident:
- `/repair`
- `/incident`
- `/why-are-you-broken`
- `/diagnose`

Implementation:
```javascript
// src/repaird/triggers.mjs
export const EXPLICIT_TRIGGERS = ['/repair', '/incident', '/why-are-you-broken', '/diagnose'];

export function isExplicitTrigger(message) {
  return EXPLICIT_TRIGGERS.some(trigger => message.startsWith(trigger));
}
```

### Automatic Triggers

Keyword/rule-based detection:
```javascript
// src/repaird/auto_trigger.mjs
export const AUTOMATIC_TRIGGERS = [
  { keyword: 'forgot', severity: 'medium' },
  { keyword: 'lost', severity: 'medium' },
  { keyword: 'broken', severity: 'high' },
  { keyword: 'crash', severity: 'critical' },
  { keyword: 'timeout', severity: 'high' },
  { keyword: 'not working', severity: 'medium' },
  { keyword: 'wrong', severity: 'low' },
];

export function autoTriggerDetection(message) {
  const matches = AUTOMATIC_TRIGGERS.filter(t => 
    message.toLowerCase().includes(t.keyword)
  );
  
  if (matches.length === 0) {
    return null;
  }
  
  // Take highest severity match
  const highestSeverity = matches.reduce((max, t) => 
    getSeverityLevel(t.severity) > getSeverityLevel(max.severity) ? t : max
  );
  
  return {
    type: 'automatic',
    severity: highestSeverity.severity,
    keyword: highestSeverity.keyword,
  };
}
```

### Severity Scoring

```javascript
export const SEVERITY_LEVELS = {
  'low': 1,
  'medium': 2,
  'high': 3,
  'critical': 4,
};

export function shouldAutoOpenIncident(detection) {
  // Only auto-open for high/critical severity
  return SEVERITY_LEVELS[detection.severity] >= 3;
}
```

---

## Next Steps

1. **Implement systemd unit files** - Create `/etc/systemd/system/openclaw-repaird.service`
2. **Implement tool functions** - Create `src/repaird/tools.mjs` with all 16 tools
3. **Implement state machine** - Create `src/repaird/state_machine.mjs`
4. **Implement OpenAI integration** - Create `src/repaird/openai_integration.mjs`
5. **Implement containment** - Create `src/repaird/containment.mjs`
6. **Implement triggers** - Create `src/repaird/triggers.mjs`

**Priority order**: State machine → Tools → OpenAI integration → Containment → Triggers

---

*Status: draft (from RAW THREAD FULL lines 1-280). Critical missing piece identified: repaird must be separate service, not embedded in OpenClaw.*
