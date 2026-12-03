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
