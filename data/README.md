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

The time field is date-shifted. For consistent signal plots, derive relative time from the sample index and the documented 500 Hz sampling frequency:

t = (0:N-1) / 500

This avoids relying on date/time strings as the plotting axis.

## Important annotation limitation

The CSV peaks column marks **ECG R peaks**, not systolic peaks in the PPG waveform. It can be used as an ECG-based reference for a preliminary heart-rate comparison, but it must not be presented as ground-truth PPG systolic-peak annotations.

The PPG systolic peaks must be detected from a selected PPG channel. A direct evaluation of PPG systolic-peak detection requires appropriate PPG annotations or a carefully documented ECG-to-PPG timing/matching procedure.

## Selected PPG channel

The initial MATLAB script uses pleth_2 (infrared PPG at the distal finger site) as the default channel. The channel is configurable in matlab/main.m; other PPG channels can be selected for visual inspection.

## Local file location

Place the downloaded CSV at:

data/raw/s1_sit.csv

The CSV has been received and inspected in this conversation, but the 39.8 MB binary file has not yet been committed to GitHub. The available GitHub connection can create and update text files but does not provide a binary-file upload operation. The file can be added with a normal git clone/add/commit/push workflow; it is below GitHub's 100 MB single-file limit. Redistribution must comply with the dataset's ODbL v1.0 license and attribution requirements.

## Required visualization

- Plot the PPG waveform against time in seconds.
- Plot ECG separately and mark its reference R peaks.
- Keep ECG R-peak annotations visually distinct from any PPG peaks detected by the algorithm.
- Allow the PPG channel to be changed.

## Citation

Mehrgardt, P., Khushi, M., Poon, S., & Withana, A. (2022). *Pulse Transit Time PPG Dataset* (version 1.1.0). PhysioNet. https://doi.org/10.13026/jpan-6n92