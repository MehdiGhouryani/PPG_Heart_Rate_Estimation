# MATLAB Program

The complete analysis is launched from the repository root:

~~~matlab
run('matlab/main.m')
~~~

Before the final run, check the configuration section at the top of main.m:

- cfg.ppgChannel: one of pleth_1 through pleth_6.
- cfg.viewWindowSec: time interval shown in the detailed plots.
- cfg.hrWindowSec: interval used for the PPG/ECG heart-rate comparison.

The program loads the starter CSV, displays all six PPG channels, detects systolic peaks on the selected channel, estimates BPM, compares PPG-derived and ECG-derived HR over time windows, and saves figures/tables/MAT results under results/.

`evaluatePeakDetection.m` computes one-to-one TP/FP/FN, Sensitivity, Positive Predictivity, and the paper's mean score within a configurable timing tolerance. Use it only with genuine PPG systolic-peak labels; do not pass the starter CSV's ECG R-peak annotations.

**Preflight:** the main script checks required MATLAB functions before running tests.

**Environment:** MATLAB R2019b or newer.

**Dependency:** MATLAB Signal Processing Toolbox (butter, filtfilt).

**Annotation limitation:** the CSV peaks column contains ECG R peaks, not PPG systolic-peak labels. The program therefore does not report PPG peak-level sensitivity or positive predictivity.
