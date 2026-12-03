load helpers

@test "ops_log escapes special characters into valid JSON" {
    run bash -c 'source "$1/lib/ops_log.sh"; ops_log_init; ops_log info "quote \" backslash \\ tab	nl
end" "odd key=a\"b" bell=$(printf "\a")' _ "$OPS_DIR"
    [ "$status" -eq 0 ]
    [ "$output" = "" ]
    [ "$(json_query '.[1].message')" = '"quote \" backslash \\ tab\tnl\nend"' ]
    [ "$(json_query '.[1]["odd key"]')" = '"a\"b"' ]
    [ "$(json_query '.[1].bell')" = '"\u0007"' ]
}

@test "ops_log writes raw JSON only for numbers and booleans" {
    run bash -c 'source "$1/lib/ops_log.sh"; ops_log_init; ops_log info m n:=42 b:=true s:="{\"x\":1}"' _ "$OPS_DIR"
    [ "$status" -eq 0 ]
    [ "$(json_query '.[1] | [.n, .b, .s]')" = '[42,true,"{\"x\":1}"]' ]
}

@test "ops_log_init records the argument count, not the arguments" {
    OPS_DIR="$OPS_DIR" run bash -c 'source "$OPS_DIR/lib/ops_log.sh"; ops_log_init "$#"' _ --dry-run sekritvalue 42
    [ "$status" -eq 0 ]
    [ "$(json_query 'first | [.message, .arg_count]')" = '["Run started",3]' ]
    ! grep -q -e sekritvalue -e dry-run "$OPS_JSON_LOG"
}

@test "every script logs its argument count but never the argument values" {
    make_conf
    export DF_CMD="cat $BATS_TEST_DIRNAME/fixtures/df.txt"
    touch -d "20 days ago" "$TEST_ROOT/logs/portal.log.1"
    touch "$TEST_ROOT/backup/portal_20270311.dump"
    bash "$OPS_DIR/qg_disk_report.sh" 93 >/dev/null
    bash "$OPS_DIR/qg_log_archive.sh" --dry-run 17 >/dev/null
    bash "$OPS_DIR/qg_db_backup_verify.sh" --dry-run >/dev/null
    [ "$(json_query '[.[] | select(.message == "Run started") | [.script, .arg_count]]')" = '[["qg_disk_report.sh",1],["qg_log_archive.sh",2],["qg_db_backup_verify.sh",1]]' ]
    # No record carries an argument value: neither "--dry-run" nor 93 or 17.
    [ "$(json_query '[.[] | del(.timestamp, .pid, .run_id, .host, .used_percent) | .. | scalars | select(. == "--dry-run" or . == 93 or . == "93" or . == 17 or . == "17")] | length')" -eq 0 ]
}

@test "OPS_JSON_LOG defaults to /var/log/qg-ops/ops.jsonl" {
    run env -u OPS_JSON_LOG bash -c 'source "$1/lib/ops_log.sh"; echo "$OPS_JSON_LOG"' _ "$OPS_DIR"
    [ "$output" = "/var/log/qg-ops/ops.jsonl" ]
}

@test "a log that cannot be written leaves stdout and the exit status alone" {
    export OPS_JSON_LOG="/dev/null/not-a-dir/ops.jsonl"
    export DF_CMD="cat $BATS_TEST_DIRNAME/fixtures/df.txt"
    bash "$OPS_DIR/qg_disk_report.sh" 90 > "$BATS_TEST_TMPDIR/out" 2> "$BATS_TEST_TMPDIR/err"
    [ "$?" -eq 0 ]
    [ "$(cat "$BATS_TEST_TMPDIR/out")" = "File systems at or above 90%:
  /var                            94%  /dev/sdb1" ]
    [ "$(cat "$BATS_TEST_TMPDIR/err")" = "warning: cannot write JSON log to /dev/null/not-a-dir/ops.jsonl" ]
}
