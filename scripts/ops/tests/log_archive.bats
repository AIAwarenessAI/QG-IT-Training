load helpers

@test "dry run lists old logs and moves nothing" {
    make_conf
    touch -d "20 days ago" "$TEST_ROOT/logs/portal.log.1"
    run bash "$OPS_DIR/qg_log_archive.sh" --dry-run 14
    [ "$status" -eq 0 ]
    [[ "$output" == *"Would archive"* ]]
    [ -e "$TEST_ROOT/logs/portal.log.1" ]
    [ ! -e "$OPS_JSON_LOG" ]
}

@test "dry run does not create an archive directory or change an existing log" {
    make_conf
    rmdir "$TEST_ROOT/archive"
    mkdir -p "$(dirname "$OPS_JSON_LOG")"
    printf 'existing\n' > "$OPS_JSON_LOG"
    run bash "$OPS_DIR/qg_log_archive.sh" --dry-run 14
    [ "$status" -eq 0 ]
    [ ! -e "$TEST_ROOT/archive" ]
    [ "$(cat "$OPS_JSON_LOG")" = "existing" ]
}

@test "archive moves old logs and writes JSON" {
    make_conf
    touch -d "20 days ago" "$TEST_ROOT/logs/portal.log.1"
    run bash "$OPS_DIR/qg_log_archive.sh" 14
    [ "$status" -eq 0 ]
    [ "$output" = "Archived $TEST_ROOT/logs/portal.log.1" ]
    [ -f "$TEST_ROOT/archive/portal.log.1" ]
    assert_json_log qg_log_archive.sh info
}
