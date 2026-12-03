load helpers

@test "dry run lists old logs and moves nothing" {
    make_conf
    rmdir "$TEST_ROOT/archive"
    touch -d "20 days ago" "$TEST_ROOT/logs/portal.log.1"
    run bash "$OPS_DIR/qg_log_archive.sh" --dry-run 14
    [ "$status" -eq 0 ]
    [ "$output" = "Would archive $TEST_ROOT/logs/portal.log.1" ]
    [ -e "$TEST_ROOT/logs/portal.log.1" ]
    [ ! -e "$TEST_ROOT/archive" ]
    [ ! -e "${OPS_JSON_LOG%/*}" ]
}

@test "archives old logs and records the result" {
    make_conf
    rmdir "$TEST_ROOT/archive"
    touch -d "20 days ago" "$TEST_ROOT/logs/portal.log.1"
    run bash "$OPS_DIR/qg_log_archive.sh" 14
    [ "$status" -eq 0 ]
    [ "$output" = "Archived $TEST_ROOT/logs/portal.log.1" ]
    [ -e "$TEST_ROOT/archive/portal.log.1" ]
    [ ! -e "$TEST_ROOT/logs/portal.log.1" ]
    assert_json_log qg_log_archive.sh info "Log archive completed"
}
