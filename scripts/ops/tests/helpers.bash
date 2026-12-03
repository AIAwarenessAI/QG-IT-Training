# Shared set-up for the scripts/ops tests (fictional training repository)
OPS_DIR="$BATS_TEST_DIRNAME/.."

# Every test writes its JSON log to its own temporary file, never to /var/log.
setup() {
    export OPS_JSON_LOG="$BATS_TEST_TMPDIR/ops.jsonl"
}

make_conf() {
    export TEST_ROOT="$BATS_TEST_TMPDIR/root"
    mkdir -p "$TEST_ROOT/logs" "$TEST_ROOT/archive" "$TEST_ROOT/backup" "$TEST_ROOT/certs"
    cat > "$BATS_TEST_TMPDIR/ops.conf" <<CONF
LOG_ROOT=$TEST_ROOT/logs
ARCHIVE_DIR=$TEST_ROOT/archive
BACKUP_DIR=$TEST_ROOT/backup
DB_HOST=db-portal.int.quellmoor.example
DB_USER=qg_backup_ro
DB_PASSWORD_FILE=$TEST_ROOT/portal-db.pass
SERVICES="qg-portal-api qg-portal-web"
CERT_DIR=$TEST_ROOT/certs
CONF
    export OPS_CONF="$BATS_TEST_TMPDIR/ops.conf"
}

# assert_json_log SCRIPT_NAME
# Checks that the JSON log exists, that every line is one JSON object with the
# required fields (timestamp in UTC ISO 8601, script, level, message), that all
# records belong to SCRIPT_NAME and one run, and that the run start and end
# were recorded.
assert_json_log() {
    local script=$1
    [ -s "$OPS_JSON_LOG" ] || { echo "JSON log $OPS_JSON_LOG is missing or empty"; return 1; }
    local n=0 line
    while IFS= read -r line; do
        n=$((n + 1))
        echo "$line" | jq -e --arg s "$script" '
            type == "object"
            and (.timestamp | type == "string" and test("^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$"))
            and .script == $s
            and (.level | IN("debug", "info", "warning", "error"))
            and (.message | type == "string" and length > 0)
        ' >/dev/null || { echo "line $n is not a valid log record: $line"; return 1; }
    done < "$OPS_JSON_LOG"
    [ "$(jq -s 'map(.run_id) | unique | length' "$OPS_JSON_LOG")" -eq 1 ] || { echo "records span several runs"; return 1; }
    [ "$(jq -s -r 'first.message' "$OPS_JSON_LOG")" = "Run started" ] || { echo "first record is not 'Run started'"; return 1; }
    jq -s -e 'last | .message | IN("Run finished", "Run failed")' "$OPS_JSON_LOG" >/dev/null || { echo "last record is not the end of the run"; return 1; }
}

# json_query JQ_FILTER - runs a jq filter over all records as one array (-s)
json_query() {
    jq -s -c "$1" "$OPS_JSON_LOG"
}
