# Project Master — PPG Heart Rate Estimation

> Single source of truth for scope, research decisions, implementation status, blockers, and next actions. Keep this file concise and update it after every meaningful change.

## Objective

Create a compact MATLAB workflow to load PPG data, visualize signals in seconds, detect systolic peaks using the selected paper method, estimate BPM, and evaluate results only against valid reference information.

## Current status

**Core MATLAB workflow and regression suite pass in CI; external PPG peak-level validation pending**

| Area | Status |
|---|---|
| Scope and dataset audit | Complete |
| Paper Method IV / Algorithm IV review | Verified against article text and Table 2 |
| MATLAB dependency preflight, loader, and six-channel overview | Implemented |
| PPG detector | Implemented; manually reviewed |
| Generic PPG peak evaluation metrics | Implemented; synthetic tests added |
| BPM estimation and HR-level comparison | Implemented; manually reviewed |
| Figures and result export | Implemented; manually reviewed |
| Core detector/HR/peak-metric/input-validation tests | Passed in MATLAB R2021a CI |
| Full six-channel MATLAB workflow | Passed in MATLAB CI; outputs reviewed |
| Full MATLAB execution | Passed in GitHub CI; local run pending |
| GitHub Actions CI | Latest full-analysis run passed on current workflow (run 49429519147) |
| Review of CI outputs and channel choice | Complete for starter record |

**Important:** the full workflow and core tests passed on MATLAB R2021a in GitHub Actions. Local execution is still pending. The starter dataset supports HR-level comparison only; no PPG peak-level performance is claimed.

## Dataset facts and constraints

- Source: [PhysioNet Pulse Transit Time PPG Dataset v1.1.0](https://physionet.org/content/pulse-transit-time-ppg/1.1.0/).
- Record: data/raw/s1_sit.csv; 254,026 samples; 500 Hz; six PPG channels; ECG; 613 ECG R-peak markers.
- PhysioNet's hardware overview says 1000 Hz for PPG multi-LED operation, but the CSV channel table and `s1_sit` WFDB header report 500 Hz; use 500 Hz for this CSV and preserve the discrepancy in the report.
- The peaks column marks **ECG R peaks**, not PPG systolic peaks.
- ECG R-R intervals may be compared with PPG P-P intervals at the heart-rate/window level only. They are not PPG peak labels.
- Do not report PPG peak-level TP/FP/FN, Sensitivity, or Positive Predictivity without PPG systolic-peak annotations.
- First full CI result on pleth_2: 613 detected peaks; median PPG HR 72.289 BPM; median ECG HR 72.289 BPM; 51 valid 10-second windows; HR MAE 0.300 BPM, RMSE 0.398 BPM, bias 0.025 BPM. This is HR-level agreement only. Because pleth_2 was chosen after exploratory comparison of all six channels against the same ECG reference, its error is descriptive and not an independent unbiased validation result.
- The paper evaluated 40 responders across 160 physician-labelled 20-second recordings; the starter file is one 508-second sitting record without PPG peak labels, so direct reproduction of its headline score is not possible on this file.
- The paper's abstract and conclusion reverse the headline Sensitivity / Positive Predictivity values; resolve this source inconsistency before stating a single target.
- Build time from sample index: t=(0:N-1)'/Fs. The CSV datetime field is unsuitable due to its date shift and backward jump.
- Retain neutral channel labels pleth_1–pleth_6; the PhysioNet v1.1.0 page conflicts internally on red/infrared channel assignments, so wavelength labels are not inferred.
- Dataset citation: Mehrgardt et al. (2022), DOI 10.13026/jpan-6n92. License: ODbL v1.0.

## Verified reference method

Elgendi et al. (2013), Method IV / Algorithm IV: [PLOS ONE article](https://doi.org/10.1371/journal.pone.0076585).

Verified sequence: zero-phase second-order 0.5–8 Hz Butterworth bandpass (`butter(1,...,'bandpass')`) → clip at zero → square → centered moving averages → dynamic threshold → contiguous candidate blocks → reject blocks narrower than W1 → select the maximum absolute filtered-PPG amplitude in each accepted block.

Paper settings: W1=111 ms, W2=667 ms, beta=0.02. At 500 Hz, nearest-odd window sizes are 55 and 333 samples. The original study used 20-second PPG recordings; the 508-second starter record therefore uses evenly partitioned near-20-second core segments for local alpha, while moving averages and candidate blocks remain continuous across the record. The paper's PPG annotation matching tolerance is ±50 ms; it cannot be applied to the ECG R peaks in our starter record.

Detailed mapping: [docs/ALGORITHM.md](docs/ALGORITHM.md). The paper specifies a second-order bandpass but does not publish coefficients; MATLAB's bandpass order doubling is handled by using a first-order prototype to produce a second-order designed bandpass.

## Compact code structure

~~~text
.github/workflows/
└── matlab-tests.yml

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

## Evaluation data strategy

- Current PTT record: suitable for six-channel signal inspection and ECG-vs-PPG HR-level comparison only; its `peaks` column labels ECG R peaks.
- Peak-level evaluation: CapnoBase IEEE TBME RR Benchmark is the leading candidate (42 eight-minute records; expert PPG pulse annotations are described in the catalog). It is held out for evaluation only; its description says not to train or tune on it.
- Its public MATLAB collator reads PPG from `signal.pleth.y` and the sampling rate from `param.samplingrate.pleth`, but explicitly omits PPG peak annotations. Inspect the original MAT files for the annotation field before implementing an importer.
- Literature reports original PPG at 100 Hz and upsampling to 300 Hz in benchmark files; read the per-record metadata instead of hardcoding.
- Rights descriptions conflict (NLM: not provided; third-party indexes: custom terms or CC BY 4.0). Confirm official Borealis terms before download or redistribution. If approved, use fixed paper parameters and one-to-one ±50 ms matching.

## Progress and next actions

- [x] Audit starter CSV, sampling frequency, channels, annotation semantics, and time axis.
- [x] Verify paper's Method IV text and Table 2 pseudocode.
- [x] Implement MATLAB dependency preflight and validated loader for six PPG channels and ECG.
- [x] Implement paper-based detector and retain intermediate signals for diagnostics.
- [x] Implement generic one-to-one PPG peak evaluation (TP/FP/FN, SE, +P, paper score); synthetic tests only until genuine PPG labels are available.
- [x] Implement peak-to-BPM calculation and ECG/PPG HR comparison over aligned 10-second windows.
- [x] Run the detector on all six PPG channels and export channel-level HR diagnostics without auto-selecting a channel.
- [x] Implement compact plots and CSV/MAT result export.
- [x] Add core calculation checks and run them at startup.
- [x] Manually review MATLAB source, indexing, empty-detection behavior, malformed HR inputs, and pipeline wiring.
- [x] Reconcile documentation, file structure, and run instructions.
- [x] Identify CapnoBase as a candidate held-out PPG peak-label benchmark; do not use it for parameter tuning.
- [ ] Confirm official CapnoBase access/usage terms; public sources conflict on the license.
- [ ] After authorization, inspect the MAT-file schema, PPG peak-label field, and per-record sample rate before implementing an importer.
- [ ] Keep CapnoBase strictly test-only; freeze paper parameters and report all 42 cases plus the 13-adult subset separately.
- [x] Configure GitHub Actions to run core MATLAB tests on pushes, pull requests, and manual dispatch.
- [x] Pass the core MATLAB test suite on MATLAB R2021a with Signal Processing Toolbox.
- [x] Extend CI to run the full six-channel analysis and upload generated results.
- [x] Run the complete six-channel MATLAB workflow in GitHub Actions and review its CSV/plot outputs.
- [x] Identify pleth_2 as the best HR-agreement channel for this one starter record (MAE 0.300 BPM); do not generalize this to other subjects or claim peak-level accuracy.
- [x] Pass the full-analysis workflow with Node 24-compatible checkout/upload actions.
- [ ] User performs the local MATLAB run after implementation is finalized.
- [x] Review CI plots/results and select pleth_2 for this starter record based on HR-level agreement only.
- [x] Strengthen synthetic tests with 50 ms peak-location, exact HR-window-boundary, invalid-signal, and invalid-index assertions.
- [x] Confirm the expanded regression suite passes in MATLAB R2021a CI.
- [x] Exclude incomplete moving-average windows at the record edges and add regression tests.
- [x] Reject HR intervals extending beyond the declared record duration and add a regression test.
- [x] Add the end-to-end project flowchart to docs/ALGORITHM.md.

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

- Implemented the six-channel MATLAB workflow, Elgendi detector, BPM calculation, HR-level ECG comparison, plots, and CSV/MAT exports.
- Added generic one-to-one peak evaluation (TP/FP/FN, SE, +P, paper score, timing error); synthetic tests include duplicate detections and the inclusive ±50 ms boundary.
- Improved long-record handling: continuous moving averages/blocks with local near-20-second alpha segments.
- Improved plots by separating raw PPG, filtered PPG, threshold, and ECG views.
- Documented the PhysioNet PPG hardware-rate discrepancy; the CSV/WFDB record uses 500 Hz. Channel labels remain neutral due conflicting wavelength descriptions.
- CapnoBase is a candidate held-out PPG-annotation benchmark (42 records, 29 pediatric / 13 adult); do not tune on it. NLM lists no rights information and says to contact the repository owner.
- Corrected the Butterworth bandpass to a second-order designed transfer function, matching the paper's stated order; added a regression assertion.
- Added a MATLAB R2019b+ / toolbox preflight, stricter input validation, and non-finite filter/energy guards.
- An independent SciPy mirror detected all 24 synthetic pulses with a 60 BPM median.
- Core tests and the full six-channel pipeline passed in MATLAB R2021a CI with Signal Processing Toolbox; the Node 24-compatible workflow also passed.
- Starter-record result: pleth_2 detected 613 peaks; PPG/ECG median HR both 72.289 BPM; 51 windows; MAE 0.300, RMSE 0.398, bias 0.025 BPM. These are HR-level diagnostics, not PPG peak-detection metrics.
- Reviewed CI plots and channel table; pleth_2 had the lowest HR MAE/RMSE among the six channels in this record.
- Results were uploaded as the `ppg-analysis-results` Actions artifact. The HR plot title was shortened after reviewing the CI image; a concurrency guard now cancels superseded runs.
- Rechecked Algorithm IV against the original article: maximum absolute filtered-PPG value is selected inside accepted blocks; the implementation matches this step.
- Defined a locked CapnoBase test-only protocol: inspect actual MAT schema/rate only after authorization, no tuning, fixed 20-second windows, all-record and adult-subset reporting.
- Strengthened synthetic regression tests for peak timing within ±50 ms, exact HR-window boundaries, non-finite PPG, duplicate peaks, and unsorted annotations; all passed in MATLAB R2021a CI.
- Latest CI run completed successfully and uploaded `ppg-analysis-results` (figures, CSV summaries, and MAT results). Peak-level real-data validation remains pending.
- Changed centered moving averages to use complete windows only; edge windows are excluded instead of being shortened. Added tests for edge exclusion and HR timestamps beyond the record duration. The updated MATLAB R2021a CI run passed.
- Latest run 49429519147: environment preflight and all core tests passed; full six-channel analysis completed and the output artifact uploaded. pleth_2 remained at 613 detections, 72.29 BPM median, 51 valid windows, MAE 0.300 BPM and RMSE 0.398 BPM.
- Reviewed the refreshed detection, channel-overview and HR-comparison plots. Signal plots use seconds on the x-axis; ECG markers are explicitly labelled as ECG R peaks, not PPG labels.
- Added a full project flowchart covering data loading, time-axis plotting, Algorithm IV, BPM, and the correct evaluation branch.
- Clarified that pleth_2's HR error is exploratory because the same ECG reference was used to compare channels; do not present it as independent validation.
