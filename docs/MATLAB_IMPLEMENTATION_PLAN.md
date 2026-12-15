# MATLAB Implementation

## Scope

A compact script-based MATLAB pipeline; no GUI, app framework, machine learning, or unrelated features.

## Entry point

Run from the repository root:

```matlab
run('matlab/main.m')
```

The configuration section in `main.m` controls the input CSV, sampling frequency, illustrative PPG channel, plot interval, HR window, and detector parameters.

## Modules

| File | Responsibility |
|---|---|
| `main.m` | Configuration, startup tests, six-channel analysis, exports |
| `checkProjectEnvironment.m` | MATLAB release and toolbox preflight |
| `loadPPGRecord.m` | Validate and load PPG, ECG, and ECG R-peak markers |
| `detectSystolicPeaks.m` | Filtering, event-related moving averages, thresholding, peak selection |
| `estimateHeartRate.m` | Peak times, IBI, BPM |
| `compareHeartRate.m` | Time-window PPG/ECG HR comparison |
| `evaluatePeakDetection.m` | One-to-one PPG peak scoring when genuine labels exist |
| `inspectCapnoBaseFile.m` | Read-only MAT metadata and nested annotation-field inventory |
| `plotProjectResults.m` | Diagnostic plots |

## Validation

`tests/run_tests.m` checks CSV schema and ECG-label validation, MAT metadata/field inventory, sample-derived time, synthetic peak timing, segment boundaries, complete moving-average windows, BPM arithmetic, one-to-one peak matching, tolerance boundaries, empty sets, row/column HR vectors, invalid inputs, and HR-window limits.

The starter record contains ECG R-peak labels only. Its evaluation is restricted to HR-level comparison; peak-level scores are unavailable until a separately annotated PPG dataset is authorized and inspected.

## Outputs

The main script creates `results/` with:

- `ppg_channel_overview.png`
- `ppg_detection_detail.png`
- `heart_rate_comparison.png`
- `summary.csv`
- `channel_comparison.csv`
- `hr_comparison.csv`
- `analysis_results.mat`

Generated outputs are ignored by Git and uploaded by the CI workflow.
