root = 'C:\toolmcp\matlab-mcp-server\speech-filtering';
addpath(fullfile(root,'scripts'));
fs = 48000;
[y,~] = audioread(fullfile(root,'audio','SuaraHasil1.wav'));
[x,~] = audioread(fullfile(root,'audio','14000hz.m4a'));
x = double(x); if size(x,2)==1, x=[x x]; end

h = fir_bandpass_hann(300,3400,fs,100);
ref = filter(h,1,x);

N = 2^nextpow2(max(size(y,1), size(ref,1)));
f = (0:N-1)*fs/N;
mask14 = f>=13500 & f<=14500;

X  = abs(fft(x(:,1),N))/N;  X2 = X.^2;
Y  = abs(fft(y(:,1),N))/N;  Y2 = Y.^2;
R  = abs(fft(ref(:,1),N))/N;R2 = R.^2;

fprintf('14kHz power  in=%.4e  DSP-out=%.4e  manual-ref=%.4e\n', ...
    sum(X2(mask14)), sum(Y2(mask14)), sum(R2(mask14)));
n = min(size(y,1), size(ref,1));
fprintf('DSP-out size=%s  ref size=%s\n', mat2str(size(y)), mat2str(size(ref)));
