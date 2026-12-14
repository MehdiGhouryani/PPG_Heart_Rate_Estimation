function [peakIndices, out] = detectSystolicPeaks(ppg, Fs, params)
%DETECTSYSTOLICPEAKS Elgendi event-related moving-average detector.
% Moving averages and candidate blocks are computed across the full record.
% The offset alpha is estimated independently in near-equal core segments.

if ~isstruct(params) || ~isscalar(params)
    error('params must be a scalar struct.');
end
required = {'lowHz','highHz','filterOrder','w1Sec','w2Sec','beta','segmentSec'};
for k = 1:numel(required)
    if ~isfield(params, required{k})
        error('Missing detector parameter: %s', required{k});
    end
    value = params.(required{k});
    if ~isnumeric(value) || ~isreal(value) || ~isscalar(value) || ~isfinite(value)
        error('Detector parameter %s must be a finite numeric scalar.', required{k});
    end
end
if ~isnumeric(Fs) || ~isreal(Fs) || ~isscalar(Fs) || ~isfinite(Fs) || Fs <= 0
    error('Fs must be a positive finite scalar.');
end
if ~isvector(ppg) || isempty(ppg) || ~isnumeric(ppg) || ...
        ~isreal(ppg) || any(~isfinite(ppg(:)))
    error('PPG input must be a non-empty finite real numeric vector.');
end
if params.lowHz <= 0 || params.highHz >= Fs/2 || ...
        params.lowHz >= params.highHz || params.w1Sec <= 0 || ...
        params.w2Sec < params.w1Sec || params.beta < 0 || ...
        params.segmentSec <= 0
    error('Invalid detector parameter values.');
end
if params.filterOrder ~= 2
    error('This implementation uses the paper second-order Butterworth design setting.');
end

ppg = double(ppg(:));
N = numel(ppg);
if N < 3 * Fs
    error('At least three seconds of PPG data are required for stable filtering.');
end

% The paper specifies a zero-phase second-order Butterworth bandpass.
% MATLAB's bandpass transformation makes butter(2) fourth order overall.
[b, a] = butter(params.filterOrder, [params.lowHz params.highHz] / (Fs/2), 'bandpass');
filtered = filtfilt(b, a, ppg);
if any(~isfinite(filtered))
    error('Bandpass filtering produced non-finite values; check the signal scale.');
end

% Clipping and squaring construct the candidate-block signal.
clipped = max(filtered, 0);
squared = clipped .^ 2;
if any(~isfinite(squared))
    error('Squaring the filtered PPG produced non-finite values; check the signal scale.');
end

% Convert the paper's moving-average durations to odd sample counts.
W1 = nearestOddWindow(params.w1Sec * Fs);
W2 = nearestOddWindow(params.w2Sec * Fs);
if W1 < 1 || W2 < W1
    error('Invalid moving-average window lengths.');
end
halfW1 = floor(W1/2);
halfW2 = floor(W2/2);

% Compute centered moving averages once over the continuous record.
maPeak = movmean(squared, [halfW1 halfW1], 'Endpoints', 'shrink');
maBeat = movmean(squared, [halfW2 halfW2], 'Endpoints', 'shrink');

% The source study used 20-second records. Estimate alpha locally for the
% longer starter record, but keep moving averages and blocks continuous.
segmentSamples = max(1, round(params.segmentSec * Fs));
nSegments = ceil(N / segmentSamples);
segmentEdges = round(linspace(1,N+1,nSegments+1));
threshold1 = zeros(N,1);
segmentAlpha = zeros(nSegments,3);

for segmentIndex = 1:nSegments
    coreStart = segmentEdges(segmentIndex);
    coreEnd = segmentEdges(segmentIndex+1)-1;
    alpha = params.beta * mean(squared(coreStart:coreEnd));
    threshold1(coreStart:coreEnd) = maBeat(coreStart:coreEnd) + alpha;
    segmentAlpha(segmentIndex,:) = [coreStart coreEnd alpha];
end

% Build candidate blocks globally so no pulse is split or duplicated at
% alpha-segment boundaries.
candidateMask = maPeak > threshold1;
edges = diff([0; double(candidateMask); 0]);
blockStarts = find(edges == 1);
blockEnds = find(edges == -1) - 1;

peakIndices = zeros(0,1);
acceptedBlocks = zeros(0,2);
for blockIndex = 1:numel(blockStarts)
    first = blockStarts(blockIndex);
    last = blockEnds(blockIndex);
    if last-first+1 < W1
        continue;
    end

    [~, localMax] = max(abs(filtered(first:last)));
    peakIndices(end+1,1) = first + localMax - 1; %#ok<AGROW>
    acceptedBlocks(end+1,:) = [first last]; %#ok<AGROW>
end

out = struct();
out.filteredSignal = filtered;
out.clippedSignal = clipped;
out.squaredSignal = squared;
out.peakLocalizationSignal = filtered;
out.maPeak = maPeak;
out.maBeat = maBeat;
out.threshold1 = threshold1;
out.candidateMask = candidateMask;
out.blocks = acceptedBlocks;
out.acceptedBlocks = acceptedBlocks;
out.peakIndices = peakIndices;
out.window1Samples = W1;
out.window2Samples = W2;
out.alphaBySegment = segmentAlpha;
out.segmentDurationSec = params.segmentSec;
out.filterOrder = params.filterOrder;
out.bandpassHz = [params.lowHz params.highHz];
end

function W = nearestOddWindow(sampleCount)
% Resolve exact half-sample ties toward the lower odd integer.
W = max(1, round(sampleCount));
if mod(W,2) == 0
    lowerOdd = W - 1;
    upperOdd = W + 1;
    if abs(sampleCount - lowerOdd) <= abs(upperOdd - sampleCount)
        W = lowerOdd;
    else
        W = upperOdd;
    end
end
end
