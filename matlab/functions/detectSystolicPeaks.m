function [peakIndices, out] = detectSystolicPeaks(ppg, Fs, params)
%DETECTSYSTOLICPEAKS Elgendi event-related moving-average detector.
% The input is zero-phase bandpass filtered, clipped, and squared for
% candidate-block generation. Accepted blocks are localized on the
% maximum absolute filtered-PPG amplitude.
%
% Long records are split into near-equal segments around a target duration.
% The local alpha is calculated per core segment; moving averages use contextual samples
% on both sides to avoid artificial segment-edge effects.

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
    error('PPG input must be a non-empty finite numeric vector.');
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
% MATLAB's butter(2,...,'bandpass') uses a second-order prototype; the
% realized bandpass transfer function is fourth order.
[b, a] = butter(params.filterOrder, [params.lowHz params.highHz] / (Fs/2), 'bandpass');
filtered = filtfilt(b, a, ppg);

% Clipping and squaring are used to construct candidate systolic blocks.
clipped = max(filtered, 0);
squared = clipped .^ 2;

% The paper rounds both moving-average durations to the nearest odd sample.
W1 = nearestOddWindow(params.w1Sec * Fs);
W2 = nearestOddWindow(params.w2Sec * Fs);
if W1 < 1 || W2 < W1
    error('Invalid moving-average window lengths.');
end

halfW1 = floor(W1/2);
halfW2 = floor(W2/2);
segmentSamples = max(1, round(params.segmentSec * Fs));
contextSamples = max(W1, W2);

maPeak = zeros(N,1);
maBeat = zeros(N,1);
threshold1 = zeros(N,1);
candidateMask = false(N,1);
peakIndices = zeros(0,1);
acceptedBlocks = zeros(0,2);
segmentAlpha = zeros(0,3);

% Balance segment lengths so the final segment is not an unusually short tail.
nSegments = ceil(N / segmentSamples);
segmentEdges = round(linspace(1,N+1,nSegments+1));
for segmentIndex = 1:nSegments
    coreStart = segmentEdges(segmentIndex);
    coreEnd = segmentEdges(segmentIndex+1)-1;

    % Add context so centered moving averages near core boundaries are
    % computed from real neighbouring samples, not truncated segment data.
    localStart = max(1, coreStart-contextSamples);
    localEnd = min(N, coreEnd+contextSamples);
    localSquared = squared(localStart:localEnd);

    localMAPeak = movmean(localSquared, [halfW1 halfW1], 'Endpoints', 'shrink');
    localMABeat = movmean(localSquared, [halfW2 halfW2], 'Endpoints', 'shrink');

    % The reference study used 20-second recordings. For longer records,
    % calculate alpha independently over each core segment.
    alpha = params.beta * mean(squared(coreStart:coreEnd));
    localThreshold = localMABeat + alpha;
    localCandidates = localMAPeak > localThreshold;

    % Copy only this segment's core into full-record diagnostic arrays.
    localCoreStart = coreStart-localStart+1;
    localCoreEnd = coreEnd-localStart+1;
    maPeak(coreStart:coreEnd) = localMAPeak(localCoreStart:localCoreEnd);
    maBeat(coreStart:coreEnd) = localMABeat(localCoreStart:localCoreEnd);
    threshold1(coreStart:coreEnd) = localThreshold(localCoreStart:localCoreEnd);
    candidateMask(coreStart:coreEnd) = localCandidates(localCoreStart:localCoreEnd);
    segmentAlpha(end+1,:) = [coreStart coreEnd alpha]; %#ok<AGROW>

    % Convert candidate samples into inclusive [start, end] blocks.
    edges = diff([0; double(localCandidates); 0]);
    blockStarts = find(edges == 1);
    blockEnds = find(edges == -1) - 1;

    for blockIndex = 1:numel(blockStarts)
        first = localStart + blockStarts(blockIndex) - 1;
        last = localStart + blockEnds(blockIndex) - 1;
        width = last-first+1;

        if width < W1
            continue;
        end

        [~, localMax] = max(abs(filtered(first:last)));
        globalPeak = first + localMax - 1;

        % Every detected peak is assigned to exactly one non-overlapping
        % core segment, even though candidate detection uses overlap context.
        if globalPeak >= coreStart && globalPeak <= coreEnd
            peakIndices(end+1,1) = globalPeak; %#ok<AGROW>
            acceptedBlocks(end+1,:) = [first last]; %#ok<AGROW>
        end
    end
end

peakIndices = sort(peakIndices);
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
out.contextSamples = contextSamples;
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
