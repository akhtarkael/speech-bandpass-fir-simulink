%% Speech Filtering with a Band-Pass FIR Filter (pure MATLAB reference)
%  Mirrors the Simulink pipeline in README "Speech Filtering with a Band-Pass
%  FIR Filter in Simulink", without requiring DSP System Toolbox.
%
%  Pipeline: read audio -> Hann-windowed FIR band-pass (order 100, 300-3400 Hz,
%  fs=48 kHz) -> convolution -> write SuaraHasil1.wav + spectrum comparison.
%
%  Author recreation for signal-processing assignment.

clear; clc;

%% Parameters (see README "Filter parameters")
fs   = 48000;          % sampling frequency [Hz]
fLo  = 300;            % lower passband edge [Hz] (ITU-T voiceband)
fHi  = 3400;           % upper passband edge [Hz]
M    = 100;            % FIR order (window length M+1 = 101)

fNyq = fs/2;           % Nyquist = 24000 Hz
fcNorm = ((fLo + fHi)/2) / fNyq;   % center frequency, normalized  ~0.0771
bwNorm = (fHi - fLo)   / fNyq;     % bandwidth, normalized         ~0.1292

%% Paths
here    = fileparts(mfilename('fullpath'));
rootDir = fileparts(here);
audioDir= fullfile(rootDir, 'audio');
mediaDir= fullfile(rootDir, 'docs', 'media');
inFile  = fullfile(audioDir, '14000hz.m4a');
outFile = fullfile(audioDir, 'SuaraHasil1.wav');
pngFile = fullfile(mediaDir, 'spectrum_comparison.png');

%% 1) Input audio
[x, fsIn] = audioread(inFile);
if fsIn ~= fs
    error('SpeechFilter:Fs', 'Input fs=%d but expected %d Hz.', fsIn, fs);
end
x = double(x);
if size(x,2) == 1, x = [x, x]; end        % make stereo if mono

%% 2) Filter design: FIR, Hann window, order M, band-pass 300-3400 Hz
h = fir_bandpass_hann(fLo, fHi, fs, M);   % M+1 taps, sum(h)~0

%% 3) Convolution filtering (discrete convolution, eq. 3), per channel
y = filter(h, 1, x);                      % zero initial conditions
%   equivalently: y(n) = sum_{k=0}^{M} h(k) x(n-k); group delay = M/2 samples

%% 4) Write output
audiowrite(outFile, y, fs);

%% 5) Spectrum comparison (two-sided), before vs after, both stereo channels
make_spectrum_figure(x, y, fs, pngFile);

%% 6) Numeric verification (honest reporting)
fNyqLocal = fs/2;
N = 2^nextpow2(size(x,1));
X = abs(fft(x(:,1), N));  X = X / N;
Y = abs(fft(y(:,1), N));  Y = Y / N;
freqs = (0:N-1) * fs / N;

inWhistleX  = bandpower_local(X, freqs, 13500, 14500);
inWhistleY  = bandpower_local(Y, freqs, 13500, 14500);
passX       = bandpower_local(X, freqs, fLo, fHi);
passY       = bandpower_local(Y, freqs, fLo, fHi);
stopX       = bandpower_local(X, freqs, fHi, fNyqLocal);
stopY       = bandpower_local(Y, freqs, fHi, fNyqLocal);

fprintf('\n=== Speech band-pass FIR (order %d, Hann, %d-%d Hz, fs=%d) ===\n', ...
    M, fLo, fHi, fs);
fprintf('taps                    : %d\n', numel(h));
fprintf('group delay             : %d samples (%.3f ms)\n', M/2, (M/2)/fs*1000);
fprintf('fcNorm (center/fNyq)    : %.6f  (README ~0.0771)\n', fcNorm);
fprintf('bwNorm (bandwidth/fNyq) : %.6f  (README ~0.1292)\n', bwNorm);
fprintf('fLoNorm / fHiNorm       : %.6f / %.6f\n', fLo/fNyq, fHi/fNyq);
fprintf('sum(h) (DC gain)        : %.3e\n', sum(h));
fprintf('|H(f=0)|                : %.3e\n', abs(sum(h)));
fprintf('14 kHz band power before: %.4e\n', inWhistleX);
fprintf('14 kHz band power after : %.4e\n', inWhistleY);
if inWhistleX > 0
    fprintf('14 kHz attenuation      : %.2f dB\n', 10*log10(inWhistleY/inWhistleX + eps));
end
fprintf('passband power before   : %.4e\n', passX);
fprintf('passband power after    : %.4e\n', passY);
fprintf('stopband(>3.4k) before  : %.4e\n', stopX);
fprintf('stopband(>3.4k) after   : %.4e\n', stopY);
fprintf('\nwrote: %s\n', outFile);
fprintf('wrote: %s\n', pngFile);

%% ------------------------------------------------------------------
function p = bandpower_local(mag, freqs, f1, f2)
mask = freqs >= f1 & freqs <= f2;
p = sum(mag(mask).^2);
end

%% ------------------------------------------------------------------
function make_spectrum_figure(x, y, fs, pngFile)
N = 2^nextpow2(size(x,1));
freqs = (-N/2:N/2-1) * fs / N;                 % two-sided
Xl = fftshift(abs(fft(x(:,1), N))) / N;
Xr = fftshift(abs(fft(x(:,2), N))) / N;
Yl = fftshift(abs(fft(y(:,1), N))) / N;
Yr = fftshift(abs(fft(y(:,2), N))) / N;
db = @(v) 20*log10(v + eps);

fig = figure('Visible','off','Color','w','Position',[100 100 1000 700]);
tiledlayout(fig, 2, 1);

nexttile;
plot(freqs, db(Xl), 'b', freqs, db(Xr), 'y', ...
     freqs, db(Yl), 'Color',[1 0.5 0], 'LineWidth',0.8);
hold on; plot(freqs, db(Yr), 'g', 'LineWidth',0.8);
xlim([-24000 24000]); ylim([-160 10]); grid on;
xlabel('Frequency (Hz)'); ylabel('Magnitude (dB)');
title('Two-sided spectrum - full range');
legend('in L','in R','out L','out R','Location','southoutside','Orientation','horizontal');

nexttile;
plot(freqs, db(Xl), 'b', freqs, db(Xr), 'y', ...
     freqs, db(Yl), 'Color',[1 0.5 0], 'LineWidth',0.8);
hold on; plot(freqs, db(Yr), 'g', 'LineWidth',0.8);
xline(300,'r--'); xline(3400,'r--'); xline(-300,'r--'); xline(-3400,'r--');
xlim([-6000 6000]); ylim([-160 10]); grid on;
xlabel('Frequency (Hz)'); ylabel('Magnitude (dB)');
title('Two-sided spectrum - zoom; red dashed = 300/3400 Hz band edges');

exportgraphics(fig, pngFile, 'Resolution', 150);
close(fig);
end
