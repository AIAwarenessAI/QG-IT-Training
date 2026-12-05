# Fails if any curl call in the scripts folder has no timeout.
CHECK="$BATS_TEST_DIRNAME/check_curl_timeouts.sh"

@test "every curl call in scripts/ sets --max-time" {
    run bash "$CHECK"
    echo "$output"
    [ "$status" -eq 0 ]
}

@test "checker flags a curl call without a timeout" {
    mkdir -p "$BATS_TEST_TMPDIR/s"
    printf '#!/bin/bash\ncurl -s https://example.invalid/health\n' > "$BATS_TEST_TMPDIR/s/bad.sh"
    run bash "$CHECK" "$BATS_TEST_TMPDIR/s"
    [ "$status" -eq 1 ]
    [[ "$output" == *"bad.sh:2"* ]]
}

@test "checker flags a timeout-less curl even when another curl on the line has one" {
    mkdir -p "$BATS_TEST_TMPDIR/s"
    printf 'x=$(curl -m 5 https://a.invalid | curl -s https://b.invalid)\n' > "$BATS_TEST_TMPDIR/s/two.sh"
    run bash "$CHECK" "$BATS_TEST_TMPDIR/s"
    [ "$status" -eq 1 ]
}

@test "checker accepts --max-time, -m and continued lines; ignores comments" {
    mkdir -p "$BATS_TEST_TMPDIR/s"
    cat > "$BATS_TEST_TMPDIR/s/good.sh" <<'SH'
# curl -s https://commented-out.invalid
curl -s --connect-timeout 5 --max-time 30 https://a.invalid
curl -s -m 10 https://b.invalid | jq .
curl -s \
     --max-time=20 https://c.invalid
SH
    run bash "$CHECK" "$BATS_TEST_TMPDIR/s"
    echo "$output"
    [ "$status" -eq 0 ]
}

@test "checker is not fooled by & or | inside a quoted URL" {
    mkdir -p "$BATS_TEST_TMPDIR/s"
    printf 'curl -s "https://a.invalid/x?a=1&b=2" --max-time 5\n' > "$BATS_TEST_TMPDIR/s/q.sh"
    run bash "$CHECK" "$BATS_TEST_TMPDIR/s"
    [ "$status" -eq 0 ]
}
