#!/bin/bash
# qg_disk_report.sh - prints file systems above a usage threshold
# Usage: qg_disk_report.sh [THRESHOLD_PERCENT]   (default 80)
set -euo pipefail
# shellcheck source=lib/ops_log.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/ops_log.sh"
THRESHOLD="${1:-80}"
DF_CMD="${DF_CMD:-df -P}"
ops_log_init threshold_percent:="$THRESHOLD"

echo "File systems at or above ${THRESHOLD}%:"
$DF_CMD | awk -v t="$THRESHOLD" 'NR > 1 { gsub("%", "", $5); if ($5 + 0 >= t) printf "%s\t%s\t%s\n", $6, $5, $1 }' |
    while IFS=$'\t' read -r mount pct dev; do
        printf "  %-30s %3s%%  %s\n" "$mount" "$pct" "$dev"
        ops_log warning "File system at or above threshold" \
            mount="$mount" device="$dev" used_percent:="$pct" threshold_percent:="$THRESHOLD"
    done
