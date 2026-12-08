% =========================================================================
% Function name: uint_to_bits
% Author: Adam
% Creation date: 2026-11-10
% Last modified: 2026-11-11
%
% Description:
% Converts unsigned integers into an 8-bit binary vector.
%
% Inputs:
%   data - Input unsigned integer values
%
% Outputs:
%   data_bits - Binary representation of the input values
% =========================================================================

function data_bits = uint_to_bits(data)

    data_bits = zeros(1, numel(data) * 8);
    
    for i = 1:numel(data)
        for b = 1:8
            data_bits((i-1)*8 + b) = bitget(data(i), 9-b);
        end
    end

end