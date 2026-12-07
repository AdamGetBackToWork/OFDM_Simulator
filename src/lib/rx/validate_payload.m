
function validate_payload(tx_bits, rx_bits)

    if isequal(tx_bits(:), rx_bits(:))
        fprintf("VALIDATION PASSED: Payloads match.\n");
    else
        fprintf("VALIDATION FAILED: Payloads do not match.\n");
    end

end
