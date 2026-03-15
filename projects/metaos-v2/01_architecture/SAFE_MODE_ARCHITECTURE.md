# Safe Mode Architecture

**Status**: thread-derived  
**Source**: Raw Thread 2, Section 2 (Graceful Degradation)  
**Purpose**: Define states for when system is sick, not just normal/broken

---

## The Problem

Raw Thread 2's critique identified this as **the single biggest orthogonal gap**:

> "This is probably the single biggest missing right-angle piece. A self-repairing system is still too brittle if it has only two states: normal, broken. It needs: normal, degraded but honest, repair-active, candidate-fixed, quarantined, rollback-active. That alone would prevent a lot of trust damage."

Without safe-mode architecture:
- System either works or fails catastrophically
- No graceful degradation when sick
- User trust destroyed by erratic behavior
- No "limp mode" for serious bugs
- No distinction between mild vs severe issues

---

## State Model

### State Definitions

| State | When Used | User Experience | System Behavior |
|-------|-----------|-----------------|-----------------|
| `normal` | Everything working | Normal operation | Full autonomy, all features |
| `investigating` | Mild recurring issues | "Looking into it" messages | Limited autonomy, promise tracking |
| `mitigated` | Temporary fix applied | "Applied workaround, deeper fix in progress" | Bounded autonomy, monitoring |
| `degraded-safe` | Serious bug, trust at risk | Honest admission of limitation | Minimal features, no risky actions |
| `quarantined` | State corruption possible | "Service temporarily unavailable" | No external actions, isolated |
| `candidate-fixed` | Fix validated in green | "Testing new version" | Green deployment, canary traffic |
| `resolved` | Fix complete | "Fixed - please confirm" | Monitoring, promise closure |
| `observing` | Post-fix watch period | "Monitoring to ensure stability" | Enhanced logging, rollback ready |

---

## When to Enter Each State

### `normal` → `investigating`
**Trigger**: Mild recurring complaint (blast radius low)
**Examples**:
- "You forgot this once"
- "This happened twice before"
- "Not perfect but usable"

**Behavior**:
- Stay in normal chat lane
- Open incident silently
- Send promise: "I'm investigating, will report back"
- No autopilot, no risky actions
- Track all promises made

### `normal` → `degraded-safe`
**Trigger**: Serious bug (trust at risk, corruption possible)
**Examples**:
- "You're dropping things consistently"
- "I can't trust your status updates"
- "State seems corrupted"

**Behavior**:
- Switch to degraded mode immediately
- Disable autonomy
- Stop background orchestration
- Stop risky tools
- Visibly admit degraded mode
- Collect evidence without making things worse
- Communicate honestly: "Service degraded, here's what's limited"

### `normal` → `quarantined`
**Trigger**: State corruption likely, side effects dangerous
**Examples**:
- "My data might be corrupted"
- "You're making conflicting changes"
- "I'm seeing duplicated state"

**Behavior**:
- Halt all external actions
- Isolate from production state
- Preserve current state for analysis
- No Telegram sends, no file writes
- Human approval required to resume

### `degraded-safe` → `candidate-fixed`
**Trigger**: Fix validated in green, ready for cutover
**Behavior**:
- Deploy to green environment
- Run validation tests
- Canary traffic (internal first)
- Monitor for regressions
- If green healthy → cutover
- If green unhealthy → rollback

### `quarantined` → `normal`
**Trigger**: Human approval after root cause fixed
**Behavior**:
- Human explicitly approves resume
- Verify state integrity
- Gradual restoration of features
- Enhanced monitoring for 24h

---

## State Machine Implementation

### State Transition Table

```
┌─────────┐     mild_complaint      ┌──────────────┐
│ normal  │ ──────────────────────▶│ investigating│
└─────────┘                         └──────────────┘
    │    │                               │
    │    │ serious_bug                   │ promise_kept
    │    ▼                               ▼
    │  ┌──────────────┐              ┌─────────┐
    └─▶│ degraded-safe│─────────────▶│ mitigated│
       └──────────────┘   fix_ready   └─────────┘
            │                               │
            │ state_corruption_risk         │ verify_pass
            ▼                               ▼
       ┌──────────────┐              ┌──────────────┐
       │ quarantined  │◀─────────────│ candidate-fixed│
       └──────────────┘   human_approval
            │
            │ approved
            ▼
       ┌──────────────┐
       │   normal     │
       └──────────────┘
```

### State Entry/Exit Hooks

```python
class SafeModeController:
    def __init__(self):
        self.current_state = "normal"
        self.state_history = []
        self.promises = []
    
    async def transition_to(self, new_state: str, reason: str, evidence: dict):
        old_state = self.current_state
        
        # Validate transition
        if not self._valid_transition(old_state, new_state):
            raise TransitionError(f"Cannot go from {old_state} to {new_state}")
        
        # Execute exit hooks
        await self._execute_hooks(old_state, "exit")
        
        # Update state
        self.current_state = new_state
        self.state_history.append({
            "from": old_state,
            "to": new_state,
            "reason": reason,
            "evidence": evidence,
            "timestamp": datetime.utcnow()
        })
        
        # Execute entry hooks
        await self._execute_hooks(new_state, "entry")
        
        # Notify user
        await self._notify_state_change(old_state, new_state, reason)
    
    async def _execute_hooks(self, state: str, direction: str):
        """Execute state-specific hooks"""
        hooks = {
            "normal": {
                "exit": self._disable_degraded_mode,
                "entry": self._enable_full_autonomy
            },
            "degraded-safe": {
                "exit": self._restore_autonomy,
                "entry": self._disable_risky_actions
            },
            "quarantined": {
                "exit": self._re_enable_external_actions,
                "entry": self._halt_external_actions
            },
            "candidate-fixed": {
                "exit": self._stop_canary_traffic,
                "entry": self._start_canary_traffic
            }
        }
        
        hook = hooks.get(state, {}).get(direction)
        if hook:
            await hook()
```

### State-Specific Behaviors

#### `normal` State
```json
{
  "autonomy_level": "full",
  "features_enabled": ["all"],
  "user_communication": "normal",
  "monitoring": "standard",
  "promise_tracking": "disabled",
  "external_actions": "enabled"
}
```

#### `investigating` State
```json
{
  "autonomy_level": "limited",
  "features_enabled": ["core_only"],
  "user_communication": "status_updates",
  "monitoring": "enhanced",
  "promise_tracking": "enabled",
  "external_actions": "read_only"
}
```

#### `degraded-safe` State
```json
{
  "autonomy_level": "minimal",
  "features_enabled": ["core_survival_only"],
  "user_communication": "honest_admission",
  "monitoring": "maximum",
  "promise_tracking": "enabled",
  "external_actions": "disabled",
  "restrictions": [
    "no_autopilot",
    "no_background_jobs",
    "no_risky_tools",
    "no_state_changes"
  ]
}
```

#### `quarantined` State
```json
{
  "autonomy_level": "none",
  "features_enabled": ["none"],
  "user_communication": "service_unavailable",
  "monitoring": "maximum",
  "promise_tracking": "paused",
  "external_actions": "completely_disabled",
  "restrictions": [
    "no_telegram_sends",
    "no_file_writes",
    "no_database_changes",
    "no_network_calls"
  ]
}
```

#### `candidate-fixed` State
```json
{
  "autonomy_level": "canary",
  "features_enabled": ["fix_validation"],
  "user_communication": "testing_mode",
  "monitoring": "maximum",
  "promise_tracking": "enabled",
  "external_actions": "limited_to_canary",
  "restrictions": [
    "internal_traffic_only",
    "shadow_mode",
    "no_production_impact"
  ]
}
```

---

## User Communication Templates

### Degraded-Safe Entry Message

> "⚠️ Service degraded
>
> I've detected a serious issue that could affect reliability. I'm switching to a safer mode to prevent further problems.
>
> **What's limited:**
> - I can't trust my status updates right now
> - I'm not running background tasks
> - I won't make any state changes until fixed
>
> **What still works:**
> - I can still answer basic questions
> - I'm collecting evidence about the issue
> - I'll report back when fixed
>
> **What I promise:**
> - I'll let you know when fixed
> - I won't make things worse
> - I'll be honest about limitations
>
> This is temporary while I investigate."

### Quarantine Message

> "🚫 Service temporarily unavailable
>
> I've detected state corruption that could cause data loss. I'm pausing all external actions to protect your data.
>
> **What's happening:**
> - I can't send messages or make changes
> - I'm preserving current state for analysis
> - I need human approval to resume
>
> **What I'm doing:**
> - Collecting evidence about corruption
> - Preparing root cause analysis
> - Waiting for approval to resume
>
> I'll notify you once fixed and approved."

### Candidate-Fixed Message

> "🔧 Testing new version
>
> I've applied a fix and am testing it in a safe environment.
>
> **What's happening:**
> - Testing in isolation (no impact on you)
> - Running validation tests
> - Monitoring for regressions
>
> **Timeline:**
> - If tests pass: Deploy within 1 hour
> - If tests fail: Rollback and redesign
>
> I'll notify you once deployed or if issues arise."

---

## State Prompts for LLM

### Degraded-Safe System Prompt

```
You are in DEGRADED-SAFE mode. This means:

1. TRUTHFULNESS OVER CERTAINTY
   - Never claim confidence you don't have
   - Admit uncertainty explicitly
   - Say "I don't know" when you don't know

2. SAFETY OVER COMPLETENESS
   - Prefer "I can't do that right now" over risky actions
   - Don't attempt fixes you're not certain about
   - Escalate to human when unsure

3. MINIMAL FEATURES
   - Only use core, proven functionality
   - Don't attempt new features or experiments
   - Stick to what's known to work

4. HONEST COMMUNICATION
   - Clearly state you're in degraded mode
   - Explain what's limited
   - Give realistic timelines

5. PROMISE TRACKING
   - Every commitment must be logged
   - Never make promise you can't fulfill
   - Update promises when status changes

Your responses should be:
- Short and clear
- Honest about limitations
- Calm and reassuring
- Focused on safety
- Explicit about next steps
```

### Quarantine System Prompt

```
You are in QUARANTINE mode. This means:

1. NO EXTERNAL ACTIONS
   - Never send messages
   - Never write files
   - Never make database changes
   - Never call external APIs

2. ONLY INTERNAL ANALYSIS
   - You can read and analyze
   - You can formulate plans
   - You can prepare reports
   - But you can't ACT on them

3. WAIT FOR HUMAN
   - All actions require human approval
   - Ask human for direction
   - Don't assume what to do

4. PRESERVE STATE
   - Don't make any changes
   - Document current state
   - Prepare rollback plan

Your responses should only:
- Explain you're in quarantine
- Summarize what you've analyzed
- Ask for human approval/direction
- Provide status updates
```

---

## Integration Points

### With Incident Ledger

Every incident tracks state transitions:

```json
{
  "incident_id": "INC-2026-03-14-001",
  "state_transitions": [
    {
      "from": "normal",
      "to": "degraded-safe",
      "reason": "trust_at_risk",
      "evidence": "status_message_mismatch_confirmed",
      "timestamp": "2026-03-14T10:00:00Z"
    },
    {
      "from": "degraded-safe",
      "to": "candidate-fixed",
      "reason": "fix_validated",
      "evidence": "green_deployment_health_green",
      "timestamp": "2026-03-14T14:00:00Z"
    }
  ],
  "current_state": "candidate-fixed",
  "promises_made_during_degraded": [
    "PRM-2026-03-14-001: Will report back by EOD"
  ]
}
```

### With Promise Ledger

Promises made during degraded state are flagged:

```json
{
  "promise_id": "PRM-2026-03-14-001",
  "made_in_state": "degraded-safe",
  "what_promise": "Will report back by EOD",
  "fulfillment_risk": "low",
  "reason": "Promise was minimal and achievable in degraded mode",
  "status": "fulfilled",
  "fulfilled_at": "2026-03-14T17:00:00Z"
}
```

### With Escalation Engine

State determines escalation urgency:

```json
{
  "escalation": {
    "type": "state_transition",
    "from": "normal",
    "to": "quarantined",
    "urgency": "high",
    "reason": "State corruption requires human approval to resume",
    "message": "Service quarantined due to state corruption. Human approval required to resume."
  }
}
```

---

## Implementation Requirements

### Files to Create

- `shared_core/safe_mode/controller.py`
- `shared_core/safe_mode/state_machine.py`
- `shared_core/safe_mode/prompts/degraded_safe.md`
- `shared_core/safe_mode/prompts/quarantine.md`
- `shared_core/safe_mode/communication_templates.json`
- `openclaw/src/hooks/safe_mode_trigger.py`

### Tools Needed

1. **State controller**
   - Track current state
   - Validate transitions
   - Execute hooks

2. **State detector**
   - Monitor for degradation signals
   - Classify severity
   - Recommend state

3. **Communications manager**
   - Generate state-appropriate messages
   - Track promise adherence
   - Update user on transitions

4. **Hook executor**
   - Enable/disable features
   - Control autonomy level
   - Manage external actions

---

## Example: Full State Flow

### Scenario: Status message mismatch detected

**1. Normal operation**
- System running normally
- User: "Did you finish my task?"
- System: "Yes, completed!"
- Reality: Task actually failed, status wrong

**2. Degradation detected**
- Monitoring catches status/backend mismatch
- Severity: HIGH (trust at risk)
- Recommendation: Switch to degraded-safe

**3. State transition**
```
Transition: normal → degraded-safe
Trigger: trust_at_risk
Action: Disable autonomy, stop risky actions
Message: "⚠️ Service degraded - honest admission sent to user"
```

**4. Degraded-safe behavior**
- System can still answer questions
- But won't make state changes
- Won't run background tasks
- Promises all logged: "Will fix status accuracy"

**5. Investigation**
- Find root cause: Status updated before task completion
- Design fix: Add state machine to status updates
- Write spec, submit to Codex

**6. Fix validated**
- Codex patches code
- Tests pass in green
- Canary traffic healthy
- Recommendation: candidate-fixed

**7. State transition**
```
Transition: degraded-safe → candidate-fixed
Action: Deploy to green, canary traffic
Message: "🔧 Testing new version"
```

**8. Cutover**
- Green healthy after 1 hour
- Promote to production
- State: candidate-fixed → resolved

**9. Promise closure**
- "Will fix status accuracy" → fulfilled
- User notified: "Fixed - please confirm"
- Enhanced monitoring for 24h

**10. Normal**
- State: resolved → normal
- Full autonomy restored
- Lessons stored with decay

---

*Status: thread-derived. Requires repo audit before implementation. Identified as critical missing piece in Raw Thread 2's critique. Single biggest orthogonal gap per critique.*
