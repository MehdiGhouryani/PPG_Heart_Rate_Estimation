# Project Master — PPG Heart Rate Estimation

> Single source of truth for project status, decisions, blockers, and next actions.

## Objective

Build a compact MATLAB workflow for PPG visualization, systolic-peak detection, BPM estimation, and defensible validation against reference annotations.

## Status

**Starter-dataset workflow is complete and CI-verified; independent PPG peak validation is prepared but awaits authorized CapnoBase files and rights confirmation.**

| Area | Status |
|---|---|
| PhysioNet starter-data audit | Complete |
| Elgendi Method IV implementation | Complete |
| Six-channel MATLAB workflow | Complete |
| BPM and ECG-based HR comparison | Complete; HR-level only |
| Figures and CSV/MAT export | Complete |
| Synthetic regression tests | Prior suite passed; new MAT-inspector test awaiting CI run 49437013381 |
| External PPG peak validation | MAT schema inspector ready; authorized data and rights pending |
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
- The NLM catalog lists no rights information and directs users to contact the repository owner. The CC BY 4.0 notice on the PPG-beats documentation site applies to that documentation, not necessarily to the dataset. Confirm the official Borealis terms before downloading or redistributing files.
- Published sources describe original PPG acquisition at 100 Hz and upsampling to 300 Hz. Read each MAT file's `param.samplingrate.pleth`; never hardcode the rate.
- A public MATLAB collator reads `signal.pleth.y` and `param.samplingrate.pleth`, maps ECG R peaks from `labels.ecg.peak.x`, and explicitly says PPG peak annotations are additional variables it does not import. The PPG annotation field path remains unverified. `matlab/functions/inspectCapnoBaseFile.m` now inventories nested fields and per-record metadata without assuming annotation semantics.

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
  MATLAB_IMPLEMENTATION_PLAN.md
  PAPER_REFERENCE_GUIDE.md
  PROJECT_PLAN.md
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
tests/run_tests.m
```

Last successful full verification: [MATLAB Actions run 49433798340](https://github.com/MehdiGhouryani/PPG_Heart_Rate_Estimation/actions/runs/49433798340) — passed on MATLAB R2021a. It covered CSV-loader validation, detector regression tests, mixed row/column HR-vector handling, and full six-channel analysis. The new CapnoBase MAT-inspector regression is being checked in [run 49437013381](https://github.com/MehdiGhouryani/PPG_Heart_Rate_Estimation/actions/runs/49437013381). The last verified starter metrics remain 613 detected peaks on `pleth_2`, median HR 72.29 BPM, 51 valid windows, MAE 0.300 BPM, and RMSE 0.398 BPM.

Generated outputs are written to `results/` and are not committed.

## Next actions

1. Confirm CapnoBase access and usage terms with the official repository owner.
2. If authorized, inspect the original MAT fields, sample rates, annotation format, index base, units, and artifact conventions.
3. Only then implement a minimal CapnoBase importer and validate it against the file metadata.
4. Run the locked test-only protocol; do not tune parameters on CapnoBase.
5. Consolidate the final university report after valid peak-level results are available.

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
