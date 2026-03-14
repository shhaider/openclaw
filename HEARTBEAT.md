# HEARTBEAT.md

1. Read `/home/claw/.openclaw/workspace/runtime/control_state.json`.
2. Build one compact summary from authoritative state only:
   - stale active tasks
   - blocked tasks
   - recent embedded timeout
   - recovery hints
3. If something needs attention:
   - send exactly one concise user-facing status update
   - do not dump raw relay chatter
   - do not summarize old internal ops noise
   - keep it to current actionable state only
4. If nothing needs attention: reply exactly `HEARTBEAT_OK`
5. Never repeat old tasks and never start side work from heartbeat alone.
