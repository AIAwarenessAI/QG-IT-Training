#!/bin/bash
# qg_log_archive.sh - moves portal logs older than N days into the archive folder
# Usage: qg_log_archive.sh [--dry-run] [DAYS]   (default 14)
set -euo pipefail
# shellcheck source=ops.conf
source "${OPS_CONF:-$(dirname "$0")/ops.conf}"
# shellcheck source=lib/ops_log.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/ops_log.sh"
ARG_COUNT=$#
DRY_RUN=0
if [ "${1:-}" = "--dry-run" ]; then DRY_RUN=1; shift; fi
DAYS="${1:-14}"
if [ "$DRY_RUN" -eq 1 ]; then dry=true; else dry=false; fi
ops_log_init "$ARG_COUNT" dry_run:="$dry" log_root="$LOG_ROOT" archive_dir="$ARCHIVE_DIR"

# A dry run changes nothing, so it doesn't create the archive folder either.
if [ "$DRY_RUN" -eq 0 ]; then mkdir -p "$ARCHIVE_DIR"; fi
find "$LOG_ROOT" -maxdepth 1 -name '*.log.*' -mtime +"$DAYS" -print | while read -r f; do
    if [ "$DRY_RUN" -eq 1 ]; then
        echo "Would archive $f"
        ops_log info "Would archive log file" file="$f" dry_run:=true
    else
        mv "$f" "$ARCHIVE_DIR/"
        echo "Archived $f"
        ops_log info "Archived log file" file="$f" destination="$ARCHIVE_DIR" dry_run:=false
    fi
done
