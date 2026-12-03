#!/bin/bash
# qg_cert_inventory.sh - lists certificate files on this server and their expiry dates
set -euo pipefail
# shellcheck source=ops.conf
source "${OPS_CONF:-$(dirname "$0")/ops.conf}"

echo "Certificates in $CERT_DIR:"
for c in "$CERT_DIR"/*.crt; do
    [ -e "$c" ] || { echo "  none found"; break; }
    end=$(openssl x509 -noout -enddate -in "$c" | cut -d= -f2)
    echo "  $(basename "$c"): expires $end"
done
