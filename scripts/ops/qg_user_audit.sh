#!/bin/bash
# qg_user_audit.sh - lists local accounts with a login shell (UID 1000 and above)
set -euo pipefail
# Run the last part of a pipeline in this shell, so the account count survives it.
shopt -s lastpipe
# shellcheck source=lib/ops_log.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/ops_log.sh"
PASSWD_FILE="${PASSWD_FILE:-/etc/passwd}"
ops_log_init "$#" passwd_file="$PASSWD_FILE"

echo "Local accounts with a login shell:"
# The account details go to the console only. The JSON log gets just the count:
# no user names, UIDs, home folders or shells.
count=0
awk -F: '$3 >= 1000 && $7 !~ /(nologin|false)$/ { printf "  %-20s uid=%-6s home=%s\n", $1, $3, $6 }' "$PASSWD_FILE" |
    while IFS= read -r line; do
        printf '%s\n' "$line"
        count=$((count + 1))
    done
ops_log info "Local accounts with a login shell counted" account_count:="$count"
