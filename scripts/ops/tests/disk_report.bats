load helpers

@test "disk report lists file systems at or above the threshold" {
    export DF_CMD="cat $BATS_TEST_DIRNAME/fixtures/df.txt"
    run bash "$OPS_DIR/qg_disk_report.sh" 90
    [ "$status" -eq 0 ]
    [[ "$output" == *"/var"* ]]
    [[ "$output" != *"/boot"* ]]
    assert_json_log qg_disk_report.sh info "Disk report completed"

    run bash "$OPS_DIR/qg_disk_report.sh" 90
    [ "$status" -eq 0 ]
    assert_json_log qg_disk_report.sh info "Disk report completed" 2
}

@test "a failed JSON write preserves disk report output and status" {
    mkdir -p "$OPS_JSON_LOG"
    DF_CMD=true run bash "$OPS_DIR/qg_disk_report.sh" 90
    [ "$status" -eq 0 ]
    [ "$output" = "File systems at or above 90%:" ]
}
