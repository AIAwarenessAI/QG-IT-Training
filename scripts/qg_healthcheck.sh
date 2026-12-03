#!/bin/bash
# qg_healthcheck.sh - checks the Quellmoor Connect portal's internal endpoints
# Quellmoor Group (fictional) - training exercise. Hostnames are invented and don't resolve.

set -u
FAILED=0

check() {
    local name="$1" url="$2"
    status=$(curl -s --connect-timeout 5 --max-time 10 -o /dev/null -w '%{http_code}' "$url")
    if [ "$status" = "200" ]; then
        echo "OK    $name ($url)"
    else
        echo "FAIL  $name ($url) returned $status"
        FAILED=$((FAILED + 1))
    fi
}

check "Portal web"        "https://portal-web.int.quellmoor.example/health"
check "Portal API"        "https://portal-api.int.quellmoor.example/api/health"
check "Auth service"      "https://auth.int.quellmoor.example/healthz"
check "Building gateway"  "https://bms-gateway.int.quellmoor.example/status"
check "Report service"    "https://reports.int.quellmoor.example/health/ready"

echo "$FAILED endpoint(s) failed"
exit $FAILED
