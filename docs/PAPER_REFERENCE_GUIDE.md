# Reference Paper Reading and Highlight Guide

Use this guide when reviewing the original article with the supervisor. The page numbers below refer to the article's PDF pagination.

**Reference:** Elgendi et al. (2013), *Systolic Peak Detection in Acceleration Photoplethysmograms Measured from Emergency Responders in Tropical Conditions*.

[Open the original article](https://doi.org/10.1371/journal.pone.0076585)

## Passages and figures to highlight

| PDF page | Highlight / mark | Why it matters to this project |
|---|---|---|
| 2 | Figure 1: identify the systolic peak, dicrotic notch, and diastolic peak; also highlight Data Collection (367 Hz, 20-second recordings, physician-annotated systolic peaks) | Defines the waveform landmarks, sampling timeline, and reference labels needed for evaluation |
| 3 | Method IV overview and the three stages of the proposed method | Establishes the algorithm structure |
| 3 | Bandpass-filter description: zero-phase, second-order Butterworth, 0.5–8 Hz | Defines the first processing step and its parameters |
| 4 | Clipping, squaring, and the definition of the first moving average | Defines signal preparation and the systolic window |
| 5 | Second moving average, offset coefficient, and Figure 8 flowchart | Defines the heartbeat window, dynamic threshold, and high-level flow |
| 6 | Table 2, Algorithm IV pseudocode; block-width threshold; ±50 ms comparison window | Main implementation reference and peak-matching rule |
| 7 | Table 3 parameter optimization and its note | Supports the selected parameter values and explains the paper's reported overall score |
| 8–10 | Figures 10 and 11, and Table 4 | Shows how annotations, detections, false positives, and false negatives are presented |
| 10–11 | Limitations and Conclusion | Helps explain limitations and avoids overclaiming the paper's results |

## What to be ready to explain

1. Why the horizontal axis of our signal plot is time in seconds: sample indices are converted using the recording's actual sampling frequency.
2. Why annotations are loaded alongside the PPG signal: they identify reference systolic-peak locations and allow objective evaluation.
3. Why the algorithm has two moving averages: one emphasizes the systolic-peak region and the other represents the broader heartbeat region for dynamic thresholding.
4. How candidate blocks are created and how narrow blocks are rejected.
5. How a detected peak is matched to a reference annotation within ±50 ms.
6. How TP, FP, FN, Sensitivity, and Positive Predictivity are calculated.
7. How detected peak times are converted to inter-beat intervals and BPM for this project.

## Source cautions

- The article title uses “Acceleration Photoplethysmograms (APG)”, while its data-collection and proposed-method sections describe PPG recordings and systolic-peak detection. Since the project brief specifies PPG, follow the PPG input described in the method, but confirm with the supervisor if APG (the second derivative of PPG) is intended.
- The paper's proposed method is called Method IV / Algorithm IV in the section and pseudocode, but Figure 8 and some results text use Method VI. Refer to it by its full method name when presenting it.
- The abstract and conclusion reverse the sensitivity and positive-predictivity headline values. Do not quote either pair as a reproduced project result.
- The original PPG-CBR signals and physician annotations are not included in this repository. This project uses HUSM as an alternative external-validation dataset (200 Hz, 66 one-minute records), so its results are not an exact reproduction of the PPG-CBR study.
- The article's detector is a systolic-peak detection method. The BPM calculation is the additional step used here to meet the project's heart-rate-estimation objective.
