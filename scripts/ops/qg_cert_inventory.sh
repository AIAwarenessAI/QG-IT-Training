#!/bin/bash
# qg_cert_inventory.sh - lists certificate files on this server and their expiry dates
set -euo pipefail
# shellcheck source=ops.conf
source "${OPS_CONF:-$(dirname "$0")/ops.conf}"
# shellcheck source=lib/ops_log.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/ops_log.sh"
ops_log_init "$#" cert_dir="$CERT_DIR"

echo "Certificates in $CERT_DIR:"
for c in "$CERT_DIR"/*.crt; do
    [ -e "$c" ] || { echo "  none found"; ops_log warning "No certificates found" cert_dir="$CERT_DIR"; break; }
    end=$(openssl x509 -noout -enddate -in "$c" | cut -d= -f2)
    echo "  $(basename "$c"): expires $end"
    ops_log info "Certificate" certificate="$(basename "$c")" path="$c" not_after="$end"
done
