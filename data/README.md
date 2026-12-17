# Dataset

## Source

Pulse Transit Time PPG Dataset, PhysioNet v1.1.0: https://physionet.org/content/pulse-transit-time-ppg/1.1.0/

Citation: Mehrgardt, P., Khushi, M., Poon, S., & Withana, A. (2022). *Pulse Transit Time PPG Dataset* (version 1.1.0). https://doi.org/10.13026/jpan-6n92

License: Open Data Commons Open Database License (ODbL) v1.0. Retain attribution and comply with the dataset terms.

## Selected starter record

- File: data/raw/s1_sit.csv
- Subject/activity: subject 1, sitting
- Samples: 254,026
- Original CSV columns: 20
- Sampling frequency: 500 Hz
- Signals: six PPG channels (pleth_1–pleth_6), ECG, and auxiliary sensor channels
- Annotation column: peaks, containing ECG R-peak markers
- Observed missing values: none in the supplied record
- Sample-derived duration: approximately 508.05 seconds

## Sampling-rate note

The PhysioNet hardware overview states 1000 Hz for the MAX30101 multi-LED configuration, while the CSV channel specification lists the PPG channels at 500 Hz. The `s1_sit` WFDB header also reports 500 Hz and 254,026 samples. This MATLAB workflow uses 500 Hz for the distributed CSV record; retain this source discrepancy in the report rather than describing the sensor's hardware rate as the CSV sampling rate.

## Important interpretation

The peaks column marks **ECG R peaks**, not PPG systolic peaks. It is plotted on the ECG trace only. ECG R-R intervals can be used for a preliminary HR-level comparison, but not as PPG peak-detection ground truth.

Direct PPG peak evaluation requires PPG systolic-peak annotations or a separately justified reference-labeling procedure.

The CSV time field is date-shifted and contains a backward jump in the supplied record. MATLAB therefore derives relative time from sample index: t=(0:N-1)'/Fs.

The PhysioNet v1.1.0 page contains conflicting red/infrared assignments: its hardware description maps infrared to pleth_1/pleth_4 and red to pleth_2/pleth_5, while its channel list reverses those assignments. The project therefore retains neutral channel names and does not infer wavelengths from the page.

## Candidate external peak-validation dataset

See [docs/DATASET_SELECTION.md](../docs/DATASET_SELECTION.md) for the full dataset decision. CapnoBase is the preferred external PPG-peak benchmark, but its official rights information remains unresolved. Do not download, commit, or redistribute its files until the official terms are confirmed. The expected MAT fields are signal.pleth.y, param.samplingrate.pleth, labels.pleth.peak.x, and optional labels.pleth.artif.x. The new loader validates these fields; actual authorized files still need a full audit. CapnoBase is test-only and must not be used to train or tune the detector.

## Local path

Place the record at data/raw/s1_sit.csv. The file is already committed to this repository. The MATLAB loader reads only the six PPG channels, ECG, and ECG R-peak annotations.
