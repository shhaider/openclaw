# Config Schema Gate — Integration Guide

## Overview

The **Config Schema Gate** prevents the OpenClaw gateway from starting with a
broken or malformed `openclaw.json`. Validation runs against a JSON Schema
(draft-07) that covers all recognised top-level configuration keys.

---

## Components

| Path | Purpose |
|---|---|
| `schemas/openclaw-config.schema.json` | JSON Schema (draft-07) for `openclaw.json` |
| `scripts/runtime/validate_config.sh` | Standalone validation script |
| `docs/config-schema-gate.md` | This guide |
| `tests/config-schema/` | Test fixtures and test runner |

---

## Quick Validation

```bash
# Validate the default config (~/.openclaw/openclaw.json)
./scripts/runtime/validate_config.sh

# Validate a specific file
./scripts/runtime/validate_config.sh /path/to/openclaw.json

# Use a custom schema
./scripts/runtime/validate_config.sh /path/to/config.json /path/to/schema.json
```

Exit codes:
- `0` — valid
- `1` — invalid (errors printed to stderr)
- `2` — usage/dependency error (missing tool or schema)

---

## Integration Patterns

### 1. Pre-write hook (shell)

Validate _before_ atomically writing the config file:

```bash
#!/usr/bin/env bash
# Example: safe-write-config.sh
set -euo pipefail

NEW_CONFIG="$1"
DEST="${HOME}/.openclaw/openclaw.json"
SCHEMA="$(dirname "$0")/../schemas/openclaw-config.schema.json"

# Validate the candidate config
if ! bash "$(dirname "$0")/scripts/runtime/validate_config.sh" \
        "${NEW_CONFIG}" "${SCHEMA}"; then
  echo "Aborting: config rejected by schema gate." >&2
  exit 1
fi

# Atomic replace
cp "${DEST}" "${DEST}.bak"
cp "${NEW_CONFIG}" "${DEST}"
echo "Config written successfully."
```

### 2. Gateway startup gate

Add the following near the top of your gateway startup script or
`openclaw gateway start` wrapper:

```bash
#!/usr/bin/env bash
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

echo "→ Validating config before gateway start..."
"${REPO_ROOT}/scripts/runtime/validate_config.sh" || {
  echo "FATAL: openclaw.json failed schema validation. Gateway will not start." >&2
  exit 1
}

exec openclaw gateway start "$@"
```

### 3. systemd `ExecStartPre`

```ini
[Service]
ExecStartPre=/home/claw/clawd/scripts/runtime/validate_config.sh
ExecStart=openclaw gateway start
```

### 4. Git pre-commit hook

If your config is tracked in git:

```bash
#!/usr/bin/env bash
# .git/hooks/pre-commit
if git diff --cached --name-only | grep -q 'openclaw\.json'; then
  echo "→ openclaw.json changed — running schema validation..."
  bash scripts/runtime/validate_config.sh \
      "$(git show :openclaw.json | python3 -c 'import sys; open("/tmp/oc-staged.json","w").write(sys.stdin.read())')" \
      schemas/openclaw-config.schema.json
fi
```

---

## Schema Design Decisions

| Decision | Rationale |
|---|---|
| `additionalProperties: true` at root | Config is forward-compatible; new keys added by future OpenClaw versions should not break validation of older installs. Leaf objects use `true` where the key set is open. |
| Required keys: `agents`, `gateway` | These two sections are strictly required for the gateway to start. Missing either one renders the config non-functional. |
| `agents.defaults.model.primary` required | Without a primary model the agent cannot boot. |
| `gateway.port` range 1–65535 | Standard TCP port constraint. |
| `gateway.mode` enum | Only `local / remote / cloud` are valid operating modes. |
| Format-checker enabled | `date-time` format is checked on `meta.lastTouchedAt` to catch copy-paste errors. |

---

## Extending the Schema

1. Add new properties to the relevant section in `schemas/openclaw-config.schema.json`.
2. Add a test fixture under `tests/config-schema/fixtures/`.
3. Run the test suite: `bash tests/config-schema/run_tests.sh`.

---

## Dependencies

| Tool | Version | Install |
|---|---|---|
| `python3` | ≥ 3.8 | system package |
| `jsonschema` (Python) | ≥ 4.0 | `pip3 install jsonschema` |

---

## Known Limitations

- `format: "uri"` checking for `baseUrl` fields requires the `jsonschema[format]`
  extra (`pip3 install "jsonschema[format]"`). Without it, format checks are
  advisory only.
- Secrets and API keys are stored as either plain strings or reference objects
  (`{source, provider, id}`). The schema accepts both (`{}` / no type constraint)
  to avoid false positives on the mixed shapes used in production.
