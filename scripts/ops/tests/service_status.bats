load helpers

@test "service status prints one line per service" {
    make_conf
    export SYSTEMCTL="echo active"
    run bash "$OPS_DIR/qg_service_status.sh"
    [ "$status" -eq 0 ]
    [ "${#lines[@]}" -eq 2 ]
    [[ "${lines[0]}" == "qg-portal-api: active"* ]]
}

@test "service status writes one JSON record per service" {
    make_conf
    printf '#!/bin/sh\n[ "$2" = qg-portal-api ] && echo active || echo failed\n' > "$BATS_TEST_TMPDIR/systemctl"
    export SYSTEMCTL="sh $BATS_TEST_TMPDIR/systemctl"
    run bash "$OPS_DIR/qg_service_status.sh"
    [ "$status" -eq 0 ]
    [ "$output" = "qg-portal-api: active
qg-portal-web: failed" ]
    assert_json_log qg_service_status.sh
    [ "$(json_query '[.[] | select(.service) | [.service, .state, .level]]')" = '[["qg-portal-api","active","info"],["qg-portal-web","failed","warning"]]' ]
}

@test "service status logs unknown state when systemctl gives no answer" {
    make_conf
    export SYSTEMCTL=false
    run bash "$OPS_DIR/qg_service_status.sh"
    [ "$status" -eq 0 ]
    [ "${lines[1]}" = "qg-portal-web: unknown" ]
    assert_json_log qg_service_status.sh
    [ "$(json_query '[.[] | select(.service) | .state] | unique')" = '["unknown"]' ]
}
