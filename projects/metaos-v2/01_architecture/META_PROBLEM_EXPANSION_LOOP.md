# Meta-Problem Expansion Loop

**Status**: thread-derived  
**Source**: Raw Thread 2, Section on "Recursive Problem Expansion Loop"  
**Purpose**: Bounded outer loop with expansion and compression passes

---

## The Problem

Raw Thread 2's critique identified this as **the more meta version** we're looking for:

> "What we designed before is the meta-repair kernel. The next higher layer is a bounded recursive problem-expansion and simplification engine with safe-mode, honesty, complexity budgeting, strategic substitution, lesson curation, and orthogonal scans built in."

Without meta-problem expansion loop:
- Only solve stated problem, not root cause
- No generalization to families of problems
- No orthogonal thinking (right-angle perspectives)
- No simplification/deletion after expansion
- No strategic alternatives considered
- Endless addition of wrappers and monitors

---

## The Loop Structure

### Pass 1: Solve the Stated Problem
**Goal**: Make the direct thing actually work

**Questions**:
- What is the concrete symptom?
- What is the immediate fix?
- What acceptance criteria must pass?

**Output**: Working fix, incident resolved

**Example**:
- Complaint: "You forgot my delegated task"
- Fix: Add timeout-ledger to track tasks
- Result: Tasks now persist across session gaps

---

### Pass 2: Generalize the Solution
**Goal**: What entire family of similar problems does this solve?

**Questions**:
- What other bugs does this fix prevent?
- What invariant did this restore?
- Can we replace special-case patch with reusable subsystem?

**Output**: Family generalization, invariant added

**Example**:
- Single bug: "Forgot delegated task after timeout"
- Family solved: "All state loss across async boundaries"
- Invariant: "All async work state must have authoritative ledger"
- Similar bugs prevented: timeout loss, session growth loss, failover loss

---

### Pass 3: Extend to Adjacent Problems
**Goal**: What nearby failure modes become solvable with small extension?

**Questions**:
- What other async work needs state ledger?
- What other boundaries need state preservation?
- What natural next capability falls out of this design?

**Output**: Extended capability, adjacent problems solved

**Example**:
- Original: Delegated task state
- Extended: All async work (subtasks, parallel work, cron jobs)
- Extended: State preservation across all async boundaries

---

### Pass 4: Orthogonal Scan
**Goal**: What right-angle issues are we still missing?

**Perspectives to check**:
- **Security**: Does this create new attack surfaces?
- **Founder/Operator**: Would a non-engineer think this is weird?
- **UX**: How does user experience this?
- **Adversary**: Could someone abuse this?
- **Finance**: Is this cost-effective?
- **Legal/Compliance**: Any regulatory issues?

**Output**: Orthogonal risks/opportunities identified

**Example**:
- Security: New state store needs encryption at rest
- Founder: "Why do we need another state file?" → Need simpler invariant
- UX: "Why did my task disappear?" → Better status messages needed
- Adversary: Could someone flood with tasks to exhaust state? → Rate limiting needed

---

### Pass 5: Simplification and Deletion
**Goal**: What did we add that can now be removed?

**Questions**:
- Is there simpler architecture that makes last three fixes unnecessary?
- Are we creating a machine only we understand?
- What can we delete?
- What complexity can we reduce?

**Output**: Simplified design, deleted components

**Example**:
- Before: 4 separate state patches + 1 timeout ledger
- After: 1 unified state ledger for ALL async work
- Deleted: 4 patches, unified into shared helper
- Simplified: One source of truth, not four

---

### Pass 6: Strategic Alternative Scan
**Goal**: Are we solving the wrong problem in wrong layer?

**Options to consider**:
- Continue upgrading current subsystem?
- Port in existing plugin?
- Replace subsystem entirely?
- Isolate and narrow subsystem's role?
- Wrap current system harder?

**Evaluation criteria**:
- Migration effort
- Reversibility
- Blast radius
- Trust impact
- Operational burden
- Speed to user benefit
- Long-term complexity
- Compatibility with product promises

**Output**: Strategic recommendation

**Example**:
- Current path: Continue building state ledger into OpenClaw
- Alternative: Use existing persistence library
- Recommendation: Use library (less effort, proven, reversible)

---

### Pass 7: Stop Decision
**Goal**: Should we continue or stop?

**Continue if last pass produced**:
- ✅ Cleaner invariant
- ✅ Broader reusable solution
- ✅ Meaningful adjacent capability
- ✅ Deleted component or complexity
- ✅ Reduction in future incident surface
- ✅ Trust improvement for users/operators

**Stop if last pass produced**:
- ❌ More knobs
- ❌ More wrappers
- ❌ More monitors
- ❌ More reviewers
- ❌ More special cases

**Output**: Continue or Stop with justification

---

## Bounded Iteration

### Iteration Limits

The loop should run **3-7 passes** maximum:

| Iteration | Focus | Stop If |
|-----------|-------|---------|
| 1-2 | Solve + Generalize | Clear family identified |
| 3-4 | Extend + Orthogonal + Simplify | Adjacent problems mapped, simplification done |
| 5-6 | Strategic alternatives | Better path found or confirmed current path best |
| 7 | Stop decision | Must decide continue or stop |

### Stop Conditions

**Stop the loop when**:
- Pass produces no net complexity reduction
- Pass produces more complexity than value
- Marginal gain falling below threshold
- Time/effort exceeding budget
- Strategic alternative clearly superior

**Continue the loop when**:
- Clear leverage identified
- Major simplification possible
- Strategic insight emerging
- Root cause not yet addressed

---

## Implementation Pattern

### Loop Controller

```python
class MetaProblemExpansionLoop:
    def __init__(self, max_iterations=7):
        self.max_iterations = max_iterations
        self.current_iteration = 0
        self.passes = []
        self.stop_criteria = []
    
    async def run(self, incident, initial_fix):
        """Run the bounded meta-problem expansion loop"""
        self.current_iteration = 0
        self.passes = []
        
        while self.current_iteration < self.max_iterations:
            self.current_iteration += 1
            
            # Run current pass
            pass_result = await self.run_pass(
                iteration=self.current_iteration,
                incident=incident,
                previous_passes=self.passes
            )
            
            self.passes.append(pass_result)
            
            # Check stop conditions
            if self.should_stop(pass_result):
                return self.generate_summary(stop_reason="Threshold reached")
            
            # Check if pass produced value
            if not self.pass_produced_value(pass_result):
                return self.generate_summary(stop_reason="No value produced")
        
        # Max iterations reached
        return self.generate_summary(stop_reason="Max iterations reached")
    
    async def run_pass(self, iteration, incident, previous_passes):
        """Run a specific pass"""
        if iteration == 1:
            return await self.run_solve_pass(incident)
        elif iteration == 2:
            return await self.run_generalize_pass(incident, previous_passes)
        elif iteration == 3:
            return await self.run_extend_pass(incident, previous_passes)
        elif iteration == 4:
            return await self.run_orthogonal_pass(incident, previous_passes)
        elif iteration == 5:
            return await self.run_simplify_pass(incident, previous_passes)
        elif iteration == 6:
            return await self.run_strategic_pass(incident, previous_passes)
        elif iteration == 7:
            return await self.run_stop_pass(incident, previous_passes)
    
    def should_stop(self, pass_result):
        """Check if we should stop based on pass result"""
        # Check stop criteria
        if pass_result.complexity_increased and not pass_result.value_added:
            return True
        if pass_result.marginal_gain < 0.1:
            return True
        return False
    
    def pass_produced_value(self, pass_result):
        """Check if pass produced meaningful value"""
        value_indicators = [
            pass_result.cleaner_invariant,
            pass_result.reusable_solution,
            pass_result.deleted_complexity,
            pass_result.adjacent_capability,
            pass_result.trust_improvement
        ]
        return any(value_indicators)
```

### Pass Templates

#### Pass 1 Template

```
PASS 1: SOLVE STATED PROBLEM
─────────────────────────────

**Stated problem**: [From incident]
**Concrete symptom**: [Specific manifestation]
**Immediate fix**: [What we're doing now]

Acceptance criteria:
- [ ] Criterion 1
- [ ] Criterion 2
- [ ] Criterion 3

**Result**: Pass/Fail

**Evidence**: [Test results, metrics, etc.]
```

#### Pass 2 Template

```
PASS 2: GENERALIZE SOLUTION
───────────────────────────

**Current fix**: [From Pass 1]

**Family of problems solved**:
- Problem A: [Similar bug prevented]
- Problem B: [Similar bug prevented]
- Problem C: [Similar bug prevented]

**Invariant restored**: [What fundamental truth now holds]

**Reusable subsystem**: [What can be generalized]

**Similar incidents addressed**: [List]

**Broader impact**: [What else now works because of this]
```

#### Pass 4 Template

```
PASS 4: ORTHOGONAL SCAN
───────────────────────

**Security perspective**:
- Attack surface: [Any new attacks enabled?]
- Data exposure: [Any data now at risk?]
- Recommendation: [If issues found]

**Founder/Operator perspective**:
- Would a non-engineer think this is weird? [Yes/No, why]
- Suspicious patterns: [Any patch spaghetti?]
- Recommendation: [Simplify if needed]

**UX perspective**:
- User story: [How does user experience this?]
- Confusion points: [Where might user be lost?]
- Recommendation: [Better communication if needed]

**Adversary perspective**:
- Abuse vectors: [Can someone game this?]
- Rate limiting: [Needed?]
- Recommendation: [Mitigations if needed]

**Combined findings**: [Top 3 orthogonal issues]
```

#### Pass 5 Template

```
PASS 5: SIMPLIFICATION AND DELETION
───────────────────────────────────

**Components added in passes 1-4**:
- [List all new files, state, flags, loops, etc.]

**Deletion candidates**:
- Can we delete X? Why/Why not
- Can we delete Y? Why/Why not

**Simpler architecture**:
- Is there simpler way to achieve same goal?
- What would that look like?

**Complexity reduction**:
- Before: [Complexity score]
- After: [Complexity score]
- Net: [Reduction]

**What we're deleting**:
- [Component 1] - replaced by [simpler alternative]
- [Component 2] - no longer needed because [reason]

**Result**: Simplified design with [X] fewer components
```

---

## Integration Points

### With Complaint-to-Contract Compiler

Loop starts AFTER contract translation:

```json
{
  "complaint_id": "INC-2026-03-14-001",
  "contract_translation": { /* From compiler */ },
  "meta_expansion": {
    "status": "running",
    "current_pass": 4,
    "passes_completed": [
      {"pass": 1, "result": "timeout_ledger_added"},
      {"pass": 2, "result": "family_generalized_to_all_async_state"},
      {"pass": 3, "result": "extended_to_all_async_boundaries"},
      {"pass": 4, "result": "orthogonal_scan_complete"}
    ],
    "invariants_added": [
      "all_async_work_state_must_have_authoritative_ledger"
    ],
    "complexity_change": "+3 state surfaces, -2 flags"
  }
}
```

### With Complexity Governor

Loop output feeds into complexity tracking:

```json
{
  "loop_id": "LOOP-2026-03-14-001",
  "passes_run": 5,
  "complexity_impact": {
    "state_surfaces": "+3",
    "flags": "-2",
    "background_loops": "+1",
    "hot_patches": "0",
    "net": "+2 points"
  },
  "value_produced": [
    "Cleaner invariant (all async state)",
    "Deleted complexity (2 flags removed)",
    "Adjacent capability (extended to all async)",
    "Orthogonal risks identified (security, UX)"
  ],
  "recommendation": "Continue - value exceeds complexity cost"
}
```

### With Judge Suite

Loop results reviewed by judges:

**Blind Founder-Judge** reviews:
- Pass 4 (orthogonal scan) findings
- Pass 5 (simplification) proposals
- Questions: "Does this feel overcomplicated?"

**Technical Verifier** reviews:
- All pass results
- Evidence for generalizations
- Implementation of simplifications

**Repair-Debt Auditor** reviews:
- Net complexity change
- Whether loop reduced or increased debt
- Whether worth continuing

---

## Example: Full Loop Run

### Scenario: Timeout state loss incident

**Incident**: "You forgot my delegated task after timeout"

#### Pass 1: Solve
- **Fix**: Add timeout-ledger table
- **Result**: Tasks now persist across timeouts
- **Evidence**: Tests pass, incident resolved

#### Pass 2: Generalize
- **Family**: All state loss across async boundaries
- **Invariant**: "All async work state must have authoritative ledger"
- **Similar bugs prevented**: Session loss, failover loss, restart loss

#### Pass 3: Extend
- **Extension**: Ledger for all async work, not just tasks
- **New capability**: Parallel work tracking, cron job state
- **Adjacent problems solved**: All async boundary state loss

#### Pass 4: Orthogonal Scan
- **Security**: Ledger needs encryption → Add at-rest encryption
- **Founder**: "Why another state file?" → Need simpler invariant
- **UX**: "Where did my task go?" → Better status messages
- **Adversary**: Task flooding → Add rate limiting
- **Findings**: 4 orthogonal issues identified

#### Pass 5: Simplify
- **Added**: 1 new table, 2 flags, 1 cron job
- **Deletion**: Can remove 2 legacy timeout flags
- **Simpler architecture**: Unified state manager replaces ad-hoc patches
- **Result**: Net +1 state surface, -2 flags, simpler overall

#### Pass 6: Strategic Alternative
- **Current path**: Continue building state manager into OpenClaw
- **Alternative**: Use existing persistence library
- **Comparison**: Library has less effort, proven reliability
- **Recommendation**: Use library for state management

#### Pass 7: Stop Decision
- **Value produced**:
  - ✅ Cleaner invariant (all async state)
  - ✅ Deleted complexity (2 flags)
  - ✅ Adjacent capability (extended)
  - ✅ Orthogonal risks identified
  - ✅ Trust improvement (honest status)
- **Decision**: Continue to implementation

---

## Why This Matters

Raw Thread 2's critique emphasized:

> "That loop is not just: make solution, ask what else to add, repeat forever. It has to alternate between: expansion, and compression. Otherwise you get a beautiful monster."

Without meta-problem expansion loop:
- Only patch stated problem
- Same class of bugs repeat
- Complexity accumulates
- Meta-solver becomes unmaintainable
- User trust erodes from "band-aid" feel

With meta-problem expansion loop:
- One complaint solves family of problems
- Regular simplification passes
- Orthogonal thinking catches hidden issues
- Strategic alternatives properly explored
- Bounded iteration prevents endless growth
- True architectural improvement

---

## Implementation Requirements

### Files to Create

- `shared_core/meta_expansion/loop_controller.py`
- `shared_core/meta_expansion/passes/`
- `shared_core/meta_expansion/templates/`
- `openclaw/src/hooks/meta_expansion_trigger.py`
- `scripts/run_meta_expansion.sh`

### Tools Needed

1. **Loop controller**
   - Manage iteration state
   - Track passes completed
   - Check stop conditions

2. **Pass executors**
   - Each pass has its own executor
   - Generate pass-specific output
   - Feed into next pass

3. **Value detector**
   - Determine if pass produced value
   - Measure complexity changes
   - Calculate marginal gain

4. **Summary generator**
   - Compile all passes
   - Generate recommendation
   - Output artifacts

---

*Status: thread-derived. Requires repo audit before implementation. This is the more meta version identified in Raw Thread 2's critique - the bounded recursive problem-expansion and simplification engine.*
