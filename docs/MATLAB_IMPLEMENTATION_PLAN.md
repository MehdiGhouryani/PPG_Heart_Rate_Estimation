# MATLAB Implementation Plan

## Objective

A compact MATLAB workflow that loads PPG/ECG data, visualizes the signals in seconds, detects PPG systolic peaks using Elgendi et al.'s Event-Related Moving Averages method, estimates BPM, and performs only defensible evaluation.

No GUI, machine learning, mobile app, or unrelated feature is in scope.

## Dataset facts

- Source: [PhysioNet Pulse Transit Time PPG Dataset v1.1.0](https://physionet.org/content/pulse-transit-time-ppg/1.1.0/)
- Starter record: data/raw/s1_sit.csv
- 254,026 samples; 20 original columns; 500 Hz; six PPG channels; ECG; ECG R-peak markers.
- The PhysioNet hardware overview mentions 1000 Hz for PPG multi-LED operation, but its CSV channel table and the `s1_sit` WFDB header report 500 Hz; this project uses 500 Hz for the CSV and records the discrepancy in data/README.md.
- The peaks column marks ECG R peaks, not PPG systolic peaks.
- The CSV time field is date-shifted and has a backward jump. Use t=(0:N-1)'/Fs.
- Retain neutral channel names (pleth_1–pleth_6): the PhysioNet v1.1.0 page conflicts internally on red/infrared channel assignments.
- Dataset citation and license are recorded in data/README.md.

## Verified detector

The reference method has been checked against Method IV and Table 2, Algorithm IV in Elgendi et al. (2013). Exact sequence and sample-rate conversion are recorded in ALGORITHM.md.

For the 500 Hz starter record: 0.5–8 Hz zero-phase Butterworth bandpass as a second-order bandpass design (`butter(1,...,'bandpass')`); 111 ms / 667 ms centered moving-average windows become 55 / 333 samples using nearest-odd rounding; offset coefficient 0.02; accept candidate blocks whose inclusive width is at least W1. The 508-second record is evenly partitioned into near-20-second core segments for local alpha estimation without leaving a short final segment. Centered moving averages and candidate blocks are computed across the full continuous record. Only complete moving-average windows are used; incomplete windows at the record edges are excluded, and segment boundaries do not create artificial moving-average edges or duplicate detections.

The code selects the maximum absolute filtered-PPG amplitude within each accepted block, following the paper's final peak-localization instruction. The clipped-squared signal is used to generate candidate blocks.

## Compact code structure

~~~text
tests/
└── run_tests.m

matlab/
├── main.m
└── functions/
    ├── checkProjectEnvironment.m
    ├── loadPPGRecord.m
    ├── detectSystolicPeaks.m
    ├── estimateHeartRate.m
    ├── compareHeartRate.m
    ├── evaluatePeakDetection.m
    └── plotProjectResults.m
~~~

- main.m: one configuration section, environment preflight, tests, and the complete workflow.
- checkProjectEnvironment.m: fail early when required MATLAB and Signal Processing Toolbox functions are unavailable.
- loadPPGRecord.m: validates and loads only six PPG channels, ECG, and ECG R-peak markers.
- detectSystolicPeaks.m: filter, clipping, squaring, moving averages, dynamic threshold, block filtering, peak selection.
- estimateHeartRate.m: peak times, IBI, BPM, mean and median summaries.
- evaluatePeakDetection.m: one-to-one peak matching and TP/FP/FN, Sensitivity, Positive Predictivity, and paper score when true PPG annotations are available.
- compareHeartRate.m: aligned time-window comparison of PPG-derived and ECG-derived HR.
- plotProjectResults.m: channel overview, detection diagnostics, and HR comparison figures.
- tests/run_tests.m: synthetic checks for detector boundaries, BPM arithmetic, HR comparison, one-to-one peak metrics, empty detections, and invalid input handling, incomplete moving-average edges, and HR intervals beyond the record duration.

## Outputs created by the completed run

A compact core test script runs automatically before analysis. It checks a synthetic PPG train with pulses near both alpha-segment boundaries, three balanced detector segments, 500 Hz window conversion, known BPM calculations, identical-reference HR comparison, flat-signal rejection, empty-detection handling, ±50 ms synthetic peak-location tolerance, exact HR-window boundaries, non-finite signals, and invalid/unsorted peak indices. The expanded suite passed in MATLAB R2021a CI. The script writes to results/:

- ppg_channel_overview.png
- ppg_detection_detail.png
- heart_rate_comparison.png
- summary.csv
- channel_comparison.csv (all six PPG channels; HR-level MAE/RMSE/bias diagnostic only)
- hr_comparison.csv (configured detailed channel)
- analysis_results.mat

The output directory is generated at runtime and is not committed.

## Evaluation rule

ECG R-R intervals are an indirect HR reference only. Comparing HR over aligned 10-second windows can produce MAE, RMSE, and bias, but this does not measure individual PPG peak-detection accuracy. Peak-level SE and +P require true PPG systolic-peak labels and one-to-one matching within the paper's ±50 ms tolerance.

A held-out peak-level evaluation dataset is still required for SE/+P. CapnoBase is the leading candidate: 42 eight-minute PPG recordings with expert pulse labels, and its description prohibits training/tuning on the benchmark. Rights are not specified in the NLM catalog; contact the repository owner before downloading or redistributing. Once authorized, inspect the actual file schema and PPG sampling rate before writing an importer. Freeze the paper parameters, evaluate the full set and the 13-adult subset separately, and process independent 20-second windows to match the paper's recording duration. This is external validation on a different clinical population, not an exact reproduction. Keep the current PhysioNet PTT record for multi-channel HR diagnostics, not peak-level ground truth.

## Current progress

- [x] Scope and starter dataset documented.
- [x] Reference Method IV / Algorithm IV verified against the article text and Table 2 pseudocode.
- [x] MATLAB data loader implemented.
- [x] Six-channel overview and selected-channel diagnostic plotting implemented.
- [x] Paper-based PPG systolic-peak detector implemented.
- [x] Generic one-to-one peak evaluation metrics implemented and covered by synthetic tests; not applied to ECG annotations.
- [x] PPG/ECG interval heart-rate estimation implemented.
- [x] HR-level window comparison implemented.
- [x] Integrated entry point runs the detector on all six PPG channels and exports HR-level channel diagnostics; detailed plots remain limited to the configured channel.
- [x] Integrated result export implemented.
- [x] Manual source review of function wiring, indexing, and empty-detection handling.
- [x] Add automatic core calculation checks to the main run.
- [x] Full six-channel workflow and core tests passed in MATLAB R2021a GitHub Actions.
- [x] Review CI figures and channel-level HR diagnostics; pleth_2 had the lowest HR MAE/RMSE on the starter record.
- [x] Strengthen synthetic tests with 50 ms peak-location, exact HR-window-boundary, invalid-signal, and invalid-index assertions.
- [x] Confirm expanded regression suite and full analysis pass in MATLAB R2021a CI.
- [ ] Confirm CapnoBase access/usage terms before any data retrieval.
- [ ] User performs the local MATLAB run after implementation is finalized.

## Execution

From the repository root:

~~~matlab
run('matlab/main.m')
~~~

MATLAB R2019b or newer is required for the import-options API; the startup preflight checks the release and required functions. MATLAB Signal Processing Toolbox is required for butter and filtfilt. The complete workflow has passed in MATLAB R2021a GitHub Actions. A local user run remains pending; the CI result artifact contains the generated figures and CSV/MAT outputs.
