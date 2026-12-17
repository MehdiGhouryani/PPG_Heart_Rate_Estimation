# Project Workflow and Architecture

## Objective

Implement Elgendi et al.'s event-related moving-average method for PPG systolic-peak detection, estimate heart rate from detected peaks, and evaluate results only against valid reference annotations.

This repository is a MATLAB research workflow, not a GUI or medical device.

## End-to-end workflow

1. **Dataset audit:** load the selected record, verify its sampling frequency, channels, duration, and annotation meaning.
2. **Signal visualization:** construct time as \(t=(0:N-1)/F_s\); plot the selected PPG channel and other channels against seconds.
3. **Preprocessing and detection:** apply the documented Elgendi method. See [ALGORITHM.md](ALGORITHM.md) for the complete sequence, parameters, and paper ambiguities.
4. **Heart-rate estimation:** convert detected peak indices to times, inter-beat intervals, and BPM.
5. **Evaluation gate:**
   - If verified PPG systolic-peak annotations exist, display them on the PPG trace and calculate one-to-one TP/FP/FN, Sensitivity, Positive Predictivity, timing error, and the paper score.
   - If only ECG R-peak annotations exist, keep them on the ECG trace and compare PPG-derived and ECG-derived heart rate only. Do not report PPG peak-detection metrics.
6. **Export:** save diagnostic figures, CSV summaries, and MATLAB results under results/.

## Dataset decision

See [DATASET_SELECTION.md](DATASET_SELECTION.md) for the distinction between exact reproduction on the original PPG-CBR cohort and external validation on CapnoBase. CapnoBase data must not be downloaded or redistributed until official access and usage terms are confirmed.

## Current dataset and limits

The committed starter record is data/raw/s1_sit.csv from the PhysioNet Pulse Transit Time PPG Dataset. It contains six PPG channels, ECG, and an annotation column named peaks.

The starter peaks column contains ECG R-peak markers. It is not PPG systolic-peak ground truth. The loader therefore exposes:
- record.ecgRPeakIndices for ECG annotations.
- record.ppgSystolicPeakIndices as an empty vector until a verified PPG reference is supplied.

The plotting and main workflow accept a separate PPG reference-index vector. It is intentionally not populated from the ECG peaks column. Peak-level evaluation remains unavailable for the starter record.

The current long-record alpha segmentation is a documented adaptation for the 508-second starter record. It is not identical to the paper's original 20-second recording protocol.

## Code map

| Path | Responsibility |
|---|---|
| matlab/main.m | Configuration, tests, six-channel analysis, evaluation gate, exports |
| matlab/functions/loadPPGRecord.m | CSV loading, schema checks, time axis, separate ECG/PPG annotation fields |
| matlab/functions/detectSystolicPeaks.m | Elgendi filtering, clipping, squaring, moving averages, threshold, block selection |
| matlab/functions/estimateHeartRate.m | Peak times, IBI, and BPM |
| matlab/functions/compareHeartRate.m | Window-aligned PPG/ECG heart-rate comparison |
| matlab/functions/evaluatePeakDetection.m | PPG peak-level scoring when true reference labels exist |
| matlab/functions/plotProjectResults.m | Time-based plots, detections, optional PPG reference markers, ECG annotations |
| matlab/functions/inspectCapnoBaseFile.m | Read-only MAT metadata and nested-field inventory |
| matlab/functions/loadCapnoBaseRecord.m | Strict PPG signal, sample-rate, peak-label, age, and artifact-interval loader |
| matlab/functions/runCapnoBaseBenchmark.m | Frozen 20-second CapnoBase evaluation, artifact-clean subset, and pooled/per-record exports |
| tests/run_tests.m | Synthetic regression and input-validation tests |
| .github/workflows/matlab-tests.yml | CI tests and full starter-record analysis |

## Validation levels

Keep these evidence levels separate in reports:

1. **Synthetic regression:** checks code behavior on generated signals; it does not establish real-world accuracy.
2. **Starter-record diagnostics:** verifies loading, plotting, detection execution, and indirect HR-level comparison; it is not independent PPG peak validation.
3. **External PPG peak validation:** requires authorized records with verified PPG systolic-peak annotations. Freeze parameters before testing and do not tune on the held-out benchmark.

CapnoBase is the preferred external benchmark candidate. The single-record MAT loader and fixed-window benchmark runner are implemented and covered by synthetic tests. Confirm official access and usage terms and inspect the actual MAT annotation fields before downloading, importing, or scoring real records.

## Report outline

1. Introduction and objective
2. PPG signal, dataset, sampling frequency, and annotations
3. Elgendi method and detailed flowchart
4. MATLAB implementation and signal plots
5. Evaluation criteria and results, with limitations
6. Conclusion and references

## Run

From the repository root in MATLAB R2019b or newer with Signal Processing Toolbox:

~~~matlab
run('matlab/main.m')
~~~

Edit the configuration block at the top of matlab/main.m to select the PPG channel, displayed time interval, and HR comparison window.
