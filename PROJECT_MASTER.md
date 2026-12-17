# Project Master — PPG Heart Rate Estimation

> Single source of truth for project status, decisions, blockers, and next actions.

## Objective

Build a compact MATLAB workflow for PPG visualization, systolic-peak detection, BPM estimation, and defensible validation against reference annotations.

## Status

**Starter-dataset workflow is complete and CI-verified. PPG reference markers and gated peak evaluation are supported, but independent PPG peak validation still awaits authorized data with verified labels.**

| Area | Status |
|---|---|
| PhysioNet starter-data audit | Complete |
| Elgendi Method IV implementation | Complete |
| Six-channel MATLAB workflow | Complete |
| BPM and ECG-based HR comparison | Complete; HR-level only |
| Figures and CSV/MAT export | Complete |
| Synthetic regression tests | Detector, MAT-inspector, no-label MAT, and CapnoBase loader schema tests passed in CI run 50042344660 |
| External PPG peak validation | CapnoBase MAT loader and fixed-window benchmark runner implemented; synthetic tests pass; official rights and real-file audit pending |
| Final report | Pending external validation decision and final results |

## Starter dataset

- Source: [PhysioNet Pulse Transit Time PPG Dataset v1.1.0](https://physionet.org/content/pulse-transit-time-ppg/1.1.0/).
- Record: `data/raw/s1_sit.csv`; 254,026 samples at 500 Hz; six PPG channels and ECG.
- The `peaks` column marks **ECG R peaks**, not PPG systolic peaks.
- ECG R-R intervals can support an indirect HR-level comparison only. They cannot be used as PPG peak labels for TP/FP/FN, Sensitivity, or Positive Predictivity.
- Build relative time from sample index: `t=(0:N-1)'/Fs`; the CSV time field has a backward jump.
- Keep channel names neutral (`pleth_1`–`pleth_6`); the dataset page has conflicting wavelength assignments.

## Reference algorithm

Elgendi et al. (2013), Method IV / Algorithm IV.

1. Zero-phase second-order Butterworth bandpass, 0.5–8 Hz.
2. Clip negative values and square.
3. Centered moving averages: W1=111 ms and W2=667 ms.
4. Dynamic threshold with beta=0.02.
5. Group consecutive candidate samples; reject blocks narrower than W1.
6. Select the maximum absolute filtered-PPG value within each accepted block.

At 500 Hz, nearest-odd windows are 55 and 333 samples. The source paper used 20-second records; the 508-second starter record uses evenly balanced near-20-second core segments for local alpha estimation. Moving averages and candidate blocks remain continuous; incomplete moving-average windows at record edges are excluded.

Detailed method and source ambiguities: [docs/ALGORITHM.md](docs/ALGORITHM.md).

## Starter-record result

The last verified full run on the configured illustrative channel `pleth_2` reported:

- 613 detected PPG peaks; median PPG HR 72.29 BPM.
- Median ECG HR 72.29 BPM.
- 51 valid 10-second windows; HR MAE 0.300 BPM, RMSE 0.398 BPM, bias 0.025 BPM.

**Interpretation:** exploratory HR-level agreement only. The channel was inspected against the same ECG reference, so this is not independent validation and says nothing about PPG peak-level accuracy. `pleth_2` is the configured diagnostic plot channel, not a proven best channel.

## External validation — CapnoBase

- Candidate: [CapnoBase IEEE TBME RR Benchmark](https://doi.org/10.5683/SP2/NLB8IT); 42 eight-minute records with expert PPG pulse-peak labels.
- The benchmark description says it is for testing/comparison and must not be used for training or tuning.
- The NLM catalog lists no rights information and directs users to contact the repository owner. The CC BY 4.0 notice on the PPG-beats documentation site applies to that documentation, not necessarily to the dataset. Confirm the official Borealis terms before downloading or redistributing files. The University of Ulm identifies CapnoBase as actively maintained by its biomedical engineering group; Prof. Walter Karlen is listed at walter.karlen@uni-ulm.de.
- Published sources describe original PPG acquisition at 100 Hz and upsampling to 300 Hz. Read each MAT file's `param.samplingrate.pleth`; never hardcode the rate.
- A public MATLAB collator reads `signal.pleth.y` and `param.samplingrate.pleth`, maps ECG R peaks from `labels.ecg.peak.x`, and notes that PPG peak annotations are additional variables it does not import. An independent public MATLAB loader reads `labels.pleth.peak.x`; a separate public Python loader reports 1-based PPG peak indices and `labels.pleth.artif.x` artifact intervals. `matlab/functions/loadCapnoBaseRecord.m` now validates these expected fields without treating ECG peaks as PPG labels. The actual 42 authorized files still require a schema audit before scoring.

**Locked evaluation protocol:** freeze the paper parameters; use the 42 records as test-only; define independent 20-second windows before scoring; report pooled and per-record TP/FP/FN, Sensitivity, Positive Predictivity, mean absolute timing error, and the paper score (mean of Sensitivity and Positive Predictivity). Report all 42 records and the 13-adult subset separately. Do not tune on benchmark results. This is external validation, not exact reproduction of the paper's original cohort.

## Compact structure

```text
.github/workflows/matlab-tests.yml
PROJECT_MASTER.md
README.md
data/README.md
data/raw/s1_sit.csv
docs/
  ALGORITHM.md
  PAPER_REFERENCE_GUIDE.md
  PROJECT_WORKFLOW.md
  DATASET_SELECTION.md
matlab/
  README.md
  main.m
  functions/
    checkProjectEnvironment.m
    loadPPGRecord.m
    detectSystolicPeaks.m
    estimateHeartRate.m
    compareHeartRate.m
    evaluatePeakDetection.m
    plotProjectResults.m
    loadCapnoBaseRecord.m
    runCapnoBaseBenchmark.m
tests/run_tests.m
```

Last successful full verification: [MATLAB Actions run 50042344660](https://github.com/MehdiGhouryani/PPG_Heart_Rate_Estimation/actions/runs/50042344660) — passed on MATLAB R2021a. It covers the full six-channel starter analysis, detector and HR regressions, MAT-inspector edge cases, and synthetic CapnoBase loader tests. No real CapnoBase files were used; their access and schema audit remain pending. The current cleanup adds a no-label MAT regression and optional PPG-reference plotting/evaluation; its CI run must pass before these changes are considered verified. The last verified starter metrics remain 613 detected peaks on `pleth_2`, median HR 72.29 BPM, 51 valid windows, MAE 0.300 BPM, and RMSE 0.398 BPM.

Generated outputs are written to `results/` and are not committed.

## Next actions

1. Confirm CapnoBase access and usage terms with the official repository owner (Prof. Walter Karlen: walter.karlen@uni-ulm.de).
2. Request the original Elgendi PPG-CBR cohort from the corresponding author if exact reproduction is required (Mohamed Elgendi: moe.elgendi@gmail.com).
3. If CapnoBase access is authorized, audit all 42 original MAT files, including PPG sample rates, PPG peak labels, artifact intervals, and index conventions.
4. After access is authorized, audit all files and run the implemented 20-second benchmark; review skipped windows and artifact-clean coverage.
5. Run the locked test-only protocol; do not tune parameters on CapnoBase.
6. Consolidate the final university report after valid peak-level results are available.

## Run

From the repository root in MATLAB R2019b or newer with Signal Processing Toolbox:

```matlab
run('matlab/main.m')
```

Do not run intermediate versions locally; the full pipeline is exercised in GitHub Actions.

## Execution rules

- Work directly on `main`.
- Keep code and repository structure compact.
- Keep this file as the single progress/status source.
- Never describe ECG R-peak agreement as PPG peak-detection accuracy.
- Distinguish synthetic tests, starter-record diagnostics, and independent benchmark validation.
