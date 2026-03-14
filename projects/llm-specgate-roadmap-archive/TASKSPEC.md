# TASKSPEC

## Objective
- Extend the newsroom/content_v2 software pipeline in the sandbox mirror so statistical accessibility and promise/payoff review become reliable LLM-backed stages, then continue the broader software pipeline program: merge the best server-local baseline into the mirror, add a spec-researcher lane for under-specified upgrade work, integrate roadmap state into project management, and resume autonomous GUI/product testing before shifting to the separate content-archive/transcript project.

## Deliverables
- LLM-backed `stat_accessibility_review` and `promise_payoff_review` steps in `/home/claw/clawcodex-mirror-specgate/skills/newsroom/content_v2/`
- Specialist prompts/spec for those review steps, with model-tier rationale and deterministic fallback/audit behavior preserved where useful
- Regression tests and verification evidence for the new review stages
- Baseline-merge plan for bringing the best confirmed server-local newsroom state into the mirror safely
- Roadmap/spec-research integration plan and initial implementation where feasible in this turn

## Constraints
- Work in staging/sandbox repos only
- Do not assume `origin/main` is authoritative if server-local verified state is newer
- Preserve the existing bridge/harness/task systems rather than replacing them
- Keep the archive/transcript phase separate until the software-pipeline phase is materially advanced

## Assumptions
- `/home/claw/clawcodex-mirror-specgate` remains the active sandbox mirror for newsroom pipeline work
- `/mnt/HC_Volume_104749342/openclaw-data/workers/clawcodex-staging` is the stronger server-local baseline for autonomous-harness patterns
- The archive/transcript work will reuse existing transcript artifacts and capability discovery already found on the host

## Risk Class
- Two-way / One-way: Two-way for mirror/spec work; one-way for any baseline merge into the mirror until verified
- Notes: main risks are prompt-step complexity explosion, integrating the wrong local baseline, and mixing software-pipeline work with the archive program too early

## Required Capabilities
- capability_group: newsroom pipeline editing and local test execution
- availability_check: available
- capability_group: server-local baseline inspection
- availability_check: available
- capability_group: transcript/archive capability discovery
- availability_check: partially available; deferred to phase 2

## Source Task (if applicable)
- Source Task: no
- Source Family: user-directed software pipeline remediation followed by archive/transcript program
- Preferred Path: finish mirror pipeline work first, then start archive system from existing host capabilities and transcript corpus
- Fallback Path: if full merge/roadmap automation is too large for one turn, land the LLM review steps plus the merge/spec for the next bounded cycle
- Provenance Artifact: user thread + local project scaffold

## Modules / Work Graph
- module_id: newsroom-llm-review-steps
  - owner: main rollout
  - inputs: mirror `phase_handlers.js`, `manifest.js`, `config.yaml`, agent specs, remediation spec
  - outputs: new review handlers/prompts/tests
  - verifier: targeted `node --test` + module load
- module_id: server-local-baseline-merge
  - owner: explorer + main rollout
  - inputs: `/home/claw/clawcodex`, `/home/claw/clawcodex-mirror-specgate`, staging findings
  - outputs: merge decision and safe integration path
  - verifier: git ancestry/diff inspection
- module_id: roadmap-and-spec-research-lane
  - owner: main rollout
  - inputs: roadmap copies, clawd task system, software engine docs
  - outputs: integration plan and initial implementation if feasible
  - verifier: task artifacts + tests where applicable

## Acceptance Checks
- check_1: new LLM review stages are present in manifest/router/handlers and are exercised by tests
- check_2: model-tier and prompt decisions are documented with rationale
- check_3: official-image baseline is chosen from server-local verified state, not just remote refs
- check_4: software phase remains separated from the archive/transcript phase in execution order

## Rollback Plan
- rollback_step_1: revert mirror-repo edits in the feature branch/worktree only
- rollback_step_2: do not merge server-local baseline changes into the mirror until tests pass and diff is reviewed

## Open Questions / Blockers
- How much of the roadmap/spec-research integration is feasible in this turn after the review-step work lands
- Which existing local newsroom changes from `/home/claw/clawcodex` should be folded into the mirror immediately versus documented for later merge

## Optional Writing Fields
- Audience: internal software pipeline operator
- Style/Tone: precise, implementation-focused
- Output Format: code + spec + verification artifacts
