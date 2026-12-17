# PPG Heart Rate Estimation

MATLAB implementation of the Elgendi et al. (2013) systolic-peak detector, evaluated against manual PPG annotations in the HUSM dataset.

## Run

Requirements: MATLAB R2021a or newer and Signal Processing Toolbox. CI uses MATLAB R2025a on Ubuntu 24.04.

From the repository root:

~~~matlab
run('matlab/main.m')
~~~

The script processes all 66 records and saves figures, per-record metrics, summary metrics, and a MAT results file under `results/husm/`. Change `cfg.recordIndex` and `cfg.viewWindowSec` in `matlab/main.m` to select the displayed record and time window.

## Verified HUSM baseline

The latest verified full run is [MATLAB CI run 50105323575](https://github.com/MehdiGhouryani/PPG_Heart_Rate_Estimation/actions/runs/50105323575), using MATLAB R2025a on Ubuntu 24.04. It processed all 66 records and 6,572 manual annotations; unit tests, full analysis, and output upload all passed.

| Metric | Result |
|---|---:|
| TP / FP / FN | 6,258 / 177 / 314 |
| Sensitivity | 95.22% |
| Positive predictivity | 97.25% |
| Paper score (mean of SE and +P) | 96.24% |
| Mean absolute peak timing error | 13.01 ms |
| Record-level pulse-rate MAE | 1.37 BPM |

| Protocol phase | Sensitivity | Positive predictivity | Paper score |
|---|---:|---:|---:|
| Rest | 92.07% | 92.90% | 92.49% |
| Treadmill | 95.62% | 98.70% | 97.16% |
| Recovery | 97.35% | 99.15% | 98.25% |

Two low-scoring records are `dpoc/3715687/rest` (49.14%) and `health/0000007/rest` (17.69%). Their record-level pulse-rate errors are only about 0.05 and 0.02 BPM, showing that average BPM can look correct while many individual peaks are missed or falsely detected. Across records, median pulse-rate error is 0.049 BPM, while the mean is 1.37 BPM because a few records have large errors. TP/FP/FN and per-record peak scores are therefore the primary evaluation. Pulse-rate MAE compares mean BPM derived from detected PPG peaks with mean BPM derived from manual PPG annotations; it is not an ECG-based clinical validation.

This implementation is offline: zero-phase filtering and centered moving averages require future samples. It is not a real-time streaming detector.

The HUSM dataset paper also presents the SRMAC detector. This project uses its waveform and annotation files only; the implemented detector is Elgendi et al. (2013), Method IV. Parameters are fixed from that paper and are not tuned on HUSM. We use Elgendi's ±50 ms matching tolerance; the HUSM/SRMAC study used 100 ms, so its reported metrics are not directly comparable. This is external validation on a different dataset, not exact reproduction of the original study.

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

[Latest MATLAB CI runs](https://github.com/MehdiGhouryani/PPG_Heart_Rate_Estimation/actions/workflows/matlab-tests.yml).

## Dataset

HUSM contains 22 participants, 66 recordings, 200 Hz PPG, and 6,572 manually annotated systolic peaks. See [data/README.md](data/README.md) for provenance, structure, and attribution.

This is external validation on HUSM, not an exact reproduction of the original Elgendi study cohort. The original paper used different recordings and a different recording duration.
