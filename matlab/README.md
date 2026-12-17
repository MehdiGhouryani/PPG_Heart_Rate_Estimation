# MATLAB

From repository root: run('matlab/main.m').

Main configuration selects a record (1–66) and displayed time range. It loads and validates the whole committed HUSM dataset, processes all records with fixed paper parameters, and writes figures and tables to results/husm. The selected IR signal and manual reference annotations are plotted on a time axis in seconds.

Core functions: loadHUSMRecord, detectSystolicPeaks, evaluatePeakDetection, estimateHeartRate, plotHUSMResults.

The previous PhysioNet script is legacy_physionet.m; its separate outputs are in results/physionet. CapnoBase tools are retained from prior preparation but not used by main.m.
