# Shared JSON Lines logging for the operations scripts.

ops_log_on_exit() {
    if [[ ${2:-} == --dry-run ]]; then
        return
    fi

    OPS_LOG_ACTION=$1
    trap 'ops_log_result "$?" "${0##*/}" "$OPS_LOG_ACTION"' EXIT
}

ops_log_result() {
    local status=$1 script=$2 action=$3
    local level=info message="$action completed"

    if (( status != 0 )); then
        level=error
        message="$action failed"
    fi

    # Keep diagnostics from the log writer out of the existing console output.
    python3 - "${OPS_JSON_LOG:-/var/log/qg-ops/ops.jsonl}" "$script" "$level" "$message" \
        >/dev/null 2>&1 <<'PY' || true
import json
import sys
from datetime import datetime, timezone
from pathlib import Path

filename, script, level, message = sys.argv[1:]
record = {
    "timestamp": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
    "script": script,
    "level": level,
    "message": message,
}
path = Path(filename)
path.parent.mkdir(parents=True, exist_ok=True)
with path.open("a", encoding="utf-8") as log:
    log.write(json.dumps(record) + "\n")
PY
}
