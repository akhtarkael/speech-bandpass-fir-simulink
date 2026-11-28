%% Build the EXACT README Simulink model using DSP System Toolbox.
%  From Multimedia File -> Bandpass FIR Filter Design (Hann, order 100,
%  fc=0.0771, bw=0.1292) -> Discrete FIR Filter (DSP, coeff-from-port,
%  Columns as channels (frame based)) -> Spectrum Analyzer (two-sided, before
%  + after) + To Multimedia File -> SuaraHasil1.wav ; fs=48000.

clear; clc;
rootDir = 'C:\toolmcp\matlab-mcp-server\speech-filtering';
addpath(fullfile(rootDir,'scripts'));

fs   = 48000;  fLo = 300;  fHi = 3400;  M = 100;  fNyq = fs/2;
fcNorm = ((fLo + fHi)/2) / fNyq;   % ~0.0771
bwNorm = (fHi - fLo)   / fNyq;     % ~0.1292

inFile  = fullfile(rootDir,'audio','14000hz.m4a');
outFile = fullfile(rootDir,'audio','SuaraHasil1.wav');
inFile  = strrep(inFile,'\','/');   % Simulink paths
outFile = strrep(outFile,'\','/');

model = 'speech_bandpass_fir_dsp';
modelPath = fullfile(rootDir,'simulink',[model '.slx']);
close_system(model,0);
new_system(model);
open_system(model);

%% 1) From Multimedia File (frame-based, no loop)
add_block('dspsrcs4/From Multimedia File', [model '/FromMultimediaFile']);
set_param([model '/FromMultimediaFile'],'inputFilename',inFile);
try, set_param([model '/FromMultimediaFile'],'audioFrameSize','1024'); end %#ok<TRYNC>
try, set_param([model '/FromMultimediaFile'],'inheritSampleTime','on'); end %#ok<TRYNC>
try, set_param([model '/FromMultimediaFile'],'loop','off'); end %#ok<TRYNC>
try, set_param([model '/FromMultimediaFile'],'outSamplingMode','Frame based'); end %#ok<TRYNC>

%% 2) Bandpass FIR Filter Design (Hann, order 100, fc=0.0771, bw=0.1292)
add_block('dspfdesign/Bandpass FIR Filter Design', [model '/BandpassFIRFilterDesign']);
set_param([model '/BandpassFIRFilterDesign'], ...
    'FilterOrder',num2str(M), ...
    'Window','Hann', ...
    'CenterFrequency',num2str(fcNorm,'%.10g'), ...
    'Bandwidth',num2str(bwNorm,'%.10g'), ...
    'SimulateUsing','Interpreted execution');

%% 3) Discrete FIR Filter (DSP) : coefficients from input port, frame-based
add_block('dsparch4/Discrete FIR Filter', [model '/DiscreteFIRFilter']);
set_param([model '/DiscreteFIRFilter'], ...
    'CoefSource','Input port', ...
    'InputProcessing','Columns as channels (frame based)', ...
    'FilterStructure','Direct form', ...
    'InitialStates','0');

%% 4) Spectrum Analyzer : two-sided, before + after (2 inputs)
add_block('dspsnks4/Spectrum Analyzer', [model '/SpectrumAnalyzer']);
set_param([model '/SpectrumAnalyzer'], ...
    'NumInputPorts','2', ...
    'PlotAsTwoSidedSpectrum','on', ...
    'OpenAtSimulationStart','off');
try, set_param([model '/SpectrumAnalyzer'],'SampleRateSource','Property','SampleRate',num2str(fs)); end %#ok<TRYNC>

%% 5) To Multimedia File : SuaraHasil1.wav
add_block('dspsnks4/To Multimedia File', [model '/ToMultimediaFile']);
set_param([model '/ToMultimediaFile'],'outputFilename',outFile);
try, set_param([model '/ToMultimediaFile'],'fileType','WAV'); end %#ok<TRYNC>
try, set_param([model '/ToMultimediaFile'],'streamSelection','Audio only'); end %#ok<TRYNC>
try, set_param([model '/ToMultimediaFile'],'audioDatatype','int16'); end %#ok<TRYNC>

%% wiring
add_line(model,'FromMultimediaFile/1','DiscreteFIRFilter/1');          % audio -> filter
add_line(model,'BandpassFIRFilterDesign/1','DiscreteFIRFilter/2');     % coeffs -> port 2
add_line(model,'FromMultimediaFile/1','SpectrumAnalyzer/1');           % before
add_line(model,'DiscreteFIRFilter/1','SpectrumAnalyzer/2');            % after
add_line(model,'DiscreteFIRFilter/1','ToMultimediaFile/1');            % save wav

%% solver + model display
set_param(model,'SolverType','Fixed-step','Solver','FixedStepDiscrete');
try, set_param(model,'ShowLineDimensions','on'); end %#ok<TRYNC>
try, set_param(model,'SampleTimeColors','on'); end %#ok<TRYNC>

try, Simulink.BlockDiagram.arrangeSystem(model); end %#ok<TRYNC>
save_system(model, modelPath);
try
    print(['-s' model], '-dpng', fullfile(rootDir,'docs','media','simulink_model.png'));
catch e
    warning('screenshot failed: %s', e.message);
end

fprintf('\nDSP model saved: %s\n', modelPath);
fprintf('fcNorm=%.6f bwNorm=%.6f order=%d window=Hann fs=%d\n', fcNorm, bwNorm, M, fs);
fprintf('input=%s\noutput=%s\n', inFile, outFile);

%% run
try
    infoIn = audioinfo(inFile);
    dur = infoIn.Duration;
catch
    dur = 10;
end
try
    in = Simulink.SimulationInput(model);
    in = setModelParameter(in,'StopTime',num2str(dur + 0.05));
    out = sim(in); %#ok<NASGU>
    fprintf('simulation finished. StopTime=%.4f\n', dur + 0.05);
    fprintf('SuaraHasil1.wav exists after sim: %d\n', isfile(fullfile(rootDir,'audio','SuaraHasil1.wav')));
catch e
    fprintf('SIMULATION ERROR: %s\n', e.message);
end

close_system(model,0);
