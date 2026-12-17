function run_tests()
%RUN_TESTS Core checks for detector, BPM calculations, and edge cases.

Fs = 500;

% HUSM zero-based annotations, polarity, and exact timing boundary.
husmTestDir = tempname;
mkdir(husmTestDir);
cleanupHusm = onCleanup(@() deleteDirsIfPresent(husmTestDir)); %#ok<NASGU>
writetable(table(0.5*ones(600,1),0.7*ones(600,1), ...
    'VariableNames',{'REDsignal','IRsignal'}),fullfile(husmTestDir,'ppg.csv'));
writetable(table([599;0;200],[0.3;0.1;0.2], ...
    'VariableNames',{'peakx','peaky'}),fullfile(husmTestDir,'beats.csv'));
husm = loadHUSMRecord(husmTestDir);
assert(husm.Fs == 200 && isequal(husm.referenceIndices,[1;201;600]) && ...
    abs(husm.ppg(1)-0.3) < 1e-12 && husm.timeSec(201) == 1 && ...
    max(abs(husm.referenceAmplitude-[0.1;0.2;0.3])) < 1e-12, ...
    'HUSM index, polarity, or time conversion failed.');
assert(evaluatePeakDetection(10010,10000,200,0.05).TP == 1, ...
    'Exact 50 ms tolerance must be inclusive.');
assert(evaluatePeakDetection(10011,10000,200,0.05).TP == 0, ...
    'Beyond-tolerance match was accepted.');

% Known interval arithmetic.
knownPeaks = [1; 501; 1001];
knownHR = estimateHeartRate(knownPeaks, Fs);
assert(abs(knownHR.meanBpm - 60) < 1e-9, ...
    'Mean heart-rate calculation failed.');
assert(abs(knownHR.medianBpm - 60) < 1e-9, ...
    'Median heart-rate calculation failed.');

% CSV loader validates schema and ECG annotation semantics.
testFile = [tempname '.csv'];
cleanupFile = onCleanup(@() deleteIfPresent(testFile)); %#ok<NASGU>
sampleCount = 20;
loaderTable = table((1:sampleCount)',(2:sampleCount+1)', ...
    (3:sampleCount+2)',(4:sampleCount+3)', ...
    (5:sampleCount+4)',(6:sampleCount+5)', ...
    'VariableNames',{'pleth_1','pleth_2','pleth_3', ...
    'pleth_4','pleth_5','pleth_6'});
loaderTable.ecg = sin((1:sampleCount)');
loaderTable.peaks = zeros(sampleCount,1);
loaderTable.peaks([3 12 19]) = 1;
writetable(loaderTable,testFile);
loadedRecord = loadPPGRecord(testFile,Fs);
assert(loadedRecord.sampleCount == sampleCount && ...
    isequal(loadedRecord.ecgRPeakIndices,[3;12;19]) && ...
    isempty(loadedRecord.ppgSystolicPeakIndices) && ...
    abs(loadedRecord.durationSec-(sampleCount-1)/Fs) < 1e-12, ...
    'CSV loader did not preserve samples, ECG labels, or sample-derived time.');
invalidLoaderTable = loaderTable;
invalidLoaderTable.peaks(5) = 2;
writetable(invalidLoaderTable,testFile);
invalidAnnotationsRejected = false;
try
    loadPPGRecord(testFile,Fs);
catch
    invalidAnnotationsRejected = true;
end
assert(invalidAnnotationsRejected, ...
    'Non-binary ECG annotation values must be rejected.');

% MAT schema inspector reports annotation paths without assuming their meaning.
testMat = [tempname '.mat'];
cleanupMat = onCleanup(@() deleteIfPresent(testMat)); %#ok<NASGU>
signal = struct('pleth',struct('y',[sin((1:99)') ; NaN]));
param = struct('samplingrate',struct('pleth',100));
labels = struct('pleth',struct('peak',struct('x',[10;30;50])), ...
    'ecg',struct('peak',struct('x',[12;32;52])));
save(testMat,'signal','param','labels');
matAudit = inspectCapnoBaseFile(testMat);
assert(matAudit.sampleCount == 100 && matAudit.samplingRateHz == 100 && ...
    abs(matAudit.durationSec-0.99) < 1e-12 && matAudit.nonFinitePpgSamples == 1, ...
    'MAT inspector did not report PPG metadata correctly.');
assert(any(strcmp(matAudit.candidatePeakOrBeatPaths,'labels.pleth.peak.x')), ...
    'MAT inspector did not expose candidate PPG annotation paths.');

save(testMat,'signal','param');
noLabelAudit = inspectCapnoBaseFile(testMat);
assert(isempty(noLabelAudit.annotationPaths) && ...
    isempty(noLabelAudit.candidatePeakOrBeatPaths), ...
    'MAT inspector must handle files without a labels structure.');

% CapnoBase loader keeps PPG labels separate from ECG labels.
capnoMat = [tempname '.mat'];
cleanupCapno = onCleanup(@() deleteIfPresent(capnoMat)); %#ok<NASGU>
signal = struct('pleth',struct('y',sin((1:1200)'/20)));
param = struct('samplingrate',struct('pleth',300));
labels = struct('pleth',struct( ...
    'peak',struct('x',[11;101;201]), ...
    'artif',struct('x',[0;50;400;500])));
save(capnoMat,'signal','param','labels');
capnoRecord = loadCapnoBaseRecord(capnoMat);
assert(capnoRecord.Fs == 300 && capnoRecord.sampleCount == 1200 && ...
    isequal(capnoRecord.ppgSystolicPeakIndices,[11;101;201]) && ...
    isequal(capnoRecord.ppgArtifactIntervals,[1 50;400 500]), ...
    'CapnoBase loader did not preserve PPG peak or artifact annotations.');
assert(capnoRecord.artifactAnnotationsAvailable && ...
    abs(capnoRecord.durationSec-1199/300) < 1e-12, ...
    'CapnoBase loader metadata or artifact availability is incorrect.');

labels.pleth.artif.x = {[0;20],[40;60]};
save(capnoMat,'signal','param','labels');
cellArtifactRecord = loadCapnoBaseRecord(capnoMat);
assert(isequal(cellArtifactRecord.ppgArtifactIntervals,[1 20;40 60]), ...
    'CapnoBase cell-array artifact intervals were not parsed correctly.');

labels.pleth.peak.x = [11;1201];
save(capnoMat,'signal','param','labels');
invalidCapnoLabelsRejected = false;
try
    loadCapnoBaseRecord(capnoMat);
catch
    invalidCapnoLabelsRejected = true;
end
assert(invalidCapnoLabelsRejected, ...
    'CapnoBase PPG peak indices outside the signal must be rejected.');

% Synthetic CapnoBase benchmark exercises fixed windows and artifact exclusion.
benchmarkDir = tempname;
benchmarkResultsDir = tempname;
mkdir(benchmarkDir);
mkdir(benchmarkResultsDir);
cleanupBenchmark = onCleanup(@() deleteDirsIfPresent( ...
    benchmarkDir,benchmarkResultsDir)); %#ok<NASGU>
benchmarkFs = 300;
benchmarkTime = (0:1/benchmarkFs:40-1/benchmarkFs)';
benchmarkPulseTimes = 0.5:1:39.5;
benchmarkPpg = zeros(size(benchmarkTime));
for k = 1:numel(benchmarkPulseTimes)
    benchmarkPpg = benchmarkPpg + exp(-0.5 * ...
        ((benchmarkTime-benchmarkPulseTimes(k))/0.06).^2);
end
signal = struct('pleth',struct('y',benchmarkPpg));
param = struct('samplingrate',struct('pleth',benchmarkFs));
labels = struct('pleth',struct( ...
    'peak',struct('x',round(benchmarkPulseTimes(:)*benchmarkFs)+1), ...
    'artif',struct('x',[3000;3100])));
meta = struct('subject',struct('age',30));
save(fullfile(benchmarkDir,'0001_8min.mat'), ...
    'signal','param','labels','meta');
benchmarkOptions = struct('expectedRecordCount',1);
benchmarkResult = runCapnoBaseBenchmark( ...
    benchmarkDir,benchmarkResultsDir,benchmarkOptions);
assert(height(benchmarkResult.perRecord) == 1 && ...
    height(benchmarkResult.cohortSummary) == 3, ...
    'CapnoBase benchmark did not produce per-record and cohort summaries.');
assert(benchmarkResult.perRecord.AgeYears(1) == 30 && ...
    benchmarkResult.perRecord.AllProcessedWindows(1) == 2 && ...
    benchmarkResult.perRecord.CleanProcessedWindows(1) == 1 && ...
    benchmarkResult.perRecord.CleanArtifactExcludedWindows(1) == 1, ...
    'CapnoBase benchmark did not apply age grouping or artifact-window exclusion.');
assert(isfile(fullfile(benchmarkResultsDir,'capnobase_per_record.csv')) && ...
    isfile(fullfile(benchmarkResultsDir,'capnobase_cohort_summary.csv')) && ...
    isfile(fullfile(benchmarkResultsDir,'capnobase_benchmark.mat')), ...
    'CapnoBase benchmark outputs were not written.');

% Synthetic train includes beats close to both alpha-segment boundaries.
t = (0:1/Fs:25-1/Fs)';
syntheticPpg = zeros(size(t));
pulseTimes = [2:8,8.33,9:16,16.67,17:23];
for k = 1:numel(pulseTimes)
    syntheticPpg = syntheticPpg + ...
        exp(-0.5 * ((t-pulseTimes(k))/0.06).^2);
end
params = struct('lowHz',0.5,'highHz',8,'filterOrder',2, ...
    'w1Sec',0.111,'w2Sec',0.667,'beta',0.02,'segmentSec',10);
[syntheticPeaks, diagnostics] = detectSystolicPeaks(syntheticPpg,Fs,params);
syntheticHR = estimateHeartRate(syntheticPeaks,Fs);
assert(diagnostics.realizedFilterOrder == 2, ...
    'The designed Butterworth bandpass must be second order.');
assert(diagnostics.window1Samples == 55 && diagnostics.window2Samples == 333, ...
    'Moving-average windows were not converted to the expected 500 Hz sizes.');
halfW2 = floor(diagnostics.window2Samples/2);
halfW1 = floor(diagnostics.window1Samples/2);
assert(all(isnan(diagnostics.maPeak(1:halfW1))) && ...
    all(isnan(diagnostics.maPeak(end-halfW1+1:end))), ...
    'Incomplete peak-window edges must be excluded.');
assert(all(isnan(diagnostics.maBeat(1:halfW2))) && ...
    all(isnan(diagnostics.maBeat(end-halfW2+1:end))), ...
    'Incomplete moving-average windows at record edges must be excluded.');
assert(~any(diagnostics.candidateMask(1:halfW2)) && ...
    ~any(diagnostics.candidateMask(end-halfW2+1:end)), ...
    'Incomplete edge windows must not generate candidate detections.');
assert(size(diagnostics.alphaBySegment,1) == 3, ...
    'A 25-second synthetic record should be balanced across three test segments.');
assert(max(diagnostics.alphaBySegment(:,2)-diagnostics.alphaBySegment(:,1)+1) - ...
    min(diagnostics.alphaBySegment(:,2)-diagnostics.alphaBySegment(:,1)+1) <= 1, ...
    'Segment lengths should be balanced to within one sample.');
assert(all(diff(syntheticPeaks) > 0), ...
    'Detected peak indices must be unique and strictly increasing.');
assert(numel(syntheticPeaks) == numel(pulseTimes), ...
    'Segment-boundary pulses were missed or duplicated.');
invalidSignalRejected = false;
badSignal = syntheticPpg;
badSignal(1) = NaN;
try
    detectSystolicPeaks(badSignal,Fs,params);
catch
    invalidSignalRejected = true;
end
assert(invalidSignalRejected, ...
    'Non-finite PPG samples must be rejected.');
expectedPeakIndices = round(pulseTimes(:)*Fs)+1;
assert(max(abs(syntheticPeaks-expectedPeakIndices)) <= round(0.05*Fs), ...
    'Synthetic systolic peak locations exceed the 50 ms tolerance.');
assert(abs(syntheticHR.medianBpm-60) < 3, ...
    'Synthetic pulse train should produce approximately 60 BPM.');

% Flat signals must not produce candidate systolic peaks.
flatPeaks = detectSystolicPeaks(zeros(size(t)),Fs,params);
assert(isempty(flatPeaks), 'A flat PPG signal must not produce detections.');

% Peak-level metrics use one-to-one matching within the configured tolerance.
peakEval = evaluatePeakDetection([101;206;401],[103;201;601],1000,0.01);
assert(peakEval.TP == 2 && peakEval.FP == 1 && peakEval.FN == 1, ...
    'One-to-one peak matching counts are incorrect.');
assert(abs(peakEval.sensitivity-2/3) < 1e-12 && ...
    abs(peakEval.positivePredictivity-2/3) < 1e-12, ...
    'Sensitivity or positive predictivity calculation failed.');
assert(abs(peakEval.paperScore-2/3) < 1e-12, ...
    'The paper score must be the mean of sensitivity and positive predictivity.');
assert(abs(peakEval.meanAbsTimingErrorMs-3.5) < 1e-9, ...
    'Mean absolute peak timing error is incorrect.');

boundaryEval = evaluatePeakDetection(151,101,1000,0.05);
assert(boundaryEval.TP == 1, ...
    'A peak exactly at the paper 50 ms tolerance must be accepted.');

duplicateEval = evaluatePeakDetection([101;104],[103],1000,0.005);
assert(duplicateEval.TP == 1 && duplicateEval.FP == 1 && duplicateEval.FN == 0, ...
    'A reference peak must not match multiple detections.');

invalidEstimateRejected = false;
try
    estimateHeartRate('',Fs);
catch
    invalidEstimateRejected = true;
end
assert(invalidEstimateRejected, ...
    'Non-numeric empty peak input must be rejected.');

invalidPeakOrderRejected = false;
try
    estimateHeartRate([1;1],Fs);
catch
    invalidPeakOrderRejected = true;
end
assert(invalidPeakOrderRejected, ...
    'Duplicate peak indices must be rejected.');

invalidEvaluatorRejected = false;
try
    evaluatePeakDetection('',[],Fs,0.05);
catch
    invalidEvaluatorRejected = true;
end
assert(invalidEvaluatorRejected, ...
    'Non-numeric empty evaluator input must be rejected.');

invalidReferenceOrderRejected = false;
try
    evaluatePeakDetection([101;201],[201;101],Fs,0.05);
catch
    invalidReferenceOrderRejected = true;
end
assert(invalidReferenceOrderRejected, ...
    'Unsorted reference annotations must be rejected.');

emptyEval = evaluatePeakDetection([],[],Fs,0.05);
assert(isnan(emptyEval.sensitivity) && isnan(emptyEval.positivePredictivity), ...
    'Empty peak sets should return undefined rates.');
noDetections = evaluatePeakDetection([],[101;201],Fs,0.05);
assert(noDetections.TP == 0 && noDetections.FP == 0 && ...
    noDetections.FN == 2 && noDetections.sensitivity == 0 && ...
    isnan(noDetections.positivePredictivity), ...
    'No detections must produce zero sensitivity and undefined positive predictivity.');
noReferences = evaluatePeakDetection([101;201],[],Fs,0.05);
assert(noReferences.TP == 0 && noReferences.FP == 2 && ...
    noReferences.FN == 0 && isnan(noReferences.sensitivity) && ...
    noReferences.positivePredictivity == 0, ...
    'No reference peaks must produce undefined sensitivity and zero positive predictivity.');

% Aligned HR comparison and empty-detection handling.
sameReference = compareHeartRate(knownHR, knownHR, 2, 10);
assert(sameReference.metrics.validWindowCount == 1, ...
    'Aligned HR comparison did not find the expected valid window.');
assert(abs(sameReference.metrics.maeBpm) < 1e-9, ...
    'Identical HR series should have zero MAE.');
assert(abs(sameReference.metrics.rmseBpm) < 1e-9, ...
    'Identical HR series should have zero RMSE.');

boundaryWindows = compareHeartRate(knownHR,knownHR,2,1);
assert(boundaryWindows.metrics.validWindowCount == 2 && ...
    all(boundaryWindows.windows.PPG_HR_BPM == 60), ...
    'HR intervals on exact window boundaries were assigned incorrectly.');
rowPpgHR = struct('intervalTimesSec',[0.5 1.5],'bpm',[60 60]);
columnEcgHR = struct('intervalTimesSec',[0.5;1.5],'bpm',[60;60]);
orientationComparison = compareHeartRate(rowPpgHR,columnEcgHR,2,1);
assert(orientationComparison.metrics.validWindowCount == 2 && ...
    orientationComparison.metrics.maeBpm == 0, ...
    'HR comparison must support row and column interval vectors.');

emptyHR = estimateHeartRate([], Fs);
assert(isnan(emptyHR.meanBpm) && isnan(emptyHR.medianBpm), ...
    'Empty peak input should return NaN summaries.');
emptyComparison = compareHeartRate(emptyHR, knownHR, 2, 10);
assert(emptyComparison.metrics.validWindowCount == 0 && ...
    isnan(emptyComparison.metrics.maeBpm), ...
    'Empty peak input should not produce fabricated comparison metrics.');

badHR = struct('intervalTimesSec',0,'bpm',[]);
invalidComparisonRejected = false;
try
    compareHeartRate(badHR,knownHR,2,10);
catch
    invalidComparisonRejected = true;
end
assert(invalidComparisonRejected, ...
    'Mismatched HR interval and BPM vectors must be rejected.');

outsideDurationRejected = false;
try
    compareHeartRate(knownHR,knownHR,1,1);
catch
    outsideDurationRejected = true;
end
assert(outsideDurationRejected, ...
    'HR intervals beyond the record duration must be rejected.');

fprintf('Core loader, detector, heart-rate, and peak-evaluation tests passed.\n');
end

function deleteIfPresent(filePath)
if isfile(filePath)
    delete(filePath);
end
end

function deleteDirsIfPresent(varargin)
for k = 1:nargin
    if isfolder(varargin{k})
        rmdir(varargin{k},'s');
    end
end
end
