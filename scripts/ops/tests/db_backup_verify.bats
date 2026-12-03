load helpers

@test "fails when there is no dump" {
    make_conf
    run bash "$OPS_DIR/qg_db_backup_verify.sh" --dry-run
    [ "$status" -eq 1 ]
}

@test "dry run finds the latest dump" {
    make_conf
    touch "$TEST_ROOT/backup/portal_20270311.dump"
    run bash "$OPS_DIR/qg_db_backup_verify.sh" --dry-run
    [ "$status" -eq 0 ]
    [[ "$output" == *"portal_20270311.dump"* ]]
}
