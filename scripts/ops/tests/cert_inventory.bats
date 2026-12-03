load helpers

@test "reports when no certificates are present" {
    make_conf
    run bash "$OPS_DIR/qg_cert_inventory.sh"
    [ "$status" -eq 0 ]
    [ "${#lines[@]}" -eq 2 ]
    [ "${lines[0]}" = "Certificates in $TEST_ROOT/certs:" ]
    [ "${lines[1]}" = "  none found" ]
    assert_json_log qg_cert_inventory.sh info "Certificate inventory completed"
}
