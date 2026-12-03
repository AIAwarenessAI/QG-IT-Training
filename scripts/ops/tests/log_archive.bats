load helpers

@test "dry run lists old logs and moves nothing" {
    make_conf
    touch -d "20 days ago" "$TEST_ROOT/logs/portal.log.1"
    run bash "$OPS_DIR/qg_log_archive.sh" --dry-run 14
    [ "$status" -eq 0 ]
    [[ "$output" == *"Would archive"* ]]
    [ -e "$TEST_ROOT/logs/portal.log.1" ]
}
