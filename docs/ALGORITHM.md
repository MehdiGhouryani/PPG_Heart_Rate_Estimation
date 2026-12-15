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

## Project flowchart

```mermaid
flowchart TD
    A([Start]) --> B[Load CSV from data/raw]
    B --> C[Validate six PPG channels, ECG and annotations]
    C --> D[Build time axis: t = (0:N-1)/Fs]
    D --> E[Plot PPG channels against time in seconds]
    E --> F[Select PPG channel]
    F --> G[Zero-phase Butterworth bandpass: 0.5–8 Hz, order 2]
    G --> H[Clip negative values and square]
    H --> I[Centered moving averages: W1=111 ms, W2=667 ms]
    I --> J[Estimate alpha = 0.02 × mean squared signal]
    J --> K[Dynamic threshold: THR1 = MAbeat + alpha]
    K --> L[Create contiguous blocks where MApeak > THR1]
    L --> M{Block width >= W1?}
    M -- No --> N[Reject block]
    M -- Yes --> O[Select max absolute filtered PPG in block]
    N --> P[Collect detected peak indices]
    O --> P
    P --> Q[Convert peak times to IBI and BPM]
    Q --> R{True PPG peak labels available?}
    R -- Yes --> S[One-to-one matching within ±50 ms]
    S --> T[Calculate TP, FP, FN, SE, +P and paper score]
    R -- No --> U[If ECG R labels exist, compare HR only]
    U --> V[Report HR MAE, RMSE and bias; no PPG peak scores]
    T --> W[Export figures, tables and MAT results]
    V --> W
    W --> X([End])
```

## Long-record adaptation

The original study evaluated 20-second PPG recordings. The supplied starter record is approximately 508 seconds, so the implementation calculates the offset \(\alpha=\beta\bar q\) independently over near-equal core segments targeted at 20 seconds rather than calculating one mean over the entire long record. The record is evenly partitioned to avoid an unusually short final segment. Centered moving averages are calculated once across the full continuous record using full windows only; incomplete windows at the record edges are set to NaN and cannot create candidates. Candidate blocks are formed globally; only the offset changes between core segments. This avoids shortened edge windows and duplicate detections at segment boundaries. This is a documented long-record adaptation; the per-segment thresholding is not a separate parameter optimization.

The sequence above follows the article's Method IV text and Table 2 pseudocode (PDF pages 3–6). The moving-average equations are centered windows. The block width is counted inclusively as end - start + 1.

## Parameters and conversion for the supplied record

| Parameter | Paper setting | MATLAB setting |
|---|---:|---:|
| Sampling frequency | 367 Hz in paper dataset | 500 Hz in selected PhysioNet record |
| Bandpass | 0.5–8 Hz | 0.5–8 Hz |
| Butterworth order | Second-order, zero-phase | Second-order Butterworth bandpass via butter(1,...,'bandpass') + filtfilt |
| W1 | 111 ms | 55 samples |
| W2 | 667 ms | 333 samples |
| beta | 0.02 | 0.02 |
| Block acceptance | width >= W1 | inclusive sample width >= 55 |

The window lengths are recalculated from duration and the actual sampling frequency, then rounded to the nearest odd number. At 500 Hz, the exact products are 55.5 and 333.5 samples; ties are resolved toward the lower odd value (55 and 333). The paper's 367 Hz sample counts must not be reused.

**Filter-order note:** the article specifies a second-order Butterworth bandpass but does not publish coefficients. MATLAB doubles the prototype order for bandpass designs, so `butter(1,...,'bandpass')` produces a second-order designed transfer function. `filtfilt` applies it forward and backward to obtain zero-phase output.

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

## Source-text ambiguities to preserve

- Table 2, line 21 says to select the “max. value” within an accepted block, while the prose immediately after Table 2 explicitly says to find the **maximum absolute value**. The MATLAB implementation follows the prose and uses `max(abs(filtered(block)))`; this interpretation is documented rather than silently treating the pseudocode wording as identical.
- The Abstract reports 99.84% Sensitivity and 99.89% Positive Predictivity, while the Conclusion reports 99.89% Sensitivity and 99.84% Positive Predictivity. Table 4 reports condition-specific results, and Table 3 reports the parameter-optimization phase. These figures describe different summaries and must not be merged into a single claimed target without reconciling the paper's tables and raw counts.
- The paper calls the method Method IV / Algorithm IV in the section and pseudocode, but Figure 8 and some result captions call it Method VI. Use the full method name when presenting it.

## Peak-level evaluation implementation

`matlab/functions/evaluatePeakDetection.m` performs sorted one-to-one matching between detected and reference PPG peak indices using a configurable time tolerance. It reports TP, FP, FN, Sensitivity, Positive Predictivity, mean absolute timing error, and the paper's combined score \((SE + +P)/2\). The matching is one-to-one so one reference pulse cannot validate multiple detections. The function is covered by synthetic unit tests. It must only be used with true PPG systolic-peak annotations; the starter dataset's `peaks` field contains ECG R peaks and is not passed to this function.

## External validation option

The current Pulse Transit Time starter record does not contain PPG systolic-peak labels, so it cannot support peak-level SE or +P. CapnoBase IEEE TBME Respiratory Rate Benchmark is a candidate held-out validation set: its 42 eight-minute records include expert-labelled PPG pulse peaks. Its dataset description says it should not be used for training or parameter tuning. Confirm access and usage terms before adding it; if approved, evaluate the fixed paper parameters only and report SE, +P, and the paper's combined score using one-to-one matching within ±50 ms. Sources: https://doi.org/10.5683/SP2/NLB8IT and https://datasetcatalog.nlm.nih.gov/dataset?q=0000127980.

## External benchmark protocol

CapnoBase IEEE TBME RR Benchmark is a candidate **held-out test set**: its repository description reports 42 eight-minute PPG recordings with expert pulse-peak labels and explicitly says not to train or tune on the benchmark. The NLM catalog reports that rights information is not provided and directs users to contact the repository owner. Do not download, commit, or redistribute its files until the repository's access and usage terms are confirmed.

Before implementing an importer, inspect the authorized files and record the actual PPG sampling rate, signal field names, annotation field names, units, index base, and missing/artifact conventions. Do not infer these from secondary examples. Preserve the original sample indices and convert annotation times only after the sample rate is verified.

Evaluation protocol once access is approved:

1. Freeze the paper parameters before reading benchmark scores: 0.5–8 Hz, second-order zero-phase Butterworth, W1=111 ms, W2=667 ms, beta=0.02, and ±50 ms one-to-one matching.
2. Treat the 42 eight-minute records as test-only; no parameter search, per-record threshold tuning, or manual score-driven changes.
3. Because the paper used 20-second records, define the segmentation protocol before scoring. Process fixed 20-second windows independently, preserve each window's original offset, and document any incomplete final window. Do not silently reuse the current long-record alpha adaptation as if it were identical to the paper's original 20-second recording protocol.
4. Report pooled TP/FP/FN, Sensitivity, Positive Predictivity, the paper's combined score, and timing error. Also report per-record distributions so a few long/easy records cannot hide failures.
5. Report all 42 records and the 13-adult subset separately. The dataset includes 29 pediatric and 13 adult cases, so its population differs from the paper's 40 healthy adult emergency responders.
6. State explicitly that this is external validation on a different clinical population, not an exact reproduction of the paper's original experiment or headline score.

Sources: [NLM Dataset Catalog](https://datasetcatalog.nlm.nih.gov/dataset?q=0000127980), [CapnoBase dataset description](https://peterhcharlton.github.io/RRest/capnobase_dataset.html), [published study describing the 29 pediatric / 13 adult cohort](https://pmc.ncbi.nlm.nih.gov/articles/PMC10604201/).

## Paper locations

- Data collection and original study labels: PDF p. 2.
- Method IV and filter/clipping/squaring: PDF pp. 3–4.
- Moving-average definitions and dynamic threshold: PDF pp. 4–5.
- Block rejection, peak selection, Table 2 pseudocode, and ±50 ms comparison: PDF p. 6.
- Parameter optimization: Table 3, PDF p. 7.
- Results and limitations: PDF pp. 8–11.
