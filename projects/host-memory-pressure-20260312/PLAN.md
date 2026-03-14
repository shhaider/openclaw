# PLAN

## Milestones
- [x] Review incident and baseline host health
- [x] Identify major swap holders and safe remediation targets
- [x] Recycle selected user services
- [x] Verify post-change health and write incident note

## Remediation Plan
- Restart dev/UI services carrying stale swapped pages:
  - `gui-studio.service`
  - `openclaw-agent-ui-web.service`
  - `openclaw-dashboard.service`
  - `openclaw-webui.service`
- Restart additional user services with measurable swap residency:
  - `openclaw-gateway.service`
  - `litellm.service`
  - `clawcodex-llm-proxy.service`
  - `openclaw-agent-ui-server.service`
  - `newsroom-ui-server.service`
  - `openclaw-tool-call-viewer.service`

## Non-Selected Actions
- No filesystem relocation was executed because `/` was only 61% used and the attached drive was healthy.
- No interactive `codex`, `claude`, tmux, or open `ssh` sessions were interrupted.
