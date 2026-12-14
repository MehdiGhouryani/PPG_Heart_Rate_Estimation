# PPG-Based Heart Rate Estimation Using MATLAB

A small MATLAB project for estimating heart rate from photoplethysmography (PPG) signals by detecting systolic peaks, calculating beat-to-beat intervals, and evaluating detections against suitable reference annotations.

## Project objective

The project follows a simple three-stage workflow:

1. **Dataset:** load PPG recordings and available reference annotations, then plot signals against **time in seconds**.
2. **Algorithm:** implement a systolic-peak detection method and document its processing steps in a detailed flowchart.
3. **Evaluation:** compare detections with appropriate reference annotations, calculate evaluation metrics, and estimate heart rate in BPM.

## Selected starter dataset

The initial record is s1_sit.csv from the open-access [Pulse Transit Time PPG Dataset on PhysioNet](https://physionet.org/content/pulse-transit-time-ppg/1.1.0/). It contains 254,026 rows, 20 columns, six PPG channels, ECG, and an ECG R-peak annotation column. The PPG and ECG sampling frequency is 500 Hz.

**Important:** the CSV peaks column marks ECG R peaks, not PPG systolic peaks. It supports preliminary loading, plotting, and ECG-derived reference heart-rate inspection; it is not ground-truth annotation for PPG systolic-peak detection.

The supplied CSV was inspected locally and committed at [data/raw/s1_sit.csv](data/raw/s1_sit.csv). See [data/README.md](data/README.md) for its source, license, citation, and limitations.

## MATLAB program plan

The program has a separate analysis and phased implementation plan: [MATLAB_IMPLEMENTATION_PLAN.md](docs/MATLAB_IMPLEMENTATION_PLAN.md). Review this before extending the MATLAB code.

## First MATLAB run

1. Download s1_sit.csv from the PhysioNet page linked above.
2. Place it in data/raw/s1_sit.csv.
3. Run the following in MATLAB from the repository root:

```matlab
run('matlab/main.m')
```

The first script plots the selected PPG channel against time in seconds and plots ECG with its R-peak annotations in a separate subplot.

## Main reference method

The initial algorithm study follows the event-related moving-average method described by Elgendi et al. (2013). The paper's reported optimized settings include a zero-phase second-order Butterworth bandpass filter from 0.5 to 8 Hz, moving-average windows of 111 ms and 667 ms, and an offset coefficient of 0.02. These settings will be applied only after confirming compatibility with the selected signal and sampling frequency.

## Repository structure

```text
PPG_Heart_Rate_Estimation/
├── README.md
├── .gitignore
├── data/
│   ├── README.md
│   └── raw/
├── docs/
│   ├── MATLAB_IMPLEMENTATION_PLAN.md
│   ├── ALGORITHM.md
│   ├── PAPER_REFERENCE_GUIDE.md
│   └── PROJECT_PLAN.md
└── matlab/
    ├── README.md
    └── main.m
```

## Current status

- [x] Initial project scope documented
- [x] Supervisor requirements transcribed and organized
- [x] Reference paper reviewed and algorithm flowchart documented
- [x] Starter CSV received and inspected locally
- [x] Initial MATLAB data-loading and visualization script added
- [x] Add the CSV binary file to the GitHub repository
- [ ] Run and verify the MATLAB script on the user's MATLAB installation
- [ ] Implement PPG systolic-peak detection
- [ ] Obtain or define valid PPG systolic-peak reference annotations
- [ ] Calculate PPG-derived BPM and evaluate detection

No PPG peak-detection performance result is claimed at this stage.

## References

1. Mehrgardt, P., Khushi, M., Poon, S., & Withana, A. (2022). *Pulse Transit Time PPG Dataset* (version 1.1.0). PhysioNet. https://doi.org/10.13026/jpan-6n92
2. Elgendi, M., Norton, I., Brearley, M., Abbott, D., & Schuurmans, D. (2013). *Systolic Peak Detection in Acceleration Photoplethysmograms Measured from Emergency Responders in Tropical Conditions*. PLOS ONE, 8(10), e76585. https://doi.org/10.1371/journal.pone.0076585