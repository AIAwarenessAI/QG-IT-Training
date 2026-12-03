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
