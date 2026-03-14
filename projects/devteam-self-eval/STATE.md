# devteam-self-eval — STATE.md
**Status:** DONE  
**Completed:** 2026-03-14T02:02Z  
**Team:** T7 (Dev Team Self-Upgrade)

---

## Objective
Implement a lightweight self-evaluation hook for Scribblios/SoftSpot `team_worker.sh` and Codex worker pattern. After each task completes, the worker rates its own output and flags low-confidence outputs for review.

---

## Deliverables

### 1. `/home/claw/clawd/scripts/self_eval.sh` ✅
- **Executable:** Yes (`chmod +x`)
- **Args:** `<task_id> <task_slug> <summary>`
- **LLM call:** `oracle --model gpt-5.2-instant` with 25s timeout
- **Fallback:** If oracle unavailable/times out, writes conservative scores (completeness=5, correctness=5, review_needed=true)
- **Output:** `SELF_EVAL.json` → `/home/claw/clawd/bridge/logs/tasks/<task_id>/SELF_EVAL.json`
- **Relay:** Appends `[SELF-EVAL] [REVIEW_NEEDED]` or `[SELF-EVAL] [OK]` to `/home/claw/clawd/watchdog-relay.md`
- **Threshold:** REVIEW_NEEDED if `completeness < 7` OR `correctness_confidence < 6`
- **Runtime target:** ≤30 seconds total (oracle timeout=25s + overhead)

### 2. `/home/claw/clawd/projects/devteam-self-eval/STATE.md` ✅
- This file.

### 3. `team_worker.sh` patch ✅
- **Applied:** Yes — patch applied safely (bash syntax verified post-edit)
- **File:** `/home/claw/clawd/scripts/bridge/team_worker.sh`
- **Hook placement:** After `bridge_log "completed"`, before memory store block

---

## Patch Diff

```diff
--- a/scripts/bridge/team_worker.sh
+++ b/scripts/bridge/team_worker.sh
@@ -141,6 +141,16 @@ $(cat "$LEARNINGS_FILE")
   rm -f "$active_marker"
   bridge_log "team $TEAM_NUM completed task=$task_id"
 
+  # Self-evaluation hook — runs after task completion, before memory store
+  SELF_EVAL_SCRIPT="/home/claw/clawd/scripts/self_eval.sh"
+  if [ -x "$SELF_EVAL_SCRIPT" ]; then
+    task_slug_for_eval=$(jq -r '.slug // .task_slug // "unknown"' "$task_file" 2>/dev/null || echo "unknown")
+    task_summary_for_eval=$(jq -r '.last_action_summary // .summary // "Task completed"' "$task_file" 2>/dev/null || echo "Task completed")
+    timeout 30 "$SELF_EVAL_SCRIPT" "$task_id" "$task_slug_for_eval" "$task_summary_for_eval" \
+      >> "$BRIDGE_LOG_DIR/self_eval.log" 2>&1 || \
+      bridge_log "self_eval.sh failed or timed out for task=$task_id (non-fatal)"
+  fi
+
   # Save task outcome to memory (non-blocking)
```

---

## SELF_EVAL.json Schema

```json
{
  "task_id": "string",
  "task_slug": "string",
  "evaluated_at": "ISO8601",
  "completeness": 0-10,
  "correctness_confidence": 0-10,
  "potential_issues": ["string"],
  "review_needed": true|false,
  "eval_notes": "string"
}
```

---

## Smoke Test Results

Fallback path (oracle unavailable) verified:
- SELF_EVAL.json written correctly to task log dir
- `REVIEW_NEEDED` appended to watchdog-relay.md (conservative fallback scores trigger review as designed)
- bash syntax check passed on both `self_eval.sh` and patched `team_worker.sh`

---

## Notes
- The self-eval log is written to `$BRIDGE_LOG_DIR/self_eval.log` (team-scoped, not shared)
- Failure is non-fatal: if `self_eval.sh` crashes or times out, `team_worker.sh` logs it and continues
- The script reads `.slug` or `.task_slug` from `task.json`; falls back to `"unknown"` if neither present
- Workers already running will pick up the change on next task (no restart required since hook checks file existence at runtime)
