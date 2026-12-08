% =========================================================================
% Function name: plot_spectrum
% Author: Adam
% Creation date: 2026-11-10
% Last modified: 2026-11-11
%
% Description:
% Debug function that plots the magnitude spectrum of a signal in dB.
%
% Inputs:
%   signal - Input signal
%
% Outputs:
%   None - Displays the signal spectrum
% =========================================================================

function plot_spectrum(signal)

    figure("Name","Signal Spectrum");
    set(gcf, "color", "white");
    
    plot(20*log10(spectrum_shift(abs(fft(signal)))));
    grid on;

end