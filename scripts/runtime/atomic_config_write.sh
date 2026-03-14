#!/usr/bin/env bash
# atomic_config_write.sh — Atomic config write with backup and validation gate.
#
# Usage:
#   atomic_config_write.sh <new-config-path> [OPTIONS]
#
# Options:
#   --config-dest PATH   Target config path (default: ~/.openclaw/openclaw.json)
#   --backup-dir PATH    Backup directory (default: ~/.openclaw/config-backups)
#   --max-backups N      Max backup versions to keep (default: 3)
#   --schema PATH        Schema file override
#   --dry-run            Validate and show what would happen; do not write
#   --quiet              Suppress informational output
#
# Exit codes:
#   0 — success (config written atomically)
#   1 — validation failed (live config untouched)
#   2 — usage / dependency error
#   3 — filesystem error (backup or rename failed)
#
# Design:
#   1. Copy <new-config-path> to a temp file on the same filesystem as the dest
#   2. Validate the temp file against schema
#   3. Backup current live config (timestamped)
#   4. Prune old backups beyond max
#   5. Rename temp → dest (atomic on POSIX filesystems; same-device guaranteed)

set -euo pipefail

# ── Resolve repo root ─────────────────────────────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"

# ── Defaults ──────────────────────────────────────────────────────────────────
DEST_CONFIG="${OPENCLAW_CONFIG:-${HOME}/.openclaw/openclaw.json}"
BACKUP_DIR="${OPENCLAW_BACKUP_DIR:-${HOME}/.openclaw/config-backups}"
MAX_BACKUPS="${OPENCLAW_MAX_BACKUPS:-3}"
SCHEMA_PATH="${OPENCLAW_SCHEMA:-${REPO_ROOT}/schemas/openclaw-config.schema.json}"
DRY_RUN=false
QUIET=false
NEW_CONFIG=""

# ── Argument parsing ──────────────────────────────────────────────────────────
if [[ $# -lt 1 ]]; then
  echo "Usage: atomic_config_write.sh <new-config-path> [--config-dest PATH] [--backup-dir PATH] [--max-backups N] [--schema PATH] [--dry-run] [--quiet]" >&2
  exit 2
fi

NEW_CONFIG="$1"
shift

while [[ $# -gt 0 ]]; do
  case "$1" in
    --config-dest)   DEST_CONFIG="$2"; shift 2 ;;
    --backup-dir)    BACKUP_DIR="$2"; shift 2 ;;
    --max-backups)   MAX_BACKUPS="$2"; shift 2 ;;
    --schema)        SCHEMA_PATH="$2"; shift 2 ;;
    --dry-run)       DRY_RUN=true; shift ;;
    --quiet)         QUIET=true; shift ;;
    *) echo "ERROR: Unknown option: $1" >&2; exit 2 ;;
  esac
done

# ── Helpers ───────────────────────────────────────────────────────────────────
log() { $QUIET || echo "$*"; }
log_err() { echo "ERROR: $*" >&2; }

# ── Pre-flight ────────────────────────────────────────────────────────────────
if [[ ! -f "${NEW_CONFIG}" ]]; then
  log_err "New config file not found: ${NEW_CONFIG}"
  exit 2
fi

if [[ ! -f "${SCHEMA_PATH}" ]]; then
  log_err "Schema file not found: ${SCHEMA_PATH}"
  exit 2
fi

if ! command -v python3 &>/dev/null; then
  log_err "python3 is required but not found in PATH."
  exit 2
fi

python3 -c "import jsonschema" 2>/dev/null || {
  log_err "python3 'jsonschema' package is not installed. Run: pip3 install jsonschema"
  exit 2
}

# ── Compute dest directory and prepare ───────────────────────────────────────
DEST_DIR="$(dirname "${DEST_CONFIG}")"
mkdir -p "${DEST_DIR}" || { log_err "Cannot create dest directory: ${DEST_DIR}"; exit 3; }
mkdir -p "${BACKUP_DIR}" || { log_err "Cannot create backup directory: ${BACKUP_DIR}"; exit 3; }

log "Atomic Config Write"
log "  source      : ${NEW_CONFIG}"
log "  destination : ${DEST_CONFIG}"
log "  backup dir  : ${BACKUP_DIR}"
log "  max backups : ${MAX_BACKUPS}"
log "  schema      : ${SCHEMA_PATH}"
$DRY_RUN && log "  [DRY RUN — no files will be written]"
log ""

# ── Step 1: Copy to temp on same filesystem as dest ──────────────────────────
TMPFILE="$(mktemp "${DEST_DIR}/.openclaw_cfg_tmp.XXXXXXXXXX")"
# Ensure temp is cleaned up on any exit (before rename = success)
RENAMED=false
cleanup() {
  if ! $RENAMED; then
    rm -f "${TMPFILE}" 2>/dev/null || true
  fi
}
trap cleanup EXIT

cp "${NEW_CONFIG}" "${TMPFILE}"
log "Step 1/4: Staged new config to temp file."

# ── Step 2: Validate the staged temp file ────────────────────────────────────
log "Step 2/4: Validating new config..."

VALIDATE_OUT="$("${SCRIPT_DIR}/validate_config.sh" "${TMPFILE}" "${SCHEMA_PATH}" 2>&1)" || {
  VCODE=$?
  log_err "Validation FAILED — live config NOT modified."
  echo "${VALIDATE_OUT}" >&2
  exit 1
}

log "  ✅ Validation passed."

CONTROL_PLANE_OUT="$(node "${SCRIPT_DIR}/control_plane_guard.js" validate-write --kind config --candidate "${TMPFILE}" --live "${DEST_CONFIG}" --json 2>&1)" || {
  CODE=$?
  log_err "Control-plane validation FAILED — live config NOT modified."
  echo "${CONTROL_PLANE_OUT}" >&2
  exit "${CODE}"
}

log "  ✅ Control-plane guard passed."

if $DRY_RUN; then
  log ""
  log "Dry run complete — no files written."
  exit 0
fi

# ── Step 3: Backup current live config ───────────────────────────────────────
if [[ -f "${DEST_CONFIG}" ]]; then
  TS="$(date -u +%Y%m%dT%H%M%SZ)"
  BACKUP_FILE="${BACKUP_DIR}/openclaw.json.${TS}.bak"
  cp "${DEST_CONFIG}" "${BACKUP_FILE}"
  log "Step 3/4: Backed up current config → ${BACKUP_FILE}"

  # Prune old backups beyond MAX_BACKUPS (oldest first)
  BACKUP_COUNT="$(find "${BACKUP_DIR}" -maxdepth 1 -name 'openclaw.json.*.bak' | wc -l)"
  if [[ "${BACKUP_COUNT}" -gt "${MAX_BACKUPS}" ]]; then
    EXCESS=$(( BACKUP_COUNT - MAX_BACKUPS ))
    log "  Pruning ${EXCESS} old backup(s) (keeping ${MAX_BACKUPS})..."
    find "${BACKUP_DIR}" -maxdepth 1 -name 'openclaw.json.*.bak' \
      | sort \
      | head -n "${EXCESS}" \
      | xargs rm -f
  fi
else
  log "Step 3/4: No existing config to back up (first write)."
fi

# ── Step 4: Atomic rename ────────────────────────────────────────────────────
mv "${TMPFILE}" "${DEST_CONFIG}"
RENAMED=true
log "Step 4/4: Atomically swapped new config into place."
log ""
log "✅ Done — config updated atomically."
