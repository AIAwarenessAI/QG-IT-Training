#!/bin/bash
# qg_service_status.sh - shows whether each portal service is active
set -euo pipefail
# shellcheck source=ops.conf
source "${OPS_CONF:-$(dirname "$0")/ops.conf}"
SYSTEMCTL="${SYSTEMCTL:-systemctl}"

for svc in $SERVICES; do
    state=$($SYSTEMCTL is-active "$svc" 2>/dev/null || true)
    echo "$svc: ${state:-unknown}"
done
