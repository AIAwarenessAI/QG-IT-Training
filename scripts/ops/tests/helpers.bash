# Shared set-up for the scripts/ops tests (fictional training repository)
OPS_DIR="$BATS_TEST_DIRNAME/.."

setup() {
    export OPS_JSON_LOG="$BATS_TEST_TMPDIR/json logs/ops.jsonl"
}

assert_json_log() {
    local script="$1" level="$2"
    [ -f "$OPS_JSON_LOG" ]
    [ "$(wc -l < "$OPS_JSON_LOG")" -eq 1 ]
    jq -e --arg script "$script" --arg level "$level" '
        .script == $script and .level == $level and
        (.message | type == "string" and length > 0) and
        (.timestamp | test("^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$"))
    ' "$OPS_JSON_LOG" >/dev/null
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
