# Project status

**Goal:** detect PPG systolic peaks using Elgendi (2013), estimate pulse rate, and evaluate against manual PPG annotations. Keep the MATLAB project simple and aligned with the supervisor's three stages: data, algorithm, evaluation.

| Stage | Status |
|---|---|
| HUSM selection and source audit | Complete |
| Dataset transfer | 66 signal CSVs + 66 annotation CSVs; all 132 Git blob hashes match the pinned upstream |
| Data loader, time axis, selectable record | Implemented |
| Elgendi detector and reference matching | Implemented; fixed paper parameters |
| Batch evaluation and annotated plots | Implemented; real-data CI pending |
| Supervisor report | Pending verified real-data results |

## Decisions

- HUSM is the primary dataset: 22 subjects, 66 approximately 60-second records, 200 Hz, published 6572 manual PPG peak labels. See data/README.md.
- Use the author's IR polarity convention (1 - IRsignal) and convert zero-based peakx to MATLAB indices.
- Process each complete HUSM record independently with one alpha calculated from that record. The original paper used 20-second records; this is an external validation on longer records, not an exact reproduction.
- Keep all peaks in scoring, including record edges; do not tune parameters or exclude noisy records based on results.
- ECG is not used as PPG reference. CapnoBase is optional legacy work, not a dependency.
- Keep the original PhysioNet starter dataset and script for reproducibility.

## Verification

- Dataset import: [commit a048110](https://github.com/MehdiGhouryani/PPG_Heart_Rate_Estimation/commit/a048110789fa2bfd5a5a8f5d361a57368921f519), 132/132 matching source hashes.
- HUSM code: [commit 689f77b](https://github.com/MehdiGhouryani/PPG_Heart_Rate_Estimation/commit/689f77b64533cb82614fb9ea39ef3e69b8c23093).
- First HUSM CI run 50079901799 found a source annotation file with nonchronological rows. Fixed by sorting labels and paired amplitudes in memory (commit 920fea2); raw CSVs remain unchanged.
- Current HUSM analysis: [CI run 50080461316](https://github.com/MehdiGhouryani/PPG_Heart_Rate_Estimation/actions/runs/50080461316), in progress; no verified numerical result yet.

## Next steps

Verify all 66 records in CI, inspect plots and error distribution, then prepare the supervisor's presentation and final report. Do not claim exact paper reproduction or clinical validation.
