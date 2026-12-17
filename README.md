# PPG Heart Rate Estimation

MATLAB implementation of the Elgendi et al. (2013) systolic-peak detector, evaluated against manual PPG annotations in the HUSM dataset.

## Run

Requirements: MATLAB R2021a or newer and Signal Processing Toolbox.

From the repository root:

~~~matlab
run('matlab/main.m')
~~~

The script processes all 66 records and saves figures, per-record metrics, summary metrics, and a MAT results file under `results/husm/`. Change `cfg.recordIndex` and `cfg.viewWindowSec` in `matlab/main.m` to select the displayed record and time window.

## Tests

~~~matlab
addpath('matlab/functions','tests');
run_tests();
~~~

## Workflow

1. **Data:** load PPG signals and manual systolic-peak annotations; plot time in seconds.
2. **Algorithm:** apply the fixed Elgendi detector and estimate pulse rate from consecutive peaks.
3. **Evaluation:** match detected peaks to manual annotations within ±50 ms; calculate TP, FP, FN, sensitivity, positive predictivity, paper score, timing error, and pulse-rate error.

## Project structure

- `data/raw/husm/` — source PPG signals and manual annotations.
- `matlab/main.m` — complete analysis entry point.
- `matlab/functions/` — data loader, detector, heart-rate, evaluation, and plotting functions.
- `tests/run_tests.m` — focused MATLAB tests.
- `docs/ALGORITHM.md` — algorithm, parameters, and flowchart.
- `docs/PAPER_REFERENCE_GUIDE.md` — sections and figures to review in the original paper.
- `.github/workflows/matlab-tests.yml` — automated MATLAB tests and full-dataset run.

## Dataset

HUSM contains 22 participants, 66 recordings, 200 Hz PPG, and 6,572 manually annotated systolic peaks. See [data/README.md](data/README.md) for provenance, structure, and attribution.

This is external validation on HUSM, not an exact reproduction of the original Elgendi study cohort. The original paper used different recordings and a different recording duration.
