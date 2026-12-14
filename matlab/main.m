%% PPG Heart Rate Estimation — Complete Analysis Entry Point
% Run from the repository root:
%   run('matlab/main.m')
%
% The ECG "peaks" annotations are R peaks, not PPG systolic-peak labels.
% Therefore, the comparison below is HR-level only; it is not a PPG
% systolic-peak sensitivity/positive-predictivity evaluation.

clear; clc; close all;

%% Configuration — keep all user-adjustable settings here
projectRoot = fileparts(fileparts(mfilename('fullpath')));
cfg.dataFile = fullfile(projectRoot,'data','raw','s1_sit.csv');
cfg.resultsDir = fullfile(projectRoot,'results');
cfg.Fs = 500;
cfg.ppgChannel = 'pleth_2';       % Inspect overview; change to pleth_1 ... pleth_6 if needed
cfg.viewWindowSec = [0 10];       % Signal detail shown in the diagnostic figure
cfg.hrWindowSec = 10;             % Window size for PPG/ECG HR comparison

cfg.algorithm = struct( ...
    'lowHz',0.5, ...
    'highHz',8, ...
    'filterOrder',2, ...
    'w1Sec',0.111, ...
    'w2Sec',0.667, ...
    'beta',0.02, ...
    'segmentSec',20);

%% Load and validate the dataset
addpath(fullfile(projectRoot,'matlab','functions'));
addpath(fullfile(projectRoot,'tests'));
run_tests();
record = loadPPGRecord(cfg.dataFile,cfg.Fs);

channelIndex = find(strcmp(record.ppgChannels,cfg.ppgChannel),1);
if isempty(channelIndex)
    error('Unknown PPG channel "%s". Choose one of: %s', ...
        cfg.ppgChannel,strjoin(record.ppgChannels,', '));
end
ppg = record.ppg(:,channelIndex);

%% Detect PPG systolic peaks and estimate heart rate
[ppgPeakIndices, detector] = detectSystolicPeaks(ppg,cfg.Fs,cfg.algorithm);
ppgHR = estimateHeartRate(ppgPeakIndices,cfg.Fs);
ecgHR = estimateHeartRate(record.ecgRPeakIndices,cfg.Fs);

%% Compare heart rate over aligned time windows
comparison = compareHeartRate(ppgHR,ecgHR,record.durationSec,cfg.hrWindowSec);

%% Create figures and save reproducible outputs
if ~exist(cfg.resultsDir,'dir')
    mkdir(cfg.resultsDir);
end
plotProjectResults(record,channelIndex,detector,comparison, ...
    cfg.viewWindowSec,cfg.resultsDir);

summary = table({cfg.ppgChannel},record.sampleCount,cfg.Fs, ...
    record.durationSec,numel(ppgPeakIndices),ppgHR.meanBpm, ...
    ppgHR.medianBpm,comparison.metrics.validWindowCount, ...
    comparison.metrics.maeBpm,comparison.metrics.rmseBpm, ...
    'VariableNames',{'PPG_Channel','Samples','Fs_Hz','Duration_s', ...
    'Detected_PPG_Peaks','PPG_Mean_HR_BPM','PPG_Median_HR_BPM', ...
    'Compared_Windows','HR_MAE_BPM','HR_RMSE_BPM'});

writetable(summary,fullfile(cfg.resultsDir,'summary.csv'));
writetable(comparison.windows,fullfile(cfg.resultsDir,'hr_comparison.csv'));
save(fullfile(cfg.resultsDir,'analysis_results.mat'), ...
    'cfg','summary','comparison','ppgPeakIndices','ppgHR','ecgHR','detector');

%% Concise console report
fprintf('\nPPG HEART-RATE ANALYSIS\n');
fprintf('Record: %s\n',record.metadata.file);
fprintf('Samples: %d | Fs: %.0f Hz | Duration: %.2f s\n', ...
    record.sampleCount,cfg.Fs,record.durationSec);
fprintf('Selected channel: %s\n',cfg.ppgChannel);
fprintf('Detected PPG systolic peaks: %d\n',numel(ppgPeakIndices));
fprintf('PPG median HR: %.2f BPM\n',ppgHR.medianBpm);
fprintf('ECG median HR: %.2f BPM\n',ecgHR.medianBpm);
fprintf('HR comparison: %d valid windows | MAE %.2f BPM | RMSE %.2f BPM\n', ...
    comparison.metrics.validWindowCount, ...
    comparison.metrics.maeBpm,comparison.metrics.rmseBpm);
fprintf('Results saved in: %s\n',cfg.resultsDir);
fprintf(['NOTE: ECG R peaks are not PPG systolic-peak annotations. ' ...
    'No PPG peak-level sensitivity or positive predictivity is reported.\n\n']);
