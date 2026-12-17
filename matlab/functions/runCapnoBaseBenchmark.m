function results = runCapnoBaseBenchmark(dataDir, resultsDir, options)
%RUNCAPNOBASEBENCHMARK Run frozen 20-second peak evaluation on CapnoBase files.

if nargin < 3 || isempty(options)
    options = struct();
end
if nargin < 2 || isempty(resultsDir)
    error('Provide a results directory.');
end
if ~isfolder(dataDir)
    error('CapnoBase data directory not found: %s',dataDir);
end
if ~isstruct(options) || ~isscalar(options)
    error('options must be a scalar struct.');
end

defaults = struct( ...
    'windowSec',20, ...
    'toleranceSec',0.05, ...
    'expectedRecordCount',42, ...
    'adultAgeYears',18, ...
    'detector',struct('lowHz',0.5,'highHz',8,'filterOrder',2, ...
        'w1Sec',0.111,'w2Sec',0.667,'beta',0.02,'segmentSec',20));
names = fieldnames(defaults);
for k = 1:numel(names)
    if ~isfield(options,names{k})
        options.(names{k}) = defaults.(names{k});
    end
end

validateScalar(options.windowSec,'windowSec',true);
validateScalar(options.toleranceSec,'toleranceSec',false);
validateScalar(options.expectedRecordCount,'expectedRecordCount',true);
validateScalar(options.adultAgeYears,'adultAgeYears',false);
if options.expectedRecordCount ~= round(options.expectedRecordCount) || ...
        options.adultAgeYears <= 0
    error('expectedRecordCount must be an integer and adultAgeYears must be positive.');
end
if ~isstruct(options.detector) || ~isscalar(options.detector) || ...
        ~isfield(options.detector,'segmentSec') || ...
        options.detector.segmentSec ~= options.windowSec
    error('Detector segmentSec must equal the independent evaluation windowSec.');
end

files = dir(fullfile(dataDir,'*_8min.mat'));
files = files(~[files.isdir]);
if numel(files) ~= options.expectedRecordCount
    error('Expected %d CapnoBase *_8min.mat files; found %d.', ...
        options.expectedRecordCount,numel(files));
end
[~,order] = sort({files.name});
files = files(order);

if ~exist(resultsDir,'dir')
    mkdir(resultsDir);
end
rows = repmat(emptyRecordRow(),numel(files),1);

for recordIndex = 1:numel(files)
    filePath = fullfile(files(recordIndex).folder,files(recordIndex).name);
    record = loadCapnoBaseRecord(filePath);
    windowSamples = round(options.windowSec*record.Fs);
    if windowSamples < 3*record.Fs || ...
            abs(windowSamples/record.Fs-options.windowSec) > 1/record.Fs
        error('Invalid window size for %s at %.6g Hz.', ...
            files(recordIndex).name,record.Fs);
    end

    allCounts = emptyCounts();
    cleanCounts = emptyCounts();
    fullWindowCount = floor(record.sampleCount/windowSamples);
    for windowIndex = 1:fullWindowCount
        firstSample = (windowIndex-1)*windowSamples+1;
        lastSample = windowIndex*windowSamples;
        ppgWindow = record.ppg(firstSample:lastSample);
        referenceMask = record.ppgSystolicPeakIndices >= firstSample & ...
            record.ppgSystolicPeakIndices <= lastSample;
        referenceIndices = record.ppgSystolicPeakIndices(referenceMask) ...
            - firstSample + 1;

        hasArtifact = record.artifactAnnotationsAvailable && ...
            any(record.ppgArtifactIntervals(:,1) <= lastSample & ...
                record.ppgArtifactIntervals(:,2) >= firstSample);
        if hasArtifact
            cleanCounts.artifactExcludedWindows = ...
                cleanCounts.artifactExcludedWindows+1;
        end

        if any(~isfinite(ppgWindow))
            allCounts.skippedWindows = allCounts.skippedWindows+1;
            allCounts.skippedReferencePeaks = ...
                allCounts.skippedReferencePeaks+numel(referenceIndices);
            if record.artifactAnnotationsAvailable && ~hasArtifact
                cleanCounts.skippedWindows = cleanCounts.skippedWindows+1;
            end
            continue;
        end

        [detectedIndices,~] = detectSystolicPeaks( ...
            ppgWindow,record.Fs,options.detector);
        evaluation = evaluatePeakDetection( ...
            detectedIndices,referenceIndices,record.Fs,options.toleranceSec);
        allCounts = addEvaluation(allCounts,evaluation);

        if record.artifactAnnotationsAvailable && ~hasArtifact
            cleanCounts = addEvaluation(cleanCounts,evaluation);
        end
    end

    tailStart = fullWindowCount*windowSamples+1;
    tailSamples = record.sampleCount-fullWindowCount*windowSamples;
    tailReferencePeaks = sum(record.ppgSystolicPeakIndices >= tailStart);

    row = emptyRecordRow();
    row.CaseID = string(record.metadata.caseId);
    row.AgeYears = record.metadata.ageYears;
    row.ArtifactLabelsAvailable = record.artifactAnnotationsAvailable;
    row.AllProcessedWindows = allCounts.processedWindows;
    row.AllSkippedWindows = allCounts.skippedWindows;
    row.AllSkippedReferencePeaks = allCounts.skippedReferencePeaks;
    row.AllTP = allCounts.TP;
    row.AllFP = allCounts.FP;
    row.AllFN = allCounts.FN;
    row.UnprocessedTailSamples = tailSamples;
    row.UnprocessedTailReferencePeaks = tailReferencePeaks;
    row.CleanProcessedWindows = cleanCounts.processedWindows;
    row.CleanSkippedWindows = cleanCounts.skippedWindows;
    row.CleanArtifactExcludedWindows = cleanCounts.artifactExcludedWindows;
    row.CleanTP = cleanCounts.TP;
    row.CleanFP = cleanCounts.FP;
    row.CleanFN = cleanCounts.FN;
    row = addMetrics(row,'All',allCounts);
    row = addMetrics(row,'Clean',cleanCounts);
    rows(recordIndex) = row;
end

perRecord = struct2table(rows);
cohortRows = [summarizeCohort(rows,true(numel(rows),1),"All"); ...
    summarizeCohort(rows,[rows.AgeYears] >= options.adultAgeYears,"Adults"); ...
    summarizeCohort(rows,isfinite([rows.AgeYears]) & ...
        [rows.AgeYears] < options.adultAgeYears,"Children")];
cohortSummary = struct2table(cohortRows);

writetable(perRecord,fullfile(resultsDir,'capnobase_per_record.csv'));
writetable(cohortSummary,fullfile(resultsDir,'capnobase_cohort_summary.csv'));
protocol = options;
protocol.filesProcessed = numel(files);
protocol.fullWindowSec = options.windowSec;
protocol.partialTailPolicy = 'Unprocessed incomplete final window; count reported.';
protocol.cleanSubsetPolicy = ...
    'Exclude every full window that intersects a PPG artifact interval.';
results = struct('perRecord',perRecord, ...
    'cohortSummary',cohortSummary,'protocol',protocol);
save(fullfile(resultsDir,'capnobase_benchmark.mat'),'results');

fprintf('CapnoBase benchmark: %d records | %d all-data windows | %d clean windows\n', ...
    height(perRecord),sum(perRecord.AllProcessedWindows), ...
    sum(perRecord.CleanProcessedWindows));
end

function validateScalar(value,name,allowZero)
if ~isnumeric(value) || ~isreal(value) || ~isscalar(value) || ~isfinite(value)
    error('%s must be a finite numeric scalar.',name);
end
if allowZero
    if value <= 0, error('%s must be positive.',name); end
else
    if value < 0, error('%s must be non-negative.',name); end
end
end

function counts = emptyCounts()
counts = struct('TP',0,'FP',0,'FN',0,'sumAbsTimingErrorMs',0, ...
    'processedWindows',0,'skippedWindows',0, ...
    'skippedReferencePeaks',0,'artifactExcludedWindows',0);
end

function counts = addEvaluation(counts,evaluation)
counts.TP = counts.TP+evaluation.TP;
counts.FP = counts.FP+evaluation.FP;
counts.FN = counts.FN+evaluation.FN;
counts.sumAbsTimingErrorMs = counts.sumAbsTimingErrorMs + ...
    1000*sum(abs(evaluation.timingErrorSec));
counts.processedWindows = counts.processedWindows+1;
end

function row = emptyRecordRow()
row = struct( ...
    'CaseID',"",'AgeYears',NaN,'ArtifactLabelsAvailable',false, ...
    'AllProcessedWindows',0,'AllSkippedWindows',0, ...
    'AllSkippedReferencePeaks',0,'AllTP',0,'AllFP',0,'AllFN',0, ...
    'AllSensitivity_pct',NaN,'AllPositivePredictivity_pct',NaN, ...
    'AllPaperScore_pct',NaN,'AllMeanAbsTimingError_ms',NaN, ...
    'UnprocessedTailSamples',0,'UnprocessedTailReferencePeaks',0, ...
    'CleanProcessedWindows',0,'CleanSkippedWindows',0, ...
    'CleanArtifactExcludedWindows',0,'CleanTP',0,'CleanFP',0,'CleanFN',0, ...
    'CleanSensitivity_pct',NaN,'CleanPositivePredictivity_pct',NaN, ...
    'CleanPaperScore_pct',NaN,'CleanMeanAbsTimingError_ms',NaN);
end

function row = addMetrics(row,prefix,counts)
if counts.TP+counts.FN > 0
    sensitivity = counts.TP/(counts.TP+counts.FN);
else
    sensitivity = NaN;
end
if counts.TP+counts.FP > 0
    positivePredictivity = counts.TP/(counts.TP+counts.FP);
else
    positivePredictivity = NaN;
end
if isfinite(sensitivity) && isfinite(positivePredictivity)
    paperScore = (sensitivity+positivePredictivity)/2;
else
    paperScore = NaN;
end
if counts.TP > 0
    timingError = counts.sumAbsTimingErrorMs/counts.TP;
else
    timingError = NaN;
end
row.([prefix 'Sensitivity_pct']) = 100*sensitivity;
row.([prefix 'PositivePredictivity_pct']) = 100*positivePredictivity;
row.([prefix 'PaperScore_pct']) = 100*paperScore;
row.([prefix 'MeanAbsTimingError_ms']) = timingError;
end

function row = summarizeCohort(rows,mask,name)
selected = rows(mask);
row = struct();
row.Cohort = string(name);
row.Records = numel(selected);
fields = {'AllProcessedWindows','AllSkippedWindows', ...
    'AllSkippedReferencePeaks','AllTP','AllFP','AllFN', ...
    'UnprocessedTailSamples','UnprocessedTailReferencePeaks', ...
    'CleanProcessedWindows','CleanSkippedWindows', ...
    'CleanArtifactExcludedWindows','CleanTP','CleanFP','CleanFN'};
for k = 1:numel(fields)
    values = [selected.(fields{k})];
    row.(fields{k}) = sum(values);
end
allCounts = emptyCounts();
allCounts.TP = row.AllTP;
allCounts.FP = row.AllFP;
allCounts.FN = row.AllFN;
allCounts.processedWindows = row.AllProcessedWindows;
row = addMetrics(row,'All',allCounts);
cleanCounts = emptyCounts();
cleanCounts.TP = row.CleanTP;
cleanCounts.FP = row.CleanFP;
cleanCounts.FN = row.CleanFN;
cleanCounts.processedWindows = row.CleanProcessedWindows;
row = addMetrics(row,'Clean',cleanCounts);
end
