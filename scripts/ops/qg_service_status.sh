#!/bin/bash
# qg_service_status.sh - shows whether each portal service is active
set -euo pipefail
# shellcheck source=ops.conf
source "${OPS_CONF:-$(dirname "$0")/ops.conf}"
# shellcheck source=lib/ops_log.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/ops_log.sh"
SYSTEMCTL="${SYSTEMCTL:-systemctl}"
ops_log_init "$#"

for svc in $SERVICES; do
    state=$($SYSTEMCTL is-active "$svc" 2>/dev/null || true)
    echo "$svc: ${state:-unknown}"
    if [ "${state:-unknown}" = "active" ]; then level=info; else level=warning; fi
    ops_log "$level" "Service state" service="$svc" state="${state:-unknown}"
done
