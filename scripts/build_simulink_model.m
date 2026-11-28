%% Build a base-Simulink scaffold of the README pipeline (no DSP toolbox).
%  ---------------------------------------------------------------------------
%  IMPORTANT (honest scope):
%  The README model requires **DSP System Toolbox**, which is NOT installed in
%  this MATLAB. The DSP-specific blocks
%     - From Multimedia File            (dspsrcs4)
%     - Bandpass FIR Filter Design      (dspfdesign4)
%     - Discrete FIR Filter (DSP)       (dsparch4, frame-based, coeff-from-port)
%     - Spectrum Analyzer               (dspsnks4, two-sided)
%     - To Multimedia File              (dspsnks4)
%  are unavailable. This script therefore builds a **base-Simulink** model that
%  reuses the SAME FIR coefficients (order 100, Hann, 300-3400 Hz, fs=48 kHz):
%     From Workspace -> base Discrete FIR Filter (sample-based) -> To Workspace
%  It produces filtered output but is NOT claimed to be bit-identical to the
%  pure-MATLAB reference. The VERIFIED numerical pipeline is
%  scripts/speech_bandpass_fir.m, which writes audio/SuaraHasil1.wav and the
%  spectrum PNG. To reproduce the exact README model, install DSP System
%  Toolbox and use the DSP blocks listed above with the settings in README.
%
%  NOTE: model built with raw MATLAB because the MCP model_edit tools are not
%  available in this environment.

clear; clc;
rootDir = 'C:\toolmcp\matlab-mcp-server\speech-filtering';
addpath(fullfile(rootDir,'scripts'));

fs   = 48000;  fLo = 300;  fHi = 3400;  M = 100;
h    = fir_bandpass_hann(fLo, fHi, fs, M);
hStr = ['[' num2str(h,'%.17g ') ']'];

[audioIn, fsIn] = audioread(fullfile(rootDir,'audio','14000hz.m4a'));
if fsIn ~= fs, error('fs mismatch'); end
if size(audioIn,2)==1, audioIn=[audioIn audioIn]; end
audioIn = double(audioIn);
Nsamp = size(audioIn,1);
audioTS = timeseries(audioIn, (0:Nsamp-1).'/fs);
assignin('base','audioIn',audioTS);
assignin('base','fs',fs);

model = 'speech_bandpass_fir_simulink';
modelPath = fullfile(rootDir,'simulink',[model '.slx']);
close_system(model,0);
new_system(model);
open_system(model);

add_block('simulink/Sources/From Workspace', [model '/FromWorkspace']);
set_param([model '/FromWorkspace'],'VariableName','audioIn', ...
    'SampleTime',num2str(1/fs),'Interpolate','off','OutputAfterFinalValue','Setting to zero');

add_block('simulink/Discrete/Discrete FIR Filter', [model '/DiscreteFIRFilter']);
set_param([model '/DiscreteFIRFilter'],'CoefSource','Dialog parameters', ...
    'Coefficients',hStr,'InputProcessing','Elements as channels (sample based)', ...
    'FilterStructure','Direct form','InitialStates','0');

add_block('simulink/Sinks/To Workspace', [model '/ToWorkspace']);
set_param([model '/ToWorkspace'],'VariableName','filteredOut','SaveFormat','Array');

add_line(model,'FromWorkspace/1','DiscreteFIRFilter/1');
add_line(model,'DiscreteFIRFilter/1','ToWorkspace/1');

set_param(model,'SolverType','Fixed-step','Solver','FixedStepDiscrete', ...
    'FixedStep',num2str(1/fs),'StopTime',num2str((Nsamp-1)/fs));

try, Simulink.BlockDiagram.arrangeSystem(model); end %#ok<TRYNC>
save_system(model, modelPath);
try
    print(['-s' model], '-dpng', fullfile(rootDir,'docs','media','simulink_model.png'));
catch e
    warning('screenshot failed: %s', e.message);
end

fprintf('base-Simulink scaffold saved: %s\n', modelPath);
close_system(model,0);
