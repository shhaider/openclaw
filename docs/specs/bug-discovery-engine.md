# Bug Discovery Engine Specification

## Overview

The Bug Discovery Engine (BDE) continuously generates adversarial test cases, runs them against the SoftSpot pipeline, detects invariant violations, minimizes reproducible failure cases, and feeds failures back into the development loop as concrete tasks.

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                    BUG DISCOVERY ENGINE                          │
│                                                                  │
│  ┌──────────────────┐    ┌──────────────────┐                  │
│  │  Synthetic Case  │───▶│  Invariant       │                  │
│  │  Generator       │    │  Checker         │                  │
│  └──────────────────┘    └──────────────────┘                  │
│           │                       │                            │
│           ▼                       ▼                            │
│  ┌──────────────────────────────────────────────┐             │
│  │         Adversarial Fixtures Storage         │             │
│  │         /audit_cases/                        │             │
│  └──────────────────────────────────────────────┘             │
│           │                       │                            │
│           ▼                       ▼                            │
│  ┌──────────────────┐    ┌──────────────────┐                  │
│  │  Repro Reducer   │    │  Failure         │                  │
│  │  (minimize)      │    │  Record          │                  │
│  └──────────────────┘    └──────────────────┘                  │
│           │                       │                            │
│           └───────────┬───────────┘                            │
│                       ▼                                        │
│         ┌──────────────────────────┐                          │
│         │  Task Memory Update      │                          │
│         │  project_tasks/inbox/    │                          │
│         │  project_memory/bugs.md  │                          │
│         └──────────────────────────┘                          │
└─────────────────────────────────────────────────────────────────┘
```

## Discovery Lanes

### 1. Reasoning Checker Adversarial (reasoning_checker_adversarial)

**Objective:** Test the adversarial logic checker that validates draft sections against source-grounded context.

#### Test Cases

1. **Wrong Section-Card Match via Fuzzy Title Similarity**
   - Input: Section title that almost matches wrong card
   - Expected: Reject ambiguous match or require exact mapping
   - Bug: Checker critiques using wrong card's sources

2. **Missing or Ambiguous Headings**
   - Input: Draft without clear ## headings
   - Expected: Graceful handling or rejection
   - Bug: Silent failure or incorrect section extraction

3. **Deploy Item/Source ID Mismatches**
   - Input: Card with [V##] IDs pointing to non-existent ledger entries
   - Expected: Rejection or warning
   - Bug: Checker proceeds with missing context

4. **Semantically Unrelated Ledger Entry**
   - Input: Source ledger entry exists but is unrelated to section
   - Expected: Identify semantic mismatch
   - Bug: Checker accepts unrelated source

5. **False Positive Critique**
   - Input: Valid section with correct source grounding
   - Expected: No critique or only minor suggestions
   - Bug: Checker flags correct content as error

6. **False Negative Miss**
   - Input: Section with severe contradiction in provided context
   - Expected: Identify and flag contradiction
   - Bug: Checker misses obvious error

7. **Hallucinated Source Issue**
   - Input: Section with no actual source problem
   - Expected: No critique
   - Bug: Checker invents source issues not present in context

8. **Domain Transfer Detection**
   - Input: Claims transferring knowledge between domains incorrectly
   - Expected: Identify domain transfer error
   - Bug: Misses domain transfer

#### Invariants

- [ ] Every draft section maps to exactly one intended card
- [ ] Every cited V-id resolves to a real source ledger entry
- [ ] Reasoning checker only critiques claims grounded in provided context
- [ ] Checker does not use model priors when context is provided
- [ ] Checker identifies all contradictions in context bundle
- [ ] Checker does not hallucinate issues not present in context

#### Adversarial Fixture Format

```json
{
  "id": "BDE-2026-03-14-001",
  "lane": "reasoning_checker_adversarial",
  "case_type": "wrong_section_card_match",
  "description": "Section title matches wrong card via fuzzy similarity",
  "input": {
    "section_text": "...",
    "section_heading": "Similar Title...",
    "section_card": {
      "title": "Slightly Different Title",
      "deploy_items": ["[V1]", "[V2]"],
      "source_ledger_refs": ["V1", "V2"]
    },
    "source_ledger": [
      {"id": "V1", "content": "..."},
      {"id": "V2", "content": "..."}
    ]
  },
  "expected_behavior": "Reject match or require exact ID mapping",
  "actual_behavior": "Critiqued using V1, V2 sources",
  "severity": "high",
  "confidence": "high",
  "minimized_repro": "audit_cases/reasoning/BDE-2026-03-14-001.json"
}
```

### 2. Meaning Preservation Regression (meaning_preservation_regression)

**Objective:** Verify all editorial transformations preserve factual content exactly.

#### Test Cases

1. **Number Preservation**
   - Input: Draft with specific numbers (dates, counts, percentages)
   - Transformation: Voice edit, surface edit, rewrite
   - Expected: All numbers identical
   - Bug: Numbers changed without permission

2. **Date Preservation**
   - Input: Draft with specific dates (YYYY-MM-DD, relative dates)
   - Transformation: Any editorial pass
   - Expected: All dates identical
   - Bug: Dates shifted or reformatted incorrectly

3. **Name Preservation**
   - Input: Draft with person names, organization names
   - Transformation: Any editorial pass
   - Expected: All names identical (spelling, form)
   - Bug: Names altered, shortened, or expanded

4. **Institution Preservation**
   - Input: Draft with institutional affiliations
   - Transformation: Any editorial pass
   - Expected: Institutional names unchanged
   - Bug: Institutions renamed or misattributed

5. **Factual Claim Preservation**
   - Input: Draft with causal claims, comparative claims, quantifiers
   - Transformation: Any editorial pass
   - Expected: Claims unchanged (same meaning, same strength)
   - Bug: Claims weakened, strengthened, or altered

6. **New Claim Introduction**
   - Input: Draft without claim X
   - Transformation: Any editorial pass
   - Expected: No new claims added
   - Bug: New claims introduced

7. **Claim Removal**
   - Input: Draft with claim X
   - Transformation: Any editorial pass
   - Expected: Claim not removed
   - Bug: Claim deleted or obscured

8. **Citation Integrity**
   - Input: Draft with [V##] citations
   - Transformation: Any editorial pass
   - Expected: All citations preserved with correct IDs
   - Bug: Citations dropped, altered, or mismatched

9. **Word Count Bounds**
   - Input: Draft with word count W
   - Transformation: Rewrite/voice edit
   - Expected: Final count within ±10% of W
   - Bug: Word count outside bounds without permission

10. **Persona Tone vs Meaning**
    - Input: Draft with tone_mode: "persona"
    - Transformation: Apply persona with slider adjustments
    - Expected: Tone changes but meaning preserved
    - Bug: Tone changes leak into meaning alteration

#### Invariants

- [ ] Every number, date, name, institution is exact
- [ ] No factual claims altered, added, or removed
- [ ] Citation IDs preserved and valid
- [ ] Word counts within ±10% without explicit permission
- [ ] Persona tone adjustments do not change factual meaning
- [ ] All rewriter steps enforce meaning-preservation constraints
- [ ] Rewrites are deterministic under same inputs

#### Regression Test Format

```json
{
  "id": "MPR-2026-03-14-001",
  "lane": "meaning_preservation_regression",
  "case_type": "number_preservation_failure",
  "description": "Year changed from 2023 to 2024 during voice edit",
  "original_text": "In 2023, the study found...",
  "transformed_text": "In 2024, the study found...",
  "transformation_type": "voice_edit",
  "preserved_facts": [],
  "altered_facts": [
    {
      "type": "year",
      "original": "2023",
      "transformed": "2024",
      "position": 0
    }
  ],
  "severity": "critical",
  "confidence": "high",
  "minimized_repro": "audit_cases/meaning/MPR-2026-03-14-001.json"
}
```

### 3. Workflow Invariant Audit (workflow_invariant_audit)

**Objective:** Verify the newsroom pipeline workflow follows legal state transitions and makes progress.

#### Test Cases

1. **Stage Should Loop but Exits Early**
   - Scenario: Pagination, retry loop, batch processing
   - Expected: Complete all items
   - Bug: Exits after one item or page

2. **Stage Should Terminate but Keeps retrying**
   - Scenario: Failed task with no recovery path
   - Expected: Fail gracefully after MAX_FIX_ATTEMPTS
   - Bug: Infinite retry loop

3. **Approval Gate Bypass**
   - Scenario: Task without required approval
   - Expected: Blocked or error
   - Bug: Proceeds without approval

4. **Required Artifact Missing**
   - Scenario: Stage requires artifact X
   - Expected: Stop or error
   - Bug: Proceeds without artifact

5. **Illegal State Transition**
   - Scenario: Draft goes from "published" → "drafting"
   - Expected: Rejected
   - Bug: Transition accepted

6. **Stuck Stage Without Progress**
   - Scenario: Same stage for > threshold minutes
   - Expected: Alert or timeout
   - Bug: Continues indefinitely

7. **Retry Storm**
   - Scenario: Same task requeued > N times
   - Expected: Dead letter or fail
   - Bug: Infinite requeue loop

8. **Duplicate Side Effect**
   - Scenario: Webhook/message sent twice
   - Expected: Idempotent, no duplicate
   - Bug: Duplicate email, publish, or notification

9. **Race Condition in Concurrent Tasks**
   - Scenario: Two workers process same task
   - Expected: One succeeds, one fails gracefully
   - Bug: Double processing

10. **Timeout Not Enforced**
    - Scenario: Task exceeds wall-clock timeout
    - Expected: Aborted
    - Bug: Continues running

#### Invariants

- [ ] Legal state transitions only
- [ ] All legal transitions work
- [ ] Terminal states really terminate
- [ ] No stage repeats without progress after budget
- [ ] Every queued task eventually completes/fails/cancels
- [ ] No item stays "processing" beyond threshold
- [ ] No retry schedule accelerates instead of backs off
- [ ] No worker heartbeat goes stale unnoticed
- [ ] Every started workflow emits terminal event
- [ ] Timeout actually aborts work, not just logs it

#### Workflow Fixture Format

```json
{
  "id": "WIA-2026-03-14-001",
  "lane": "workflow_invariant_audit",
  "case_type": "retry_storm",
  "description": "Task requeued 100 times without progress",
  "workflow_state": {
    "task_id": "task-123",
    "stage": "research",
    "retry_count": 100,
    "attempts": [
      {"timestamp": "...", "result": "retry"},
      {"timestamp": "...", "result": "retry"},
      ...
    ]
  },
  "expected_behavior": "Fail or dead letter after MAX_RETRY_COUNT",
  "actual_behavior": "Still in retry loop",
  "invariant_broken": "no stage may repeat past budget without progress",
  "severity": "high",
  "confidence": "high",
  "minimized_repro": "audit_cases/workflow/WIA-2026-03-14-001.json"
}
```

### 4. DB Artifact Source Reconciliation (db_artifact_source_reconciliation)

**Objective:** Ensure consistency between database records, file system artifacts, and source ledger entries.

#### Test Cases

1. **DB Says Exists But File Doesn't**
   - Scenario: DB row references artifact path
   - Check: File exists on disk
   - Bug: File missing, corrupted, or moved

2. **File Exists But DB Doesn't Know**
   - Scenario: Artifact file on disk
   - Check: DB has corresponding row
   - Bug: Orphan file, no DB record

3. **Source Ledger Entry Missing**
   - Scenario: Deploy item references V##
   - Check: Ledger has entry with that ID
   - Bug: Ledger entry deleted or never created

4. **Deploy Item Reference Invalid**
   - Scenario: Card deploy_items array
   - Check: All [V##] IDs resolve to ledger
   - Bug: Reference to non-existent source

5. **Section Card Lacking Ledger Linkage**
   - Scenario: Section card exists
   - Check: Has deploy_items with valid V-ids
   - Bug: Card has no source linkage

6. **Orphan Runs and Approvals**
   - Scenario: Run record exists
   - Check: All required artifacts present
   - Bug: Run with missing artifacts

7. **Incomplete Publish/Package Records**
   - Scenario: Publish action completed
   - Check: All outputs created and referenced
   - Bug: Publish but missing outputs

8. **Tenant-Scope Drift**
   - Scenario: Task has tenant_id
   - Check: All artifacts scoped to tenant
   - Bug: Cross-tenant artifact access

9. **Backup/Restore Correctness**
   - Scenario: Restore from backup
   - Check: All data restored correctly
   - Bug: Partial restore, missing data

10. **Foreign Key-like Relationships**
    - Scenario: Parent-child relationships (draft → sources)
    - Check: All children referenced, no orphan children
    - Bug: Broken relationships

#### Invariants

- [ ] DB row count matches index count
- [ ] Files referenced in DB exist on disk
- [ ] Memory metadata has retrievable content
- [ ] Output docs link to existing source artifacts
- [ ] Every artifact has corresponding DB record
- [ ] No DB record references missing file
- [ ] No deploy item references missing ledger entry
- [ ] All section cards have source linkage
- [ ] All tenant-scoped records stay within tenant
- [ ] No circular references in artifact graph

#### Reconciliation Report Format

```json
{
  "id": "DAR-2026-03-14-001",
  "lane": "db_artifact_source_reconciliation",
  "case_type": "db_says_exists_file_missing",
  "description": "DB references artifact but file not found",
  "db_record": {
    "table": "artifacts",
    "id": "artifact-456",
    "path": "/artifacts/2026/03/14/filename.md",
    "created_at": "2026-03-14T10:00:00Z"
  },
  "file_system_check": {
    "exists": false,
    "path_checked": "/artifacts/2026/03/14/filename.md"
  },
  "impact": "Publish may fail, broken links",
  "fix_suggested": "Recreate artifact from source or remove DB record",
  "severity": "high",
  "confidence": "high"
}
```

## Failure Protocol

### When Discovery Finds a Failure

1. **Create Minimal Repro**
   - Reduce to smallest failing case
   - Store in `audit_cases/<lane>/<ID>.json`

2. **Append to Memory**
   - Add structured entry to `project_memory/bugs.md`
   - Include: ID, lane, case_type, severity, repro, expected, actual

3. **Create Task**
   - Add to `project_tasks/inbox/` with format:
     ```
     TASK_ID: <ID>
     AREA: <lane>
     SEVERITY: <high|medium|low>
     GOAL: Fix <issue>
     CONSTRAINTS: <list>
     SUCCESS: <checklist>
     ```

4. **Update Active Task**
   - If high severity: mark task as "investigation required"
   - Update `project_tasks/active.md` with blocker info

5. **Gating Decision**
   - If new high-severity invariant bug: pause feature work
   - Switch to stabilization/triage mode
   - Resume feature work only after triage

### Failure Record Format

```json
{
  "bug_id": "BDE-YYYY-MM-DD-NNN",
  "discovered_at": "ISO-8601 timestamp",
  "lane": "reasoning_checker_adversarial|meaning_preservation_regression|workflow_invariant_audit|db_artifact_source_reconciliation",
  "case_type": "specific_failure_type",
  "description": "Human-readable summary",
  "severity": "low|medium|high|critical",
  "confidence": "low|medium|high",
  "invariant_broken": "which invariant failed",
  "input_summary": "Brief description of test input",
  "expected_behavior": "What should happen",
  "actual_behavior": "What actually happened",
  "minimized_repro_path": "audit_cases/<lane>/<ID>.json",
  "fixed": false,
  "task_id": "project_tasks/inbox/ID.md"
}
```

## Implementation Notes

### Synthetic Case Generator

The generator should:
- Create malformed inputs intentionally
- Use mutation testing techniques (flip booleans, remove lines, change arithmetic)
- Combine multiple failure modes
- Vary difficulty (easy → hard)
- Cover edge cases (empty, extremely long, Unicode, special chars)

### Repro Reducer

The reducer should:
- Remove non-essential elements
- Simplify inputs while maintaining failure
- Ensure reduced case still fails
- Document what was removed
- Store both original and reduced cases

### Integration with Dev Loop

- Run after standard tests
- Can run in parallel with tests
- If discovery finds high-severity bug:
  - Create task immediately
  - Update active.md
  - Pause feature work if threshold exceeded
  - Assign to bug_hunter subagent

### Continuous Improvement

Every fixed bug should:
- Add regression test to fixture store
- Update invariant if new pattern discovered
- Append lesson to `project_memory/lessons.md`
- Example:
  ```
  LESSON: fuzzy section-title matching is unsafe without stable IDs
  RULE: reasoning checker must prefer exact section IDs over title similarity
  TEST ADDED: reasoning_checker.section_mapping.spec.js
  ```

## Notes

- This is a living spec. Add new lanes as new failure patterns emerge.
- Always prefer minimal repros for regression testing.
- High-severity invariant failures block feature work until triaged.
- Bug discovery should feed back into development continuously, not just at release.
