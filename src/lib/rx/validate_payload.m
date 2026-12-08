% =========================================================================
% Function name: validate_payload
% Author: Adam
% Creation date: 2026-11-11
% Last modified: 2026-12-07
%
% Description:
% Compares the transmitted and received payload bits to verify successful
% payload recovery.
%
% Inputs:
%   tx_bits - Original transmitted payload bits
%   rx_bits - Recovered received payload bits
%
% Outputs:
%   None - Displays the validation result in the MATLAB console
% =========================================================================

function validate_payload(tx_bits, rx_bits)

    if isequal(tx_bits(:), rx_bits(:))
        fprintf("VALIDATION PASSED: Payloads match.\n");
    else
        fprintf("VALIDATION FAILED: Payloads do not match.\n");
    end

end
