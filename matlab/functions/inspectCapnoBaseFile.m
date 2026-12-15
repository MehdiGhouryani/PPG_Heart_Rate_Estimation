function audit = inspectCapnoBaseFile(filePath)
%INSPECTCAPNOBASEFILE Inspect an authorized CapnoBase MAT file without guessing labels.
if nargin ~= 1 || ~(ischar(filePath) || (isstring(filePath) && isscalar(filePath)))
    error('Provide one MAT-file path.');
end
filePath = char(filePath);
if ~isfile(filePath), error('MAT file not found: %s',filePath); end
loaded = load(filePath);
if ~isfield(loaded,'signal') || ~isfield(loaded.signal,'pleth') || ~isfield(loaded.signal.pleth,'y')
    error('Expected PPG field signal.pleth.y was not found.');
end
if ~isfield(loaded,'param') || ~isfield(loaded.param,'samplingrate') || ~isfield(loaded.param.samplingrate,'pleth')
    error('Expected PPG sampling-rate field param.samplingrate.pleth was not found.');
end
ppg = loaded.signal.pleth.y;
Fs = loaded.param.samplingrate.pleth;
if ~isnumeric(ppg) || ~isreal(ppg) || ~isvector(ppg) || isempty(ppg)
    error('signal.pleth.y must be a non-empty real numeric vector.');
end
if ~isnumeric(Fs) || ~isreal(Fs) || ~isscalar(Fs) || ~isfinite(Fs) || Fs <= 0
    error('param.samplingrate.pleth must be a positive finite scalar.');
end
inventory = struct('FieldPath',{{}},'Class',{{}},'Size',{{}});
inventory = collectFields(loaded,'',inventory);
fieldInventory = table(inventory.FieldPath,inventory.Class,inventory.Size, ...
    'VariableNames',{'FieldPath','Class','Size'});
annotationPaths = {};
if isfield(loaded,'labels')
    allPaths = fieldInventory.FieldPath;
    isLabel = cellfun(@(p) strncmp(p,'labels.',7),allPaths);
    annotationPaths = allPaths(isLabel);
end
candidatePaths = annotationPaths(cellfun( ...
    @(p) ~isempty(regexpi(p,'peak|pulse|beat','once')),annotationPaths));
audit = struct('file',filePath,'ppgField','signal.pleth.y', ...
    'ppgSamplingRateField','param.samplingrate.pleth', ...
    'sampleCount',numel(ppg),'samplingRateHz',double(Fs), ...
    'durationSec',(numel(ppg)-1)/double(Fs), ...
    'nonFinitePpgSamples',sum(~isfinite(ppg(:))), ...
    'annotationPaths',{annotationPaths}, ...
    'candidatePeakOrBeatPaths',{candidatePaths}, ...
    'fieldInventory',fieldInventory);
fprintf('CapnoBase audit: %d samples | %.3f Hz | %.2f s | %d label fields\n', ...
    audit.sampleCount,audit.samplingRateHz,audit.durationSec,numel(annotationPaths));
fprintf('Candidate peak/beat fields: %d (inspect semantics before use).\n',numel(candidatePaths));
end

function inventory = collectFields(value,prefix,inventory)
if isstruct(value)
    names = fieldnames(value);
    if isempty(names), inventory = addField(value,prefix,inventory); return; end
    for k = 1:numel(names)
        if isempty(prefix), childPath = names{k}; else, childPath = [prefix '.' names{k}]; end
        inventory = collectFields(value(1).(names{k}),childPath,inventory);
    end
else
    inventory = addField(value,prefix,inventory);
end
end

function inventory = addField(value,path,inventory)
inventory.FieldPath{end+1,1} = path;
inventory.Class{end+1,1} = class(value);
dimensions = sprintf('%dx',size(value));
inventory.Size{end+1,1} = dimensions(1:end-1);
end
