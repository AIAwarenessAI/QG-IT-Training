load helpers

@test "service status prints one line per service" {
    make_conf
    export SYSTEMCTL="echo active"
    run bash "$OPS_DIR/qg_service_status.sh"
    [ "$status" -eq 0 ]
    [ "${#lines[@]}" -eq 2 ]
    [[ "${lines[0]}" == "qg-portal-api: active"* ]]
    assert_json_log qg_service_status.sh info "Service status check completed"
}
