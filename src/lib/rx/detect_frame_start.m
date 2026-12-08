% =========================================================================
% Function name: detect_frame_start
% Author: Adam
% Creation date: 2026-11-11
% Last modified: 2026-12-07
%
% Description:
% Detects the beginning of the received OFDM frame using coarse
% autocorrelation and fine cross-correlation with the known preamble.
%
% Inputs:
%   config   - Configuration structure containing synchronization parameters
%   signal   - Received signal including channel effects, noise, and
%              frequency offset
%   preamble - Known transmitted preamble [GI; A; A]
%
% Outputs:
%   frame_start - Detected preamble start index (1-based)
%   corr_vals   - Autocorrelation values used for frequency offset
%                 estimation
%
% Notes:
%   Coarse detection uses the repeated preamble blocks to estimate the
%   frame position and frequency offset. Fine detection uses the known
%   preamble to refine the frame start estimate.
% =========================================================================

function [frame_start, corr_vals] = detect_frame_start(config, signal, preamble)

    fprintf("(f) detect_frame_start: started\n");

    signal   = signal(:);
    preamble = preamble(:);
    n_signal = length(signal);
    n_pream  = length(preamble);

    % ---- Stage 1: coarse point and rough frequency offset ----------------
    corr_vals = ofdm_moving_segment_correlation( ...
        signal, config.sync_win, config.sync_jump);

    [peak_val, coarse_idx] = max(abs(corr_vals));
    if peak_val <= 0
        error("    (f) detect_frame_start: no correlation detected");
    end

    f_coarse = angle(corr_vals(coarse_idx)) / ...
        (2 * pi * config.sync_jump * config.sample_period);

    % Derotate before the long correlation: an uncompensated offset would
    % rotate the signal by almost a full cycle over the preamble and
    % destroy the correlation peak.
    n = (0 : n_signal - 1).';
    signal_derotated = signal .* exp(-1i * 2 * pi * f_coarse * config.sample_period * n);

    % ---- Stage 2: cross-correlation with the known preamble --------------
    n_fft = 1;
    while n_fft < n_signal + n_pream
        n_fft = 2 * n_fft;
    end
    xcorr_full = ifft(fft(signal_derotated, n_fft) .* conj(fft(preamble, n_fft)));

    % Index k <-> preamble starts at signal sample k
    xcorr_mag = abs(xcorr_full(1 : n_signal - n_pream + 1));

    [~, frame_start] = max(xcorr_mag);

    % ---- Report ----------------------------------------------------------
    delay_samples = frame_start - 1;
    fprintf("    (f) detect_frame_start: coarse point %d, rough CFO %.2f Hz\n", ...
        coarse_idx, f_coarse);
    fprintf("    (f) detect_frame_start: preamble starts at sample %d -> delay %d samples (%.3f us)\n", ...
        frame_start, delay_samples, delay_samples * config.sample_period * 1e6);
    fprintf("(f) detect_frame_start: finished successfully\n");

end
