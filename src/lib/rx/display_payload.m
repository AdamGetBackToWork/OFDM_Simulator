% =========================================================================
% Function name: display_payload
% Author: Adam
% Creation date: 2026-11-11
% Last modified: 2026-11-11
%
% Description:
% Displays the reconstructed ASCII image in the MATLAB console.
%
% Inputs:
%   data - Structure containing the reconstructed image (data.image)
%
% Outputs:
%   None
% =========================================================================


function display_payload(data)

    fprintf("    (f) display_payload: started\n");

    fprintf("\nReconstructed ASCII art:\n\n");
    fprintf('%s\n', data.image);

    fprintf("\n    (f) display_payload: finished successfully\n");

end
