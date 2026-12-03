#!/bin/bash
# qg_api_smoke_test.sh - runs three read-only calls against the portal API after a deployment
# Quellmoor Group (fictional) - training exercise. The API is invented.

set -u
BASE="${BASE:-https://portal-api.int.quellmoor.example}"

echo "Version:"
curl -s --connect-timeout 5 --max-time 30 "$BASE/api/version"
echo
echo "Sites (first page):"
curl -s --connect-timeout 5 --max-time 30 "$BASE/api/sites?page=1&size=5" | jq -r '.items[].name'
echo "Report export (small):"
curl -s --connect-timeout 5 --max-time 30 -o /tmp/smoke_report.csv -w '%{http_code} in %{time_total}s\n' "$BASE/api/reports/export?site=demo&days=1"
