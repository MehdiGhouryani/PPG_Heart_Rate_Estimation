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

CapnoBase IEEE TBME Respiratory Rate Benchmark (DOI: https://doi.org/10.5683/SP2/NLB8IT) contains 42 eight-minute ECG/PPG/capnography recordings. Expert PPG pulse-peak labels are described in the dataset catalog; the individual MAT-file fields must be inspected before building an importer. The public MATLAB collator imports `signal.pleth.y` and `param.samplingrate.pleth`, and maps ECG R peaks from `labels.ecg.peak.x`. It explicitly states that PPG peak annotations are additional variables not imported into its combined output. The individual files are described as `*_8min.mat`; the exact PPG-label field path remains unverified and must be inspected in an authorized original MAT file. The optional `matlab/functions/inspectCapnoBaseFile.m` helper inventories nested fields and reports the per-record PPG sampling rate without assigning meaning to candidate annotation fields. A later PPG-beat dataset guide also identifies manual beat annotations, but their signal association must be verified from the MAT files.

**Sampling rate:** literature reports original PPG acquisition at 100 Hz and upsampling to 300 Hz in the benchmark files. Use the per-record MATLAB metadata (`param.samplingrate.pleth`) and actual sample count; do not hardcode either rate.

**Access/rights:** the NLM catalog says rights information is not provided and directs users to contact the repository owner. A third-party dataset index labels the terms as custom. The CC BY 4.0 notice on the PPG-beats documentation website applies to that documentation and does not establish the dataset license. Confirm the official Borealis terms before downloading, committing, or redistributing data. Keep the benchmark test-only; its description says not to train or tune on it.

Sources: https://datasetcatalog.nlm.nih.gov/dataset?q=0000127980, https://peterhcharlton.github.io/RRest/capnobase_dataset.html, https://ppg-beats.readthedocs.io/en/stable/datasets/capnobase/, https://raw.githubusercontent.com/peterhcharlton/info/master/collating_datasets/collate_capnobase_dataset.m, and https://doi.org/10.5683/SP2/NLB8IT.

## Local path

Place the record at data/raw/s1_sit.csv. The file is already committed to this repository. The MATLAB loader reads only the six PPG channels, ECG, and ECG R-peak annotations.
