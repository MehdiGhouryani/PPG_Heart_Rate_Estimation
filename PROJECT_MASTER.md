# Project Master — PPG Heart Rate Estimation (MATLAB)

> **Single source of truth.** Keep the current scope, verified research, technical decisions, progress, blockers, and next actions in this file. Update it whenever the project changes. Supporting documents may contain detail, but this file must always summarize the current state.

## 1. Project objective

Build a small MATLAB workflow that estimates heart rate from PPG by detecting systolic peaks, converting consecutive peak intervals to BPM, and evaluating results only against valid reference information.

The supervisor's required workflow is:

1. **Dataset:** load the recording and annotations; visualize the signal with **time (seconds)** on the horizontal axis.
2. **Algorithm:** derive a detailed, parameterized flowchart from the reference paper and implement it step by step.
3. **Evaluation:** compare detections with suitable reference annotations and calculate the specified metrics.

Keep the project simple and reproducible. No GUI, machine learning, mobile app, or unrelated feature is currently required.

## 2. Current project status

**Overall status: early implementation / not complete.**

| Workstream | Status | Evidence / remaining work |
|---|---|---|
| Project scope and supervisor requirements | Documented | README and project plan |
| Reference paper initial review | Partially complete | Method and parameters extracted; implementation details still need line-by-line verification |
| Starter dataset | Acquired and committed | `data/raw/s1_sit.csv` |
| Dataset structure audit | Complete for starter record | 254,026 rows, 20 columns, six PPG channels, ECG, ECG R-peak markers, no missing values observed |
| MATLAB data inspection | Basic script exists | `matlab/main.m` currently plots one provisional PPG channel and ECG; it is not the full planned Phase 1 |
| Six-channel inspection / time-window selection | Not implemented | Required before choosing a PPG channel |
| Preprocessing | Not started | Awaiting final paper-to-code audit |
| PPG systolic-peak detector | Not started | No detections or performance claims |
| BPM and evaluation | Not started | Requires completed detector and careful reference alignment |
| End-to-end MATLAB execution | Not performed | User will run the completed integrated project once, not intermediate drafts |

**Important:** a previously prepared Phase 1 update package was not pushed to GitHub. The current repository tree does not contain its proposed helper functions or tests. Treat only files visible in the repository as implemented.

## 3. Dataset — verified facts and limitations

### Selected record

- Dataset: [Pulse Transit Time PPG Dataset, PhysioNet v1.1.0](https://physionet.org/content/pulse-transit-time-ppg/1.1.0/)
- Record: `s1_sit.csv`
- Repository path: `data/raw/s1_sit.csv`
- Sampling frequency: 500 Hz for PPG and ECG
- Rows: 254,026
- Columns: 20
- PPG channels: `pleth_1` through `pleth_6`
- ECG channel: `ecg`
- Annotation column: `peaks`
- Observed ECG R-peak markers: 613
- Missing values: none observed in the supplied CSV
- Sample-derived duration: approximately 508.05 seconds
- Signal amplitudes: arbitrary units

Dataset citation: Mehrgardt, P., Khushi, M., Poon, S., & Withana, A. (2022). *Pulse Transit Time PPG Dataset* (version 1.1.0). PhysioNet. https://doi.org/10.13026/jpan-6n92  
License: ODbL v1.0; retain attribution and comply with the dataset terms.

### Dataset interpretation rules

1. The `peaks` column marks **ECG R peaks**, not PPG systolic peaks.
2. Plot ECG R-peak markers on the ECG trace only. Never present them as PPG peak labels.
3. ECG R-R intervals may provide an ECG-derived heart-rate reference for a preliminary **heart-rate-level** comparison with PPG-derived heart rate. This does not establish individual PPG peak-detection accuracy.
4. A valid PPG peak-detection evaluation (TP, FP, FN, Sensitivity, Positive Predictivity) requires PPG systolic-peak annotations or a separately justified and documented reference-labeling procedure.
5. The CSV datetime field is date-shifted and contains a backward jump in this supplied record. Use a monotonic relative time axis derived from sample index: `t = (0:N-1)' / Fs`.
6. PhysioNet's page contains conflicting wavelength mappings for some channel names. Until resolved, use neutral labels `pleth_1`–`pleth_6`; do not assign red/infrared labels as fact.

## 4. Reference algorithm — current research state

Candidate method: **Event-Related Moving Averages with Dynamic Threshold**, from Elgendi et al. (2013), Method IV / Algorithm IV.

Paper reference: Elgendi, M., Norton, I., Brearley, M., Abbott, D., & Schuurmans, D. (2013). *Systolic Peak Detection in Acceleration Photoplethysmograms Measured from Emergency Responders in Tropical Conditions*. PLOS ONE, 8(10), e76585. https://doi.org/10.1371/journal.pone.0076585

Initial extracted settings:

- Zero-phase, second-order Butterworth bandpass: 0.5–8 Hz
- Short moving-average window W1: 111 ms
- Long moving-average window W2: 667 ms
- Dynamic threshold offset coefficient: 0.02
- Candidate blocks narrower than W1 are rejected
- The paper's evaluation discusses a ±50 ms matching window for reference systolic peaks

These are **paper-reported candidate settings**, not yet a verified MATLAB implementation.

Before coding the detector, verify the exact definitions and ordering of the two moving averages, threshold construction, block boundaries/width rule, signal used to locate the maximum in each accepted block, and matching procedure against Method IV text, Figure 8, Algorithm IV pseudocode, and parameter/evaluation tables.

The article title mentions APG, but Method IV explicitly applies its filter and detector to PPG. Do not automatically differentiate the PPG to create APG; follow the method text and confirm the assignment interpretation with the supervisor if needed.

For the selected 500 Hz record, derive sample-window sizes from durations using the paper's stated odd-length rounding rule. Do not reuse the paper's 367 Hz sample counts.

## 5. Evaluation design

- Primary output: detected PPG systolic-peak times and PPG-derived beat-to-beat intervals/BPM.
- Preliminary reference: ECG R-R-derived heart rate, compared with PPG-derived heart rate over aligned windows.
- Possible HR-level error metrics: MAE and RMSE, with windowing and alignment explicitly documented.
- Do not calculate or claim PPG peak-level TP/FP/FN or Sensitivity/Positive Predictivity using ECG R-peak annotations as if they were PPG systolic-peak labels.
- If suitable PPG annotations are obtained, implement one-to-one peak matching and calculate the paper's metrics with the paper's tolerance and definitions.

## 6. Planned MATLAB structure

Keep the code small and modular:

```text
matlab/
├── main.m
└── functions/
    ├── loadPPGRecord.m
    ├── plotPPGRecord.m
    ├── preprocessPPG.m
    ├── detectSystolicPeaks.m
    ├── estimateHeartRate.m
    └── compareHeartRate.m
```

Responsibilities:
- `main.m`: configuration and end-to-end execution.
- `loadPPGRecord.m`: read and validate CSV, columns, sampling frequency, and annotations.
- `plotPPGRecord.m`: inspect all six PPG channels, full-record overview, selectable time window, and separate ECG plot with R peaks.
- `preprocessPPG.m`: implement verified preprocessing and expose intermediate outputs.
- `detectSystolicPeaks.m`: implement the verified paper method and return sample indices.
- `estimateHeartRate.m`: convert peak indices to times, IBI, and BPM.
- `compareHeartRate.m`: perform valid aligned HR-level comparison; peak-level evaluation only when valid PPG labels exist.

Combine helpers if doing so makes the implementation clearer; do not create abstractions without a reason.

## 7. Roadmap and progress tracker

### Phase 0 — Analysis and design
- [x] Define scope from supervisor requirements.
- [x] Acquire and inspect the starter CSV.
- [x] Confirm 500 Hz sampling and six PPG channels.
- [x] Identify ECG R-peak annotation semantics.
- [x] Document time-axis issue and sample-derived time solution.
- [ ] Finish detailed paper-to-code verification.
- [ ] Confirm with supervisor whether PPG or APG is intended if ambiguity remains.

**Exit criterion:** dataset, algorithm, and evaluation assumptions are technically resolved and documented.

### Phase 1 — Data loading and visualization
- [x] Commit the starter CSV to GitHub.
- [x] Add a basic `main.m` for one provisional PPG channel and separate ECG/R-peak plotting.
- [ ] Refactor data loading into a validated reusable function.
- [ ] Inspect/select among all six PPG channels.
- [ ] Add full-record overview and user-selectable time segment.
- [ ] Improve plot labels, legends, and record summary.
- [ ] Add static/unit checks for data loading, time vector, and channel selection.

**Exit criterion:** all six channels can be inspected; the user can select a channel and time segment; the x-axis is seconds; ECG R annotations appear only on ECG.

### Phase 2 — Preprocessing
- [ ] Complete paper parameter audit.
- [ ] Implement filter and other preprocessing steps.
- [ ] Plot raw and processed signal in the same time window.
- [ ] Verify sample alignment and intermediate outputs.

**Exit criterion:** every preprocessing step is reproducible, visualizable, and explainable.

### Phase 3 — PPG systolic-peak detection
- [ ] Finalize detailed flowchart and paper-to-code mapping.
- [ ] Implement the event-related moving-average detector.
- [ ] Return valid peak indices/times.
- [ ] Overlay detections on original PPG.
- [ ] Inspect representative signal sections.

**Exit criterion:** detections are traceable to the paper and visually reviewable.

### Phase 4 — BPM and evaluation
- [ ] Calculate PPG IBI and BPM.
- [ ] Calculate ECG R-R reference BPM.
- [ ] Align and compare HR series; calculate justified error metrics.
- [ ] Add peak-level metrics only if valid PPG reference annotations are available.

**Exit criterion:** each reported metric has a valid reference and documented formula.

### Phase 5 — Integration and final verification
- [ ] Integrate the workflow into one clear entry point.
- [ ] Add final run instructions and dependency notes.
- [ ] Perform static code review and automated checks where possible.
- [ ] Prepare figures, tables, flowchart, and supervisor-facing explanations.
- [ ] User performs the first full MATLAB run on the completed version.
- [ ] Fix issues found in that final run and update this master file.

**Exit criterion:** the complete program runs from the repository root and its outputs can be explained and defended.

## 8. Execution policy

- Work directly on the repository's `main` branch unless the user changes this instruction.
- Do not ask the user to run incomplete intermediate versions. The user intends to run MATLAB only when the integrated project is complete.
- Continue implementation and static verification between phases. Clearly distinguish code written, static checks performed, and MATLAB runtime tests not yet performed.
- Update this file after every material decision, implementation milestone, or blocker.
- Keep supporting documents concise and link them from this master file. This file remains the authoritative progress record.

## 9. Supporting documents

- [Project scope and report structure](docs/PROJECT_PLAN.md)
- [MATLAB analysis and implementation plan](docs/MATLAB_IMPLEMENTATION_PLAN.md)
- [Algorithm notes and flowchart](docs/ALGORITHM.md)
- [Paper highlighting guide](docs/PAPER_REFERENCE_GUIDE.md)
- [Dataset details and limitations](data/README.md)

## 10. Latest progress log

### 2026-12-15 — Status reconciliation

- Inspected the live GitHub `main` tree and latest commits.
- Confirmed the starter CSV is present in `data/raw/s1_sit.csv`.
- Confirmed the only MATLAB source file currently committed is `matlab/main.m`; the helper modules and test files proposed in an earlier generated update package are not in the repository.
- Confirmed `main.m` currently loads one provisional PPG channel, plots it against sample-derived time, and plots ECG with ECG R-peak markers separately.
- No MATLAB runtime execution has been performed; no final integrated program or detector results exist yet.
- This master file is now the canonical status and progress document.
