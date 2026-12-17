# Data

## Primary: HUSM & GMicro PPG Peak Detection

Abascal Machado, C., O. Costa, V., Augusto Prior, C., Ramos Rodrigues, C., de Albuquerque, I. M., & Schmidt Pasqualoto, A. (2023). HUSM and GMicro: PPG Peak detection. Zenodo. https://doi.org/10.5281/zenodo.8280127

Dataset paper: https://arxiv.org/abs/2312.10013 (Section II).

Source mirror: https://github.com/GMicro-uPPG/SRMAC_peak_detector/tree/dbb5157e16e1494b7f50fa14f686284b137a262d/ppg-dataset_husm

The 132 CSVs in raw/husm were imported byte-for-byte from that pinned author repository (30,277,524 bytes). The upstream MIT license notice is retained at raw/husm/LICENSE. The author paper describes the dataset as openly available for research; the separate Zenodo data-specific license text was not independently visible during verification. Retain the original attribution and do not infer a separate Zenodo license.

## Structure

- 22 participants: 11 healthy (health) and 11 with cardiopulmonary conditions (dpoc).
- Three phases per participant: rest, balke (treadmill), recovery.
- 66 records, approximately 60 seconds each, sampled at 200 Hz.
- Published total: 6572 manual systolic peak annotations, annotated by one researcher and audited by another.
- Each record directory contains ppg.csv (REDsignal, IRsignal) and beats.csv (peakx, peaky).
- The author's read_datasets.py uses 1 - IRsignal as the detector input. peakx is a zero-based sample position; MATLAB uses peakx + 1. Plot time as (index - 1)/200. peaky is preserved but not used to recalculate ground-truth positions. The loader sorts out-of-order annotation rows by peakx, preserving the paired amplitudes; duplicate or out-of-range indices are rejected. At least one upstream record has unsorted rows. No raw CSV is edited.

No ground-truth label is derived from our algorithm. No record is removed on the basis of its score.

## Legacy starter

raw/s1_sit.csv is the PhysioNet Pulse Transit Time PPG Dataset v1.1.0, ODbL 1.0: https://doi.org/10.13026/jpan-6n92. It contains six PPG channels and ECG at 500 Hz; its peaks column is ECG R-peak ground truth, not PPG peak ground truth. Kept for the earlier HR-only diagnostic script, not the primary evaluation.
