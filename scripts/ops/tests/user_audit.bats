load helpers

@test "user audit skips system and nologin accounts" {
    printf 'root:x:0:0:root:/root:/bin/bash\nsvc-app:x:1001:1001::/srv/app:/sbin/nologin\nkmeyer:x:1002:1002::/home/kmeyer:/bin/bash\n' > "$BATS_TEST_TMPDIR/passwd"
    PASSWD_FILE="$BATS_TEST_TMPDIR/passwd" run bash "$OPS_DIR/qg_user_audit.sh"
    [ "$status" -eq 0 ]
    [[ "$output" == *"kmeyer"* ]]
    [[ "$output" != *"svc-app"* ]]
    assert_json_log qg_user_audit.sh info "User audit completed"
}
