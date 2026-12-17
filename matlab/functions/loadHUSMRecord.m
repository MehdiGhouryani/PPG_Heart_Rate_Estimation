function record = loadHUSMRecord(recordDir)
%LOADHUSMRECORD Read both PPG channels and manual systolic peak labels.
signalFile = fullfile(recordDir,'ppg.csv');
beatsFile = fullfile(recordDir,'beats.csv');
if ~isfile(signalFile) || ~isfile(beatsFile)
    error('Missing HUSM CSV pair: %s',recordDir);
end
signals = readtable(signalFile);
beats = readtable(beatsFile);
if ~all(ismember({'REDsignal','IRsignal'},signals.Properties.VariableNames)) || ...
        ~all(ismember({'peakx','peaky'},beats.Properties.VariableNames))
    error('Invalid HUSM CSV headers: %s',recordDir);
end
raw = [signals.REDsignal signals.IRsignal];
if ~isnumeric(raw) || isempty(raw) || any(~isfinite(raw(:)))
    error('Invalid HUSM waveform: %s',recordDir);
end
N = size(raw,1);
Fs = 200;
if N < 3*Fs
    error('HUSM record is too short: %s',recordDir);
end
x = beats.peakx;
if ~isnumeric(x) || isempty(x) || any(~isfinite(x)) || ...
        any(x ~= round(x)) || any(x < 0) || any(x >= N) || numel(unique(x)) ~= numel(x)
    error('Invalid zero-based HUSM peak labels: %s',recordDir);
end
if ~isnumeric(beats.peaky) || any(~isfinite(beats.peaky))
    error('Invalid HUSM peak amplitudes: %s',recordDir);
end
% Sort annotations without changing labels or source files.
[x,order] = sort(x(:));
[subjectDir,phase] = fileparts(recordDir);
[groupDir,subject] = fileparts(subjectDir);
[~,group] = fileparts(groupDir);
record = struct('Fs',Fs,'sampleCount',N,'timeSec',(0:N-1)'/Fs, ...
    'durationSec',(N-1)/Fs,'redRaw',raw(:,1),'irRaw',raw(:,2), ...
    'ppg',1-raw(:,2),'referenceIndices',double(x(:))+1, ...
    'referenceAmplitude',beats.peaky(order),'group',string(group), ...
    'subject',string(subject),'phase',string(phase));
end
