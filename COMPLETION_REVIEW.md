# COMPLETION_REVIEW.md

Apply this gate before declaring L2/L3/L4 tasks done.

## Required Checks
1. Artifact existence check
2. Tool-result sanity check
3. Task-specific verification
4. Blocker analysis when verification fails
5. One repair/retry cycle when plausible
6. Final concise report

For source-driven tasks, add:
7. Provenance check (source path used, fallback attempted/skipped with reason)
8. Source artifact check (`SOURCE_DOSSIER.md` or `RESEARCH_BUNDLE.md`)
9. Partial-completion disclosure when data access is blocked or rate-limited

## Verification Examples
- Software: build/test/lint/manual run as applicable.
- Retrieval/research: source exists, content matches request, blockers documented if partial.
- Writing: outline + draft + review pass + final artifact saved.

## Failure Rule
If verification fails, do not stop at apology.
Inspect errors, revise assumptions, attempt a materially different workaround when plausible, then report residual blocker.

## Multi-Critic Lightweight Pattern
For complex tasks, prefer a small critique loop:
- researcher/implementer/verifier, or
- draft/reviewer/synthesizer.

Keep ownership explicit and avoid duplicate assignments.

## Final Response Contract
Before marking done, state:
- what was attempted
- what is verified
- what remains unverified
