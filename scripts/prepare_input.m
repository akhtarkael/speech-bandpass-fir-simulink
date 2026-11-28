%% Ingest user-supplied original 14000hz.m4a.
%  Original is stereo 44100 Hz AAC; README filter math assumes fs=48000 Hz.
%  Preserve original, preserve synthetic backup, produce a 48 kHz working copy.
clear; clc;
root = 'C:\toolmcp\matlab-mcp-server\speech-filtering';
audioDir = fullfile(root,'audio');
src = 'C:\Users\Akhtar\Downloads\14000hz.m4a';

info = audioinfo(src);
fprintf('ORIGINAL: %s | ch=%d | fs=%d | samples=%d | dur=%.4f s | %s\n', ...
    src, info.NumChannels, info.SampleRate, info.TotalSamples, info.Duration, info.CompressionMethod);

% preserve copies
copyfile(src, fullfile(audioDir,'14000hz_original_44100.m4a'));
synth = fullfile(audioDir,'14000hz.m4a');
if isfile(synth)
    copyfile(synth, fullfile(audioDir,'14000hz_synthetic_backup.m4a'));
end

[x, fsIn] = audioread(src);
x = double(x);
if size(x,2)==1, x=[x x]; end          % ensure stereo

fsTarget = 48000;
if fsIn ~= fsTarget
    xR = resample(x, fsTarget, fsIn);  % Signal Processing Toolbox
    fprintf('resampled %d -> %d Hz; length %d -> %d samples\n', ...
        fsIn, fsTarget, size(x,1), size(xR,1));
else
    xR = x;
end
xR = max(min(xR,1),-1);

outFile = fullfile(audioDir,'14000hz.m4a');
audiowrite(outFile, xR, fsTarget);
info2 = audioinfo(outFile);
fprintf('WORKING COPY: %s | ch=%d | fs=%d | samples=%d | dur=%.4f s\n', ...
    outFile, info2.NumChannels, info2.SampleRate, info2.TotalSamples, info2.Duration);
