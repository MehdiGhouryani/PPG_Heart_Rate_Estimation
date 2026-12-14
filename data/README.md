# Dataset and Annotations

## Selected dataset record

The initial project record is **s1_sit.csv** from the open-access Pulse Transit Time PPG Dataset (PhysioNet, version 1.1.0).

- Dataset page: https://physionet.org/content/pulse-transit-time-ppg/1.1.0/
- Direct CSV download: https://physionet.org/files/pulse-transit-time-ppg/1.1.0/csv/s1_sit.csv
- Dataset DOI: https://doi.org/10.13026/jpan-6n92
- License: Open Data Commons Open Database License (ODbL) v1.0
- Selected record: subject 1, sitting activity
- Sampling frequency: 500 Hz for PPG and ECG
- CSV columns: time, ECG, ECG R-peak annotation, six PPG channels, and auxiliary sensor channels

The supplied s1_sit.csv file was inspected locally:

| Property | Observed value |
|---|---:|
| File size | approximately 39.8 MB |
| Rows | 254,026 |
| Columns | 20 |
| Missing values | 0 |
| PPG channels | pleth_1 through pleth_6 |
| ECG reference annotation column | peaks |
| Annotated ECG R peaks | 613 |

The time field is date-shifted. Inspection of this supplied record also found one backward jump in its datetime values, while sample intervals otherwise remain approximately 2 ms. For consistent signal plots, do not use the datetime column as the x-axis; derive relative time from the sample index and the documented 500 Hz sampling frequency:

t = (0:N-1) / 500

This avoids relying on date/time strings as the plotting axis.

## Important annotation limitation

The CSV peaks column marks **ECG R peaks**, not systolic peaks in the PPG waveform. It can be used as an ECG-based reference for a preliminary heart-rate comparison, but it must not be presented as ground-truth PPG systolic-peak annotations.

The PPG systolic peaks must be detected from a selected PPG channel. The ECG R peaks occur at a different physiological event and have a pulse arrival delay relative to the peripheral PPG pulse. For this reason, compare ECG-derived and PPG-derived heart-rate series for the initial evaluation; do not count ECG R peaks as direct PPG systolic-peak ground truth. A direct evaluation of PPG systolic-peak detection requires appropriate PPG annotations or a separately justified reference-labeling procedure.

## Selected PPG channel

The initial MATLAB script uses pleth_2 as a provisional PPG channel. The PhysioNet page contains conflicting wavelength mappings for pleth_1/pleth_2 and pleth_4/pleth_5 (the hardware description and channel list disagree). Until this is resolved, refer to channels by their exact column names only and inspect all six channels before selecting a final one. The channel is configurable in matlab/main.m.

## Local file location

Place the downloaded CSV at:

data/raw/s1_sit.csv

The CSV has been committed to this repository at [raw/s1_sit.csv](raw/s1_sit.csv). The commit was pushed to the `main` branch. Redistribution must comply with the dataset's ODbL v1.0 license and attribution requirements.

## Required visualization

- Plot the PPG waveform against time in seconds.
- Plot ECG separately and mark its reference R peaks.
- Keep ECG R-peak annotations visually distinct from any PPG peaks detected by the algorithm.
- Allow the PPG channel to be changed.

## Citation

Mehrgardt, P., Khushi, M., Poon, S., & Withana, A. (2022). *Pulse Transit Time PPG Dataset* (version 1.1.0). PhysioNet. https://doi.org/10.13026/jpan-6n92