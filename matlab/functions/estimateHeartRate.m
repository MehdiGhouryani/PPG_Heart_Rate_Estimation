function hr = estimateHeartRate(peakIndices, Fs)
%ESTIMATEHEARTRATE Convert peak sample indices to IBI and BPM.

if ~isnumeric(Fs) || ~isreal(Fs) || ~isscalar(Fs) || ~isfinite(Fs) || Fs <= 0
    error('Fs must be a positive finite scalar.');
end
if ~isempty(peakIndices) && (~isnumeric(peakIndices) || ...
        ~isreal(peakIndices) || ~isvector(peakIndices))
    error('Peak indices must be a real numeric vector.');
end

peakIndices = double(peakIndices(:));
if ~isreal(peakIndices) || any(~isfinite(peakIndices)) || any(peakIndices < 1) || ...
        any(peakIndices ~= round(peakIndices)) || any(diff(peakIndices) <= 0)
    error('Peak indices must be positive, integer, and strictly increasing.');
end

hr = struct();
hr.peakIndices = peakIndices;
hr.peakTimesSec = (peakIndices - 1) / Fs;
hr.ibiSec = diff(hr.peakTimesSec);
hr.intervalTimesSec = (hr.peakTimesSec(1:end-1) + hr.peakTimesSec(2:end)) / 2;
hr.bpm = 60 ./ hr.ibiSec;

if isempty(hr.ibiSec)
    hr.meanBpm = NaN;
    hr.medianBpm = NaN;
else
    hr.meanBpm = 60 / mean(hr.ibiSec);
    hr.medianBpm = median(hr.bpm);
end
end
