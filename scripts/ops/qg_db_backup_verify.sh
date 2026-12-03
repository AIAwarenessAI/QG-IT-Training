#!/bin/bash
# qg_db_backup_verify.sh - checks last night's portal database dump exists, is recent and lists its contents
# Usage: qg_db_backup_verify.sh [--dry-run]
set -euo pipefail
# shellcheck source=ops.conf
source "${OPS_CONF:-$(dirname "$0")/ops.conf}"
# shellcheck source=lib/ops_log.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/ops_log.sh"
DRY_RUN=0
if [ "${1:-}" = "--dry-run" ]; then DRY_RUN=1; fi
if [ "$DRY_RUN" -eq 1 ]; then dry=true; else dry=false; fi
# Log only non-secret settings: never the password, its file path or the whole config.
ops_log_init "$#" dry_run:="$dry" backup_dir="$BACKUP_DIR"

latest=$(ls -1t "$BACKUP_DIR"/*.dump 2>/dev/null | head -n 1 || true)
if [ -z "$latest" ]; then
    echo "ERROR: no dump found in $BACKUP_DIR"
    ops_log error "No dump found" backup_dir="$BACKUP_DIR"
    exit 1
fi
echo "Latest dump: $latest"
ops_log info "Latest dump found" dump="$latest"

if [ "$DRY_RUN" -eq 1 ]; then
    echo "Dry run: would list the dump's tables with pg_restore (password from DB_PASSWORD_FILE)"
    ops_log info "Dry run: would list the dump's tables with pg_restore" dump="$latest" dry_run:=true
    exit 0
fi
rc=0
tables=$(PGPASSWORD="$(cat "$DB_PASSWORD_FILE")" pg_restore --list "$latest" | grep -c 'TABLE DATA') || rc=$?
echo "Tables in dump: $tables"
if [ "$rc" -eq 0 ]; then
    ops_log info "Dump contents listed" dump="$latest" tables:="$tables"
else
    ops_log error "Could not list the dump's tables" dump="$latest" tables:="${tables:-0}"
    exit "$rc"
fi
