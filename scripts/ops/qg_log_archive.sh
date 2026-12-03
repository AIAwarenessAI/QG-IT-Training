#!/bin/bash
# qg_log_archive.sh - moves portal logs older than N days into the archive folder
# Usage: qg_log_archive.sh [--dry-run] [DAYS]   (default 14)
set -euo pipefail
# shellcheck source=ops_logging.sh
source "$(dirname "$0")/ops_logging.sh"
ops_log_on_exit "Log archive" "${1:-}"
# shellcheck source=ops.conf
source "${OPS_CONF:-$(dirname "$0")/ops.conf}"
DRY_RUN=0
if [ "${1:-}" = "--dry-run" ]; then DRY_RUN=1; shift; fi
DAYS="${1:-14}"

if [ "$DRY_RUN" -eq 0 ]; then
    mkdir -p "$ARCHIVE_DIR"
fi
find "$LOG_ROOT" -maxdepth 1 -name '*.log.*' -mtime +"$DAYS" -print | while read -r f; do
    if [ "$DRY_RUN" -eq 1 ]; then
        echo "Would archive $f"
    else
        mv "$f" "$ARCHIVE_DIR/"
        echo "Archived $f"
    fi
done
