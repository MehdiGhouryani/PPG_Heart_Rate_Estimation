# PPG-Based Heart Rate Estimation

MATLAB implementation of Elgendi et al.'s event-related moving-average method for PPG systolic-peak detection and heart-rate estimation.

## Current status

- Six-channel starter-record workflow: implemented.
- Time axis and signal plots: use seconds derived from the sampling frequency.
- Elgendi detector, BPM calculation, CSV/MAT exports, and synthetic regression tests: implemented.
- PPG peak-level validation: pending a dataset with verified PPG systolic-peak annotations and confirmed usage terms.

**Important:** the committed starter record's peaks column marks ECG R peaks, not PPG systolic peaks. It supports an HR-level comparison only. It must not be used to calculate PPG peak-detection TP/FP/FN, Sensitivity, or Positive Predictivity.

## Run

Requirements: MATLAB R2019b+ and Signal Processing Toolbox.

From the repository root:

~~~matlab
run('matlab/main.m')
~~~

Edit the configuration block at the top of matlab/main.m to change the input path, sampling frequency, PPG channel, diagnostic time window, HR comparison window, and detector parameters.

## Outputs

The script writes to the ignored results/ directory:

- ppg_channel_overview.png
- ppg_detection_detail.png
- heart_rate_comparison.png
- summary.csv
- channel_comparison.csv
- hr_comparison.csv
- analysis_results.mat

When verified PPG systolic-peak annotations are supplied, the detailed PPG plot displays reference markers and the script also writes ppg_peak_evaluation.csv.

## Repository map

- PROJECT_MASTER.md — current status, decisions, blockers, and next actions.
- docs/PROJECT_WORKFLOW.md — project sequence, architecture, validation levels, and report outline.
- docs/DATASET_SELECTION.md — exact-reproduction versus external-validation dataset decision and access gate.
- docs/ALGORITHM.md — detailed algorithm steps, parameters, and source-text ambiguities.
- docs/PAPER_REFERENCE_GUIDE.md — exact paper sections and figures to highlight for supervisor review.
- data/README.md — dataset provenance, structure, and annotation limitations.
- matlab/ — executable MATLAB pipeline and functions, including the CapnoBase MAT loader.
- tests/ — synthetic regression tests.

## Validation integrity

Do not describe synthetic tests or ECG-based HR agreement as PPG systolic-peak detection accuracy. Direct peak-level evaluation requires verified PPG annotations. See [Project Workflow](docs/PROJECT_WORKFLOW.md) and [Algorithm](docs/ALGORITHM.md).

## CI

GitHub Actions runs the synthetic test suite and the full six-channel starter-record analysis on MATLAB. See [workflow runs](https://github.com/MehdiGhouryani/PPG_Heart_Rate_Estimation/actions).
