function record = loadPPGRecord(filePath, Fs)
%LOADPPGRECORD Load six PPG channels and ECG reference data.
% The peaks column contains ECG R-peak annotations only.

if nargin < 2 || ~isnumeric(Fs) || ~isreal(Fs) || ...
        ~isscalar(Fs) || ~isfinite(Fs) || Fs <= 0
    error('Fs must be a positive finite numeric scalar.');
end
if ~isfile(filePath)
    error('Dataset file not found: %s', filePath);
end

ppgChannels = {'pleth_1','pleth_2','pleth_3', ...
               'pleth_4','pleth_5','pleth_6'};
sensorSites = {'Distal phalanx';'Distal phalanx';'Distal phalanx'; ...
               'Proximal phalanx';'Proximal phalanx';'Proximal phalanx'};
wavelengths = {'Red';'Infrared';'Green';'Red';'Infrared';'Green'};
required = [ppgChannels, {'ecg','peaks'}];

opts = detectImportOptions(filePath);
opts.VariableNamingRule = 'preserve';
available = opts.VariableNames;
missing = setdiff(required, available);
if ~isempty(missing)
    error('Dataset is missing required columns: %s', strjoin(missing, ', '));
end

% Read only the signals needed by this project.
opts.SelectedVariableNames = required;
T = readtable(filePath, opts);

ppg = double(T{:, ppgChannels});
ecg = double(T.('ecg'));
peakLabels = double(T.('peaks'));

if isempty(ppg) || size(ppg,2) ~= numel(ppgChannels)
    error('The CSV did not return all six expected PPG channels.');
end
if any(~isfinite(ppg(:))) || any(~isfinite(ecg(:))) || any(~isfinite(peakLabels(:)))
    error('Required PPG/ECG columns contain missing or non-finite values.');
end
if any(~ismember(peakLabels, [0 1]))
    error('The ECG peaks column must contain only 0/1 annotation values.');
end

N = size(ppg,1);
if N < 10 || numel(ecg) ~= N || numel(peakLabels) ~= N
    error('PPG, ECG, and annotation columns must have equal valid lengths.');
end

record = struct();
record.ppg = ppg;
record.ppgChannels = ppgChannels;
record.ppgSensorSite = sensorSites;
record.ppgWavelength = wavelengths;
record.ecg = ecg(:);
record.ecgRPeakIndices = find(peakLabels == 1);
record.Fs = Fs;
record.sampleCount = N;
record.timeSec = (0:N-1)' / Fs;
record.durationSec = record.timeSec(end);
record.metadata = struct( ...
    'file', filePath, ...
    'sampleCount', N, ...
    'channelCount', size(ppg,2), ...
    'samplingFrequencyHz', Fs, ...
    'durationSec', record.durationSec, ...
    'ecgRPeakCount', numel(record.ecgRPeakIndices));
end
