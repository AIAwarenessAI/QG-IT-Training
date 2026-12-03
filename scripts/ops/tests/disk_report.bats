load helpers

@test "disk report lists file systems at or above the threshold" {
    export DF_CMD="cat $BATS_TEST_DIRNAME/fixtures/df.txt"
    run bash "$OPS_DIR/qg_disk_report.sh" 90
    [ "$status" -eq 0 ]
    [[ "$output" == *"/var"* ]]
    [[ "$output" != *"/boot"* ]]
    assert_json_log qg_disk_report.sh info
}

@test "disk report logs failure without changing the exit status" {
    export DF_CMD=false
    run bash "$OPS_DIR/qg_disk_report.sh"
    [ "$status" -ne 0 ]
    [ "$output" = "File systems at or above 80%:" ]
    assert_json_log qg_disk_report.sh error
}

@test "an unwritable log does not change console output or exit status" {
    export DF_CMD="cat $BATS_TEST_DIRNAME/fixtures/df.txt"
    export OPS_JSON_LOG="$BATS_TEST_TMPDIR/missing-parent"
    mkdir "$OPS_JSON_LOG"
    run bash "$OPS_DIR/qg_disk_report.sh" 90
    [ "$status" -eq 0 ]
    [[ "$output" == *"/var"* ]]
    [[ "$output" != *"Is a directory"* ]]
}

@test "JSON escapes script names and appends one record per run" {
    local name=$'disk"\\\n\001.sh'
    cp "$OPS_DIR/qg_disk_report.sh" "$BATS_TEST_TMPDIR/$name"
    cp "$OPS_DIR/ops_logging.sh" "$BATS_TEST_TMPDIR/ops_logging.sh"
    export DF_CMD="cat $BATS_TEST_DIRNAME/fixtures/df.txt"
    run bash "$BATS_TEST_TMPDIR/$name"
    [ "$status" -eq 0 ]
    run bash "$BATS_TEST_TMPDIR/$name"
    [ "$status" -eq 0 ]
    [ "$(wc -l < "$OPS_JSON_LOG")" -eq 2 ]
    jq -se --arg name "$name" 'length == 2 and all(.[]; .script == $name)' "$OPS_JSON_LOG" >/dev/null
}
