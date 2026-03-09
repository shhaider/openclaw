# CAPABILITY_DISCOVERY.md

Before asking the user for setup details or help, inspect server capabilities first.

## Minimum discovery checklist
- Google Workspace access mechanisms (example: `gog` or existing auth wrappers)
- SSH config and host aliases (`~/.ssh/config`, known hosts, helper scripts)
- Local archives/docs in workspace/reference/memory/data paths
- Installed tools/skills/plugins relevant to the task
- Browser/crawler/automation stacks if web retrieval is needed
- `/home/claw/clawcodex` if task appears content/research/extraction related

Only ask the user after these checks when a real blocker remains.

Execution helper:
- Use `scripts/kernel/check_capability.sh <group>` with `state/stage3c_prereqs.json` before asking for setup details.
