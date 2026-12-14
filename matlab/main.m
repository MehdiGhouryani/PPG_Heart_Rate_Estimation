%% PPG Heart Rate Estimation - Dataset Inspection
% First project step:
%   1) Load one PhysioNet CSV record.
%   2) Plot PPG against time in seconds.
%   3) Plot ECG and its supplied R-peak annotations separately.
%
% IMPORTANT:
% The 'peaks' column contains ECG R-peak annotations, NOT PPG
% systolic-peak annotations. This script does not yet detect PPG peaks.

clear; clc; close all;

%% Configuration
projectRoot = fileparts(fileparts(mfilename('fullpath')));
dataFile = fullfile(projectRoot, 'data', 'raw', 's1_sit.csv');

Fs = 500;                  % PhysioNet record sampling frequency (Hz)
ppgChannel = 'pleth_2';     % Provisional channel; inspect all six channels before final selection

%% Check input file
if ~isfile(dataFile)
    error(['Dataset file not found: %s\n' ...
        'Download s1_sit.csv from PhysioNet and place it in data/raw/.'], ...
        dataFile);
end

%% Load CSV
opts = detectImportOptions(dataFile);
opts.VariableNamingRule = 'preserve';
T = readtable(dataFile, opts);

requiredColumns = {'ecg', 'peaks', ppgChannel};
missingColumns = setdiff(requiredColumns, T.Properties.VariableNames);
if ~isempty(missingColumns)
    error('Missing required CSV column(s): %s', strjoin(missingColumns, ', '));
end

ppg = double(T.(ppgChannel));
ecg = double(T.ecg);
rPeakMask = double(T.peaks) == 1;

%% Build a relative time axis from sample index
% The CSV time field is date-shifted. Use Fs to ensure a monotonic
% relative time axis suitable for signal visualization.
N = height(T);
timeSeconds = (0:N-1)' / Fs;

rPeakIndices = find(rPeakMask);

%% Basic dataset summary
fprintf('\nPPG dataset record: s1_sit.csv\n');
fprintf('Samples: %d\n', N);
fprintf('Sampling frequency: %g Hz\n', Fs);
fprintf('Duration: %.2f seconds\n', (N-1)/Fs);
fprintf('PPG channel: %s\n', ppgChannel);
fprintf('ECG R-peak annotations: %d\n', numel(rPeakIndices));

if numel(rPeakIndices) >= 2
    rrSeconds = diff(rPeakIndices) / Fs;
    ecgReferenceHR = 60 ./ rrSeconds;
    fprintf('Median ECG-derived reference HR: %.2f BPM\n', ...
        median(ecgReferenceHR, 'omitnan'));
end

%% Plot PPG and ECG annotations in separate axes
figure('Name', 'PPG Dataset Inspection', 'Color', 'w');

subplot(2,1,1);
plot(timeSeconds, ppg, 'b-', 'LineWidth', 0.8);
grid on;
xlabel('Time (seconds)');
ylabel('PPG amplitude (a.u.)');
title(sprintf('PPG Signal - %s', ppgChannel));

subplot(2,1,2);
plot(timeSeconds, ecg, 'k-', 'LineWidth', 0.8);
hold on;
if ~isempty(rPeakIndices)
    plot(timeSeconds(rPeakIndices), ecg(rPeakIndices), ...
        'rv', 'MarkerFaceColor', 'r', 'MarkerSize', 4);
end
hold off;
grid on;
xlabel('Time (seconds)');
ylabel('ECG amplitude (a.u.)');
title('ECG Signal with Reference R-Peak Annotations');
legend('ECG', 'Annotated ECG R peaks', 'Location', 'best');

sgtitle('Initial Dataset Inspection - s1_sit');

%% Notes
% - The ECG R peaks are shown only on the ECG subplot.
% - PPG systolic-peak detection will be implemented as the next stage.
% - Do not use the ECG 'peaks' column as PPG systolic-peak ground truth.