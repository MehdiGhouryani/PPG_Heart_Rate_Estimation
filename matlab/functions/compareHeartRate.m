function comparison = compareHeartRate(ppgHR, ecgHR, durationSec, windowSec)
%COMPAREHEARTRATE Compare interval-derived HR, not individual peak labels.
% ECG R peaks are a reference for HR-level comparison only; they are not
% PPG systolic-peak ground truth.

if nargin < 4 || ~isnumeric(windowSec) || ~isreal(windowSec) || ...
        ~isscalar(windowSec) || ~isfinite(windowSec) || windowSec <= 0
    error('windowSec must be a positive finite scalar.');
end
if ~isnumeric(durationSec) || ~isreal(durationSec) || ...
        ~isscalar(durationSec) || ~isfinite(durationSec) || durationSec <= 0
    error('durationSec must be a positive scalar.');
end
validateHeartRate(ppgHR,'ppgHR');
validateHeartRate(ecgHR,'ecgHR');
if any(ppgHR.intervalTimesSec > durationSec) || ...
        any(ecgHR.intervalTimesSec > durationSec)
    error('HR interval times must not exceed durationSec.');
end

nWindows = ceil(durationSec / windowSec);
starts = (0:nWindows-1)' * windowSec;
ends = min(starts + windowSec, durationSec);
centers = (starts + ends) / 2;
ppgBpm = nan(nWindows,1);
ecgBpm = nan(nWindows,1);

for k = 1:nWindows
    if k == nWindows
        ppgMask = ppgHR.intervalTimesSec >= starts(k) & ppgHR.intervalTimesSec <= ends(k);
        ecgMask = ecgHR.intervalTimesSec >= starts(k) & ecgHR.intervalTimesSec <= ends(k);
    else
        ppgMask = ppgHR.intervalTimesSec >= starts(k) & ppgHR.intervalTimesSec < ends(k);
        ecgMask = ecgHR.intervalTimesSec >= starts(k) & ecgHR.intervalTimesSec < ends(k);
    end
    if any(ppgMask)
        ppgBpm(k) = median(ppgHR.bpm(ppgMask));
    end
    if any(ecgMask)
        ecgBpm(k) = median(ecgHR.bpm(ecgMask));
    end
end

errorBpm = ppgBpm - ecgBpm;
valid = isfinite(errorBpm);
windows = table(starts, ends, centers, ppgBpm, ecgBpm, errorBpm, ...
    'VariableNames', {'WindowStart_s','WindowEnd_s','WindowCenter_s', ...
    'PPG_HR_BPM','ECG_HR_BPM','Error_BPM'});

if any(valid)
    metrics = struct( ...
        'validWindowCount', sum(valid), ...
        'maeBpm', mean(abs(errorBpm(valid))), ...
        'rmseBpm', sqrt(mean(errorBpm(valid).^2)), ...
        'biasBpm', mean(errorBpm(valid)));
else
    metrics = struct( ...
        'validWindowCount', 0, ...
        'maeBpm', NaN, ...
        'rmseBpm', NaN, ...
        'biasBpm', NaN);
end

comparison = struct('windows', windows, 'metrics', metrics, ...
    'windowDurationSec', windowSec);
end

function validateHeartRate(hr,name)
required = {'intervalTimesSec','bpm'};
if ~isstruct(hr) || ~isscalar(hr) || ~all(isfield(hr,required))
    error('%s must contain intervalTimesSec and bpm.',name);
end
times = hr.intervalTimesSec;
bpm = hr.bpm;
if ~isnumeric(times) || ~isreal(times) || ...
        (~isempty(times) && ~isvector(times)) || ...
        ~isnumeric(bpm) || ~isreal(bpm) || ...
        (~isempty(bpm) && ~isvector(bpm))
    error('%s interval times and BPM must be real numeric vectors.',name);
end
times = times(:);
bpm = bpm(:);
if numel(times) ~= numel(bpm) || any(~isfinite(times)) || ...
        any(~isfinite(bpm)) || any(times < 0) || any(bpm <= 0) || ...
        any(diff(times) <= 0)
    error('%s contains invalid or misaligned HR intervals.',name);
end
end
