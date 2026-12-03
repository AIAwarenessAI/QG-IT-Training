# Shared set-up for the scripts/ops tests (fictional training repository)
OPS_DIR="$BATS_TEST_DIRNAME/.."

setup() {
    export OPS_JSON_LOG="$BATS_TEST_TMPDIR/json logs/ops.jsonl"
}

assert_json_log() {
    python3 - "$OPS_JSON_LOG" "$1" "$2" "$3" "${4:-1}" <<'PY'
import json
import re
import sys
from datetime import datetime
from pathlib import Path

filename, script, level, message, count = sys.argv[1:]
lines = Path(filename).read_text(encoding="utf-8").splitlines(keepends=True)
assert len(lines) == int(count), lines
for line in lines:
    assert line.endswith("\n"), line
    record = json.loads(line)
    timestamp = record.pop("timestamp")
    assert re.fullmatch(r"\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z", timestamp), timestamp
    datetime.strptime(timestamp, "%Y-%m-%dT%H:%M:%SZ")
    assert record == {"script": script, "level": level, "message": message}, record
PY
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
