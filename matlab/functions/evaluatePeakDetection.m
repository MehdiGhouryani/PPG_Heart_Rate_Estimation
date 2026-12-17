function evaluation = evaluatePeakDetection(detectedIndices, referenceIndices, Fs, toleranceSec)
%EVALUATEPEAKDETECTION Score one-to-one PPG peak matches within a time tolerance.

if ~isnumeric(Fs) || ~isreal(Fs) || ~isscalar(Fs) || ~isfinite(Fs) || Fs <= 0
    error('Fs must be a positive finite scalar.');
end
if ~isnumeric(toleranceSec) || ~isreal(toleranceSec) || ...
        ~isscalar(toleranceSec) || ~isfinite(toleranceSec) || toleranceSec < 0
    error('toleranceSec must be a non-negative finite scalar.');
end

detectedIndices = validateIndices(detectedIndices,'detectedIndices');
referenceIndices = validateIndices(referenceIndices,'referenceIndices');
toleranceSamples = toleranceSec*Fs;
margin = 4*eps(max(1,toleranceSamples));

i = 1;
j = 1;
matchedDetected = zeros(0,1);
matchedReference = zeros(0,1);
timingErrorSec = zeros(0,1);

% Sorted two-pointer matching guarantees that each peak is used at most once.
while i <= numel(detectedIndices) && j <= numel(referenceIndices)
    delta = detectedIndices(i)-referenceIndices(j);
    if delta < -toleranceSamples-margin
        i = i+1;
    elseif delta > toleranceSamples+margin
        j = j+1;
    else
        matchedDetected(end+1,1) = detectedIndices(i); %#ok<AGROW>
        matchedReference(end+1,1) = referenceIndices(j); %#ok<AGROW>
        timingErrorSec(end+1,1) = delta/Fs; %#ok<AGROW>
        i = i+1;
        j = j+1;
    end
end

TP = numel(matchedDetected);
FP = numel(detectedIndices)-TP;
FN = numel(referenceIndices)-TP;
if TP+FN > 0
    sensitivity = TP/(TP+FN);
else
    sensitivity = NaN;
end
if TP+FP > 0
    positivePredictivity = TP/(TP+FP);
else
    positivePredictivity = NaN;
end
if isfinite(sensitivity) && isfinite(positivePredictivity)
    paperScore = (sensitivity+positivePredictivity)/2;
else
    paperScore = NaN;
end
if TP > 0
    meanAbsTimingErrorMs = 1000*mean(abs(timingErrorSec));
else
    meanAbsTimingErrorMs = NaN;
end

evaluation = struct();
evaluation.TP = TP;
evaluation.FP = FP;
evaluation.FN = FN;
evaluation.sensitivity = sensitivity;
evaluation.positivePredictivity = positivePredictivity;
evaluation.paperScore = paperScore;
evaluation.meanAbsTimingErrorMs = meanAbsTimingErrorMs;
evaluation.toleranceSec = toleranceSec;
evaluation.matchedDetectedIndices = matchedDetected;
evaluation.matchedReferenceIndices = matchedReference;
evaluation.timingErrorSec = timingErrorSec;
end

function indices = validateIndices(indices,name)
if ~isnumeric(indices) || ~isreal(indices) || ...
        (~isempty(indices) && ~isvector(indices))
    error('%s must be a real numeric vector.',name);
end
indices = double(indices(:));
if ~isreal(indices) || any(~isfinite(indices)) || any(indices < 1) || ...
        any(indices ~= round(indices)) || any(diff(indices) <= 0)
    error('%s must contain positive, strictly increasing integer sample indices.',name);
end
end
