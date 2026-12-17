# Project status

**Goal:** implement Elgendi (2013) in MATLAB and validate PPG systolic-peak detection and pulse-rate estimation on HUSM.

## Verified baseline

[MATLAB R2021a CI run 50080461316](https://github.com/MehdiGhouryani/PPG_Heart_Rate_Estimation/actions/runs/50080461316) successfully processed all 66 HUSM recordings and 6572 reference peaks.

| Metric | Baseline |
|---|---:|
| TP | 6258 |
| FP | 177 |
| FN | 314 |
| Sensitivity | 95.22% |
| Positive predictivity | 97.25% |
| Pulse-rate MAE (record mean BPM) | 1.37 BPM |

This is external validation on HUSM, not reproduction of the original cohort. All records and edge annotations are scored. No parameter tuning or score-based exclusions. Raw files match the author repository (132/132 blob hashes). The Zenodo data-specific license text could not be independently retrieved; the upstream MIT notice and source attribution are retained.

## Active workflow

1. Load and validate HUSM waveform + manual peak CSV; use time in seconds.
2. Run the fixed Elgendi detector, one alpha per record; derive BPM.
3. Match detections to manual labels within ±50 ms; export figures and per-record/pooled metrics.

The cleanup removes unused PhysioNet and CapnoBase paths from main; the previous tree remains retrievable at [e4a3b7a](https://github.com/MehdiGhouryani/PPG_Heart_Rate_Estimation/tree/e4a3b7a6fac71d32081e4efe95dbc4c4f5545e42). It separates CI unit tests from analysis, simplifies alpha calculation, adds traceable RecordID and HR coverage, and distinguishes TP/FP/FN in plots. Re-run CI to verify unchanged baseline counts.

## Remaining

- Confirm cleanup CI results and inspect generated figures.
- Prepare the supervisor's presentation and report using the verified results and [paper reference guide](docs/PAPER_REFERENCE_GUIDE.md).
