#!/bin/bash
# qg_user_audit.sh - lists local accounts with a login shell (UID 1000 and above)
set -euo pipefail
# shellcheck source=lib/ops_log.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/ops_log.sh"
PASSWD_FILE="${PASSWD_FILE:-/etc/passwd}"
ops_log_init passwd_file="$PASSWD_FILE"

echo "Local accounts with a login shell:"
awk -F: '$3 >= 1000 && $7 !~ /(nologin|false)$/ { printf "%s\t%s\t%s\t%s\n", $1, $3, $6, $7 }' "$PASSWD_FILE" |
    while IFS=$'\t' read -r user uid home shell; do
        printf "  %-20s uid=%-6s home=%s\n" "$user" "$uid" "$home"
        ops_log info "Local account with a login shell" user="$user" uid:="$uid" home="$home" shell="$shell"
    done
