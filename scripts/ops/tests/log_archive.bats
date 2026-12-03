load helpers

@test "dry run lists old logs and moves nothing" {
    make_conf
    touch -d "20 days ago" "$TEST_ROOT/logs/portal.log.1"
    run bash "$OPS_DIR/qg_log_archive.sh" --dry-run 14
    [ "$status" -eq 0 ]
    [[ "$output" == *"Would archive"* ]]
    [ -e "$TEST_ROOT/logs/portal.log.1" ]
}

@test "dry run does not create the archive folder" {
    make_conf
    rmdir "$TEST_ROOT/archive"
    touch -d "20 days ago" "$TEST_ROOT/logs/portal.log.1"
    run bash "$OPS_DIR/qg_log_archive.sh" --dry-run 14
    [ "$status" -eq 0 ]
    [ ! -e "$TEST_ROOT/archive" ]
}

@test "dry run is recorded in the JSON log" {
    make_conf
    touch -d "20 days ago" "$TEST_ROOT/logs/portal.log.1"
    touch "$TEST_ROOT/logs/portal.log.2"
    run bash "$OPS_DIR/qg_log_archive.sh" --dry-run 14
    [ "$status" -eq 0 ]
    [ "$output" = "Would archive $TEST_ROOT/logs/portal.log.1" ]
    assert_json_log qg_log_archive.sh
    [ "$(json_query 'first | [.dry_run, .arg_count]')" = '[true,2]' ]
    [ "$(json_query '[.[] | select(has("days"))] | length')" -eq 0 ]
    [ "$(json_query '[.[] | select(.file) | [.message, .file, .dry_run]]')" = "[[\"Would archive log file\",\"$TEST_ROOT/logs/portal.log.1\",true]]" ]
}

@test "real run moves old logs and records each one in the JSON log" {
    make_conf
    touch -d "20 days ago" "$TEST_ROOT/logs/portal.log.1"
    touch "$TEST_ROOT/logs/portal.log.2"
    run bash "$OPS_DIR/qg_log_archive.sh" 14
    [ "$status" -eq 0 ]
    [ "$output" = "Archived $TEST_ROOT/logs/portal.log.1" ]
    [ -e "$TEST_ROOT/archive/portal.log.1" ]
    [ -e "$TEST_ROOT/logs/portal.log.2" ]
    assert_json_log qg_log_archive.sh
    [ "$(json_query '[.[] | select(.file) | [.message, .file, .destination, .dry_run]]')" = "[[\"Archived log file\",\"$TEST_ROOT/logs/portal.log.1\",\"$TEST_ROOT/archive\",false]]" ]
}
