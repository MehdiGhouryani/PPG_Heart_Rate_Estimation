function record = loadCapnoBaseRecord(filePath)
%LOADCAPNOBASERECORD Load PPG and expert peak labels from one CapnoBase MAT file.

if nargin ~= 1 || ~(ischar(filePath) || (isstring(filePath) && isscalar(filePath)))
    error('Provide one CapnoBase MAT-file path.');
end
filePath = char(filePath);
if ~isfile(filePath)
    error('CapnoBase MAT file not found: %s',filePath);
end

loaded = load(filePath,'signal','param','labels','meta');
requirePath(loaded,{'signal','pleth','y'},'signal.pleth.y');
requirePath(loaded,{'param','samplingrate','pleth'}, ...
    'param.samplingrate.pleth');
requirePath(loaded,{'labels','pleth','peak','x'}, ...
    'labels.pleth.peak.x');

ppg = loaded.signal.pleth.y;
Fs = loaded.param.samplingrate.pleth;
if ~isnumeric(ppg) || ~isreal(ppg) || ~isvector(ppg) || isempty(ppg)
    error('signal.pleth.y must be a non-empty real numeric vector.');
end
ppg = double(ppg(:));
nonFinitePpgSamples = sum(~isfinite(ppg));
if ~isnumeric(Fs) || ~isreal(Fs) || ~isscalar(Fs) || ...
        ~isfinite(Fs) || Fs <= 0
    error('param.samplingrate.pleth must be a positive finite scalar.');
end
Fs = double(Fs);

peakIndices = validateSampleIndices( ...
    loaded.labels.pleth.peak.x,numel(ppg),'labels.pleth.peak.x',false);

artifactAvailable = false;
if isfield(loaded.labels.pleth,'artif')
    if ~isstruct(loaded.labels.pleth.artif) || ...
            ~isfield(loaded.labels.pleth.artif,'x')
        error('labels.pleth.artif must contain an x field when present.');
    end
    artifactAvailable = true;
end
if artifactAvailable
    artifactIntervals = parseArtifactIntervals( ...
        loaded.labels.pleth.artif.x,numel(ppg));
else
    artifactIntervals = zeros(0,2);
end

record = struct();
record.ppg = ppg;
record.Fs = Fs;
record.sampleCount = numel(ppg);
record.timeSec = (0:numel(ppg)-1)' / Fs;
record.durationSec = record.timeSec(end);
record.ppgSystolicPeakIndices = peakIndices;
record.ppgArtifactIntervals = artifactIntervals;
record.artifactAnnotationsAvailable = artifactAvailable;
ageYears = NaN;
if isfield(loaded,'meta') && isstruct(loaded.meta) && ...
        isfield(loaded.meta,'subject') && isstruct(loaded.meta.subject) && ...
        isfield(loaded.meta.subject,'age')
    ageValue = loaded.meta.subject.age;
    if ~isnumeric(ageValue) || ~isreal(ageValue) || ...
            ~isscalar(ageValue) || ~isfinite(ageValue) || ageValue < 0
        error('meta.subject.age must be a non-negative finite numeric scalar.');
    end
    ageYears = double(ageValue);
end
[~,caseId] = fileparts(filePath);

record.metadata = struct( ...
    'file',filePath, ...
    'caseId',caseId, ...
    'ageYears',ageYears, ...
    'nonFinitePpgSamples',nonFinitePpgSamples, ...
    'samplingFrequencyHz',Fs, ...
    'sampleCount',numel(ppg), ...
    'durationSec',record.durationSec, ...
    'ppgPeakCount',numel(peakIndices), ...
    'ppgArtifactIntervalCount',size(artifactIntervals,1), ...
    'peakIndexBase',1, ...
    'artifactIntervalIndexBase',1);
end

function requirePath(value,path,label)
for k = 1:numel(path)
    if ~isstruct(value) || ~isfield(value,path{k})
        error('Required CapnoBase field is missing: %s',label);
    end
    value = value.(path{k});
end
end

function indices = validateSampleIndices(value,sampleCount,label,allowEmpty)
if ~isnumeric(value) || ~isreal(value) || ...
        (~isempty(value) && ~isvector(value))
    error('%s must be a real numeric vector.',label);
end
indices = double(value(:));
if isempty(indices) && ~allowEmpty
    error('%s is empty; reference PPG peak labels are required.',label);
end
if any(~isfinite(indices)) || any(indices < 1) || ...
        any(indices > sampleCount) || any(indices ~= round(indices)) || ...
        any(diff(indices) <= 0)
    error('%s must contain increasing 1-based sample indices within the PPG signal.',label);
end
end

function intervals = parseArtifactIntervals(value,sampleCount)
if iscell(value)
    parts = cell(size(value));
    for k = 1:numel(value)
        part = value{k};
        if ~isnumeric(part) || ~isreal(part) || ...
                (~isempty(part) && ~isvector(part))
            error('PPG artifact cells must contain real numeric vectors.');
        end
        parts{k} = double(part(:));
    end
    if isempty(parts)
        values = zeros(0,1);
    else
        values = vertcat(parts{:});
    end
else
    if ~isnumeric(value) || ~isreal(value) || ...
            (~isempty(value) && ~isvector(value))
        error('labels.pleth.artif.x must be a numeric vector or cell array of vectors.');
    end
    values = double(value(:));
end

if isempty(values)
    intervals = zeros(0,2);
    return;
end
if any(~isfinite(values)) || any(values < 0) || ...
        any(values > sampleCount) || any(values ~= round(values)) || ...
        mod(numel(values),2) ~= 0
    error('PPG artifact annotations must be interleaved valid start/end sample indices.');
end

% Source labels use 1-based inclusive intervals; zero starts at sample one.
intervals = reshape(values,2,[])';
intervals(:,1) = max(intervals(:,1),1);
if any(intervals(:,1) > intervals(:,2)) || ...
        any(diff(intervals(:,1)) <= 0) || ...
        any(intervals(2:end,1) <= intervals(1:end-1,2))
    error('PPG artifact intervals must be sorted, non-overlapping, and inclusive.');
end
end
