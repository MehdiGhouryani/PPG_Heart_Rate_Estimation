function [peakIndices, out] = detectSystolicPeaks(ppg, Fs, params)
%DETECTSYSTOLICPEAKS Elgendi event-related moving-average detector.
% Implements Method IV / Algorithm IV: bandpass, clip, square, two
% centered moving averages, dynamic threshold, block-width rejection.
%
% Peak locations follow the paper's final instruction: maximum absolute
% filtered-PPG amplitude within each accepted block.

required = {'lowHz','highHz','filterOrder','w1Sec','w2Sec','beta'};
for k = 1:numel(required)
    if ~isfield(params, required{k})
        error('Missing detector parameter: %s', required{k});
    end
end
if ~isvector(ppg) || isempty(ppg) || any(~isfinite(ppg(:)))
    error('PPG input must be a non-empty finite vector.');
end
parameterValues = [Fs params.lowHz params.highHz params.w1Sec params.w2Sec params.beta];
if any(~isfinite(parameterValues)) || ~isscalar(Fs) || Fs <= 0 || ...
        params.lowHz <= 0 || params.highHz >= Fs/2 || ...
        params.lowHz >= params.highHz || params.w1Sec <= 0 || ...
        params.w2Sec < params.w1Sec || params.beta < 0
    error('Invalid detector parameter values.');
end
if params.filterOrder ~= 2
    error('This implementation uses the paper second-order Butterworth design setting.');
end

ppg = double(ppg(:));
if numel(ppg) < 3 * Fs
    error('At least three seconds of PPG data are required for stable filtering.');
end

% Follow the paper's second-order Butterworth design setting.
% MATLAB's bandpass transformation yields a fourth-order transfer function
% from a second-order lowpass prototype; filtfilt makes it zero-phase.
[b, a] = butter(params.filterOrder, [params.lowHz params.highHz] / (Fs/2), 'bandpass');
filtered = filtfilt(b, a, ppg);

% Algorithm IV: clipping and squaring.
clipped = max(filtered, 0);
squared = clipped .^ 2;

% Convert the paper's durations to the nearest odd sample count.
W1 = nearestOddWindow(params.w1Sec * Fs);
W2 = nearestOddWindow(params.w2Sec * Fs);
if W1 < 1 || W2 < W1
    error('Invalid moving-average window lengths.');
end

halfW1 = floor(W1/2);
halfW2 = floor(W2/2);
maPeak = movmean(squared, [halfW1 halfW1], 'Endpoints', 'shrink');
maBeat = movmean(squared, [halfW2 halfW2], 'Endpoints', 'shrink');

zBar = mean(squared);
alpha = params.beta * zBar;
threshold1 = maBeat + alpha;
candidateMask = maPeak > threshold1;

% Convert the binary candidate mask into inclusive [start, end] blocks.
edges = diff([0; double(candidateMask); 0]);
blockStarts = find(edges == 1);
blockEnds = find(edges == -1) - 1;
blocks = [blockStarts blockEnds];

accepted = false(size(blockStarts));
peakIndices = zeros(0,1);
for k = 1:size(blocks,1)
    first = blocks(k,1);
    last = blocks(k,2);
    width = last - first + 1;

    if width >= W1
        accepted(k) = true;
        [~, localMax] = max(abs(filtered(first:last)));
        peakIndices(end+1,1) = first + localMax - 1; %#ok<AGROW>
    end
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
out.blocks = blocks;
out.acceptedBlocks = blocks(accepted,:);
out.peakIndices = peakIndices;
out.window1Samples = W1;
out.window2Samples = W2;
out.alpha = alpha;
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
