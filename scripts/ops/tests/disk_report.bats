load helpers

@test "disk report lists file systems at or above the threshold" {
    export DF_CMD="cat $BATS_TEST_DIRNAME/fixtures/df.txt"
    run bash "$OPS_DIR/qg_disk_report.sh" 90
    [ "$status" -eq 0 ]
    [[ "$output" == *"/var"* ]]
    [[ "$output" != *"/boot"* ]]
}
