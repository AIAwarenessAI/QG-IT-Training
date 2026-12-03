load helpers

@test "disk report lists file systems at or above the threshold" {
    export DF_CMD="cat $BATS_TEST_DIRNAME/fixtures/df.txt"
    run bash "$OPS_DIR/qg_disk_report.sh" 90
    [ "$status" -eq 0 ]
    [[ "$output" == *"/var"* ]]
    [[ "$output" != *"/boot"* ]]
}

@test "disk report console output is unchanged" {
    export DF_CMD="cat $BATS_TEST_DIRNAME/fixtures/df.txt"
    run bash "$OPS_DIR/qg_disk_report.sh" 20
    [ "$status" -eq 0 ]
    [ "$output" = "File systems at or above 20%:
  /                               50%  /dev/sda2
  /boot                           21%  /dev/sda1
  /var                            94%  /dev/sdb1" ]
}

@test "disk report writes JSON records for each file system over the threshold" {
    export DF_CMD="cat $BATS_TEST_DIRNAME/fixtures/df.txt"
    run bash "$OPS_DIR/qg_disk_report.sh" 90
    [ "$status" -eq 0 ]
    assert_json_log qg_disk_report.sh
    [ "$(json_query 'first.arg_count')" -eq 1 ]
    [ "$(json_query '[.[] | select(has("threshold_percent"))] | length')" -eq 0 ]
    [ "$(json_query '[.[] | select(.mount)] | length')" -eq 1 ]
    [ "$(json_query '.[] | select(.mount == "/var") | [.level, .device, .used_percent]')" = '["warning","/dev/sdb1",94]' ]
    [ "$(json_query 'last | [.level, .exit_code]')" = '["info",0]' ]
}

@test "disk report records a failed run in the JSON log" {
    export DF_CMD=false
    run bash "$OPS_DIR/qg_disk_report.sh"
    [ "$status" -ne 0 ]
    assert_json_log qg_disk_report.sh
    [ "$(json_query 'last | [.level, .message]')" = '["error","Run failed"]' ]
}
