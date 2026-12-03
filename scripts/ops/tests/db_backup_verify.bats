load helpers

@test "fails when there is no dump" {
    make_conf
    run bash "$OPS_DIR/qg_db_backup_verify.sh" --dry-run
    [ "$status" -eq 1 ]
    [ ! -e "$OPS_JSON_LOG" ]
}

@test "dry run finds the latest dump" {
    make_conf
    touch "$TEST_ROOT/backup/portal_20270311.dump"
    run bash "$OPS_DIR/qg_db_backup_verify.sh" --dry-run
    [ "$status" -eq 0 ]
    [[ "$output" == *"portal_20270311.dump"* ]]
    [ ! -e "$OPS_JSON_LOG" ]
}

@test "verification logs success without the password or its path" {
    make_conf
    touch "$TEST_ROOT/backup/portal.dump"
    printf 'fictional-password-value\n' > "$TEST_ROOT/portal-db.pass"
    mkdir "$BATS_TEST_TMPDIR/bin"
    printf '#!/bin/bash\nprintf "TABLE DATA\\n"\n' > "$BATS_TEST_TMPDIR/bin/pg_restore"
    chmod +x "$BATS_TEST_TMPDIR/bin/pg_restore"
    export PATH="$BATS_TEST_TMPDIR/bin:$PATH"
    run bash "$OPS_DIR/qg_db_backup_verify.sh"
    [ "$status" -eq 0 ]
    [[ "$output" == *"Tables in dump: 1"* ]]
    assert_json_log qg_db_backup_verify.sh info
    ! grep -F 'fictional-password-value' "$OPS_JSON_LOG"
    ! grep -F "$TEST_ROOT/portal-db.pass" "$OPS_JSON_LOG"
}

@test "missing dump logs an error" {
    make_conf
    run bash "$OPS_DIR/qg_db_backup_verify.sh"
    [ "$status" -eq 1 ]
    [ "$output" = "ERROR: no dump found in $TEST_ROOT/backup" ]
    assert_json_log qg_db_backup_verify.sh error
}
