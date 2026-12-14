# Event-Related Moving-Average Detector

## Source and scope

Primary source: Elgendi et al. (2013), Method IV and Table 2, Algorithm IV: https://doi.org/10.1371/journal.pone.0076585

The paper's method section and pseudocode call this **Method IV / Algorithm IV**. Figure 8 and parts of the results discussion label it Method VI; this is an inconsistency in the article. This project identifies the method by its full name.

## Verified processing sequence

1. Apply a zero-phase Butterworth bandpass to the input PPG (0.5–8 Hz).
2. Clip the filtered signal at zero: \(z[n]=\max(s[n],0)\).
3. Square the clipped signal: \(q[n]=z[n]^2\).
4. Compute centered moving averages of \(q[n]\):
   - \(MA_{peak}\), using the systolic-duration window \(W_1=111\) ms.
   - \(MA_{beat}\), using the beat-duration window \(W_2=667\) ms.
5. For each recording, compute \(\bar q=\operatorname{mean}(q)\) and \(\alpha=\beta\bar q\), with \(\beta=0.02\). For the longer starter record, the implementation estimates this mean separately within each near-20-second core segment.
6. Form the dynamic threshold \(THR_1[n]=MA_{beat}[n]+\alpha\).
7. Mark samples for which \(MA_{peak}[n]>THR_1[n]\), then group consecutive marked samples into blocks.
8. Set \(THR_2=W_1\). Accept a block when its width is greater than or equal to \(W_1\); reject narrower blocks.
9. For each accepted block, select the index of the maximum absolute filtered-PPG amplitude within that block, following the paper's final peak-localization instruction. The squared, clipped signal is used for candidate-block generation; the filtered waveform is used to locate the systolic maximum.
10. Return the detected systolic-peak sample indices.

## Long-record adaptation

The original study evaluated 20-second PPG recordings. The supplied starter record is approximately 508 seconds, so the implementation calculates the offset \(\alpha=\beta\bar q\) independently over near-equal core segments targeted at 20 seconds rather than calculating one mean over the entire long record. The record is evenly partitioned to avoid an unusually short final segment. Centered moving averages are calculated once across the full continuous record, and candidate blocks are formed globally; only the offset changes between core segments. This avoids artificial moving-average edges and duplicate detections at segment boundaries. This is a documented long-record adaptation; the per-segment thresholding is not a separate parameter optimization.

The sequence above follows the article's Method IV text and Table 2 pseudocode (PDF pages 3–6). The moving-average equations are centered windows. The block width is counted inclusively as end - start + 1.

## Parameters and conversion for the supplied record

| Parameter | Paper setting | MATLAB setting |
|---|---:|---:|
| Sampling frequency | 367 Hz in paper dataset | 500 Hz in selected PhysioNet record |
| Bandpass | 0.5–8 Hz | 0.5–8 Hz |
| Butterworth order | Second-order, zero-phase | Second-order Butterworth design via butter(2,...) + filtfilt |
| W1 | 111 ms | 55 samples |
| W2 | 667 ms | 333 samples |
| beta | 0.02 | 0.02 |
| Block acceptance | width >= W1 | inclusive sample width >= 55 |

The window lengths are recalculated from duration and the actual sampling frequency, then rounded to the nearest odd number. At 500 Hz, the exact products are 55.5 and 333.5 samples; ties are resolved toward the lower odd value (55 and 333). The paper's 367 Hz sample counts must not be reused.

**Filter-order note:** the paper says “second-order Butterworth” but does not publish filter coefficients. This implementation uses MATLAB butter(2,...,'bandpass'), the conventional MATLAB design-order interpretation; MATLAB's bandpass transformation doubles the lowpass prototype order, so the realized transfer function is fourth order. filtfilt applies it with zero phase. This is an explicit implementation convention, not a claim that the paper published these exact coefficients. If the supervisor intends a strictly second-order realized transfer function, the order interpretation should be confirmed before final reporting.

## Heart-rate calculation

For detected peak indices p and sampling frequency Fs:

\[
t_p=(p-1)/F_s,\qquad IBI=\operatorname{diff}(t_p),\qquad HR=60/IBI.
\]

The project also reports \(60/\operatorname{mean}(IBI)\) and the median interval BPM. These are project-level heart-rate outputs; the cited paper focuses on systolic-peak detection.

## Evaluation and annotation limits

The paper compares detected PPG systolic peaks with physician-annotated PPG systolic peaks using a ±50 ms matching range. It defines:

- \(SE=TP/(TP+FN)\)
- \(+P=TP/(TP+FP)\)
- Table 3's overall score is the average of SE and +P, not conventional classification accuracy.

The supplied s1_sit.csv annotation column marks **ECG R peaks**, not PPG systolic peaks. Consequently:

- ECG R peaks are plotted on the ECG trace only.
- ECG R-R intervals may be compared with PPG P-P intervals at the heart-rate/window level.
- ECG R peaks are not used as PPG peak ground truth; no PPG peak-level TP, FP, FN, SE, or +P is claimed.

## Peak-level evaluation implementation

`matlab/functions/evaluatePeakDetection.m` performs sorted one-to-one matching between detected and reference PPG peak indices using a configurable time tolerance. It reports TP, FP, FN, Sensitivity, Positive Predictivity, mean absolute timing error, and the paper's combined score \((SE + +P)/2\). The matching is one-to-one so one reference pulse cannot validate multiple detections. The function is covered by synthetic unit tests. It must only be used with true PPG systolic-peak annotations; the starter dataset's `peaks` field contains ECG R peaks and is not passed to this function.

## External validation option

The current Pulse Transit Time starter record does not contain PPG systolic-peak labels, so it cannot support peak-level SE or +P. CapnoBase IEEE TBME Respiratory Rate Benchmark is a candidate held-out validation set: its 42 eight-minute records include expert-labelled PPG pulse peaks. Its dataset description says it should not be used for training or parameter tuning. Confirm access and usage terms before adding it; if approved, evaluate the fixed paper parameters only and report SE, +P, and the paper's combined score using one-to-one matching within ±50 ms. Sources: https://doi.org/10.5683/SP2/NLB8IT and https://datasetcatalog.nlm.nih.gov/dataset?q=0000127980.

## Paper locations

- Data collection and original study labels: PDF p. 2.
- Method IV and filter/clipping/squaring: PDF pp. 3–4.
- Moving-average definitions and dynamic threshold: PDF pp. 4–5.
- Block rejection, peak selection, Table 2 pseudocode, and ±50 ms comparison: PDF p. 6.
- Parameter optimization: Table 3, PDF p. 7.
- Results and limitations: PDF pp. 8–11.
