% =========================================================================
% Function name: configuration
% Author: Adam
% Creation date: 2026-11-10
% Last modified: 2026-12-07
%
% Description:
% Defines the configuration parameters for the OFDM simulation, including
% OFDM timing, payload settings, transmitter, synchronization preamble,
% channel characteristics, and receiver parameters.
%
% Inputs:
%   None
%
% Outputs:
%   config - Structure containing all parameters required by the OFDM
%            transmitter, channel, and receiver.
%
% Notes:
%   Time-related parameters are specified in seconds. Sample lengths and
%   subcarrier indices are specified in samples and subcarriers,
%   respectively.
% =========================================================================

%% 1. OFDM PARAMETERS

config.fft_size = 4096;
config.oversampling_factor = 4;

% Useful OFDM symbol duration [s]
config.useful_symbol_time = (2000 / 4096) * 1e-6;
 
% Guard interval duration [s]
config.guard_interval_length = config.useful_symbol_time / 8;

% Sampling period before and after oversampling [s]
config.elementary_period = config.useful_symbol_time / config.fft_size;

% Oversampled IFFT size and corresponding sample lengths
config.ifft_size = config.fft_size * config.oversampling_factor;
config.gi_samples = config.ifft_size / 8;
config.ofdm_symbol_samples = config.ifft_size + config.gi_samples;


%% 2. PAYLOAD PARAMETERS

% Available images: cat, dog, fish, rabbit, owl, castle, random
config.payload_img = "castle";

% Number of bits used to encode image dimensions
config.dimension_bits = 8;

% Scrambler initial states
config.tx_scrambler_state = [1 1 1 1 1 1 1];
config.rx_scrambler_state = [1 1 1 1 1 1 1];

% Padding byte (null character)
config.pad_byte = 0;


%% 3. TRANSMITTER PARAMETERS

% Frequency guard bands
config.left_zero_subcarriers = 400;
config.right_zero_subcarriers = 399;

% Number of active subcarriers
config.used_subcarriers = config.fft_size ...
    - config.left_zero_subcarriers ...
    - config.right_zero_subcarriers;

% QPSK modulation with Gray mapping
config.bits_per_qam_symbol = 2;
config.constellation = [1+1i, 1-1i, -1+1i, -1-1i] / sqrt(2);

% Pilot configuration
config.pilot_spacing = 8;
config.pilot_idx = 1:config.pilot_spacing:config.used_subcarriers;

is_data = true(1, config.used_subcarriers);
is_data(config.pilot_idx) = false;
config.data_idx = find(is_data);
clear is_data;

config.pilots_per_symbol = length(config.pilot_idx);
config.data_per_symbol = length(config.data_idx);

% BPSK pilot amplitude and PRBS initial state
config.pilot_boost = 4/3;
config.pilot_prbs_state = [1 0 1 0 1 1 1];

% Payload capacity per OFDM symbol
config.bits_per_ofdm_symbol = ...
    config.data_per_symbol * config.bits_per_qam_symbol;

% Ensure payload padding can be performed in whole bytes
if mod(config.bits_per_ofdm_symbol, 8) ~= 0
    error("configuration: bits_per_ofdm_symbol (%d) must be divisible by 8", ...
        config.bits_per_ofdm_symbol);
end


%% 4. SYNCHRONIZATION PREAMBLE

% Preamble structure: GI followed by two identical OFDM blocks
config.preamble_repetitions = 2;
config.preamble_prbs_state = [1 1 0 0 1 0 1];

% Correlation window and separation between repeated blocks [samples]
config.sync_win = config.ifft_size;
config.sync_jump = config.ifft_size;

% Search window for frame detection [samples]
config.peak_search_window = 2 * config.ofdm_symbol_samples;

% Normalized detection threshold
config.detection_threshold_alfa = 0.99;


%% 5. CHANNEL PARAMETERS

% Channel time reference [s]
config.channel_symbol_time = 2000e-6;

% Channel sampling period [s]
config.channel_sample_period = config.channel_symbol_time ...
    / config.ifft_size;

% Multipath delays [s]
config.delays = [100e-6, 110e-6];

% Complex path amplitudes
config.amplitudes = [ ...
    1.0 * exp(1i*pi/7), ...
    0.3 * exp(1i*pi/42)];

% Channel impairments
config.frequency_shift = 200;   % Frequency offset [Hz]
config.SNR = 30;                 % Signal-to-noise ratio [dB]


%% 6. RECEIVER PARAMETERS

% Fine timing estimation
config.timing_path_threshold = 0.3;

% Timing backoff into the cyclic prefix [samples]
config.timing_backoff = config.gi_samples / 8;

% Receiver sampling period [s]
config.sample_period = config.channel_sample_period;
