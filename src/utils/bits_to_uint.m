% =========================================================================
% Function name: bits_to_uint
% Author: Adam
% Creation date: 2026-11-10
% Last modified: 2026-11-11
%
% Description:
% Converts a binary bit vector to an unsigned integer.
%
% Inputs:
%   bits - Binary bit vector
%
% Outputs:
%   value - Converted unsigned integer
% =========================================================================

function value = bits_to_uint(bits)

    value = 0;

    for i = 1:length(bits)
        value = value + bits(i) * 2^(length(bits)-i);
    end

end