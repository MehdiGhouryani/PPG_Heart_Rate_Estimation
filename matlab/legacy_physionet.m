%% PPG Heart Rate Estimation — Complete Analysis Entry Point
% Run from the repository root:
%   run('matlab/main.m')
%
% The CSV "peaks" annotations are ECG R peaks, not PPG systolic-peak labels.
% Therefore, comparison with ECG is HR-level only, not PPG peak-level
% sensitivity / positive-predictivity evaluation.

clear; clc; close all;

%% Configuration — keep all user-adjustable settings here
projectRoot = fileparts(fileparts(mfilename('fullpath')));
cfg.dataFile = fullfile(projectRoot,'data','raw','s1_sit.csv');
cfg.resultsDir = fullfile(projectRoot,'results','physionet');
cfg.Fs = 500;
cfg.ppgChannel = 'pleth_2';       % Illustrative plot channel; not an independent validation choice
cfg.viewWindowSec = [0 10];       % Time segment shown in diagnostic plots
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
checkProjectEnvironment();
run_tests();
record = loadPPGRecord(cfg.dataFile,cfg.Fs);

channelIndex = find(strcmp(record.ppgChannels,cfg.ppgChannel),1);
if isempty(channelIndex)
    error('Unknown PPG channel "%s". Choose one of: %s', ...
        cfg.ppgChannel,strjoin(record.ppgChannels,', '));
end

%% Run the same detector on all six channels for evidence-based inspection
channelCount = numel(record.ppgChannels);
detectedCounts = zeros(channelCount,1);
medianHrByChannel = nan(channelCount,1);
validWindowCounts = zeros(channelCount,1);
maeByChannel = nan(channelCount,1);
rmseByChannel = nan(channelCount,1);
biasByChannel = nan(channelCount,1);

selectedPeaks = [];
selectedDetector = [];
selectedPpgHR = [];
selectedComparison = [];

ecgHR = estimateHeartRate(record.ecgRPeakIndices,cfg.Fs);

for k = 1:channelCount
    [channelPeaks, channelDetector] = detectSystolicPeaks( ...
        record.ppg(:,k),cfg.Fs,cfg.algorithm);
    channelHR = estimateHeartRate(channelPeaks,cfg.Fs);
    channelComparison = compareHeartRate( ...
        channelHR,ecgHR,record.durationSec,cfg.hrWindowSec);

    detectedCounts(k) = numel(channelPeaks);
    medianHrByChannel(k) = channelHR.medianBpm;
    validWindowCounts(k) = channelComparison.metrics.validWindowCount;
    maeByChannel(k) = channelComparison.metrics.maeBpm;
    rmseByChannel(k) = channelComparison.metrics.rmseBpm;
    biasByChannel(k) = channelComparison.metrics.biasBpm;

    if k == channelIndex
        selectedPeaks = channelPeaks;
        selectedDetector = channelDetector;
        selectedPpgHR = channelHR;
        selectedComparison = channelComparison;
    end
end

hasPpgPeakAnnotations = ~isempty(record.ppgSystolicPeakIndices);
if hasPpgPeakAnnotations
    selectedPeakEvaluation = evaluatePeakDetection( ...
        selectedPeaks,record.ppgSystolicPeakIndices,cfg.Fs,0.05);
    selectedPeakEvaluation.available = true;
else
    selectedPeakEvaluation = struct('available',false);
end

channelSummary = table(record.ppgChannels(:),detectedCounts, ...
    medianHrByChannel,validWindowCounts,maeByChannel,rmseByChannel, ...
    biasByChannel, ...
    'VariableNames',{'PPG_Channel','Detected_PPG_Peaks', ...
    'PPG_Median_HR_BPM','Valid_HR_Windows','HR_MAE_BPM', ...
    'HR_RMSE_BPM','HR_Bias_BPM'});

%% Create figures and save reproducible outputs
if ~exist(cfg.resultsDir,'dir')
    mkdir(cfg.resultsDir);
end
plotProjectResults(record,channelIndex,selectedDetector, ...
    selectedComparison,cfg.viewWindowSec,cfg.resultsDir, ...
    record.ppgSystolicPeakIndices);

summary = table({cfg.ppgChannel},record.sampleCount,cfg.Fs, ...
    record.durationSec,numel(selectedPeaks),selectedPpgHR.meanBpm, ...
    selectedPpgHR.medianBpm,selectedComparison.metrics.validWindowCount, ...
    selectedComparison.metrics.maeBpm,selectedComparison.metrics.rmseBpm, ...
    selectedComparison.metrics.biasBpm, ...
    'VariableNames',{'PPG_Channel','Samples','Fs_Hz','Duration_s', ...
    'Detected_PPG_Peaks','PPG_Mean_HR_BPM','PPG_Median_HR_BPM', ...
    'Compared_Windows','HR_MAE_BPM','HR_RMSE_BPM','HR_Bias_BPM'});

writetable(summary,fullfile(cfg.resultsDir,'summary.csv'));
writetable(channelSummary,fullfile(cfg.resultsDir,'channel_comparison.csv'));
writetable(selectedComparison.windows, ...
    fullfile(cfg.resultsDir,'hr_comparison.csv'));
if hasPpgPeakAnnotations
    peakEvaluationSummary = table(selectedPeakEvaluation.TP, ...
        selectedPeakEvaluation.FP,selectedPeakEvaluation.FN, ...
        100*selectedPeakEvaluation.sensitivity, ...
        100*selectedPeakEvaluation.positivePredictivity, ...
        selectedPeakEvaluation.paperScore, ...
        selectedPeakEvaluation.meanAbsTimingErrorMs, ...
        'VariableNames',{'TP','FP','FN','Sensitivity_pct', ...
        'PositivePredictivity_pct','PaperScore','MeanAbsTimingError_ms'});
    writetable(peakEvaluationSummary, ...
        fullfile(cfg.resultsDir,'ppg_peak_evaluation.csv'));
end
save(fullfile(cfg.resultsDir,'analysis_results.mat'), ...
    'cfg','summary','channelSummary','selectedComparison', ...
    'selectedPeaks','selectedPpgHR','ecgHR','selectedDetector', ...
    'selectedPeakEvaluation');

%% Concise console report
fprintf('\nPPG HEART-RATE ANALYSIS\n');
fprintf('Record: %s\n',record.metadata.file);
fprintf('Samples: %d | Fs: %.0f Hz | Duration: %.2f s\n', ...
    record.sampleCount,cfg.Fs,record.durationSec);
fprintf('Detailed channel: %s\n',cfg.ppgChannel);
fprintf('Detected PPG systolic peaks: %d\n',numel(selectedPeaks));
fprintf('PPG median HR: %.2f BPM\n',selectedPpgHR.medianBpm);
fprintf('ECG median HR: %.2f BPM\n',ecgHR.medianBpm);
fprintf('HR comparison: %d valid windows | MAE %.2f BPM | RMSE %.2f BPM\n', ...
    selectedComparison.metrics.validWindowCount, ...
    selectedComparison.metrics.maeBpm,selectedComparison.metrics.rmseBpm);
if hasPpgPeakAnnotations
    fprintf('PPG peak evaluation: TP %d | FP %d | FN %d | SE %.2f%% | +P %.2f%%\n', ...
        selectedPeakEvaluation.TP,selectedPeakEvaluation.FP, ...
        selectedPeakEvaluation.FN,100*selectedPeakEvaluation.sensitivity, ...
        100*selectedPeakEvaluation.positivePredictivity);
else
    fprintf('PPG peak evaluation: unavailable (no PPG systolic annotations).\n');
end
fprintf('\nSix-channel diagnostic summary:\n');
disp(channelSummary);
fprintf('Results saved in: %s\n',cfg.resultsDir);
fprintf(['NOTE: ECG R peaks are not PPG systolic-peak annotations. ' ...
    'Channel-level HR agreement is diagnostic only, not PPG peak-level accuracy.\n\n']);
