# Elgendi event-related moving-average detector

Original source: Elgendi et al. (2013), Method IV / Algorithm IV, Table 2: https://doi.org/10.1371/journal.pone.0076585

## Detailed flowchart

~~~mermaid
flowchart TD
    A[Load PPG and manual peak CSV] --> B[IR polarity: 1 minus raw IR]
    B --> C[Convert zero-based labels to MATLAB indices and build time axis]
    C --> D[Plot waveform and reference annotations in seconds]
    D --> E[Zero-phase Butterworth bandpass: 0.5–8 Hz, design order 2]
    E --> F[Clip negatives: z = max filtered signal and zero]
    F --> G[Square: q = z squared]
    G --> H[Centered moving averages: W1 111 ms, W2 667 ms]
    H --> I[alpha = 0.02 times mean q of the entire record]
    I --> J[Threshold = MAbeat + alpha]
    J --> K[Group contiguous samples where MApeak exceeds threshold]
    K --> L{Block width at least W1?}
    L -- No --> M[Reject block]
    L -- Yes --> N[Select max absolute filtered signal within block]
    M --> O[Collect peak indices]
    N --> O
    O --> P[Peak times, IBI and BPM]
    P --> Q[One-to-one matching to manual PPG labels within 50 ms]
    Q --> R[TP, FP, FN, SE, PPV, paper score and timing error]
    R --> S[Export results and diagnostic plots]
~~~

## Parameters

| Item | Setting | HUSM at 200 Hz |
|---|---|---|
| Bandpass | 0.5–8 Hz | butter(1, normalized band, bandpass) + filtfilt |
| Butterworth design order | 2 | 2; forward/backward filtering for zero phase |
| W1 | 111 ms | 23 samples |
| W2 | 667 ms | 133 samples |
| beta | 0.02 | unchanged |
| Matching tolerance | ±50 ms | 10 samples inclusive |

MATLAB doubles the prototype order of a bandpass design. The article does not publish filter coefficients. Moving average durations are converted to nearest odd samples (ties toward lower odd), with full centered windows only; incomplete edge windows are not candidate blocks. Each complete HUSM record has one mean-squared offset alpha. The paper used 20-second recordings; HUSM is approximately 60 seconds per record. This length difference is documented; no parameter is optimized on HUSM. Edge reference labels remain in scoring.

## Execution scope

This implementation is **offline**, not streaming real-time: zero-phase `filtfilt` and centered moving averages use samples on both sides of each time point. A causal real-time version would be a separate implementation and would require a new evaluation.

## Evaluation

**Matching tolerance:** this project uses ±50 ms, following Elgendi et al. (2013). The HUSM/SRMAC paper uses a 100 ms criterion for its own experiments; its reported metrics are therefore not directly comparable with this project's results.

- TP: one-to-one match within tolerance.
- FP: unmatched detected peak.
- FN: unmatched reference peak.
- SE = TP/(TP+FN); PPV (+P) = TP/(TP+FP).
- Paper score = (SE + PPV)/2, not classification accuracy.
- Mean absolute timing error = mean absolute difference of matched peak times, in ms.
- IBI = difference of consecutive peak times; BPM = 60/IBI. Record mean BPM = 60/mean(IBI). HR MAE is the mean absolute difference between detected and annotation-derived record mean pulse rates, not ECG-based clinical HR validation.

Pooled scores are computed from summed TP, FP, FN, not averaged percentages.

## Paper locations and cautions

PDF p. 2: data and annotations. Pp. 3–6: Method IV, moving averages, Figure 8 and Table 2, matching tolerance. P. 7: Table 3. Pp. 8–11: results and limitations. See [PAPER_REFERENCE_GUIDE.md](PAPER_REFERENCE_GUIDE.md).

The text and pseudocode refer to Method IV; some captions refer to Method VI. The peak-localization prose specifies maximum absolute filtered amplitude, implemented as such. Abstract and conclusion interchange the headline sensitivity and positive predictivity figures. HUSM results must be reported separately from those figures and are not an exact reproduction.
