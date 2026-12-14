# Project Scope and Implementation Plan

## 1. Project definition

The detailed program analysis, dataset audit, testing strategy, and phased MATLAB implementation plan are documented in [MATLAB_IMPLEMENTATION_PLAN.md](MATLAB_IMPLEMENTATION_PLAN.md).

**Project title:** PPG-Based Heart Rate Estimation Using MATLAB

**Main objective:** estimate heart rate from PPG recordings by detecting systolic peaks, calculating the time between consecutive beats, and evaluating the detected peaks against reference annotations when available.

The work is intentionally limited to the requested MATLAB signal-processing workflow. It does not include a GUI, mobile application, machine-learning model, or unrelated features.

## 2. Required workflow

### Stage 1 — Dataset loading and visualization

1. Keep the recordings in a clearly defined local data directory.
2. Load one selected recording and its sampling frequency.
3. Load the corresponding reference annotations, if supplied with the dataset.
4. Construct the time vector from the sampling frequency: t = (0:N-1) / Fs.
5. Plot the PPG waveform with **time (seconds)** on the horizontal axis.
6. Overlay reference systolic peaks using distinct markers.
7. Allow the user to select and inspect different recordings.

The loader must be adapted to the real dataset format after the files have been inspected. Do not assume a file format or annotation convention before that inspection.

### Stage 2 — Systolic-peak detection

1. Follow the event-related moving-average method described in the reference paper.
2. Implement each processing step in the order shown in [ALGORITHM.md](ALGORITHM.md).
3. Keep the paper's parameters explicit and configurable.
4. Plot detected peaks on the original time-based signal.
5. Keep detected peaks visually distinct from reference annotations.

### Stage 3 — Heart-rate estimation and evaluation

1. Convert detected peak sample indices to times.
2. Calculate beat-to-beat intervals.
3. Convert intervals to BPM.
4. Match detected peaks to reference annotations using the paper's ±50 ms matching window.
5. Count TP, FP, and FN.
6. Calculate Sensitivity and Positive Predictivity.
7. Present the results in a compact table and signal plot.

If reference annotations are absent, peak detection and BPM calculation can still be demonstrated, but annotation-based evaluation metrics must not be reported as validated.

## 3. Heart-rate calculation

For detected peak indices p and sampling frequency Fs:

- Peak time: t_peak = (p - 1) / Fs
- Beat interval: IBI = diff(t_peak)
- Interval heart rate: HR = 60 ./ IBI BPM
- Mean heart rate for the recording: meanHR = 60 / mean(IBI) BPM

These calculations are the project's heart-rate estimation step. The reference paper primarily describes and evaluates systolic-peak detection.

## 4. Evaluation criteria

The reference paper defines:

- **TP:** a reference systolic peak matched by a detected peak.
- **FP:** a detected peak that does not match a reference peak.
- **FN:** a reference peak that was not detected.

Using one-to-one matching within ±50 ms:

- Sensitivity: SE = TP / (TP + FN)
- Positive Predictivity: +P = TP / (TP + FP)

The paper's Table 3 defines its reported overall score as the average of SE and +P. This is not the conventional classification-accuracy formula; the report must preserve the paper's definition if that score is used.

## 5. Suggested report structure

This follows the handwritten project outline:

1. **Chapter 1 — Introduction:** project motivation, PPG, and heart-rate estimation.
2. **Chapter 2 — PPG signal:** signal characteristics, recording, and relevant concepts.
3. **Chapter 3 — Detection methods:** methods for detecting heart beats/systolic peaks from PPG.
4. **Chapter 4 — MATLAB simulation:** dataset, algorithm flowchart, implementation, evaluation criteria, and results.
5. **Chapter 5 — Conclusion:** summary, limitations, and possible improvements.
6. **References**

## 6. Completion checklist

- [x] Starter CSV received and inspected locally
- [x] Starter record sampling frequency confirmed as 500 Hz; PPG channels are in arbitrary units
- [x] CSV peaks column identified as ECG R-peak annotations (not PPG systolic annotations)
- [x] Initial CSV loader and plotting script added; local MATLAB run still pending
- [ ] Signal plot uses time in seconds
- [ ] Reference annotations are overlaid correctly
- [ ] Algorithm flowchart agrees with the paper
- [ ] MATLAB implementation follows the documented steps
- [ ] Detected peaks are plotted clearly
- [ ] BPM is calculated from detected peak intervals
- [ ] TP, FP, FN, SE, and +P are calculated correctly
- [ ] Results are checked on more than one recording
- [ ] Figures and tables are ready for the report

## 7. Important scope and source notes

- The paper's core method detects systolic peaks; BPM calculation is added to meet this project's heart-rate-estimation objective.
- Although the article title uses “Acceleration Photoplethysmograms”, Method IV says it is adapted from APG/ECG methods but explicitly applies its filter and systolic-peak detector to the PPG signal. The planned implementation therefore uses the raw PPG channel, not a second derivative, unless the supervisor specifies otherwise.
- PhysioNet's dataset page gives conflicting wavelength mappings for pleth_1/pleth_2 and pleth_4/pleth_5 between its hardware description and channel list. Until verified, use neutral channel names (pleth_1 to pleth_6) rather than claiming a specific wavelength.
- The article describes a study-specific PPG-CBR dataset but does not provide a direct public download link for the signal and annotation files in the article. Dataset access remains an open prerequisite.
- The paper uses inconsistent method labels in places: the section and pseudocode call the proposed detector Method IV / Algorithm IV, while some figure and results captions say Method VI. This project identifies the method by its name, **Event-Related Moving Averages with Dynamic Threshold**, and follows Algorithm IV's pseudocode.
- The abstract and conclusion reverse the reported sensitivity and positive-predictivity values. Do not copy a headline result as a project result; use the table definitions and independently calculated metrics.


## Starter dataset decision

The supplied s1_sit.csv record is used for initial data-loading and visualization. It contains PPG channels and ECG R-peak annotations. Those annotations must not be treated as PPG systolic-peak ground truth. A valid PPG-peak evaluation requires suitable PPG annotations or a documented synchronization and matching strategy.
