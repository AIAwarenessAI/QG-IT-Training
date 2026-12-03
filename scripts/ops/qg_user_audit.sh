#!/bin/bash
# qg_user_audit.sh - lists local accounts with a login shell (UID 1000 and above)
set -euo pipefail
# shellcheck source=ops_logging.sh
source "$(dirname "$0")/ops_logging.sh"
ops_log_on_exit "User audit"
PASSWD_FILE="${PASSWD_FILE:-/etc/passwd}"

echo "Local accounts with a login shell:"
awk -F: '$3 >= 1000 && $7 !~ /(nologin|false)$/ { printf "  %-20s uid=%-6s home=%s\n", $1, $3, $6 }' "$PASSWD_FILE"
