% =========================================================================
% Function name: bits_to_data
% Author: Adam
% Creation date: 2026-11-11
% Last modified: 2026-11-11
%
% Description:
% Converts the image bitstream into 8-bit characters and reconstructs
% the ASCII image.
%
% Inputs:
%   data - Structure containing the image bitstream (data.image_bits)
%
% Outputs:
%   data - Updated structure containing the reconstructed image (data.image)
% =========================================================================

function data = bits_to_data(data)

    fprintf("    (f) bits_to_data: started\n");

    % Validate image bit count
    if mod(length(data.image_bits), 8) ~= 0
        error("        (f) bits_to_data: image bit count must be divisible by 8");
    end

    % Calculate number of characters
    num_chars = length(data.image_bits) / 8;
    image_chars = zeros(1, num_chars, 'uint8');

    % Convert every 8 bits into one character
    for i = 1:num_chars

        bit_start = (i-1)*8 + 1;
        bit_end = i*8;

        image_chars(i) = bits_to_uint(data.image_bits(bit_start:bit_end));

    end

    n_valid = num_chars;
    while n_valid > 0 && image_chars(n_valid) == 0
        n_valid = n_valid - 1;
    end
    image_chars = image_chars(1:n_valid);
    fprintf("        (f) bits_to_data: removed %d padding bytes\n", num_chars - n_valid);

    % Convert uint8 values into ASCII characters
    data.image = char(image_chars);

    fprintf("        (f) bits_to_data: reconstructed %d characters\n", n_valid);
    fprintf("    (f) bits_to_data: finished successfully\n");

end
