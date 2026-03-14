#!/usr/bin/env bash
# validate_config.sh — Validate openclaw.json against the OpenClaw config JSON Schema.
#
# Usage:
#   validate_config.sh [CONFIG_PATH] [SCHEMA_PATH]
#
# Defaults:
#   CONFIG_PATH  = ~/.openclaw/openclaw.json
#   SCHEMA_PATH  = <repo_root>/schemas/openclaw-config.schema.json
#
# Exit codes:
#   0 — config is valid
#   1 — config is invalid or unreadable (errors printed to stderr)
#   2 — usage / dependency error

set -euo pipefail

# ── Resolve paths ────────────────────────────────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"

CONFIG_PATH="${1:-${OPENCLAW_CONFIG:-${HOME}/.openclaw/openclaw.json}}"
SCHEMA_PATH="${2:-${OPENCLAW_SCHEMA:-${REPO_ROOT}/schemas/openclaw-config.schema.json}}"

# ── Pretty header ─────────────────────────────────────────────────────────────
echo "OpenClaw Config Validator"
echo "  config : ${CONFIG_PATH}"
echo "  schema : ${SCHEMA_PATH}"
echo ""

# ── Pre-flight checks ─────────────────────────────────────────────────────────
if ! command -v python3 &>/dev/null; then
  echo "ERROR: python3 is required but not found in PATH." >&2
  exit 2
fi

python3 -c "import jsonschema" 2>/dev/null || {
  echo "ERROR: python3 'jsonschema' package is not installed." >&2
  echo "       Install it with:  pip3 install jsonschema" >&2
  exit 2
}

if [[ ! -f "${CONFIG_PATH}" ]]; then
  echo "ERROR: Config file not found: ${CONFIG_PATH}" >&2
  exit 1
fi

if [[ ! -f "${SCHEMA_PATH}" ]]; then
  echo "ERROR: Schema file not found: ${SCHEMA_PATH}" >&2
  exit 2
fi

# ── Validation ────────────────────────────────────────────────────────────────
python3 - <<PYEOF
import sys
import json
import jsonschema
from jsonschema import Draft7Validator, FormatChecker

CONFIG_PATH = """${CONFIG_PATH}"""
SCHEMA_PATH = """${SCHEMA_PATH}"""

# 1. Load and parse config
try:
    with open(CONFIG_PATH, "r") as f:
        raw = f.read().strip()
    if not raw:
        print("ERROR: Config file is empty.", file=sys.stderr)
        sys.exit(1)
    config = json.loads(raw)
except json.JSONDecodeError as e:
    print(f"ERROR: Config file is not valid JSON: {e}", file=sys.stderr)
    sys.exit(1)
except Exception as e:
    print(f"ERROR: Could not read config: {e}", file=sys.stderr)
    sys.exit(1)

# 2. Load schema
try:
    with open(SCHEMA_PATH, "r") as f:
        schema = json.load(f)
except Exception as e:
    print(f"ERROR: Could not load schema: {e}", file=sys.stderr)
    sys.exit(2)

# 3. Validate
validator = Draft7Validator(schema, format_checker=FormatChecker())
errors = sorted(validator.iter_errors(config), key=lambda e: list(e.path))

if not errors:
    print("✅  PASS — openclaw.json is valid.")
    sys.exit(0)

print(f"❌  FAIL — openclaw.json has {len(errors)} validation error(s):\n", file=sys.stderr)
for i, err in enumerate(errors, 1):
    path = " → ".join(str(p) for p in err.absolute_path) or "(root)"
    print(f"  [{i}] Path   : {path}", file=sys.stderr)
    print(f"       Message: {err.message}", file=sys.stderr)
    if err.context:
        for sub in err.context:
            sub_path = " → ".join(str(p) for p in sub.absolute_path) or "(root)"
            print(f"         - {sub_path}: {sub.message}", file=sys.stderr)
    print("", file=sys.stderr)
sys.exit(1)
PYEOF
