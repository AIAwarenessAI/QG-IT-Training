load helpers

write_passwd() {
    printf 'root:x:0:0:root:/root:/bin/bash\nsvc-app:x:1001:1001::/srv/app:/sbin/nologin\nkmeyer:x:1002:1002::/home/kmeyer:/bin/bash\n' > "$BATS_TEST_TMPDIR/passwd"
}

@test "user audit skips system and nologin accounts" {
    write_passwd
    PASSWD_FILE="$BATS_TEST_TMPDIR/passwd" run bash "$OPS_DIR/qg_user_audit.sh"
    [ "$status" -eq 0 ]
    [[ "$output" == *"kmeyer"* ]]
    [[ "$output" != *"svc-app"* ]]
}

@test "user audit console output is unchanged" {
    write_passwd
    PASSWD_FILE="$BATS_TEST_TMPDIR/passwd" run bash "$OPS_DIR/qg_user_audit.sh"
    [ "$status" -eq 0 ]
    [ "$output" = "Local accounts with a login shell:
  kmeyer               uid=1002   home=/home/kmeyer" ]
}

@test "user audit writes one JSON record per account with a login shell" {
    write_passwd
    PASSWD_FILE="$BATS_TEST_TMPDIR/passwd" run bash "$OPS_DIR/qg_user_audit.sh"
    [ "$status" -eq 0 ]
    assert_json_log qg_user_audit.sh
    [ "$(json_query '[.[] | select(.user) | [.user, .uid, .home, .shell]]')" = '[["kmeyer",1002,"/home/kmeyer","/bin/bash"]]' ]
}
