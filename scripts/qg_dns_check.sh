#!/bin/bash
# qg_dns_check.sh - confirms the portal names resolve on both internal DNS servers
# Quellmoor Group (fictional) - training exercise. Names and addresses are invented.

set -u
SERVERS="10.20.0.10 10.20.0.11"
NAMES="portal.quellmoor.example portal-api.int.quellmoor.example db-portal.int.quellmoor.example"

for server in $SERVERS; do
    for name in $NAMES; do
        answer=$(dig +short +time=3 +tries=2 "@$server" "$name")
        if [ -z "$answer" ]; then
            echo "FAIL  $name on $server: no answer"
        else
            echo "OK    $name on $server: $answer"
        fi
    done
done
