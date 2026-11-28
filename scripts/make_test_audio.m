function make_test_audio(outFile, fs, durSec)
%MAKE_TEST_AUDIO Synthesize a stereo test signal with a loud 14 kHz whistle.
%   Speech-like harmonic content + noise + low-frequency hum + 14 kHz tone.
%   Saved as stereo at fs Hz. Pure MATLAB (audiowrite, no toolbox).
%
%   NOTE: This is a synthetic stand-in for the original `14000hz.m4a`
%   recording, which is not present locally. It reproduces the key property
%   described in the README: a loud 14 kHz whistle added to the speech.

if nargin < 2, fs = 48000; end
if nargin < 3, durSec = 2.0; end

t = (0:1/fs:durSec-1/fs).';

% --- speech-like component: fundamental + harmonics, slowly amplitude-modulated
f0 = 150;                                   % pitch ~150 Hz
speech = zeros(size(t));
for hIdx = 1:12
    amp = 1 / hIdx;
    speech = speech + amp * sin(2*pi*f0*hIdx*t + 0.3*hIdx);
end
speech = speech .* (0.6 + 0.4*sin(2*pi*4*t));   % ~4 Hz syllabic modulation
speech = speech / max(abs(speech) + eps);       % normalize

% --- added noise and contaminants
noise   = 0.02 * randn(size(t));
hum     = 0.05 * sin(2*pi*50*t);                % low-frequency hum 50 Hz
whistle = 0.5  * sin(2*pi*14000*t);             % LOUD 14 kHz whistle

mono = speech + noise + hum + whistle;
mono = 0.7 * mono / max(abs(mono) + eps);       % headroom

% --- stereo: small inter-channel difference
left  = mono;
right = mono + 0.01 * randn(size(t));   % near-identical second channel

stereo = [left, right];
stereo = stereo / max(abs(stereo(:)) + eps) * 0.7;

audiowrite(outFile, stereo, fs);
end
