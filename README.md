# PPG Heart Rate Estimation

MATLAB implementation of the Elgendi et al. (2013) systolic-peak detector with external validation on the manually annotated HUSM dataset.

## Run

MATLAB R2021a (verified CI environment) and Signal Processing Toolbox. From the repository root:

~~~matlab
run('matlab/main.m')
~~~

The complete HUSM dataset is already tracked in data/raw/husm. No separate download is required. Edit cfg.recordIndex (1–66) and cfg.viewWindowSec in main.m to change the plotted record and interval.

## Three project stages

1. **Data:** read 66 paired PPG and annotation CSVs; plot PPG against seconds.
2. **Algorithm:** fixed Elgendi parameters; detect systolic peaks and estimate pulse rate.
3. **Evaluation:** one-to-one matching against manual PPG labels within 50 ms; report TP, FP, FN, sensitivity, positive predictivity, paper score and timing error.

## Outputs

In results/husm (generated, not committed): ppg_annotations.png, ppg_processing.png, ppg_detection.png, per_record.csv, summary.csv and analysis_results.mat.

## Guides

- [Current project status](PROJECT_MASTER.md)
- [Dataset provenance](data/README.md)
- [Algorithm and detailed flowchart](docs/ALGORITHM.md)
- [Paper sections to highlight](docs/PAPER_REFERENCE_GUIDE.md)

HUSM is the only active dataset. Earlier PhysioNet and CapnoBase work is preserved in [Git history](https://github.com/MehdiGhouryani/PPG_Heart_Rate_Estimation/tree/e4a3b7a6fac71d32081e4efe95dbc4c4f5545e42), not in the active implementation. HUSM validation is not exact reproduction of the original Elgendi cohort.

To run unit tests separately: `addpath('matlab/functions','tests'); run_tests();`

[MATLAB CI](https://github.com/MehdiGhouryani/PPG_Heart_Rate_Estimation/actions).
