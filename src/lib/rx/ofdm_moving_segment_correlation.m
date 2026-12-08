% =========================================================================
% Function name: ofdm_moving_segment_correlation
% Author: Adam
% Creation date: 2026-11-11
% Last modified: 2026-11-11
%
% Description:
% Calculates moving-segment autocorrelation between two signal segments
% separated by a specified number of samples.
%
% Inputs:
%   vec  - Input received signal
%   win  - Length of each correlation segment in samples
%   jump - Distance between the starting positions of both segments
%
% Outputs:
%   corr_vals - Complex correlation values for all valid segment pairs
% =========================================================================

function corr_vals = ofdm_moving_segment_correlation(vec, win, jump)

    fprintf("    (f) ofdm_moving_segment_correlation: started\n");

    vec = vec(:);
    N = length(vec);

    max_shift = N - win - jump + 1;

    if max_shift < 1
        error("        (f) ofdm_moving_segment_correlation: no valid pairs");
    end

    corr_vals = zeros(max_shift, 1);

    for i = 1:max_shift

        A = vec(i:i+win-1);
        B = vec(i+jump:i+jump+win-1);
        corr_vals(i) = sum(conj(A) .* B);

    end

    fprintf("    (f) ofdm_moving_segment_correlation: finished successfully\n");

end