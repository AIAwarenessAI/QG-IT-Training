#!/bin/bash
# qg_disk_report.sh - prints file systems above a usage threshold
# Usage: qg_disk_report.sh [THRESHOLD_PERCENT]   (default 80)
set -euo pipefail
# shellcheck source=ops_logging.sh
source "$(dirname "$0")/ops_logging.sh"
ops_log_on_exit "Disk report"
THRESHOLD="${1:-80}"
DF_CMD="${DF_CMD:-df -P}"

echo "File systems at or above ${THRESHOLD}%:"
$DF_CMD | awk -v t="$THRESHOLD" 'NR > 1 { gsub("%", "", $5); if ($5 + 0 >= t) printf "  %-30s %3s%%  %s\n", $6, $5, $1 }'
