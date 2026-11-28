function h = fir_bandpass_hann(fLo, fHi, fs, M)
%FIR_BANDPASS_HANN Linear-phase FIR band-pass filter, Hann window.
%   h = fir_bandpass_hann(fLo, fHi, fs, M) returns M+1 filter taps for a
%   band-pass filter passing [fLo, fHi] Hz at sampling rate fs Hz.
%   Order M (window length M+1), Hann window, zero phase distortion.
%
%   Pure MATLAB, no toolbox required. Ideal band-pass impulse response is
%   band-pass = lowpass(fHi) - lowpass(fLo), centered for linear phase,
%   multiplied by Hann window  w[n] = 0.5*(1 - cos(2*pi*n/M)).

n  = 0:M;                 % sample index
N  = M + 1;               % number of taps
k  = n - M/2;             % centered for linear phase (group delay = M/2)

wLo = 2*pi*fLo/fs;        % lower cutoff, rad/sample
wHi = 2*pi*fHi/fs;        % upper cutoff, rad/sample

hLo = zeros(1, N);
hHi = zeros(1, N);
for i = 1:N
    kk = k(i);
    if kk == 0
        hLo(i) = wLo/pi;
        hHi(i) = wHi/pi;
    else
        hLo(i) = sin(wLo*kk) / (pi*kk);
        hHi(i) = sin(wHi*kk) / (pi*kk);
    end
end

hBP = hHi - hLo;                  % ideal band-pass impulse response
w   = 0.5 * (1 - cos(2*pi*n/M));  % Hann window, 0 <= n <= M
h   = hBP .* w;                   % windowed FIR coefficients
end
