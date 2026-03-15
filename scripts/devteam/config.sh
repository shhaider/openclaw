#!/bin/bash
# Devteam scheduler configuration
# Bounded dev cycle limits for Codex autonomous development

# Soft gates (warnings) for development phase
MAX_FILES_CHANGED_DEV=8
MAX_LINES_CHANGED_DEV=400

# Hard gates (auto-pause) at 2x soft limits
MAX_FILES_CHANGED_TOTAL=16
MAX_LINES_CHANGED_TOTAL=800

# Fix attempt limits
MAX_FIX_ATTEMPTS=2

# Paths
DEVTEAM_STATE_DIR="/home/claw/clawd/bridge/state"
DEVTEAM_OUTBOX_DIR="/home/claw/clawd/bridge/outbox/devteam"
DEVTEAM_LOG="/home/claw/clawd/bridge/ORCHESTRATOR_LOG.md"

# Ensure directories exist
mkdir -p "$DEVTEAM_STATE_DIR"
mkdir -p "$DEVTEAM_OUTBOX_DIR"
