# PPG-Based Heart Rate Estimation Using MATLAB

A compact MATLAB workflow for PPG systolic-peak detection and heart-rate estimation.

**Current progress and technical decisions:** see the single project tracker, [PROJECT_MASTER.md](PROJECT_MASTER.md).

## Objective

1. Load and inspect PPG channels; plot signals against time in seconds.
2. Implement the Event-Related Moving Averages with Dynamic Threshold method from Elgendi et al. (2013).
3. Detect PPG systolic peaks, calculate BPM, and compare PPG-derived HR with ECG-derived HR where appropriate.

## Dataset

The starter record is s1_sit.csv from the [PhysioNet Pulse Transit Time PPG Dataset](https://physionet.org/content/pulse-transit-time-ppg/1.1.0/). It contains six PPG channels and ECG at 500 Hz.

**Annotation limitation:** the CSV peaks column marks ECG R peaks, not PPG systolic peaks. It is suitable for an indirect heart-rate-level comparison, not for PPG peak-level TP/FP/FN, Sensitivity, or Positive Predictivity.

Dataset source, license, and details: [data/README.md](data/README.md).

Peak-level scoring is available through `evaluatePeakDetection.m` for datasets with true PPG systolic-peak annotations. The starter CSV has ECG R-peak labels only, so this scorer is tested synthetically but is not applied to the starter record.

## Run

From the repository root, in MATLAB:

~~~matlab
run('matlab/main.m')
~~~

The script configuration at the top of main.m controls the PPG channel, displayed time segment, and HR comparison window. A preflight check verifies the MATLAB release and required functions before tests start. MATLAB R2019b or newer and Signal Processing Toolbox are required.

The startup tests cover synthetic peak timing within ±50 ms, detector segment boundaries, full moving-average edge windows, BPM arithmetic, one-to-one peak scoring, exact HR-window boundaries, empty inputs, non-finite PPG, duplicate/unsorted indices, and malformed or out-of-duration HR series.

The complete workflow runs the same detector on all six PPG channels and saves a channel-level HR diagnostic table, selected-channel figures, CSV summaries, and a MAT results file in results/. The ECG comparison is HR-level only; it is not PPG peak-level ground truth. The six-channel HR comparison is exploratory; pleth_2 was selected after comparing against the same ECG reference, so its reported error is not an independent validation estimate.

## Repository structure

~~~text
PPG_Heart_Rate_Estimation/
├── .github/workflows/matlab-tests.yml
├── PROJECT_MASTER.md
├── README.md
├── data/
│   ├── README.md
│   └── raw/s1_sit.csv
├── docs/
│   ├── ALGORITHM.md
│   ├── MATLAB_IMPLEMENTATION_PLAN.md
│   ├── PAPER_REFERENCE_GUIDE.md
│   └── PROJECT_PLAN.md
├── tests/
│   └── run_tests.m
└── matlab/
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

## Current status

- [x] Starter dataset audit and project scope.
- [x] Reference Method IV / Algorithm IV checked against the article text and pseudocode.
- [x] Compact MATLAB pipeline implemented.
- [x] Channel overview, detection diagnostics, HR comparison, peak-evaluation helper, and result export implemented.
- [x] Manual source review of indexing, empty detections, and main workflow.
- [x] MATLAB GitHub Actions workflow configured for full six-channel analysis and result artifacts.
- [x] Core tests and full six-channel MATLAB analysis passed in GitHub Actions.
- [x] Analysis outputs and diagnostic plots uploaded as a workflow artifact.

**Latest MATLAB R2021a CI run passed**, including the expanded regression suite and full six-channel workflow ([run 49429519147](https://github.com/MehdiGhouryani/PPG_Heart_Rate_Estimation/actions/runs/49429519147)). The `ppg-analysis-results` artifact contains the generated plots, CSV summaries, and MAT results. PPG peak-level accuracy is still unmeasured because the starter dataset contains ECG, not PPG, peak annotations.

## References

1. Mehrgardt, P., Khushi, M., Poon, S., & Withana, A. (2022). *Pulse Transit Time PPG Dataset* (version 1.1.0). PhysioNet. https://doi.org/10.13026/jpan-6n92
2. Elgendi, M., Norton, I., Brearley, M., Abbott, D., & Schuurmans, D. (2013). *Systolic Peak Detection in Acceleration Photoplethysmograms Measured from Emergency Responders in Tropical Conditions*. PLOS ONE, 8(10), e76585. https://doi.org/10.1371/journal.pone.0076585
