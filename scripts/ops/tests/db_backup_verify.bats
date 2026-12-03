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

@test "missing dump is logged as an error in JSON" {
    make_conf
    run bash "$OPS_DIR/qg_db_backup_verify.sh" --dry-run
    [ "$status" -eq 1 ]
    [ "$output" = "ERROR: no dump found in $TEST_ROOT/backup" ]
    assert_json_log qg_db_backup_verify.sh
    [ "$(json_query '[.[] | select(.message == "No dump found") | .level]')" = '["error"]' ]
    [ "$(json_query 'last | .exit_code')" -eq 1 ]
}

@test "dry run is logged in JSON and does not call pg_restore" {
    make_conf
    touch "$TEST_ROOT/backup/portal_20270311.dump"
    mkdir -p "$BATS_TEST_TMPDIR/bin"
    printf '#!/bin/sh\ntouch "%s/pg_restore_called"\n' "$BATS_TEST_TMPDIR" > "$BATS_TEST_TMPDIR/bin/pg_restore"
    chmod +x "$BATS_TEST_TMPDIR/bin/pg_restore"
    PATH="$BATS_TEST_TMPDIR/bin:$PATH" run bash "$OPS_DIR/qg_db_backup_verify.sh" --dry-run
    [ "$status" -eq 0 ]
    [ ! -e "$BATS_TEST_TMPDIR/pg_restore_called" ]
    assert_json_log qg_db_backup_verify.sh
    [ "$(json_query 'first.dry_run')" = "true" ]
    [ "$(json_query '.[] | select(.message == "Latest dump found") | .dump')" = "\"$TEST_ROOT/backup/portal_20270311.dump\"" ]
}

@test "real run logs the table count and never the password or its file" {
    make_conf
    echo 'Fict1onal-Passw0rd' > "$TEST_ROOT/portal-db.pass"
    touch "$TEST_ROOT/backup/portal_20270311.dump"
    mkdir -p "$BATS_TEST_TMPDIR/bin"
    printf '#!/bin/sh\necho "1; 0 0 TABLE DATA public guests"\necho "2; 0 0 TABLE DATA public rooms"\n' > "$BATS_TEST_TMPDIR/bin/pg_restore"
    chmod +x "$BATS_TEST_TMPDIR/bin/pg_restore"
    PATH="$BATS_TEST_TMPDIR/bin:$PATH" run bash "$OPS_DIR/qg_db_backup_verify.sh"
    [ "$status" -eq 0 ]
    [ "$output" = "Latest dump: $TEST_ROOT/backup/portal_20270311.dump
Tables in dump: 2" ]
    assert_json_log qg_db_backup_verify.sh
    [ "$(json_query '.[] | select(.message == "Dump contents listed") | .tables')" -eq 2 ]
    ! grep -q 'Fict1onal-Passw0rd' "$OPS_JSON_LOG"
    ! grep -q 'portal-db.pass' "$OPS_JSON_LOG"
    ! grep -q 'DB_PASSWORD_FILE' "$OPS_JSON_LOG"
    ! grep -q 'qg_backup_ro' "$OPS_JSON_LOG"
    ! grep -q 'db-portal.int' "$OPS_JSON_LOG"
}

@test "real run that cannot read the dump keeps its exit status and logs an error" {
    make_conf
    echo 'Fict1onal-Passw0rd' > "$TEST_ROOT/portal-db.pass"
    touch "$TEST_ROOT/backup/portal_20270311.dump"
    mkdir -p "$BATS_TEST_TMPDIR/bin"
    printf '#!/bin/sh\nexit 3\n' > "$BATS_TEST_TMPDIR/bin/pg_restore"
    chmod +x "$BATS_TEST_TMPDIR/bin/pg_restore"
    PATH="$BATS_TEST_TMPDIR/bin:$PATH" run bash "$OPS_DIR/qg_db_backup_verify.sh"
    [ "$status" -ne 0 ]
    [ "${lines[1]}" = "Tables in dump: 0" ]
    assert_json_log qg_db_backup_verify.sh
    [ "$(json_query 'last.level')" = '"error"' ]
}
