load helpers

@test "fails when there is no dump" {
    make_conf
    run bash "$OPS_DIR/qg_db_backup_verify.sh"
    [ "$status" -eq 1 ]
    [ "$output" = "ERROR: no dump found in $TEST_ROOT/backup" ]
    assert_json_log qg_db_backup_verify.sh error "Database backup verification failed"
}

@test "dry run finds the latest dump" {
    make_conf
    touch "$TEST_ROOT/backup/portal_20270311.dump"
    run bash "$OPS_DIR/qg_db_backup_verify.sh" --dry-run
    [ "$status" -eq 0 ]
    [[ "$output" == *"portal_20270311.dump"* ]]
    [ ! -e "${OPS_JSON_LOG%/*}" ]
}

@test "dry run with no dump preserves an existing log" {
    make_conf
    mkdir -p "${OPS_JSON_LOG%/*}"
    printf '%s\n' '{"message":"previous entry"}' > "$OPS_JSON_LOG"
    run bash "$OPS_DIR/qg_db_backup_verify.sh" --dry-run
    [ "$status" -eq 1 ]
    [ "$output" = "ERROR: no dump found in $TEST_ROOT/backup" ]
    printf '%s\n' '{"message":"previous entry"}' | cmp - "$OPS_JSON_LOG"
}

@test "logs successful verification without password or configuration data" {
    make_conf
    touch "$TEST_ROOT/backup/portal_20270311.dump"
    printf '%s\n' 'test-password-value' > "$TEST_ROOT/portal-db.pass"
    mkdir "$TEST_ROOT/bin"
    cat > "$TEST_ROOT/bin/pg_restore" <<'SH'
#!/bin/bash
[[ "$PGPASSWORD" == test-password-value ]] || exit 1
printf '%s\n' 'TABLE DATA portal'
SH
    chmod +x "$TEST_ROOT/bin/pg_restore"
    PATH="$TEST_ROOT/bin:$PATH" run bash "$OPS_DIR/qg_db_backup_verify.sh"
    [ "$status" -eq 0 ]
    [ "${#lines[@]}" -eq 2 ]
    [ "${lines[0]}" = "Latest dump: $TEST_ROOT/backup/portal_20270311.dump" ]
    [ "${lines[1]}" = "Tables in dump: 1" ]
    assert_json_log qg_db_backup_verify.sh info "Database backup verification completed"
}
