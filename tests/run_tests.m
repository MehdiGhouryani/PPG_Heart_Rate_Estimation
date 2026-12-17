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
writetable(table([0;600],[0.1;0.2], ...
    'VariableNames',{'peakx','peaky'}),fullfile(husmTestDir,'beats.csv'));
rejected = false;
try
    loadHUSMRecord(husmTestDir);
catch
    rejected = true;
end
assert(rejected,'Out-of-range HUSM labels must be rejected.');
writetable(table([0;0],[0.1;0.2], ...
    'VariableNames',{'peakx','peaky'}),fullfile(husmTestDir,'beats.csv'));
duplicateRejected = false;
try
    loadHUSMRecord(husmTestDir);
catch
    duplicateRejected = true;
end
assert(duplicateRejected,'Duplicate HUSM labels must be rejected.');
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

% Synthetic pulses at known times.
t = (0:1/Fs:25-1/Fs)';
syntheticPpg = zeros(size(t));
pulseTimes = [2:8,8.33,9:16,16.67,17:23];
for k = 1:numel(pulseTimes)
    syntheticPpg = syntheticPpg + ...
        exp(-0.5 * ((t-pulseTimes(k))/0.06).^2);
end
params = struct('lowHz',0.5,'highHz',8,'filterOrder',2, ...
    'w1Sec',0.111,'w2Sec',0.667,'beta',0.02);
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
assert(abs(diagnostics.alpha-params.beta*mean(diagnostics.squaredSignal)) < 1e-12, ...
    'Offset must use the whole record mean.');
assert(all(diff(syntheticPeaks) > 0), ...
    'Detected peak indices must be unique and strictly increasing.');
assert(numel(syntheticPeaks) == numel(pulseTimes), ...
    'Synthetic pulses were missed or duplicated.');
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

emptyHR = estimateHeartRate([],Fs);
assert(isnan(emptyHR.meanBpm) && isnan(emptyHR.medianBpm), ...
    'Empty peak input must return undefined BPM.');

% Actual HUSM sampling rate and nearest odd windows.
[~,d200] = detectSystolicPeaks(zeros(600,1),200,params);
assert(d200.window1Samples == 23 && d200.window2Samples == 133, ...
    'Incorrect HUSM moving-average sample counts.');
tieParams = params;
tieParams.w1Sec = 0.1125; % 22.5 samples at 200 Hz.
[~,tieDiagnostics] = detectSystolicPeaks(zeros(600,1),200,tieParams);
assert(tieDiagnostics.window1Samples == 21, ...
    'Exact odd-window ties must resolve to the lower odd integer.');

fprintf('Core loader, detector, heart-rate, and peak-evaluation tests passed.\n');
end

function deleteDirsIfPresent(varargin)
for k = 1:nargin
    if isfolder(varargin{k})
        rmdir(varargin{k},'s');
    end
end
end
