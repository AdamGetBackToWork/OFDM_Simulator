% =========================================================================
% Function: detect_frame_start
% Responsible person: ADAM
%
% Inputs:
%   config - Configuration structure containing synchronization parameters
%   signal - Received signal
%
% Outputs:
%   frame_start - Detected starting sample of the frame
%   corr_vals   - Moving-segment correlation values
%
% Description:
%   Detects the beginning of an OFDM frame using moving-segment
%   autocorrelation. The maximum correlation is searched within a
%   restricted window starting at the first non-zero correlation value.
% =========================================================================

% function [frame_start, corr_vals] = detect_frame_start(config, signal)
% 
%     fprintf("(f) detect_frame_start: started\n");
% 
%     corr_vals = ofdm_moving_segment_correlation( ...
%         signal, config.sync_win, config.sync_jump);
% 
%     correlation_magnitude = abs(corr_vals);
% 
%     % Find the first non-zero correlation position
%     first_position = find(correlation_magnitude > 0, 1, 'first');
% 
%     if isempty(first_position)
%         error("    (f) detect_frame_start: no correlation detected");
%     end
% 
%     last_position = min(first_position + config.peak_search_window - 1, ...
%                         length(correlation_magnitude));
% 
%     % Find maximum only inside the restricted window
%     [~, local_position] = max( ...
%         correlation_magnitude(round(first_position):round(last_position)));
% 
%     frame_start = first_position + local_position - 1;
% 
%     fprintf("    (f) detect_frame_start: detected frame at sample %d\n", ...
%         frame_start);
% 
%     fprintf("(f) detect_frame_start: finished successfully\n");
% 
% end
% 
% function [frame_start, corr_vals] = detect_frame_start(config, signal)
% 
%     fprintf("(f) detect_frame_start: started\n");
% 
%     corr_vals = ofdm_moving_segment_correlation( ...
%         signal, config.sync_win, config.sync_jump);
% 
%     correlation_magnitude = abs(corr_vals);
% 
%     % Find the strongest correlation peak
%     [peak_mag, peak_idx] = max(correlation_magnitude);
% 
%     if peak_mag <= 0
%         error("    (f) detect_frame_start: no correlation detected");
%     end
% 
%     % Walk backward from the peak to where correlation rises above 90% of peak
%     % (the start of the repeated-block alignment rather than the shifted/flat peak)
%     edge_thresh = 0.90 * peak_mag;
%     start_search = max(1, peak_idx - config.gi_samples - config.sync_win);
%     idx_before_peak = find(correlation_magnitude(start_search:peak_idx) < edge_thresh, 1, 'last');
% 
%     if isempty(idx_before_peak)
%         frame_start = start_search;
%     else
%         frame_start = start_search + idx_before_peak;
%     end
% 
%     fprintf("    (f) detect_frame_start: detected frame at sample %d\n", ...
%         frame_start);
% 
%     fprintf("(f) detect_frame_start: finished successfully\n");
% 
% end
% 
% function [frame_start, corr_vals] = detect_frame_start(config, signal)
% 
%     fprintf("(f) detect_frame_start: started\n");
% 
%     corr_vals = ofdm_moving_segment_correlation( ...
%         signal, config.sync_win, config.sync_jump);
% 
%     correlation_magnitude = abs(corr_vals);
% 
%     % Ignore the first few samples if needed, or find the main correlation peak
%     [peak_mag, frame_start] = max(correlation_magnitude);
% 
%     if peak_mag <= 0
%         error("    (f) detect_frame_start: no correlation detected");
%     end
% 
%     fprintf("    (f) detect_frame_start: detected frame at sample %d\n", ...
%         frame_start);
% 
%     fprintf("(f) detect_frame_start: finished successfully\n");
% 
% end
% 
% function [frame_start, corr_vals] = detect_frame_start(config, signal)
% 
%     fprintf("(f) detect_frame_start: started\n");
% 
%     vec = signal(:);
%     win = config.sync_win;
%     jump = config.sync_jump;
% 
%     corr_vals = ofdm_moving_segment_correlation(vec, win, jump);
%     max_shift = length(corr_vals);
% 
%     % Normalized Schmidl & Cox metric: |P(d)|^2 / R(d)^2
%     energy_B = zeros(max_shift, 1);
%     for i = 1:max_shift
%         B = vec(i + jump : i + jump + win - 1);
%         energy_B(i) = sum(abs(B).^2);
%     end
% 
%     % Guard against noise division when signal hasn't arrived yet
%     noise_floor = 0.05 * max(energy_B);
%     valid = energy_B > noise_floor;
% 
%     metric = zeros(max_shift, 1);
%     metric(valid) = (abs(corr_vals(valid)) ./ energy_B(valid)).^2;
% 
%     % Find the peak of the normalized metric and take the first sample
%     % crossing 90% of peak (locks onto start of block A1, not the trailing plateau)
%     [peak_val, peak_idx] = max(metric);
%     if peak_val <= 0
%         error("    (f) detect_frame_start: no correlation detected");
%     end
% 
%     search_start = max(1, peak_idx - config.gi_samples);
%     rel_idx = find(metric(search_start:peak_idx) >= 0.90 * peak_val, 1, 'first');
%     frame_start = search_start + rel_idx - 1;
% 
%     fprintf("    (f) detect_frame_start: detected frame at sample %d\n", ...
%         frame_start);
%     fprintf("(f) detect_frame_start: finished successfully\n");
% 
% end
% 
% function [frame_start, corr_vals] = detect_frame_start(config, signal)
% 
%     fprintf("(f) detect_frame_start: started\n");
% 
%     vec = signal(:);
%     corr_vals = ofdm_moving_segment_correlation(vec, config.sync_win, config.sync_jump);
%     mag = abs(corr_vals);
% 
%     [peak_val, ~] = max(mag);
%     if peak_val <= 0
%         error("    (f) detect_frame_start: no correlation detected");
%     end
% 
%     % The correlation plateau spans the GI and ends where block A1 starts
%     plateau = find(mag >= 0.98 * peak_val);
%     frame_start = plateau(end);
% 
%     fprintf("    (f) detect_frame_start: detected frame at sample %d\n", ...
%         frame_start);
%     fprintf("(f) detect_frame_start: finished successfully\n");
% 
% end
% function [frame_start, corr_vals] = detect_frame_start(config, signal)
% 
%     fprintf("(f) detect_frame_start: started\n");
% 
%     vec = signal(:);
%     corr_vals = ofdm_moving_segment_correlation(vec, config.sync_win, config.sync_jump);
%     mag = abs(corr_vals);
% 
%     [peak_val, ~] = max(mag);
%     if peak_val <= 0
%         error("    (f) detect_frame_start: no correlation detected");
%     end
% 
%     % Midpoint of the top plateau (within 1% of peak)
%     plateau_idx = find(mag >= 0.99 * peak_val);
%     frame_start = round(median(plateau_idx));
% 
%     fprintf("    (f) detect_frame_start: detected frame at sample %d\n", ...
%         frame_start);
%     fprintf("(f) detect_frame_start: finished successfully\n");
% 
% end
% 
% function [frame_start, corr_vals] = detect_frame_start(config, signal)
% 
%     fprintf("(f) detect_frame_start: started\n");
% 
%     corr_vals = ofdm_moving_segment_correlation(signal(:), config.sync_win, config.sync_jump);
%     [peak_val, frame_start] = max(abs(corr_vals));
% 
%     if peak_val <= 0
%         error("    (f) detect_frame_start: no correlation detected");
%     end
% 
%     fprintf("    (f) detect_frame_start: detected frame at sample %d\n", frame_start);
%     fprintf("(f) detect_frame_start: finished successfully\n");
% 
% end

% =========================================================================
% Function: detect_frame_start
% Responsible person: ADAM
%
% Inputs:
%   config   - Configuration structure, uses:
%              sync_win, sync_jump, sample_period
%   signal   - Received signal (channel + noise + frequency offset)
%   preamble - Known preamble [GI; A; A], shared by TX and RX
%
% Outputs:
%   frame_start - Sample index where the preamble starts (1-based),
%                 i.e. channel delay in samples = frame_start - 1
%   corr_vals   - Moving-segment correlation values (used later for the
%                 frequency offset estimation)
%
% Description:
%   Two-stage detection of the exact preamble start.
%   Stage 1 (coarse): moving-segment autocorrelation finds a point on the
%     correlation plateau and gives a rough frequency offset estimate.
%   Stage 2 (fine): the signal is derotated by that estimate and
%     cross-correlated with the known preamble (via FFT). The sharp
%     peak of this correlation marks the exact preamble start.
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
    n_fft = 2^nextpow2(n_signal + n_pream);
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
