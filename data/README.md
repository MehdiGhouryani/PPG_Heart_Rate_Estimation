# Dataset and Annotations

## 1. Dataset described in the reference paper

The paper describes a study-specific heat-stress PPG dataset associated with emergency responders and refers to it as the PPG-CBR responders in tropical conditions database.

Reported characteristics:

| Item | Paper description |
|---|---|
| Participants | 40 emergency responders |
| Recordings | 160 total recordings |
| Measurement conditions | Before exercise and after exercise 1, 2, and 3 |
| Recording duration | 20 seconds per recording |
| Sampling frequency | 367 Hz |
| Reference annotations | Systolic peaks annotated by an emergency physician |
| Total beats reported | 5,071 |

The article does not provide a direct public download link for the signal and annotation files. It also notes that a generally available database of PPG signals measured in tropical or post-heat-stress conditions was not available for broader comparison.

**Status:** the original recording and annotation files have not yet been confirmed as available for this project. Do not report results on this dataset until the actual files have been obtained and inspected.

## 2. Local folder organization

Keep actual data files in this directory, separated from MATLAB source code.

Suggested organization:

~~~text
data/
├── README.md
├── raw/
│   └── original recording files
└── processed/
    └── optional prepared files
~~~

Raw recordings should not be committed to GitHub unless their redistribution rights and privacy status have been confirmed.

## 3. Signal and annotation requirements

For each recording, the project needs:

- The PPG sample vector
- Its actual sampling frequency
- A recording identifier
- Reference systolic-peak locations, when supplied

Annotation locations may be expressed as sample indices or timestamps, depending on the actual dataset. The loader must inspect and convert the real format correctly; no annotation convention is assumed at this stage.

## 4. Required visualization

- Plot the PPG waveform with **time in seconds** on the horizontal axis.
- Plot signal amplitude on the vertical axis, with the unit identified if provided by the dataset.
- Overlay reference systolic peaks using a distinct marker and legend.
- Allow different recordings to be selected and inspected.
- Later, overlay algorithm-detected peaks with a separate marker.

For N samples and a known sampling frequency Fs, the time vector is:

t = (0:N-1) / Fs

## 5. Dataset validation before implementation

- [ ] Confirm the dataset source and permission to use it.
- [ ] Inspect the actual file format.
- [ ] Confirm the signal channel and units.
- [ ] Confirm the sampling frequency for each recording.
- [ ] Identify the annotation file associated with each recording.
- [ ] Confirm whether annotations are sample indices or time values.
- [ ] Check that annotation locations fall within the recording.
- [ ] Confirm that the signal and annotation identifiers correspond.

Until these checks are complete, the loader and plotting code should not assume a particular file format.
