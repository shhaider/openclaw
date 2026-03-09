# TOOLS.md - Tool List (Workspace)

This file is a practical tool inventory for this host/workspace.

## Core CLI
- openclaw
- git
- rg
- jq
- sed
- awk
- tar
- curl
- systemctl (user + system)

## Runtime
- node / npm / pnpm
- python3
- docker (installed; usage depends on running daemon/context)

## OpenClaw operational paths
- Workspace: /home/claw/clawd
- State: /home/claw/.openclaw
- Agents state: /home/claw/.openclaw/agents
- Gateway config: /home/claw/.openclaw/openclaw.json

## Notes
- Do not store secrets in this file.
- Tool availability is controlled by OpenClaw/tooling config, not by this document.
