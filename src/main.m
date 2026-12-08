% =========================================================================
% Function name: main
% Author: Adam
% Creation date: 2026-11-10
% Last modified: 2026-12-07
%
% Description:
% Runs the complete OFDM simulation, including transmission, channel
% effects, reception, and payload validation.
%
% Inputs:
%   None
%
% Outputs:
%   None
% =========================================================================
close all; clc; clear;

%% ========================================================================
% OFDM Simulation Configuration 
% =========================================================================

% Load Configuration parameters
run("configuration.m");

% Load libraries and utilities
addpath("lib/tx");
addpath("lib/rx");
addpath("lib/channel");
addpath("utils/");
    
%% ========================================================================
% OFDM Simulation - Transmitter 
% =========================================================================

fprintf("===== TX Started =====\n");

% Load the payload (incl. zero-byte padding and scrambling)
[payload, config] = get_payload_tx(config);

% Divide the bitstream into groups of bits for QAM modulation
bit_groups = split_payload(config, payload.bits);

% QAM modulator
data_symbols = qam_modulate(config, bit_groups);

% Pilot values
pilots = generate_pilots(config);

% Time-frequency grid: data + pilots on used subcarriers
grid = map_resource_grid(config, data_symbols, pilots);

% Insert zero subcarriers (frequency guard bands)
spectrum = insert_null_subcarriers(config, grid);

% Upsampling (zero padding of the spectrum)
spectrum_os = oversample_spectrum(config, spectrum);

% IFFT with shift: ifft(spectrum_shift(X))
symbols_t = ofdm_modulate(config, spectrum_os);

% Add Guard Interval
symbols_gi = add_guard_interval(config, symbols_t);

% (pilots are inserted above, in map_resource_grid - before the IFFT)

% Synchronization preamble [GI; A; A]
preamble = generate_preamble(config);

% Build OFDM frame - preamble + data symbols, column vector
signal = build_frame(config, preamble, symbols_gi);

fprintf("===== TX Finished Successfully =====\n\n\n");

%% ========================================================================
% OFDM Simulation - Channel 
% =========================================================================

fprintf("===== CHANNEL Started =====\n");

% Apply Channel - from tssr_lib
signal = ofdm_wbchannel(signal, config.delays, config.amplitudes, config.sample_period);

% Apply Noise - from tssr_lib
signal = ofdm_addnoise(signal, config.SNR);

% Apply Frequency Shift - from tssr_lib
signal = ofdm_addfreqshift(signal, config.frequency_shift, config.sample_period);

fprintf("===== CHANNEL Finished Successfully =====\n\n\n");

%% ========================================================================
% OFDM Simulation - Receiver 
% =========================================================================

fprintf("===== RX Started =====\n");

% Detect frame start
[frame_start, corr_vals] = detect_frame_start(config, signal, preamble);

% Estimate frequency offset
ferror = estimate_frequency_offset(config, corr_vals, frame_start);

% Compensate frequency offset
signal = compensate_frequency_offset(config, signal, ferror);

% extract OFDM symbols
symbols_gi_rx = extract_ofdm_symbols(config, signal, frame_start, preamble);

% remove GI
symbols_t_rx = remove_guard_interval(config, symbols_gi_rx);

% OFDM demodulator
spectrum_os_rx = ofdm_demodulate(config, symbols_t_rx);

% extract subcarriers
grid_rx = extract_subcarriers(config, spectrum_os_rx);

% estimate channel
h_pilots = estimate_channel(config, grid_rx, pilots);

% interpolate channel
h_est = interpolate_channel(config, h_pilots);

% equalize symbols
data_symbols_rx = equalize_symbols(config, grid_rx, h_est);

% qam demodulator
payload_rx.bits = qam_demodulate(config, data_symbols_rx);

% get payload back
[data_rx, config] = get_payload_rx(config, payload_rx);

fprintf("===== RX Finished Successfully =====\n\n\n");

%% ========================================================================
% OFDM Simulation - Validation
% =========================================================================

fprintf("===== Validation Results =====\n");

% Rx<->Tx validation
validate_payload(payload.bits, payload_rx.bits);

% ============================== FILE END =================================