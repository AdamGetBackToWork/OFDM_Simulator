% =========================================================================
% Function name: compensate_frequency_offset
% Author: Adam
% Creation date: 2026-11-11
% Last modified: 2026-11-11
%
% Description:
% Compensates the carrier frequency offset by applying an opposite
% complex phase rotation to the received signal.
%
% Inputs:
%   config  - Configuration structure containing the sampling period
%   signal  - Received signal with frequency offset
%   ferror  - Estimated carrier frequency offset [Hz]
%
% Outputs:
%   signal_corrected - Frequency-corrected received signal
%
% Notes:
%   Compensation is performed by multiplying the received signal by
%   a complex exponential with the opposite frequency offset.
% =========================================================================

function signal_corrected = compensate_frequency_offset(config, signal, ferror)

    fprintf("(f) compensate_frequency_offset: started\n");

    N = size(signal, 1);

    % Generate frequency compensation vector
    fvec = exp(-1i * 2 * pi * ferror * config.sample_period * (0:N-1)).';

    % Compensate frequency offset
    signal_corrected = signal .* fvec;

    fprintf("    (f) compensate_frequency_offset: compensated %.2f Hz\n", ferror);

    fprintf("(f) compensate_frequency_offset: finished successfully\n");

end