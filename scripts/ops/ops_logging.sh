#!/bin/bash

ops_json_escape() {
    local LC_ALL=C value="$1" char escaped i
    REPLY=
    for ((i = 0; i < ${#value}; i++)); do
        char=${value:i:1}
        case "$char" in
            '"') REPLY+='\"' ;;
            \\) REPLY+="\\\\" ;;
            $'\b') REPLY+='\b' ;;
            $'\f') REPLY+='\f' ;;
            $'\n') REPLY+='\n' ;;
            $'\r') REPLY+='\r' ;;
            $'\t') REPLY+='\t' ;;
            *)
                if [[ "$char" < ' ' ]]; then
                    printf -v escaped '\\u%04x' "'$char"
                    REPLY+="$escaped"
                else
                    REPLY+="$char"
                fi
                ;;
        esac
    done
}

ops_log_exit() {
    local status="$1" level=info message="Script completed successfully"
    local timestamp script log_file="${OPS_JSON_LOG:-/var/log/qg-ops/ops.jsonl}"
    if [ "$status" -ne 0 ]; then
        level=error
        message="Script failed (exit status $status)"
    fi
    timestamp=$(date -u '+%Y-%m-%dT%H:%M:%SZ') || return 0
    ops_json_escape "${0##*/}"
    script="$REPLY"
    mkdir -p -- "$(dirname -- "$log_file")" &&
        printf '{"timestamp":"%s","script":"%s","level":"%s","message":"%s"}\n' \
            "$timestamp" "$script" "$level" "$message" >> "$log_file"
    return 0
}

ops_log_init() {
    if [ "${1:-}" != "--dry-run" ]; then
        trap 'ops_log_exit "$?" 2>/dev/null || true' EXIT
    fi
}
