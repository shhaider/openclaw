# Team SoftSpot Claw — OpenClaw Development Roadmap

## Mission
Port SoftSpot multi-team orchestration into OpenClaw natively. Make Claude the lead orchestrator INSIDE OpenClaw. Harden OpenClaw for production autonomous operation.

## NEW EPIC: OC-EPIC-SS — SoftSpot Architecture Integration
Priority: CRITICAL (before all other epics)
Goal: Implement the SoftSpot bridge queue/worker/team system as a native OpenClaw extension.

### Sprint 0 — Mobilization (current)
- Import epic/story pack into project tracking
- Map OpenClaw extension architecture
- Define team/queue/worker data model
- Create softspot-integration extension skeleton
- Wire evidence fields and sprint board

### Sprint 1 — Truth Surface + SoftSpot Extension Foundation
- OC-1: Build runtime and version inventory (3 pts)
- OC-2: Build integration and channel inventory (3 pts)
- OC-3: Build working-vs-broken workflow matrix (5 pts)
- OC-4: Publish truthful status command (5 pts)
- OC-5: Create baseline smoke suite (5 pts)
- OC-10: Pin runtime versions (3 pts)
- OC-11: Add config schema gate (5 pts)
- OC-SS-1: Create SoftSpot extension skeleton with team registry (5 pts)
  - Register extension via OpenClaw Plugin SDK
  - Expose tools: softspot_submit, softspot_status, softspot_result
  - Team config stored in extension state

### Sprint 2 — Config Stability + Task Queue
- OC-12: Atomic config writes and rollback (5 pts)
- OC-13: Serialize config writers (3 pts)
- OC-14: Harden watchdog (5 pts)
- OC-20: Owner-channel contract (5 pts)
- OC-21: Send/receive probes (5 pts)
- OC-30: Model-role policy (3 pts)
- OC-31: Route decision logging (3 pts)
- OC-33: API-first safety guard (3 pts)
- OC-SS-2: Implement task queue lifecycle in extension (5 pts)
  - inbox → active → outbox → archive
  - Task state persistence (task.json, status.json, result.json)
  - Use sessions_spawn for task execution

### Sprint 3 — Memory + Worker Orchestration
- OC-22: Missed-message recovery ledger (5 pts)
- OC-23: Duplicate/stall handling (3 pts)
- OC-32: Provider timeout/auth fallback (5 pts)
- OC-40: Memory lane map (3 pts)
- OC-41: Working-state checkpoints (5 pts)
- OC-42: Memory router logs (3 pts)
- OC-80: Unified trace schema (3 pts)
- OC-81: Incident artifact pipeline (5 pts)
- OC-SS-3: Implement multi-team worker orchestration (8 pts)
  - Team isolation (separate workspaces per team)
  - Parallel execution with sessions_spawn maxSpawnDepth:2
  - Worker polling and task pickup
  - Learnings injection into every spawn

### Sprints 4-9 — Per original OpenClaw roadmap
(Continuity, execution ledger, departmental lanes, review councils, dashboards, upstream intelligence, soak testing, company mode)

## Acceptance Criteria for SoftSpot Integration
- All 5 SoftSpot team equivalents run inside OpenClaw
- Claude operates as lead orchestrator within OpenClaw sessions
- No external bridge required for team communication
- Task queue lifecycle fully managed by OpenClaw extension
- Learnings/memory system uses OpenClaw memory lanes
- Merge orchestration automated within OpenClaw

## Sprint Dependencies
OC-SS-1 depends on: OC-1 (runtime inventory)
OC-SS-2 depends on: OC-SS-1, OC-11 (config schema)
OC-SS-3 depends on: OC-SS-2, OC-41 (checkpoints), OC-80 (trace schema)
