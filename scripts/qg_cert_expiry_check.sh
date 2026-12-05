#!/bin/bash
# qg_cert_expiry_check.sh - warns when a portal TLS certificate expires within 30 days
# Quellmoor Group (fictional) - training exercise. Hostnames are invented.

set -u
WARN_DAYS=30
HOSTS="portal.quellmoor.example portal-api.int.quellmoor.example auth.int.quellmoor.example"

for host in $HOSTS; do
    end=$(echo | timeout 10 openssl s_client -servername "$host" -connect "$host:443" 2>/dev/null \
          | openssl x509 -noout -enddate | cut -d= -f2)
    if [ -z "$end" ]; then
        echo "ERROR $host: no certificate returned"
        continue
    fi
    days=$(( ($(date -d "$end" +%s) - $(date +%s)) / 86400 ))
    if [ "$days" -lt "$WARN_DAYS" ]; then
        echo "WARN  $host expires in $days days ($end)"
    else
        echo "OK    $host expires in $days days"
    fi
done
