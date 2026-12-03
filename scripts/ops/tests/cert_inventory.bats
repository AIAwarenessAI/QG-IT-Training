load helpers

@test "reports when no certificates are present" {
    make_conf
    run bash "$OPS_DIR/qg_cert_inventory.sh"
    [ "$status" -eq 0 ]
    [[ "$output" == *"none found"* ]]
}

@test "logs a warning in JSON when no certificates are present" {
    make_conf
    run bash "$OPS_DIR/qg_cert_inventory.sh"
    [ "$status" -eq 0 ]
    assert_json_log qg_cert_inventory.sh
    [ "$(json_query '[.[] | select(.message == "No certificates found") | .level]')" = '["warning"]' ]
}

@test "lists certificates on the console and in the JSON log" {
    make_conf
    openssl req -x509 -newkey rsa:2048 -nodes -days 30 -subj "/CN=portal.test" \
        -keyout "$BATS_TEST_TMPDIR/key.pem" -out "$TEST_ROOT/certs/portal.crt" 2>/dev/null
    end=$(openssl x509 -noout -enddate -in "$TEST_ROOT/certs/portal.crt" | cut -d= -f2)
    run bash "$OPS_DIR/qg_cert_inventory.sh"
    [ "$status" -eq 0 ]
    [ "$output" = "Certificates in $TEST_ROOT/certs:
  portal.crt: expires $end" ]
    assert_json_log qg_cert_inventory.sh
    [ "$(json_query '.[] | select(.certificate) | [.certificate, .not_after]')" = "[\"portal.crt\",\"$end\"]" ]
}
