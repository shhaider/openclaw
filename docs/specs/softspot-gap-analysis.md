# SoftSpot Spec Gap Analysis

## Executive Summary

This document compares three views of SoftSpot development infrastructure:
1. **Original Specs** - What was specified in the conversation log (softspot_v1_specs.txt)
2. **Phase 0 Specs** - What was formalized in docs/specs/phase-0-autonomous-setup.md
3. **Current SoftSpot State** - What actually exists in /home/claw/clawd/extensions/softspot/

## Three-Way Comparison Matrix

| Component | Original Specs | Phase 0 Specs | Current SoftSpot | Gap Status |
|-----------|---------------|---------------|------------------|------------|
| **AGENTS.md** | Required at repo root | Required at repo root | ✅ EXISTS at `/home/claw/clawd/AGENTS.md` | ✅ COMPLETE |
| **project_memory/** | Required structure | Required structure | ⚠️ PARTIAL: exists but wrong structure | ❌ GAP |
| **project_tasks/** | Required structure | Required structure | ⚠️ PARTIAL: exists but minimal | ❌ GAP |
| **harness/** | Config + scripts | Config + scripts | ❌ MISSING | ❌ GAP |
| **scripts/agent/** | Bootstrap, run_cycle, run_tests, etc. | Bootstrap, run_cycle, run_tests, etc. | ❌ MISSING | ❌ GAP |
| **scripts/ops/** | Health monitoring | Health monitoring | ❌ MISSING | ❌ GAP |
| **audit_cases/** | 4 discovery lanes | 4 discovery lanes | ❌ MISSING | ❌ GAP |
| **docs/agent/** | Environment report, runbook | Environment report, runbook | ❌ MISSING | ❌ GAP |
| **Bounded cycle config** | MAX_FILES_CHANGED_DEV=8, MAX_LINES_CHANGED_DEV=400 | Same defaults | ❌ NOT IMPLEMENTED | ❌ GAP |
| **Bug discovery engine** | 4 lanes with invariants | 4 lanes with invariants | ❌ NOT IMPLEMENTED | ❌ GAP |
| **Staging workspace** | Separate from prod | Separate from prod | ⚠️ PARTIAL: softspot exists but unclear if staging | ❌ GAP |
| **Memory file structure** | INDEX, architecture, decisions, lessons, bugs, experiments, system_map | Same structure | ❌ MISSING (only baselines/, experiments/, goal_anchor.md exist) | ❌ GAP |
| **Task file structure** | active.md, backlog.md, blocked.md, inbox/, outbox/, archive/, templates/ | Same structure | ❌ MISSING (only outbox/ exists) | ❌ GAP |

## Detailed Gap Analysis

### 1. Memory System Gap

**Original Spec:**
```
project_memory/
  INDEX.md
  architecture.md
  decisions.md
  lessons.md
  bugs.md
  experiments.md
  system_map.md
  summaries/latest.md
```

**Phase 0 Spec:**
Same as original.

**Current SoftSpot:**
```
project_memory/
  baselines/
  experiments/
  goal_anchor.md
```

**Gap:**
- ❌ Missing INDEX.md
- ❌ Missing architecture.md
- ❌ Missing decisions.md
- ❌ Missing lessons.md
- ❌ Missing bugs.md
- ❌ Missing system_map.md
- ❌ Missing summaries/latest.md
- ⚠️ baselines/ is not in spec (might be old OpenClaw structure)
- ⚠️ goal_anchor.md is not in spec (might be OpenClaw artifact)

**Action Required:**
Migrate from OpenClaw-style memory to SoftSpot-style memory structure.

### 2. Task System Gap

**Original Spec:**
```
project_tasks/
  active.md
  backlog.md
  blocked.md
  inbox/
  outbox/
  archive/
  templates/
    course_correction.md
    task.md
    bug.md
```

**Phase 0 Spec:**
Same as original.

**Current SoftSpot:**
```
project_tasks/
  outbox/
```

**Gap:**
- ❌ Missing active.md
- ❌ Missing backlog.md
- ❌ Missing blocked.md
- ❌ Missing inbox/
- ❌ Missing archive/
- ❌ Missing templates/
- ⚠️ outbox/ exists but likely not used

**Action Required:**
Create full task system structure with templates.

### 3. Harness Infrastructure Gap

**Original Spec:**
- Bounded dev cycle with config
- Max files/lines before tests
- Mandatory testing gates
- Fix loop with MAX_FIX_ATTEMPTS

**Phase 0 Spec:**
- `harness/config.env` with defaults
- `harness/prompts/` with templates
- `scripts/agent/run_cycle.sh`
- `scripts/agent/run_tests.sh`
- `scripts/agent/run_discovery.sh`
- `scripts/agent/write_report.sh`
- Locking mechanism (flock)

**Current SoftSpot:**
- ❌ No harness/ directory
- ❌ No scripts/agent/ directory
- ❌ No bounded cycle config
- ❌ No mandatory testing gates

**Action Required:**
Create harness infrastructure from scratch.

### 4. Bug Discovery Engine Gap

**Original Spec:**
4 discovery lanes with:
- Adversarial fixtures
- Invariant checks
- Repro reducer
- Failure-to-task pipeline

**Phase 0 Spec:**
- `audit_cases/` with 4 subdirectories
- Detection scripts
- Invariant definitions
- Failure protocol

**Current SoftSpot:**
- ❌ No audit_cases/ directory
- ❌ No detection scripts
- ❌ No invariant checks
- ❌ No failure protocol

**Action Required:**
Build bug discovery engine from scratch.

### 5. Health Monitoring Gap

**Original Spec:**
- Separate cron for health monitoring
- CPU, RAM, disk, inode, load, mounts, services
- Output to health status file

**Phase 0 Spec:**
- `scripts/ops/` with 8 monitoring scripts
- Cron entries
- `harness/state/health_latest.md`

**Current SoftSpot:**
- ❌ No health monitoring scripts
- ❌ No cron entries
- ❌ No health status file

**Action Required:**
Create health monitoring infrastructure.

### 6. Staging Environment Gap

**Original Spec:**
- Separate staging clone from production
- Separate DB, artifacts, logs
- Never touch production paths

**Phase 0 Spec:**
- Stage 0: Discovery and safe workspace
- If current directory is live repo, create staging clone
- Prefer attached storage for staging

**Current SoftSpot:**
- ⚠️ `/home/claw/clawd/extensions/softspot/` exists
- ❓ Unclear if this is staging or production
- ❓ No explicit separation documented

**Action Required:**
Clarify staging vs production separation.

### 7. Codex Native Components Gap

**Original Spec:**
- AGENTS.md (Codex-native)
- Skills for repeatable procedures
- MCP servers for tools
- codex exec for cron

**Phase 0 Spec:**
- AGENTS.md at repo root
- Skills (optional, if reduce complexity)
- MCP (optional, if reduce complexity)
- codex exec in run_cycle.sh

**Current SoftSpot:**
- ✅ AGENTS.md exists (but at /home/claw/clawd/, not at softspot repo root)
- ❓ Unclear if Codex skills configured
- ❓ Unclear if MCP configured
- ❓ Unclear if codex exec used

**Action Required:**
Verify Codex-native setup and configure if missing.

## Critical Gaps (Must Fix Before Autonomy)

### 🔴 CRITICAL - Memory System
The entire autonomous loop depends on project_memory/. Current structure is OpenClaw-compatible but not SoftSpot-compatible.

**Impact:** High - Autonomous agent cannot learn or track decisions.

### 🔴 CRITICAL - Task System
No active.md means agent has no "what to do next".

**Impact:** High - Agent has no direction.

### 🔴 CRITICAL - Harness Scripts
No run_cycle.sh means no bounded dev cycle.

**Impact:** High - Cannot run autonomous cycles.

### 🔴 CRITICAL - Bug Discovery
No discovery engine means no adversarial testing.

**Impact:** Medium - Can still develop, but no safety net.

### 🟡 MEDIUM - Health Monitoring
Can still work without separate health monitoring, but risk of resource exhaustion.

**Impact:** Medium - System could become unresponsive.

### 🟡 MEDIUM - Staging Environment
Unclear if softspot is staging or production.

**Impact:** Medium - Risk of accidentally modifying production.

## Missing from Phase 0 Specs (That Were in Original)

After comparing Phase 0 specs to original specs, Phase 0 is actually **complete** relative to original. No significant gaps found.

Phase 0 correctly captured:
- All memory file structure
- All task file structure
- All harness scripts
- All discovery lanes
- All health monitoring scripts
- All config defaults
- All safety gates
- All course correction protocols

## Current State Summary

**What exists:**
- AGENTS.md at /home/claw/clawd/ (not at softspot repo root)
- project_memory/ (OpenClaw-style, needs migration)
- project_tasks/ (minimal, needs full structure)
- softspot repo at /home/claw/clawd/extensions/softspot/

**What's missing:**
- Full project_memory/ structure (7 files)
- Full project_tasks/ structure (7 components)
- harness/ directory with config and scripts
- scripts/agent/ directory with 10 scripts
- scripts/ops/ directory with 8 scripts
- audit_cases/ directory with 4 subdirectories
- docs/agent/ directory with environment.md and runbook.md
- Bounded cycle config (max files/lines, max fix attempts)
- Bug discovery engine with 4 lanes
- Health monitoring with 8 scripts
- Clear staging vs production separation

## Recommendations

### Immediate (Phase 1)
1. **Migrate memory system** - Create full project_memory/ structure
2. **Create task system** - Create full project_tasks/ structure
3. **Clarify staging** - Confirm softspot is staging, not production

### Short-term (Phase 2)
4. **Create harness** - Build harness/ and scripts/agent/
5. **Implement bounded cycle** - Configure max files/lines
6. **Add mandatory tests** - Integrate with existing test suite

### Medium-term (Phase 3)
7. **Build bug discovery** - Implement 4 discovery lanes
8. **Add health monitoring** - Create 8 monitoring scripts
9. **Enable cron** - Start with conservative intervals

### Long-term (Phase 4)
10. **Add Codex skills** - Convert repeatable procedures to skills
11. **Configure MCP** - Add MCP servers if they reduce complexity
12. **Enable multi-agent** - If Codex multi-agent reduces complexity

## Conclusion

**Gap Status:** ❌ SIGNIFICANT GAPS EXIST

The original specs and Phase 0 specs are comprehensive and well-aligned. However, the current SoftSpot state is missing critical infrastructure to support autonomous development:

- Memory system needs migration (7 files missing)
- Task system needs creation (6 components missing)
- Harness infrastructure needs building (10+ scripts missing)
- Bug discovery needs implementation (4 lanes missing)
- Health monitoring needs creation (8 scripts missing)

**Recommendation:** Follow the phased implementation plan in Phase 0 specs, starting with Stage 0 (Discovery and Safe Workspace) to clarify staging vs production, then proceed through all 5 stages.

This is not a "quick fix" - it's a complete infrastructure build. Expect 2-4 weeks of focused work to implement all components and reach Phase 0 completion.
