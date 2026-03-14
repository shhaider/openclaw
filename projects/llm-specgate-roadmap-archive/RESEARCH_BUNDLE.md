# RESEARCH BUNDLE

## Objective
- Decide how to convert statistical accessibility and promise/payoff detection into robust LLM-backed pipeline behavior, and determine the correct server-local baseline for continuing mirror work.

## Sources Queried
| family | connector | status | artifact |
|---|---|---|---|
| local codebase | shell/rg | complete | `/home/claw/clawcodex-mirror-specgate/skills/newsroom/content_v2/*` |
| local staging harness | shell/rg | complete | `/mnt/HC_Volume_104749342/openclaw-data/workers/clawcodex-staging/*` |
| project scaffold research | local docs | complete | `/home/claw/clawd/projects/llm-specgate-roadmap-archive/*` |

## Normalized Findings
- Existing prompts mention both review concerns, but only as soft guidance; they were not first-class pipeline artifacts.
- Reusing `copy_edit` and `architect_review` would be lower-plumbing, but would blur ownership and make failures harder to inspect.
- Hybrid specialist review is better than pure LLM review: deterministic heuristic + LLM judgment + merged artifact.
- Both `/home/claw/clawcodex` and `/home/claw/clawcodex-mirror-specgate` already share the strongest local product baseline commit `b70a8c2`.
- The staging worker tree is a stronger reference for autonomous-harness patterns, but not the mirror code baseline.

## Evidence Index
- raw/
- normalized/
- provenance.json

## Verification
- checks_run: targeted code inspection, test execution, live-review rerun with recheck
- unresolved: roadmap/spec-research lane and archive/transcript phase remain to be resumed after the mirror review-step work
