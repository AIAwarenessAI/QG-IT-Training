#!/bin/bash
# check_curl_timeouts.sh - fails if any curl call under scripts/ has no overall timeout
# A curl call passes only if it sets --max-time (or -m). --connect-timeout alone
# does not count: it does not stop a server that accepts the connection and then stalls.
# Usage: check_curl_timeouts.sh [dir]   (default: the scripts folder this file lives in)
set -euo pipefail
ROOT="${1:-$(cd "$(dirname "$0")/.." && pwd)}"

bad=0
while IFS= read -r -d '' f; do
    # Join backslash-continued lines, drop comments, then look at each curl invocation.
    awk -v file="$f" '
        { line = $0; n = NR }
        /\\$/ { buf = buf substr(line, 1, length(line) - 1) " "; if (!start) start = n; next }
        {
            full = buf line; at = start ? start : n; buf = ""; start = 0
            sub(/^[ \t]*#.*/, "", full)          # whole-line comment
            sub(/[ \t]#[^"'\'']*$/, "", full)     # trailing comment
            rest = full
            while (match(rest, /(^|[^A-Za-z0-9_.\/-])curl([ \t]|$)/)) {
                rest = substr(rest, RSTART + RLENGTH)
                # The call ends at the next pipe, command separator or closing paren.
                call = rest
                gsub(/"[^"]*"/, "Q", call)         # mask quoted strings so a & or | in a URL
                gsub(/'\''[^'\'']*'\''/, "Q", call)  # is not taken as the end of the command
                if (match(call, /[|;&)]/)) call = substr(call, 1, RSTART - 1)
                if (call !~ /(^|[ \t])(--max-time([ \t]|=)|-m[ \t]*[0-9])/) {
                    printf "%s:%d: curl call has no --max-time: %s\n", file, at, full
                    bad = 1
                }
            }
        }
        END { exit bad }
    ' "$f" || bad=1
done < <(grep -rlZ --exclude-dir=tests -E '(^|[^A-Za-z0-9_.-])curl([[:space:]]|$)' "$ROOT" || true)

if [ "$bad" -ne 0 ]; then
    echo "Every curl call must set --max-time (and ideally --connect-timeout)." >&2
    exit 1
fi
echo "All curl calls under $ROOT set a timeout."
