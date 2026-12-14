# Project Master — PPG Heart Rate Estimation

> Single source of truth for scope, research decisions, implementation status, blockers, and next actions. Keep this file concise and update it after every meaningful change.

## Objective

Create a compact MATLAB workflow to load PPG data, visualize signals in seconds, detect systolic peaks using the selected paper method, estimate BPM, and evaluate results only against valid reference information.

## Current status

**In implementation — runtime not yet validated**

| Area | Status |
|---|---|
| Scope and dataset audit | Complete |
| Paper Method IV / Algorithm IV review | Verified against article text and Table 2 |
| MATLAB loader and six-channel overview | Implemented |
| PPG detector | Implemented; manually reviewed |
| Generic PPG peak evaluation metrics | Implemented; synthetic tests added |
| BPM estimation and HR-level comparison | Implemented; manually reviewed |
| Figures and result export | Implemented; manually reviewed |
| Core detector/HR tests | Added; awaiting MATLAB execution |
| Full MATLAB execution | Not yet performed |
| Review of real outputs and channel choice | Pending first full run |

**Important:** code has been committed, but MATLAB has not been run. No runtime success, measured BPM result, or PPG peak-detection performance is claimed.

## Dataset facts and constraints

- Source: [PhysioNet Pulse Transit Time PPG Dataset v1.1.0](https://physionet.org/content/pulse-transit-time-ppg/1.1.0/).
- Record: data/raw/s1_sit.csv; 254,026 samples; 500 Hz; six PPG channels; ECG; 613 ECG R-peak markers.
- PhysioNet's hardware overview says 1000 Hz for PPG multi-LED operation, but the CSV channel table and `s1_sit` WFDB header report 500 Hz; use 500 Hz for this CSV and preserve the discrepancy in the report.
- The peaks column marks **ECG R peaks**, not PPG systolic peaks.
- ECG R-R intervals may be compared with PPG P-P intervals at the heart-rate/window level only. They are not PPG peak labels.
- Do not report PPG peak-level TP/FP/FN, Sensitivity, or Positive Predictivity without PPG systolic-peak annotations.
- Build time from sample index: t=(0:N-1)'/Fs. The CSV datetime field is unsuitable due to its date shift and backward jump.
- Retain neutral channel labels pleth_1–pleth_6; the PhysioNet v1.1.0 page conflicts internally on red/infrared channel assignments, so wavelength labels are not inferred.
- Dataset citation: Mehrgardt et al. (2022), DOI 10.13026/jpan-6n92. License: ODbL v1.0.

## Verified reference method

Elgendi et al. (2013), Method IV / Algorithm IV: [PLOS ONE article](https://doi.org/10.1371/journal.pone.0076585).

Verified sequence: zero-phase 0.5–8 Hz Butterworth bandpass (MATLAB butter(2) design setting) → clip at zero → square → centered moving averages → dynamic threshold → contiguous candidate blocks → reject blocks narrower than W1 → select the maximum absolute filtered-PPG amplitude in each accepted block.

Paper settings: W1=111 ms, W2=667 ms, beta=0.02. At 500 Hz, nearest-odd window sizes are 55 and 333 samples. The original study used 20-second PPG recordings; the 508-second starter record therefore uses evenly partitioned near-20-second core segments for local alpha, while moving averages and candidate blocks remain continuous across the record. The paper's PPG annotation matching tolerance is ±50 ms; it cannot be applied to the ECG R peaks in our starter record.

Detailed mapping and filter-order interpretation: [docs/ALGORITHM.md](docs/ALGORITHM.md). The paper's “second-order” wording is not coefficient-level specific; the MATLAB implementation uses butter(2), whose realized bandpass transfer function is fourth order. Confirm the intended interpretation if the supervisor requires strict total order two.

## Compact code structure

~~~text
tests/
└── run_tests.m

matlab/
├── main.m
└── functions/
    ├── loadPPGRecord.m
    ├── detectSystolicPeaks.m
    ├── estimateHeartRate.m
    ├── compareHeartRate.m
    ├── evaluatePeakDetection.m
    ├── compareHeartRate.m
    └── plotProjectResults.m
~~~

## Evaluation data strategy

- Current PTT record: suitable for six-channel signal inspection and ECG-vs-PPG HR-level comparison only; its `peaks` column labels ECG R peaks.
- Peak-level evaluation: CapnoBase IEEE TBME RR Benchmark is the leading candidate (42 eight-minute records with expert-labelled PPG pulse peaks). It is held out for evaluation only; its description says not to use it for training or tuning.
- Confirm CapnoBase access and usage terms before downloading. If approved, use the fixed paper parameters and evaluate one-to-one peak matches within ±50 ms; report SE, +P, and the paper's combined score.

## Progress and next actions

- [x] Audit starter CSV, sampling frequency, channels, annotation semantics, and time axis.
- [x] Verify paper's Method IV text and Table 2 pseudocode.
- [x] Implement validated loader for six PPG channels and ECG.
- [x] Implement paper-based detector and retain intermediate signals for diagnostics.
- [x] Implement generic one-to-one PPG peak evaluation (TP/FP/FN, SE, +P, paper score); synthetic tests only until genuine PPG labels are available.
- [x] Implement peak-to-BPM calculation and ECG/PPG HR comparison over aligned 10-second windows.
- [x] Run the detector on all six PPG channels and export channel-level HR diagnostics without auto-selecting a channel.
- [x] Implement compact plots and CSV/MAT result export.
- [x] Add core calculation checks and run them at startup.
- [x] Manually review MATLAB source, indexing, empty-detection behavior, and pipeline wiring.
- [x] Reconcile documentation, file structure, and run instructions.
- [x] Identify CapnoBase as a candidate held-out PPG peak-label benchmark; do not use it for parameter tuning.
- [ ] Confirm CapnoBase access/usage terms and add an evaluation adapter only after approval.
- [ ] Execute the integrated workflow and automatic core tests in MATLAB.
- [ ] User performs the first full MATLAB run after implementation is ready.
- [ ] Review real plots/results, select the most suitable PPG channel, and correct any runtime issues.

## Execution policy

- Work directly on main.
- Keep the architecture small; do not add files or abstractions without a clear need.
- Do not ask the user to run intermediate versions.
- Clearly separate implementation from runtime verification.
- Update this file after meaningful changes.

## Supporting notes

- [docs/ALGORITHM.md](docs/ALGORITHM.md) — verified algorithm and parameters.
- [docs/MATLAB_IMPLEMENTATION_PLAN.md](docs/MATLAB_IMPLEMENTATION_PLAN.md) — compact architecture and workflow.
- [docs/PROJECT_PLAN.md](docs/PROJECT_PLAN.md) — scope and evaluation rules.
- [docs/PAPER_REFERENCE_GUIDE.md](docs/PAPER_REFERENCE_GUIDE.md) — article review guide.
- [data/README.md](data/README.md) — dataset source, license, and caveats.

## Latest log — 2026-12-15

- Added five focused MATLAB functions and integrated them through main.m.
- Replaced the one-channel inspection-only script with a full workflow: six-channel overview, selected-channel detection, BPM estimation, HR-level comparison, plots, and result exports.
- Verified the detector sequence against the original paper's Method IV text and Table 2 pseudocode.
- Corrected peak localization to the maximum absolute filtered-PPG amplitude inside accepted blocks, matching the paper's final description.
- Reconciled the 500 Hz moving-average windows as 55 and 333 samples using nearest-odd rounding.
- Adapted long-record thresholding to evenly partitioned near-20-second core segments; moving averages and candidate blocks remain continuous across the full record to avoid boundary artifacts and duplicate detections.
- Added a compact test runner for a synthetic PPG train with pulses near both segment boundaries, 500 Hz window conversion, flat-signal rejection, HR arithmetic, aligned comparison, and empty detections; main.m runs it before analysis.
- Updated the channel overview to show all six PPG channels over the configured time segment, making visual channel comparison clearer.
- Added per-channel detector runs and a compact channel_comparison.csv with peak count, median HR, valid comparison windows, HR MAE/RMSE/bias, and positive-energy fraction. This supports channel inspection but does not establish peak-level accuracy.
- Manually reviewed MATLAB source, indexing, empty-detection handling, and pipeline wiring.
- Reworked long-record detection so moving averages and candidate blocks remain continuous across the full record while alpha is local to near-20-second segments; added tests for pulses near segment boundaries and flat-signal rejection.
- Split raw and filtered PPG into separate diagnostic axes and added a generic one-to-one peak evaluator with synthetic metric tests; the ECG annotation column is not used as PPG ground truth.
- Reworked long-record detection so moving averages and candidate blocks remain continuous across the full record while alpha is local to near-20-second segments; added tests for pulses near segment boundaries and flat-signal rejection.
- Added HR bias to the per-channel and selected-channel exports.
- Independently sanity-checked the continuous-block detector logic with a synthetic pulse train in Python (24 expected detections and 60 BPM median, including boundary-adjacent pulses); this is not MATLAB runtime validation.
- Identified CapnoBase as a candidate held-out dataset with expert PPG pulse labels; access terms remain to be confirmed and it must not be used for tuning.
- Updated the algorithm, implementation, project-scope, and MATLAB run documentation.
- Added evaluatePeakDetection.m for one-to-one peak matching, TP/FP/FN, sensitivity, positive predictivity, paper score, and timing error; tests use synthetic labels only.
- Reworked detection diagnostics to show raw PPG, filtered PPG, threshold, and ECG in separate axes.
- Documented the PhysioNet PPG hardware-rate versus CSV/WFDB-rate discrepancy; the CSV workflow uses 500 Hz.
- Updated the algorithm, implementation, project-scope, and MATLAB run documentation.
- Rechecked PhysioNet v1.1.0 metadata: its hardware and channel descriptions conflict on red/infrared assignments. Kept channel IDs neutral and removed unverified wavelength labels from the code.
- MATLAB execution has deliberately not been performed; runtime validation remains pending.
