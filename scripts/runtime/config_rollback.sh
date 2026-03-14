#!/usr/bin/env bash
# config_rollback.sh — Restore openclaw.json from a backup.
#
# Usage:
#   config_rollback.sh [OPTIONS]
#   config_rollback.sh --list                  # list available backups
#   config_rollback.sh                         # restore latest backup
#   config_rollback.sh --index N               # restore Nth most-recent backup (1=latest)
#   config_rollback.sh --file PATH             # restore a specific backup file
#
# Options:
#   --config-dest PATH   Target config path (default: ~/.openclaw/openclaw.json)
#   --backup-dir PATH    Backup directory (default: ~/.openclaw/config-backups)
#   --schema PATH        Schema override for post-restore validation
#   --list               List available backups and exit
#   --index N            Restore Nth most-recent backup (1 = latest, default: 1)
#   --file PATH          Restore a specific backup file
#   --skip-validate      Skip schema validation of the backup before restore
#   --dry-run            Show what would be restored; do not write
#   --quiet              Suppress informational output
#
# Exit codes:
#   0 — success
#   1 — validation failed
#   2 — usage / dependency / no backups available
#   3 — filesystem error

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"

# ── Defaults ──────────────────────────────────────────────────────────────────
DEST_CONFIG="${OPENCLAW_CONFIG:-${HOME}/.openclaw/openclaw.json}"
BACKUP_DIR="${OPENCLAW_BACKUP_DIR:-${HOME}/.openclaw/config-backups}"
SCHEMA_PATH="${OPENCLAW_SCHEMA:-${REPO_ROOT}/schemas/openclaw-config.schema.json}"
LIST_ONLY=false
INDEX=1
SPECIFIC_FILE=""
SKIP_VALIDATE=false
DRY_RUN=false
QUIET=false

# ── Argument parsing ──────────────────────────────────────────────────────────
while [[ $# -gt 0 ]]; do
  case "$1" in
    --config-dest)   DEST_CONFIG="$2"; shift 2 ;;
    --backup-dir)    BACKUP_DIR="$2"; shift 2 ;;
    --schema)        SCHEMA_PATH="$2"; shift 2 ;;
    --list)          LIST_ONLY=true; shift ;;
    --index)         INDEX="$2"; shift 2 ;;
    --file)          SPECIFIC_FILE="$2"; shift 2 ;;
    --skip-validate) SKIP_VALIDATE=true; shift ;;
    --dry-run)       DRY_RUN=true; shift ;;
    --quiet)         QUIET=true; shift ;;
    *) echo "ERROR: Unknown option: $1" >&2; exit 2 ;;
  esac
done

# ── Helpers ───────────────────────────────────────────────────────────────────
log() { $QUIET || echo "$*"; }
log_err() { echo "ERROR: $*" >&2; }

# ── List mode ─────────────────────────────────────────────────────────────────
list_backups() {
  if [[ ! -d "${BACKUP_DIR}" ]]; then
    echo "No backup directory found: ${BACKUP_DIR}"
    return
  fi

  mapfile -t BACKUPS < <(find "${BACKUP_DIR}" -maxdepth 1 -name 'openclaw.json.*.bak' | sort -r)

  if [[ ${#BACKUPS[@]} -eq 0 ]]; then
    echo "No backups found in: ${BACKUP_DIR}"
    return
  fi

  echo "Available backups (newest first):"
  local i=1
  for f in "${BACKUPS[@]}"; do
    local ts size
    ts="$(basename "$f" | sed 's/openclaw\.json\.\(.*\)\.bak/\1/')"
    size="$(wc -c < "$f" | tr -d ' ')"
    printf "  [%d] %s  (%s bytes)  %s\n" "$i" "$ts" "$size" "$f"
    (( i++ ))
  done
}

if $LIST_ONLY; then
  list_backups
  exit 0
fi

# ── Resolve which backup to restore ──────────────────────────────────────────
if [[ -n "${SPECIFIC_FILE}" ]]; then
  RESTORE_FROM="${SPECIFIC_FILE}"
  if [[ ! -f "${RESTORE_FROM}" ]]; then
    log_err "Specified backup file not found: ${RESTORE_FROM}"
    exit 2
  fi
else
  if [[ ! -d "${BACKUP_DIR}" ]]; then
    log_err "Backup directory not found: ${BACKUP_DIR}"
    exit 2
  fi

  mapfile -t BACKUPS < <(find "${BACKUP_DIR}" -maxdepth 1 -name 'openclaw.json.*.bak' | sort -r)

  if [[ ${#BACKUPS[@]} -eq 0 ]]; then
    log_err "No backups found in: ${BACKUP_DIR}"
    exit 2
  fi

  if [[ "${INDEX}" -lt 1 || "${INDEX}" -gt "${#BACKUPS[@]}" ]]; then
    log_err "Index ${INDEX} out of range (1–${#BACKUPS[@]})."
    exit 2
  fi

  RESTORE_FROM="${BACKUPS[$(( INDEX - 1 ))]}"
fi

log "Config Rollback"
log "  restore from : ${RESTORE_FROM}"
log "  destination  : ${DEST_CONFIG}"
$DRY_RUN && log "  [DRY RUN — no files will be written]"
log ""

# ── Validate the backup before restoring ─────────────────────────────────────
if ! $SKIP_VALIDATE; then
  if [[ -f "${SCHEMA_PATH}" ]]; then
    log "Validating backup before restore..."
    VALIDATE_OUT="$("${SCRIPT_DIR}/validate_config.sh" "${RESTORE_FROM}" "${SCHEMA_PATH}" 2>&1)" || {
      log_err "Backup failed schema validation — restore aborted."
      echo "${VALIDATE_OUT}" >&2
      echo "Tip: use --skip-validate to force restore." >&2
      exit 1
    }
    log "  ✅ Backup is valid."
  else
    log "  (Schema not found at ${SCHEMA_PATH} — skipping validation)"
  fi
fi

if $DRY_RUN; then
  log ""
  log "Dry run complete — no files written."
  exit 0
fi

# ── Perform restore via atomic write ─────────────────────────────────────────
DEST_DIR="$(dirname "${DEST_CONFIG}")"
mkdir -p "${DEST_DIR}" || { log_err "Cannot create dest directory: ${DEST_DIR}"; exit 3; }

TMPFILE="$(mktemp "${DEST_DIR}/.openclaw_rollback_tmp.XXXXXXXXXX")"
RENAMED=false
cleanup() {
  if ! $RENAMED; then
    rm -f "${TMPFILE}" 2>/dev/null || true
  fi
}
trap cleanup EXIT

cp "${RESTORE_FROM}" "${TMPFILE}"
mv "${TMPFILE}" "${DEST_CONFIG}"
RENAMED=true

log "✅ Rollback complete — config restored from backup."
log "   Restored: $(basename "${RESTORE_FROM}")"
