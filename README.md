# PPG-Based Heart Rate Estimation Using MATLAB

Compact MATLAB implementation of Elgendi et al.'s event-related moving-average method for PPG systolic-peak detection and heart-rate estimation.

## Quick start

Requirements: MATLAB R2019b+ and Signal Processing Toolbox.

From the repository root:

```matlab
run('matlab/main.m')
```

Edit the configuration at the top of `matlab/main.m` to change the PPG channel, diagnostic time window, or HR comparison window.

## Pipeline

1. Load and validate the six PPG channels and ECG reference.
2. Build the time axis from sample indices and the 500 Hz sampling rate.
3. Run the paper-based detector on all six PPG channels.
4. Estimate inter-beat intervals and BPM.
5. Compare PPG- and ECG-derived HR over aligned windows.
6. Export figures, CSV summaries, and MAT results to `results/`.

## Evaluation limits

The starter CSV's `peaks` column contains **ECG R-peak annotations**, not PPG systolic-peak labels. ECG can therefore support HR-level comparison only. Do not use these annotations to report PPG peak-level TP/FP/FN, Sensitivity, or Positive Predictivity.

The peak-scoring helper `evaluatePeakDetection.m` is tested synthetically and must only be used with genuine PPG systolic-peak annotations. CapnoBase is the candidate held-out benchmark; its access terms and original MAT annotation schema must be verified before use.

## Repository guide

- `PROJECT_MASTER.md` — current status, decisions, results, blockers, and next actions.
- `docs/ALGORITHM.md` — algorithm details, parameters, and source ambiguities.
- `docs/PAPER_REFERENCE_GUIDE.md` — article reading guide.
- `docs/PROJECT_PLAN.md` — project scope and report outline.
- `docs/MATLAB_IMPLEMENTATION_PLAN.md` — code architecture and outputs.
- `data/README.md` — dataset provenance and constraints.
- `matlab/functions/inspectCapnoBaseFile.m` — optional read-only CapnoBase MAT schema audit.

## CI

GitHub Actions runs the synthetic regression suite and full six-channel analysis on MATLAB R2021a, then uploads the generated outputs as `ppg-analysis-results`.

Last successful full-analysis run on MATLAB R2021a: [MATLAB Actions run 49433798340](https://github.com/MehdiGhouryani/PPG_Heart_Rate_Estimation/actions/runs/49433798340). The new CapnoBase MAT-inspector regression is being verified in [run 49437013381](https://github.com/MehdiGhouryani/PPG_Heart_Rate_Estimation/actions/runs/49437013381).
