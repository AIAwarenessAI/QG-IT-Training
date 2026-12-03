#!/bin/bash
# ops_log.sh - shared structured JSON logging for the scripts in scripts/ops
#
# Source this file, then call ops_log_init once near the top of the script,
# passing the script's argument count ($#) before any shift:
#
#   source "$(dirname "${BASH_SOURCE[0]}")/lib/ops_log.sh"
#   ops_log_init "$#"
#   ops_log info "Something happened" key=value count:=3
#
# Each call appends one JSON object (one line) to the file named in OPS_JSON_LOG
# (default /var/log/qg-ops/ops.jsonl). Every record carries:
#   timestamp  UTC, ISO 8601 (e.g. 2027-03-12T08:15:00Z)
#   script     name of the calling script
#   level      debug | info | warning | error
#   message    human-readable text
#   host, pid, run_id  to group the records of one run
# Extra fields are passed as key=value (JSON string) or key:=value (raw JSON,
# for numbers and booleans only).
#
# The logger never writes to stdout, so the scripts' console output is unchanged.
# A failure to write the log never stops the calling script; it is reported once
# on stderr.
#
# Never pass secrets, secret file paths, the whole configuration, the raw script
# arguments or personal data (user names, home folders) to ops_log.

OPS_JSON_LOG="${OPS_JSON_LOG:-/var/log/qg-ops/ops.jsonl}"

# Escape a string for use inside a JSON string literal.
_ops_json_escape() {
    local s=$1 out="" c i
    s=${s//\\/\\\\}
    s=${s//\"/\\\"}
    s=${s//$'\n'/\\n}
    s=${s//$'\r'/\\r}
    s=${s//$'\t'/\\t}
    # Any other control characters (0x01-0x1f, 0x7f) become \u00XX.
    if [[ $s == *[$'\001'-$'\037'$'\177']* ]]; then
        for ((i = 0; i < ${#s}; i++)); do
            c=${s:i:1}
            if [[ $c == [$'\001'-$'\037'$'\177'] ]]; then
                printf -v c '\\u%04x' "'$c"
            fi
            out+=$c
        done
        s=$out
    fi
    printf '%s' "$s"
}

# ops_log LEVEL MESSAGE [key=value | key:=json] ...
ops_log() {
    local level=$1 message=$2 line kv key val ts
    shift 2
    ts=$(date -u +%Y-%m-%dT%H:%M:%SZ)
    line="{\"timestamp\":\"$ts\""
    line+=",\"script\":\"$(_ops_json_escape "$OPS_LOG_SCRIPT")\""
    line+=",\"level\":\"$(_ops_json_escape "$level")\""
    line+=",\"message\":\"$(_ops_json_escape "$message")\""
    line+=",\"host\":\"$(_ops_json_escape "$OPS_LOG_HOST")\""
    line+=",\"pid\":$$"
    line+=",\"run_id\":\"$OPS_LOG_RUN_ID\""
    for kv in "$@"; do
        if [[ $kv == *:=* && ${kv%%:=*} != *=* ]]; then
            key=${kv%%:=*}
            val=${kv#*:=}
            # Only numbers, booleans and null are accepted as raw JSON.
            if [[ $val =~ ^-?[0-9]+(\.[0-9]+)?$ || $val == true || $val == false || $val == null ]]; then
                line+=",\"$(_ops_json_escape "$key")\":$val"
            else
                line+=",\"$(_ops_json_escape "$key")\":\"$(_ops_json_escape "$val")\""
            fi
        else
            key=${kv%%=*}
            val=${kv#*=}
            line+=",\"$(_ops_json_escape "$key")\":\"$(_ops_json_escape "$val")\""
        fi
    done
    line+="}"
    # One write per record, appended, so concurrent runs don't interleave lines.
    if ! { printf '%s\n' "$line" >>"$OPS_JSON_LOG"; } 2>/dev/null; then
        if [ "${_OPS_LOG_WARNED:-0}" -eq 0 ]; then
            echo "warning: cannot write JSON log to $OPS_JSON_LOG" >&2
            _OPS_LOG_WARNED=1
        fi
    fi
    return 0
}

_ops_log_on_exit() {
    local rc=$1
    if [ "$rc" -eq 0 ]; then
        ops_log info "Run finished" exit_code:="$rc"
    else
        ops_log error "Run failed" exit_code:="$rc"
    fi
}

# ops_log_init ARG_COUNT [key=value ...]
# Records the start of the run with the number of script arguments (never their
# values) and any extra fields given, and arranges for the end of the run, and
# its exit code, to be recorded too.
ops_log_init() {
    local arg_count=${1:-0}
    shift || true
    [[ $arg_count =~ ^[0-9]+$ ]] || arg_count=0
    OPS_LOG_SCRIPT=$(basename "$0")
    OPS_LOG_HOST=$(hostname 2>/dev/null || uname -n)
    OPS_LOG_RUN_ID="$(date -u +%Y%m%dT%H%M%SZ)-$$"
    _OPS_LOG_WARNED=0
    mkdir -p "$(dirname "$OPS_JSON_LOG")" 2>/dev/null || true
    trap '_ops_log_on_exit $?' EXIT
    ops_log info "Run started" arg_count:="$arg_count" "$@"
}
