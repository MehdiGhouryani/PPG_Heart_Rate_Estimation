# Project Scope

## Project title

PPG-Based Heart Rate Estimation Using MATLAB

## Objective

Load a PPG recording, display it against time in seconds, detect systolic peaks using the selected paper method, calculate beat-to-beat intervals and BPM, and evaluate results only against suitable reference data.

## Required workflow

1. **Dataset:** load PPG and available reference channels; validate the record; plot PPG against a sample-derived time axis in seconds.
2. **Algorithm:** implement the Event-Related Moving Averages with Dynamic Threshold method from Elgendi et al. (2013), with its steps and parameters documented in ALGORITHM.md.
3. **Evaluation:** calculate PPG-derived BPM and compare it with a valid reference at the same level. Report peak-detection metrics only when true PPG systolic-peak annotations are available.

## Dataset and evaluation decision

The starter record is s1_sit.csv from the PhysioNet Pulse Transit Time PPG Dataset. It contains six PPG channels, ECG, and an annotation column named peaks. The latter marks **ECG R peaks**, not PPG systolic peaks.

Accordingly, ECG R-R intervals may be used for a preliminary heart-rate-level comparison with PPG P-P intervals. They must not be used as PPG peak labels for TP/FP/FN, Sensitivity, or Positive Predictivity. A direct PPG peak evaluation requires PPG annotations or a separately justified labeling protocol.

## Report outline

1. Introduction and objective
2. PPG signal and dataset
3. Reference detection algorithm
4. MATLAB implementation, flowchart, and results
5. Evaluation, limitations, and conclusion
6. References

## Scope exclusions

No GUI, App Designer, mobile/web application, machine learning, or broad multi-dataset benchmark is planned unless the supervisor explicitly requests it.

## References

- Mehrgardt et al. (2022), [Pulse Transit Time PPG Dataset](https://doi.org/10.13026/jpan-6n92).
- Elgendi et al. (2013), [Systolic Peak Detection](https://doi.org/10.1371/journal.pone.0076585).
