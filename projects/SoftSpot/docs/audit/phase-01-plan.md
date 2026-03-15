# Phase 1 — Baseline, inventory, and gap map for SoftSpot/ClawCodex

## General rules for this audit
- You are auditing, not doing a broad refactor.
- Prefer exposing bugs over redesigning architecture.
- Make the smallest code changes necessary to create audit harnesses, assertions, or tests.
- Do not silently "fix and move on." Every discovered issue must be recorded.
- Separate:
  1) confirmed bug
  2) likely bug / suspicious logic
  3) missing test / missing invariant
  4) architectural risk
- Stop at the end of the phase even if you see more work to do.
- For every phase, produce:
  - a concise summary
  - exact commands run
  - changed files
  - findings grouped by severity
  - what remains unknown
  - recommendation for the next phase
- Prefer deterministic local tests using temp DBs, dry-run modes, mocks, and seeded fixtures.
- Do not introduce internet-dependent tests.
- Do not delete existing tests.
- Do not weaken assertions just to make tests pass.
- Any fallback behavior around LLMs must be treated as a potential bug surface, not assumed correct.

## Mission for Phase 1

Build the most accurate possible baseline of what exists today, what is already tested, what is not tested, what the critical bug surfaces are, and where the highest-probability logical inconsistencies live.

**DO NOT do a broad fix pass in this phase.**

---

## Team Assignment: Parallel Execution

**Teams 1-7 running in parallel:**
- **Team 1 (Repo Inventory)**: Enumerate all subsystems, entrypoints, test surfaces
- **Team 2 (Test Baseline)**: Run existing tests, capture pass/fail/duration/flakiness
- **Team 3 (Loop/Polling Audit)**: Find all loops, polling paths, retry logic
- **Team 4 (Fallback Path Audit)**: Find all .catch(), try-catch, fallback paths
- **Team 5 (LLM Call Site Audit)**: Enumerate all LLM calls, wrappers, gateways
- **Team 6 (State Machine Audit)**: Enumerate workflow transitions, approval gates
- **Team 7 (Auth/Tenant Audit)**: Find all role/permission/tenant checks

---

## Tasks

### Task 1: Repo Inventory

**Teams**: Team 1 (primary), all teams (contribute)

**Objectives:**
1. Enumerate all major subsystems and their entrypoints
2. Enumerate all test surfaces and how they are run
3. Enumerate all directories that contain executable logic
4. Enumerate all places where state is persisted:
   - DB files
   - artifact directories
   - local storage / session storage
   - config/env driven state
5. Enumerate all places where external side effects happen:
   - LLM calls
   - filesystem writes
   - publish actions
   - webhook delivery
   - schedules
   - backups/restore
   - auth/session writes

**Deliverables:**
- `docs/audit/phase-01-inventory.md` - Complete system inventory
- `scripts/audit/inventory.js` - Script to regenerate inventory
- `docs/audit/phase-01-test-matrix.md` - Test surface coverage matrix

**Commands to run:**
```bash
# Run from softspot repo root
find . -type f \( -name "*.js" -o -name "*.ts" -o -name "*.tsx" -o -name "*.py" \) ! -path "*/node_modules/*" ! -path "*/.git/*" | wc -l
find . -type f -name "package.json" | head -5
find . -type f -name "pyproject.toml" | head -5
find . -type f -name "jest.config*" -o -name "pytest.ini" -o -name "setup.py"
grep -r "callGatewayLLM\|openai\|anthropic\|gemini\|deepseek" --include="*.js" --include="*.ts" | head -50
grep -r "localStorage\|sessionStorage" --include="*.js" --include="*.ts"
grep -r "DB\|sqlite\|database" --include="*.js" --include="*.ts" --include="*.py" | head -30
```

---

### Task 2: Test Baseline

**Teams**: Team 2 (primary)

**Objectives:**
1. Run every existing test surface you can find
2. Capture:
   - pass/fail
   - duration
   - flaky behavior
   - setup blockers
   - which suites are not included by the top-level test command
3. At minimum investigate:
   - root tests
   - UI-server tests
   - UI Playwright tests
4. If a suite cannot run, do not skip silently; document exactly why

**Deliverables:**
- `docs/audit/phase-01-test-baseline.md` - Test baseline report
- `docs/audit/phase-01-gap-matrix.md` - Coverage gap matrix
- `scripts/audit/run-all-tests.sh` - Script to run all test suites

**Commands to run:**
```bash
# Check package.json for test scripts
cat package.json | grep -A 10 '"scripts"'

# Run all tests
npm test 2>&1 | tee logs/test-run-$(date +%Y%m%d-%H%M%S).log

# Check for test commands
cat jest.config.cjs
cat jest.config.js
cat pytest.ini
cat setup.py

# Run specific test suites
npm test -- --coverage 2>&1 | tee logs/coverage-$(date +%Y%m%d-%H%M%S).log

# Check if any tests are skipped
grep -r "test.skip\|it.skip\|describe.skip" --include="*.test.js" --include="*.spec.js"
```

---

### Task 3: Bug-Surface Inventory

**Teams**: Teams 3, 4, 5, 6, 7 (parallel)

**Objectives:**
Create a structured inventory of:
- all loops and polling paths
- all retry-like paths
- all .catch(...) fallback paths
- all direct or indirect LLM call sites
- all workflow transitions
- all approval gates
- all role/permission checks
- all tenant-scoped reads/writes
- all artifact writers/readers
- all publisher flows
- all webhook flows
- all schedule/manual-run flows

**Deliverables:**
- `scripts/audit/loops-and-retries.js` - Find all loops
- `scripts/audit/fallback-paths.js` - Find all .catch() and try-catch
- `scripts/audit/llm-calls.js` - Enumerate all LLM calls
- `scripts/audit/workflow-transitions.js` - Enumerate state machine transitions
- `scripts/audit/auth-tenant-checks.js` - Enumerate auth/tenant checks
- `docs/audit/phase-01-bug-surface.md` - Consolidated bug surface inventory

**Commands to run:**
```bash
# Find all loops
grep -rE "(while\s*\(|for\s*\(|for\s*\(\s*;|setInterval|\.every)" --include="*.js" --include="*.ts" | grep -v node_modules | wc -l

# Find all fallback paths
grep -rE "\.catch\s*\(|try\s*\{|except\s+:" --include="*.js" --include="*.ts" --include="*.py" | wc -l

# Find all LLM calls
grep -rE "(callGatewayLLM|openai\.|anthropic\.|gemini\.|deepseek\.)" --include="*.js" --include="*.ts" | wc -l

# Find all workflow/state machine code
find . -type f \( -name "*workflow*" -o -name "*state*" -o -name "*machine*" \) ! -path "*/node_modules/*"
```

---

### Task 4: Coverage Gap Map

**Teams**: All teams (contribute to shared matrix)

**Objectives:**
Produce a matrix with columns:
- subsystem
- what exists
- what is currently tested
- what is not tested
- likely failure modes
- severity
- candidate phase to address it

**Deliverables:**
- `docs/audit/phase-01-gap-matrix.md` - Coverage gap matrix (Excel-like format in Markdown)
- `scripts/audit/gap-matrix-generator.js` - Script to auto-generate gap matrix from inventory

**Format:**
```markdown
| Subsystem | What Exists | Currently Tested | Not Tested | Likely Failure Modes | Severity | Candidate Phase |
|-----------|-------------|------------------|------------|---------------------|----------|----------------|
| Newsroom Pipeline | Full workflow engine | 3/12 stages | 9 stages | Invalid state transitions | HIGH | Phase 3 |
| LLM Gateway | Wrapper with retries | 0/100% | All | Silent failures, infinite retries | CRITICAL | Phase 5 |
| ... | ... | ... | ... | ... | ... | ... |
```

---

### Task 5: Minimal Audit Scaffolding

**Teams**: Team 1 (primary), all teams (contribute)

**Objectives:**
Add only non-invasive audit helpers:
- scripts/audit/run-all-tests.sh or equivalent
- scripts/audit/inventory.js to print:
  - LLM call sites
  - loop/polling sites
  - fallback/catch sites
  - route definitions
  - state-machine stages
- optional grep/AST-based audit scripts for:
  - callGatewayLLM(
  - fetch(
  - setTimeout(
  - setInterval(
  - while (
  - for (;;)
  - .catch(
  - localStorage
  - tenant_id
  - /api/
- Do not change runtime behavior except for harmless instrumentation or audit scripts

**Deliverables:**
- `scripts/audit/` directory with all audit scripts
- `scripts/audit/inventory.js`
- `scripts/audit/run-all-tests.sh`
- `scripts/audit/audit-helpers.js` - AST-based finders

---

### Task 6: First-Pass Findings

**Teams**: All teams (contribute findings)

**Objectives:**
Specifically look for likely issues in these categories:
- things that should be there but are missing
- things that are there but should not be
- loops that may never converge
- loops that have no progress assertion
- retries without clear caps
- fallback paths that can mask real failures
- DB/artifact references that may drift
- root CI that likely misses UI-server or UI suites
- state transitions that depend on data not fully asserted
- role or tenant checks that may only be partially covered
- UI polling or refresh logic that could spin, stall, or misreport success

**Deliverables:**
- `docs/audit/phase-01-findings.md` - Findings grouped by severity and confidence
- `docs/audit/phase-01-concerns.md` - List of suspicious logic needing investigation
- `docs/audit/phase-01-missing-invariants.md` - List of missing assertions

**Format:**
```markdown
## CRITICAL (Requires immediate attention)
1. **No retry cap in LLM gateway** - Found in `src/gateway/llm.js:45-120`
   - Evidence: `while (attempts < MAX) { retry(); }` with no MAX defined
   - Impact: Can cause infinite loops
   - Confidence: HIGH
   - Recommendation: Add MAX_ATTEMPTS = 5 cap

2. **Missing tenant_id check in /api/publish** - Found in `src/api/publish.js`
   - Evidence: No tenant_id validation before publishing
   - Impact: Potential cross-tenant data leakage
   - Confidence: MEDIUM
   - Recommendation: Add tenant_id validation
```

---

### Task 7: Deliverables Summary

**Final deliverables for Phase 1:**
- `docs/audit/phase-01-baseline.md` - Complete baseline report
- `docs/audit/phase-01-gap-matrix.md` - Coverage gap matrix
- `docs/audit/phase-01-findings.md` - Findings grouped by severity
- `docs/audit/phase-01-inventory.md` - System inventory
- `docs/audit/phase-01-test-matrix.md` - Test coverage matrix
- `docs/audit/phase-01-bug-surface.md` - Bug surface inventory
- `scripts/audit/` - All audit helper scripts
- `scripts/audit/inventory.js` - Inventory generator
- `scripts/audit/run-all-tests.sh` - Test runner

---

### Task 8: Required Output Format

**Final response must include:**

1. **Executive Summary** (1-2 paragraphs)
2. **Commands Run** (exact commands executed)
3. **Suites That Passed** (list)
4. **Suites That Failed or Were Blocked** (list with reasons)
5. **Inventory Summary** (key subsystems found)
6. **Top 15 Findings** (ranked by severity and confidence)
7. **Exact Files Changed** (list of all modified/created files)
8. **Recommended Scope for Phase 2** (what to tackle next)

---

## Important Constraints

- **No big refactors**
- **No dependency churn unless absolutely required for audit execution**
- **No speculative fixes hidden inside unrelated edits**
- **Stop after Phase 1**

---

## Execution Plan

### Phase 1 Timeline (Estimates)
- **Hours 1-4**: Repo inventory (Team 1)
- **Hours 4-8**: Test baseline (Team 2)
- **Hours 8-16**: Bug-surface inventory (Teams 3-7 parallel)
- **Hours 16-20**: Coverage gap map (All teams)
- **Hours 20-24**: Audit scaffolding (Team 1)
- **Hours 24-32**: First-pass findings (All teams)
- **Hours 32-36**: Consolidation and deliverables (All teams)

**Total: ~36 hours of work**

### Team Coordination
- Use `project_tasks/inbox/` for assigning specific sub-tasks
- Use `project_tasks/active.md` to track progress
- Use `docs/audit/phase-01-findings.md` as shared findings repository
- Hold check-ins at hours 4, 8, 16, 24, 32

---

## Start Command

```bash
# From softspot repo root
cd /home/claw/clawd/projects/SoftSpot
./scripts/audit/run-all-audits.sh
```

This single command should:
1. Spawn Teams 1-7 in parallel
2. Run all audit tasks
3. Consolidate findings into `docs/audit/phase-01-findings.md`
4. Generate all deliverables
5. Create `docs/audit/phase-01-summary.md` with the required output format

---

## Next Phase Recommendation

After Phase 1 completes, Phase 2 should focus on:
- **Static architecture and spec integrity sweep**
- Add custom Semgrep rules for architectural violations
- Implement invariant checks
- Create state machine assertions
- Begin fixing CRITICAL and HIGH severity findings

---

## End of Phase 1 Spec
