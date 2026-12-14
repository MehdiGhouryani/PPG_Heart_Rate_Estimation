function run_tests()
%RUN_TESTS Small dependency-free checks for HR calculations and edge cases.

Fs = 500;
knownPeaks = [1; 501; 1001];
knownHR = estimateHeartRate(knownPeaks, Fs);

assert(abs(knownHR.meanBpm - 60) < 1e-9, ...
    'Mean heart-rate calculation failed.');
assert(abs(knownHR.medianBpm - 60) < 1e-9, ...
    'Median heart-rate calculation failed.');

sameReference = compareHeartRate(knownHR, knownHR, 2, 10);
assert(sameReference.metrics.validWindowCount == 1, ...
    'Aligned HR comparison did not find the expected valid window.');
assert(abs(sameReference.metrics.maeBpm) < 1e-9, ...
    'Identical HR series should have zero MAE.');
assert(abs(sameReference.metrics.rmseBpm) < 1e-9, ...
    'Identical HR series should have zero RMSE.');

emptyHR = estimateHeartRate([], Fs);
assert(isnan(emptyHR.meanBpm) && isnan(emptyHR.medianBpm), ...
    'Empty peak input should return NaN summaries.');
emptyComparison = compareHeartRate(emptyHR, knownHR, 2, 10);
assert(emptyComparison.metrics.validWindowCount == 0 && ...
    isnan(emptyComparison.metrics.maeBpm), ...
    'Empty peak input should not produce fabricated comparison metrics.');

fprintf('Core calculation tests passed.\n');
end
