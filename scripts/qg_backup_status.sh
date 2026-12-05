#!/bin/bash
# qg_backup_status.sh - reads last night's backup job results from the backup server API
# Quellmoor Group (fictional) - training exercise. The API and token file are invented.

set -u
API="https://backup.int.quellmoor.example/api/v2/jobs?since=24h"
TOKEN_FILE="${TOKEN_FILE:-$HOME/.qg_backup_token}"

response=$(curl -s --connect-timeout 5 --max-time 30 -H "Authorization: Bearer $(cat "$TOKEN_FILE")" "$API")
failed=$(echo "$response" | jq '[.jobs[] | select(.result != "success")] | length')
total=$(echo "$response" | jq '.jobs | length')

echo "Backup jobs in the last 24 hours: $total, not successful: $failed"
echo "$response" | jq -r '.jobs[] | select(.result != "success") | "  \(.name): \(.result)"'
