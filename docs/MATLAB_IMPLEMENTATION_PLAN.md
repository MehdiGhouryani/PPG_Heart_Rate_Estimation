# MATLAB Program Analysis and Implementation Plan

## 1. Purpose

Build a small, understandable MATLAB program that loads a PPG recording, displays it against a time axis in seconds, detects systolic peaks, estimates heart rate in BPM, and evaluates the result as far as the available reference annotations legitimately allow.

The program should directly address the supervisor's three required parts:

1. Dataset loading and visualization.
2. A step-by-step algorithm based on the reference paper.
3. Evaluation using appropriate reference annotations and clearly defined metrics.

The scope is deliberately limited. No GUI, machine learning, mobile application, or unrelated feature is planned.

## 2. Source-based dataset audit

The selected starter record is `data/raw/s1_sit.csv`, from the open-access [Pulse Transit Time PPG Dataset, PhysioNet v1.1.0](https://physionet.org/content/pulse-transit-time-ppg/1.1.0/).

The dataset documentation describes 22 healthy participants and 66 recordings across sitting, walking, and running activities. The PPG and ECG channels are sampled at 500 Hz. The CSV contains six PPG channels, ECG, an ECG R-peak annotation column, and auxiliary sensor channels.

### Inspection of the supplied CSV

| Property | Observed value |
|---|---:|
| Record | s1_sit |
| Rows | 254,026 |
| Columns | 20 |
| PPG channels | pleth_1 to pleth_6 |
| ECG channel | ecg |
| Annotation column | peaks |
| Marked ECG R peaks | 613 |
| Missing values | 0 |
| Sampling frequency | 500 Hz |
| Sample-derived duration | 508.05 seconds |
| Approximate file size | 39.8 MB |

### PPG channel mapping from the dataset documentation

| Column | Sensor / wavelength | Location |
|---|---|---|
| pleth_1 to pleth_6 | Six PPG streams from two finger locations and multiple wavelengths | Exact wavelength mapping must be verified before assigning channel names |

The signal amplitudes are in arbitrary units. The initial script may inspect `pleth_2` as a provisional channel label only. The PhysioNet page contains conflicting wavelength mappings: its hardware description assigns infrared to pleth_1/pleth_4 and red to pleth_2/pleth_5, while its channel-description list assigns red to pleth_1/pleth_4 and infrared to pleth_2/pleth_5. Therefore, do not label a channel as red or infrared in project outputs until this inconsistency is resolved. Inspect all six waveforms and retain neutral channel names meanwhile.

### Important time-axis finding

The CSV `time` field is date-shifted, as described by PhysioNet. In the supplied file, there is also one backward timestamp jump even though the sample-to-sample intervals otherwise remain approximately 2 ms.

Therefore, the MATLAB program must **not** use the CSV datetime column directly as its plotting axis. For this record, build a monotonic relative time vector from sample index and the documented sampling frequency:

`t = (0:N-1)' / Fs`

with `Fs = 500 Hz`. This produces the correct relative sample timeline for plotting and interval calculations.

## 3. Critical annotation limitation

The CSV `peaks` column identifies **ECG R peaks** (1 = annotated R peak, 0 = otherwise). It does not identify systolic peaks in the PPG waveform.

Consequences:

- The annotations can be plotted on the ECG trace.
- ECG R-R intervals can provide an ECG-derived reference heart-rate series.
- The ECG annotations must not be overlaid on PPG as if they were PPG systolic-peak locations.
- They must not be used directly to calculate PPG peak-detection TP, FP, FN, Sensitivity, or Positive Predictivity with the same peak-matching tolerance. The ECG R peak and peripheral PPG systolic peak are different physiological events and have a pulse arrival delay.

A defensible first evaluation on this record is to compare heart-rate estimates derived from ECG R-R intervals and PPG P-P intervals over corresponding time windows. This is a heart-rate-level comparison, not a ground-truth evaluation of individual PPG systolic-peak detections.

A true PPG peak-detection evaluation requires PPG systolic-peak annotations or a separately justified reference-labeling procedure. The project must state this limitation clearly.

## 4. Reference algorithm audit before implementation

The initial candidate method is the Event-Related Moving Averages method with a dynamic threshold described in Elgendi et al. (2013).

The existing [algorithm notes](ALGORITHM.md) are a starting extraction, not yet a verified implementation specification. Before coding the detector, re-check the article's method text, Figure 8, Algorithm IV pseudocode, parameter tables, and evaluation definitions side by side.

Items to resolve from the paper before implementation:

- Exact definitions and order of the two moving-average signals.
- Whether the final maximum in each accepted block is selected from the original filtered PPG or another signal.
- Exact block-width comparison and boundary behavior.
- Exact rounding of the 111 ms and 667 ms windows for the actual 500 Hz record.
- Preserve the paper's distinction: Method IV is described as adapted from methods for APG and ECG, but the paper explicitly applies the bandpass filter to the PPG signal and uses PPG as the detector input. Do not take a second derivative merely because APG appears in the article title; the method section must govern the implementation.
- Whether the article's ±50 ms matching rule is appropriate for the PPG reference available in this project. It cannot be applied to ECG R peaks as if they were PPG peak labels.

The paper's reported parameter values (second-order zero-phase Butterworth bandpass 0.5–8 Hz, W1 = 111 ms, W2 = 667 ms, offset coefficient 0.02) should be recorded as paper settings. For the 500 Hz dataset, sample-window lengths must be derived from milliseconds and the chosen odd-length rounding rule; do not copy sample counts from the paper's 367 Hz recordings.

PhysioNet notes that its sensor signals are unfiltered and discusses a 0.75–5 Hz bandpass as one possible conversion approach. This is dataset guidance, not a replacement for the paper's method. If preprocessing choices are compared, keep the paper's settings as the primary reproduction and label any alternative as a separate experiment.

## 5. Proposed program structure

Keep the first version script-based and small:

```text
matlab/
├── main.m
└── functions/
    ├── loadPPGRecord.m
    ├── plotPPGRecord.m
    ├── preprocessPPG.m
    ├── detectSystolicPeaks.m
    ├── estimateHeartRate.m
    └── compareHeartRate.m
```

Responsibilities:

- `main.m`: configuration, execution order, and summary output.
- `loadPPGRecord.m`: validate file, read only required columns, and return PPG, ECG, ECG R-peak markers, Fs, and metadata.
- `plotPPGRecord.m`: show selected PPG channel against relative time; show ECG and its R peaks in a separate axes; allow a time segment to be inspected.
- `preprocessPPG.m`: implement the documented filtering and intermediate signals, with parameters explicit.
- `detectSystolicPeaks.m`: implement the paper's verified peak-detection steps and return sample indices.
- `estimateHeartRate.m`: convert peak indices to times, calculate inter-beat intervals and BPM, and summarize robustly.
- `compareHeartRate.m`: compare ECG-derived and PPG-derived heart-rate series over aligned windows; do not claim individual PPG peak-detection accuracy without PPG labels.

If the implementation remains clearer as fewer files, combine related helper functions rather than creating unnecessary abstractions.

## 6. Implementation phases and acceptance criteria

### Phase 0 — Analysis and design

- [x] Inspect the selected CSV structure and missing values.
- [x] Confirm 500 Hz PPG/ECG sampling frequency from dataset documentation.
- [x] Identify all six PPG channels.
- [x] Identify `peaks` as ECG R-peak annotations.
- [x] Identify the date-shifted/non-monotonic timestamp issue and specify a sample-derived time axis.
- [ ] Verify the paper's detector details against the original article before coding.
- [ ] Confirm with the supervisor whether the intended signal is PPG or APG if the distinction matters to the assignment.

**Exit condition:** dataset assumptions, signal channel, algorithm steps, and evaluation limitations are documented.

### Phase 1 — Data loading and visualization

- [ ] Load the local CSV from the repository's `data/raw` directory.
- [ ] Validate required columns, numeric values, missing values, and record length.
- [ ] Allow selection of `pleth_1` through `pleth_6`.
- [ ] Use `t = (0:N-1)/Fs` for the x-axis, labeled “Time (seconds)”.
- [ ] Display a full-record overview and a selectable/adjustable short time segment.
- [ ] Plot ECG separately and mark its R peaks on the ECG trace only.
- [ ] Print a compact record summary.

**Exit condition:** a user can select a PPG channel and time segment, and the plots have correct time units and clearly labeled signals/annotations.

### Phase 2 — Preprocessing and signal inspection

- [ ] Plot raw and processed PPG for the same time segment.
- [ ] Inspect baseline drift, pulse morphology, clipping, and motion artifacts.
- [ ] Implement the verified reference filter and intermediate signals.
- [ ] Keep parameters in one configuration section.
- [ ] Confirm filtering does not silently change the time alignment or sample count.

**Exit condition:** each preprocessing step can be explained and its output visualized.

### Phase 3 — Systolic-peak detection

- [ ] Finalize the paper-to-code mapping and detailed flowchart.
- [ ] Implement the event-related moving-average detector.
- [ ] Return peak sample indices and peak times.
- [ ] Overlay detected PPG peaks on the original PPG waveform.
- [ ] Check representative segments manually for missed and extra peaks.

**Exit condition:** detections are visible and traceable to each step of the documented algorithm.

### Phase 4 — Heart-rate estimation and evaluation

- [ ] Calculate PPG inter-beat intervals and BPM.
- [ ] Calculate ECG R-R-based reference BPM.
- [ ] Compare both HR series over aligned windows and report error metrics such as MAE and RMSE.
- [ ] Keep heart-rate comparison separate from individual PPG peak-detection metrics.
- [ ] Add TP, FP, FN, Sensitivity, and Positive Predictivity only if valid PPG systolic-peak reference labels become available.

**Exit condition:** every reported metric has a valid reference, a stated unit, and a reproducible formula.

### Phase 5 — Verification and report outputs

- [ ] Run the complete workflow on the supplied record.
- [ ] Test at least one additional record if one becomes available.
- [ ] Save clear figures and a compact results table.
- [ ] Document limitations and the exact dataset citation.
- [ ] Prepare the flowchart and article page references for the supervisor meeting.

**Exit condition:** the project can be run from the repository root and its outputs can be explained step by step.

## 7. Testing strategy

- File-path test: missing file produces a clear actionable error.
- Column test: missing required columns produce a clear error.
- Time-axis test: time starts at zero, is strictly increasing, and ends at `(N-1)/Fs`.
- Channel-selection test: all six PPG channels can be selected.
- Annotation test: ECG R markers appear on ECG only.
- Peak-index test: detected indices are within signal bounds and strictly increasing.
- Heart-rate test: known synthetic peak intervals produce the expected BPM.
- Evaluation test: HR comparison uses aligned time windows and does not mislabel ECG peaks as PPG peaks.

## 8. Scope controls

Included:

- MATLAB script-based workflow.
- One selected PhysioNet CSV record for initial development.
- PPG visualization and systolic-peak detection.
- BPM calculation.
- Honest comparison with ECG-derived reference heart rate.
- Clear plots, metrics, and documentation.

Not included unless specifically required:

- GUI or App Designer interface.
- Machine learning or deep learning.
- Mobile/web application.
- Large-scale multi-dataset benchmarking.
- Claims of PPG peak-detection accuracy without PPG reference annotations.

## 9. References

1. Mehrgardt, P., Khushi, M., Poon, S., & Withana, A. (2022). *Pulse Transit Time PPG Dataset* (version 1.1.0). PhysioNet. https://doi.org/10.13026/jpan-6n92
2. Elgendi, M., Norton, I., Brearley, M., Abbott, D., & Schuurmans, D. (2013). *Systolic Peak Detection in Acceleration Photoplethysmograms Measured from Emergency Responders in Tropical Conditions*. PLOS ONE, 8(10), e76585. https://doi.org/10.1371/journal.pone.0076585
