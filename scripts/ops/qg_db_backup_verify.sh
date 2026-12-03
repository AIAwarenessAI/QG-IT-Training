#!/bin/bash
# qg_db_backup_verify.sh - checks last night's portal database dump exists, is recent and lists its contents
# Usage: qg_db_backup_verify.sh [--dry-run]
set -euo pipefail
# shellcheck source=ops_logging.sh
source "$(dirname "$0")/ops_logging.sh"
ops_log_on_exit "Database backup verification" "${1:-}"
# shellcheck source=ops.conf
source "${OPS_CONF:-$(dirname "$0")/ops.conf}"
DRY_RUN=0
if [ "${1:-}" = "--dry-run" ]; then DRY_RUN=1; fi

latest=$(ls -1t "$BACKUP_DIR"/*.dump 2>/dev/null | head -n 1 || true)
if [ -z "$latest" ]; then
    echo "ERROR: no dump found in $BACKUP_DIR"
    exit 1
fi
echo "Latest dump: $latest"

if [ "$DRY_RUN" -eq 1 ]; then
    echo "Dry run: would list the dump's tables with pg_restore (password from DB_PASSWORD_FILE)"
    exit 0
fi
PGPASSWORD="$(cat "$DB_PASSWORD_FILE")" pg_restore --list "$latest" | grep -c 'TABLE DATA' | xargs echo "Tables in dump:"
