load helpers

@test "reports when no certificates are present" {
    make_conf
    run bash "$OPS_DIR/qg_cert_inventory.sh"
    [ "$status" -eq 0 ]
    [[ "$output" == *"none found"* ]]
    assert_json_log qg_cert_inventory.sh info
}
