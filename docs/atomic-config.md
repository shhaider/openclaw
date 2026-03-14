# Atomic Config Write & Rollback

> Part of OpenClaw Sprint 2 — `oc-12-atomic-config`

## Overview

OpenClaw's live configuration (`~/.openclaw/openclaw.json`) is critical: a corrupt write leaves the runtime in an unbootable state. This module ensures every config write is:

1. **Validated** — rejected before touching the live file if schema-invalid
2. **Atomic** — POSIX `rename(2)` swap; no partial-write window
3. **Backed up** — last N timestamped backups retained automatically
4. **Recoverable** — one-command rollback to any retained backup

---

## Scripts

| Script | Purpose |
|---|---|
| `scripts/runtime/atomic_config_write.sh` | Write a new config atomically with validation + backup |
| `scripts/runtime/config_rollback.sh` | Restore a previous backup |
| `scripts/runtime/validate_config.sh` | Validate a config file against the JSON Schema (Sprint 1) |

---

## atomic_config_write.sh

### Usage

```bash
scripts/runtime/atomic_config_write.sh <new-config-path> [OPTIONS]
```

### Options

| Flag | Default | Description |
|---|---|---|
| `--config-dest PATH` | `~/.openclaw/openclaw.json` | Where to write the final config |
| `--backup-dir PATH` | `~/.openclaw/config-backups` | Where to store timestamped backups |
| `--max-backups N` | `3` | Max backup copies to retain (oldest pruned) |
| `--schema PATH` | `schemas/openclaw-config.schema.json` | JSON Schema for validation |
| `--dry-run` | off | Validate and preview; do not write |
| `--quiet` | off | Suppress informational output |

### Exit Codes

| Code | Meaning |
|---|---|
| 0 | Success — config swapped atomically |
| 1 | Validation failed — live config untouched |
| 2 | Usage / dependency error |
| 3 | Filesystem error (backup or rename failed) |

### Environment Variables

These override defaults when set:

- `OPENCLAW_CONFIG` — destination config path
- `OPENCLAW_BACKUP_DIR` — backup directory
- `OPENCLAW_MAX_BACKUPS` — max backup count
- `OPENCLAW_SCHEMA` — schema file path

### Example

```bash
# Write a new config safely
scripts/runtime/atomic_config_write.sh /tmp/my-new-config.json

# Custom destination and 5 backup versions
scripts/runtime/atomic_config_write.sh /tmp/my-config.json \
  --config-dest /srv/openclaw/openclaw.json \
  --backup-dir /srv/openclaw/backups \
  --max-backups 5

# Dry run — validate only, no writes
scripts/runtime/atomic_config_write.sh /tmp/my-config.json --dry-run
```

### Design: Write Path

```
<new-config-path>
       │
       ▼
  cp → <dest-dir>/.openclaw_cfg_tmp.XXXXXX   (temp on same FS as dest)
       │
       ▼ validate_config.sh
  FAIL → exit 1 (live config untouched, temp cleaned up)
  PASS ↓
       │
       ▼
  cp live → <backup-dir>/openclaw.json.<timestamp>.bak
       │
       ▼ prune oldest if > max-backups
       │
       ▼
  mv temp → <dest-config>   (atomic POSIX rename)
```

Because the temp file lives in the same directory as the destination, the final `mv` is always a same-device rename — guaranteed atomic by the kernel.

---

## config_rollback.sh

### Usage

```bash
# List available backups
scripts/runtime/config_rollback.sh --list

# Restore latest backup (default)
scripts/runtime/config_rollback.sh

# Restore 2nd most recent backup
scripts/runtime/config_rollback.sh --index 2

# Restore a specific backup file
scripts/runtime/config_rollback.sh --file ~/.openclaw/config-backups/openclaw.json.20260314T050000Z.bak
```

### Options

| Flag | Default | Description |
|---|---|---|
| `--config-dest PATH` | `~/.openclaw/openclaw.json` | Where to restore the config |
| `--backup-dir PATH` | `~/.openclaw/config-backups` | Backup directory to search |
| `--schema PATH` | `schemas/openclaw-config.schema.json` | Schema for pre-restore validation |
| `--list` | — | List backups and exit |
| `--index N` | `1` | Restore Nth most-recent backup |
| `--file PATH` | — | Restore a specific backup file |
| `--skip-validate` | off | Restore without schema check |
| `--dry-run` | off | Preview; do not write |
| `--quiet` | off | Suppress informational output |

### Exit Codes

| Code | Meaning |
|---|---|
| 0 | Success — config restored |
| 1 | Backup validation failed |
| 2 | Usage / no backups found |
| 3 | Filesystem error |

### Example

```bash
# List backups
scripts/runtime/config_rollback.sh --list
# Available backups (newest first):
#   [1] 20260314T051200Z  (12420 bytes)  /home/user/.openclaw/config-backups/openclaw.json.20260314T051200Z.bak
#   [2] 20260314T050000Z  (12418 bytes)  /home/user/.openclaw/config-backups/openclaw.json.20260314T050000Z.bak

# Rollback to latest
scripts/runtime/config_rollback.sh

# Rollback even if backup schema-invalid (emergency)
scripts/runtime/config_rollback.sh --skip-validate
```

---

## Backup Naming & Retention

Backups are named: `openclaw.json.<UTC-timestamp>.bak`

Example: `openclaw.json.20260314T051200Z.bak`

The `--max-backups` ceiling (default 3) is enforced after each write. The oldest backups are pruned first. Set `OPENCLAW_MAX_BACKUPS=0` to disable backup pruning (keep all).

---

## Safety Properties

| Property | Guarantee |
|---|---|
| No partial write | Temp file on same FS; `rename(2)` is atomic |
| No silent corruption | Validation runs before backup+swap |
| Live config unchanged on failure | Exit 1 leaves dest untouched; temp cleaned up on EXIT trap |
| Rollback is also atomic | Rollback uses same temp+rename pattern |
| Backup validated before restore | Schema check before rollback; `--skip-validate` for emergencies |

---

## Tests

Run the test suite:

```bash
bash scripts/runtime/tests/test_atomic_config.sh
```

Requires: `bash`, `python3`, `jsonschema` pip package.
