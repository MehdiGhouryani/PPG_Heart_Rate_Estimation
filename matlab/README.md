# MATLAB Implementation

MATLAB source files will be added here after the real dataset and annotation formats have been inspected.

Planned implementation order:

1. Load one PPG recording and its sampling frequency.
2. Load its reference annotations.
3. Plot the signal against time in seconds and overlay annotations.
4. Implement the documented event-related moving-average detector.
5. Plot detected peaks and calculate BPM.
6. Calculate TP, FP, FN, Sensitivity, and Positive Predictivity when annotations are available.

Keep the implementation small and divided into functions only where that makes the workflow clearer. See [../docs/ALGORITHM.md](../docs/ALGORITHM.md).
