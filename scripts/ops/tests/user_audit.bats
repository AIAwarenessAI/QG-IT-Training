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

@test "user audit logs only the number of accounts with a login shell" {
    write_passwd
    PASSWD_FILE="$BATS_TEST_TMPDIR/passwd" run bash "$OPS_DIR/qg_user_audit.sh"
    [ "$status" -eq 0 ]
    assert_json_log qg_user_audit.sh
    [ "$(json_query '[.[] | select(has("account_count")) | .account_count]')" = '[1]' ]
    [ "$(json_query '[.[] | select(has("user") or has("uid") or has("home") or has("shell"))] | length')" -eq 0 ]
}

@test "user audit JSON log contains no user name or home folder" {
    printf '%s\n' \
        'root:x:0:0:root:/root:/bin/bash' \
        'svcqgapp:x:1001:1001::/srv/qgappdata:/sbin/nologin' \
        'kmeyerqg:x:1002:1002:K Meyer:/home/kmeyerqg:/bin/bash' \
        'adoyleqg:x:1003:1003::/srv/homes/adoyleqg:/bin/zsh' \
        'tlinqg:x:1004:1004::/export/tlinhome:/bin/false' > "$BATS_TEST_TMPDIR/passwd"
    PASSWD_FILE="$BATS_TEST_TMPDIR/passwd" run bash "$OPS_DIR/qg_user_audit.sh"
    [ "$status" -eq 0 ]
    # The console still lists the accounts...
    [[ "$output" == *"kmeyerqg"* && "$output" == *"/srv/homes/adoyleqg"* ]]
    assert_json_log qg_user_audit.sh
    [ "$(json_query '[.[] | select(has("account_count")) | .account_count]')" = '[2]' ]
    # ...but no log line may contain any user name or home folder from the file.
    local name home
    while IFS=: read -r name _ _ _ _ home _; do
        if grep -n -F -e "$name" -e "$home" "$OPS_JSON_LOG"; then
            echo "JSON log contains user name '$name' or home folder '$home'"
            return 1
        fi
    done < "$BATS_TEST_TMPDIR/passwd"
}
