# Reference Algorithm and Flowchart

## 1. Selected method

The selected method is **Event-Related Moving Averages with Dynamic Threshold**, described in the reference paper's Method IV section and Algorithm IV pseudocode.

The method has three broad parts:

1. Pre-processing: bandpass filtering, clipping, and squaring.
2. Feature extraction: two event-related moving averages and candidate-block generation.
3. Classification: dynamic thresholding, block-width rejection, and systolic-peak selection.

The paper's Figure 8 caption and some results captions use the label "Method VI", while the section and pseudocode use "Method IV". The method name and Algorithm IV pseudocode are used here to avoid that naming inconsistency.

## 2. Detailed flowchart

~~~mermaid
flowchart TD
    A([Start]) --> B[Select PPG recording]
    B --> C[Load signal, sampling frequency, and reference annotations]
    C --> D[Create time vector: t = (0:N-1)/Fs]
    D --> E[Plot PPG against time in seconds]
    E --> F[Overlay reference annotations when available]
    F --> G[Second-order Butterworth bandpass filter: 0.5-8 Hz]
    G --> H[Zero-phase filtering]
    H --> I[Clip negative values: keep filtered signal above zero]
    I --> J[Square clipped signal]
    J --> K[Moving average MApeak: 111 ms]
    J --> L[Moving average MAbeat: 667 ms]
    J --> M[Calculate mean of squared clipped signal]
    M --> N[Offset: alpha = 0.02 x mean]
    L --> O[Dynamic threshold: THR1 = MAbeat + alpha]
    K --> P{MApeak > THR1?}
    O --> P
    P -- Yes --> Q[Mark candidate samples]
    P -- No --> R[Outside candidate block]
    Q --> S[Group consecutive candidate samples into blocks]
    R --> S
    S --> T{Block width >= W1?}
    T -- No --> U[Reject block as noise]
    T -- Yes --> V[Select maximum within accepted block]
    U --> W[Collect detected peak indices]
    V --> W
    W --> X[Convert peak indices to times]
    X --> Y[Calculate IBI and BPM]
    Y --> Z{Reference annotations available?}
    Z -- No --> AA[Report detections and BPM only]
    Z -- Yes --> AB[Match peaks within +/- 50 ms]
    AB --> AC[Count TP, FP, and FN]
    AC --> AD[Calculate SE and +P]
    AA --> AE[Plot detected peaks and save results]
    AD --> AE
    AE --> AF([End])
~~~

## 3. Step-by-step algorithm

### Step 1 — Input and time axis

Inputs:

- PPG signal vector
- Sampling frequency Fs
- Optional reference systolic-peak annotations

For a signal containing N samples, use:

t[n] = (n-1)/Fs

In MATLAB, the horizontal axis must be time in seconds, not sample number.

The paper's recordings were sampled at 367 Hz. This value must only be used when working with data that actually have that sampling frequency.

### Step 2 — Bandpass filtering

The paper specifies a **zero-phase, second-order Butterworth bandpass filter from 0.5 to 8 Hz**.

The purpose is to reduce baseline wander and high-frequency components that do not contribute to systolic-peak detection.

For MATLAB, the intended zero-phase operation is typically implemented with filtfilt after designing the Butterworth filter. The filter order and cutoff frequencies must remain explicit in the code.

### Step 3 — Clipping

Keep only the part of the filtered signal above zero:

z[n] = max(filtered[n], 0)

This is the clipped signal described in the paper.

### Step 4 — Squaring

Square the clipped signal:

q[n] = z[n]^2

The paper explains that this emphasizes the larger systolic-wave differences relative to smaller diastolic-wave and noise variations.

### Step 5 — Two moving averages

Calculate two moving averages of the squared signal:

- MApeak: emphasizes the systolic-peak region.
- MAbeat: emphasizes the broader beat region and is used to form the dynamic threshold.

The optimized durations reported in the paper are:

| Parameter | Duration | Role |
|---|---:|---|
| W1 | 111 ms | Systolic-peak window |
| W2 | 667 ms | Approximate heartbeat window |

The paper rounds window lengths to the nearest odd number of samples.

For Fs = 367 Hz:

- W1 = round-to-odd(0.111 × 367) = 41 samples
- W2 = round-to-odd(0.667 × 367) = 245 samples

For any other sampling frequency, calculate the sample counts again from the durations; do not reuse 41 and 245 blindly.

### Step 6 — Dynamic threshold

Calculate the mean of the squared clipped signal:

mu = mean(q)

The paper's optimized offset coefficient is:

beta = 0.02

Then:

alpha = beta × mu

The first threshold is:

THR1[n] = MAbeat[n] + alpha

### Step 7 — Candidate blocks

Compare the first moving average against the dynamic threshold:

MApeak[n] > THR1[n]

Consecutive samples satisfying this condition form candidate blocks. Record the start and end of each continuous block.

### Step 8 — Reject blocks that are too narrow

The paper defines the second threshold as:

THR2 = W1

Reject candidate blocks whose width is less than THR2. Blocks with width greater than or equal to THR2 are retained as potential systolic-peak regions.

### Step 9 — Locate systolic peaks

For each retained block, select the sample index of the maximum value within that block. The paper's pseudocode specifies the maximum within the block but does not explicitly name the exact signal vector used for this final maximum operation; this detail must be checked against the implementation and documented in the MATLAB code.

The resulting indices are the detected systolic peaks.

### Step 10 — Convert peaks to heart rate

Convert peak indices to seconds:

t_peak = (peak_index - 1) / Fs

Calculate beat-to-beat intervals:

IBI = diff(t_peak)

Calculate interval heart rate:

HR = 60 ./ IBI

The mean heart rate for a recording can be reported as:

meanHR = 60 / mean(IBI)

These BPM calculations extend the paper's systolic-peak detector to meet the project objective.

### Step 11 — Evaluation against annotations

When reference annotations are available, match detected peaks to reference peaks within **±50 ms**, as specified by the paper.

Use one-to-one matching so that a single reference peak cannot validate multiple detections.

- TP: matched detected/reference peak pair
- FP: unmatched detected peak
- FN: unmatched reference peak

Calculate:

Sensitivity = TP / (TP + FN)

Positive Predictivity = TP / (TP + FP)

The paper's Table 3 defines its overall score as the average of Sensitivity and Positive Predictivity. Do not substitute the conventional classification-accuracy formula.

## 4. Parameters from the paper

| Parameter | Value | Source |
|---|---:|---|
| Filter | 2nd-order Butterworth, zero-phase | Method IV, p. 3 |
| Bandpass | 0.5–8 Hz | Method IV, p. 3 |
| W1 | 111 ms | Method IV, p. 4 |
| W2 | 667 ms | Method IV, p. 5 |
| Offset coefficient | 0.02 | Method IV, p. 5 |
| Block width threshold | W1 | Algorithm IV, p. 6 |
| Annotation matching tolerance | ±50 ms | Algorithm IV discussion, p. 6 |

## 5. Where to verify each step in the paper

| Project step | Paper location |
|---|---|
| Recording details and reference annotations | Materials and Methods — Data Collection, p. 2 |
| Proposed method overview | Method IV, p. 3 |
| Filter, clipping, and squaring | Method IV, pp. 3–4 |
| Moving-average definitions | Method IV, pp. 4–5 |
| Candidate blocks and thresholding | Method IV, pp. 5–6 |
| Full pseudocode | Table 2, p. 6 |
| Parameter optimization | Table 3, p. 7 |
| Detection plots | Figures 10 and 11, pp. 8–10 |
| Evaluation definitions and results | Table 4, p. 10 |

Reference: [Elgendi et al. (2013), DOI: 10.1371/journal.pone.0076585](https://doi.org/10.1371/journal.pone.0076585)
