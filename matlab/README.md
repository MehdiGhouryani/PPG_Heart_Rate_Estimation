# MATLAB Program

Run from the repository root:

```matlab
run('matlab/main.m')
```

## Configuration

Edit the configuration section at the top of `main.m`:

- `cfg.ppgChannel`: channel used for detailed plots and the primary summary.
- `cfg.viewWindowSec`: time interval shown in diagnostic plots.
- `cfg.hrWindowSec`: window used for PPG/ECG HR comparison.

The detector runs on all six PPG channels. The configured channel controls the detailed plots and primary output; the channel table provides HR-level diagnostics for all six.

## Requirements

- MATLAB R2019b or newer.
- Signal Processing Toolbox (`butter`, `filtfilt`).

The preflight checks required functions, then runs synthetic regression tests and the full analysis.

## Evaluation limit

The starter CSV's `peaks` column contains ECG R peaks, not PPG systolic-peak labels. ECG supports HR-level comparison only. Use `evaluatePeakDetection.m` only with genuine PPG systolic-peak annotations.
