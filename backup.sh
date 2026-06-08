#!/usr/bin/env bash
set -euo pipefail

# ── Variables ──────────────────────────────────────────
BACKUP_DIR="./backups"
TIMESTAMP="$(date +%F_%H-%M-%S)"
PASS_COUNT=0
FAIL_COUNT=0

# ── Argument check ─────────────────────────────────────
if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <source_dir> [source_dir2 ...]"
  exit 1
fi

mkdir -p "$BACKUP_DIR"
echo "Backup destination: $BACKUP_DIR"
echo "-------------------------------------------"

# ── Loop over all arguments ────────────────────────────
for SRC in "$@"; do

  if [[ ! -d "$SRC" ]]; then
    echo "[WARN] Skipping '$SRC' — not a directory"
    (( FAIL_COUNT++ )) || true
    continue
  fi

  FOLDER_NAME="$(basename "$SRC")"
  ARCHIVE="${BACKUP_DIR}/backup-${FOLDER_NAME}-${TIMESTAMP}.tar.gz"

  echo "[INFO] Archiving '$SRC' → '$ARCHIVE'"

  if tar -czf "$ARCHIVE" "$SRC" 2>/dev/null; then
    echo "[INFO] ✔ Backed up $SRC"
    (( PASS_COUNT++ )) || true
  else
    echo "[ERROR] ✘ Failed to archive '$SRC'"
    (( FAIL_COUNT++ )) || true
  fi

done

echo "-------------------------------------------"
echo "Done. ${PASS_COUNT} succeeded, ${FAIL_COUNT} failed."

if   [[ $FAIL_COUNT -eq 0 ]]; then exit 0
elif [[ $PASS_COUNT -gt 0 ]]; then exit 1
else exit 2
fi
