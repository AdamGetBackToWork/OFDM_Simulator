% =========================================================================
% Function name: estimate_frequency_offset
% Author: Adam
% Creation date: 2026-11-11
% Last modified: 2026-11-11
%
% Description:
% Estimates the carrier frequency offset using the phase difference
% between two repeated segments of the synchronization preamble.
%
% Inputs:
%   config      - Configuration structure containing synchronization
%                 parameters and sampling period
%   corr_vals   - Moving-segment correlation values
%   frame_start - Detected starting position of the OFDM frame
%
% Outputs:
%   ferror      - Estimated frequency offset in Hz
%
% Notes:
%   The frequency offset is calculated from the correlation phase
%   divided by the time separation between the repeated segments.
% =========================================================================

function ferror = estimate_frequency_offset(config, corr_vals, frame_start)

    fprintf("(f) estimate_frequency_offset: started\n");

    if frame_start < 1 || frame_start > length(corr_vals)
        error("    (f) estimate_frequency_offset: invalid frame_start");
    end

    % Extract phase difference between repeated segments
    ksi = angle(corr_vals(frame_start));

    % Calculate frequency offset in Hz
    ferror = ksi / (2 * pi * config.sync_jump * config.sample_period);

    fprintf("    (f) estimate_frequency_offset: frequency offset = %.2f Hz\n", ferror);

    fprintf("(f) estimate_frequency_offset: finished successfully\n");

end