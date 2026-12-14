# PPG-Based Heart Rate Estimation Using MATLAB

A small MATLAB project for estimating heart rate from photoplethysmography (PPG) signals by detecting systolic peaks, calculating beat-to-beat intervals, and evaluating peak detection against reference annotations.

## Project objective

The project follows a simple three-stage workflow:

1. **Dataset:** load PPG recordings and their reference annotations, then plot the signals against **time in seconds**.
2. **Algorithm:** implement the systolic-peak detection method described in the reference paper and document its processing steps in a detailed flowchart.
3. **Evaluation:** compare detected peaks with annotated peaks, calculate the required metrics, and estimate heart rate in beats per minute (BPM).

The reference paper provides the systolic-peak detector. Converting detected peak times into beat intervals and BPM is the project-level heart-rate estimation step.

## Main method

The initial implementation will follow the paper's event-related moving-average method with a dynamic threshold:

- Zero-phase, second-order Butterworth bandpass filter: **0.5–8 Hz**
- Positive clipping and squaring
- Two moving averages: **111 ms** and **667 ms**
- Dynamic threshold offset: **0.02 × mean of the squared clipped signal**
- Candidate-block width check
- Systolic peak selection inside accepted blocks

The parameters above are the paper's reported optimal settings. Their sample counts will be calculated using the sampling frequency of the selected dataset.

## Dataset and annotations

The paper describes a heat-stress PPG-CBR study with 40 participants, 160 recordings, a sampling frequency of 367 Hz, 20-second recordings, and physician-annotated systolic peaks.

The paper does not provide a direct public download link for those recording and annotation files. The actual dataset files and their format must therefore be obtained and checked before implementation is considered validated. See [data/README.md](data/README.md).

Raw recordings are not included in this repository.

## Repository structure

~~~text
PPG_Heart_Rate_Estimation/
├── README.md
├── .gitignore
├── data/
│   └── README.md
├── docs/
│   ├── ALGORITHM.md
│   ├── PAPER_REFERENCE_GUIDE.md
│   └── PROJECT_PLAN.md
└── matlab/
    └── README.md
~~~

## MATLAB requirements

- MATLAB
- Signal Processing Toolbox for Butterworth filtering and zero-phase filtering

## Current status

- [x] Initial project scope documented
- [x] Reference paper reviewed
- [x] Supervisor requirements transcribed and organized
- [x] Algorithm flowchart and parameters documented
- [ ] Obtain and inspect the actual PPG recordings and annotation files
- [ ] Implement data loading and time-based visualization
- [ ] Implement the peak detector
- [ ] Calculate BPM and evaluation metrics
- [ ] Validate results and prepare report figures

No performance result is claimed until the implementation has been run on the actual data and checked against its annotations.

## Reference

Elgendi, M., Norton, I., Brearley, M., Abbott, D., & Schuurmans, D. (2013). *Systolic Peak Detection in Acceleration Photoplethysmograms Measured from Emergency Responders in Tropical Conditions*. PLOS ONE, 8(10), e76585.

- [https://doi.org/10.1371/journal.pone.0076585](https://doi.org/10.1371/journal.pone.0076585)
- [Full article](https://pmc.ncbi.nlm.nih.gov/articles/PMC3805543/)
