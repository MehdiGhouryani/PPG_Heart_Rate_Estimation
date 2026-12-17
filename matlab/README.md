# MATLAB Pipeline

Run from the repository root:

~~~matlab
run('matlab/main.m')
~~~

## Configuration

Edit the configuration block at the top of main.m:

- cfg.dataFile: input CSV path.
- cfg.Fs: sampling frequency of that file.
- cfg.ppgChannel: channel used for detailed plots and the primary summary.
- cfg.viewWindowSec: displayed interval in seconds.
- cfg.hrWindowSec: PPG/ECG HR comparison window.
- cfg.algorithm: paper-derived detector parameters.

The detector runs on all six PPG channels. The selected channel controls the detailed plot and primary output; the channel table provides HR-level diagnostics for all six.

## Annotation handling

The starter CSV's peaks column contains ECG R-peak annotations only. The loader stores them in record.ecgRPeakIndices and leaves record.ppgSystolicPeakIndices empty.

When a verified PPG annotation importer is added, populate record.ppgSystolicPeakIndices with increasing sample indices. The plotter will display those reference markers on the PPG trace, and the main workflow will run peak-level evaluation using the paper's 50 ms matching tolerance. Never copy ECG R peaks into this field.

## Requirements

- MATLAB R2019b or newer.
- Signal Processing Toolbox (butter, filtfilt).

The main script runs the synthetic regression suite before the full analysis.

## Optional CapnoBase schema audit

After obtaining an authorized original *_8min.mat file:

~~~matlab
audit = inspectCapnoBaseFile('path/to/authorized_record_8min.mat');
audit.fieldInventory
audit.candidatePeakOrBeatPaths
~~~

The helper reports metadata and nested field paths. Candidate names are clues only; verify annotation meaning, units, index base, signal association, and artifact conventions before scoring.


## CapnoBase MAT loader

`loadCapnoBaseRecord(filePath)` reads one authorized `*_8min.mat` file and validates:

- `signal.pleth.y`
- `param.samplingrate.pleth`
- `labels.pleth.peak.x`
- optional `labels.pleth.artif.x`

The loader preserves the PPG peak labels as 1-based MATLAB sample indices and reports artifact intervals separately. The current synthetic tests validate the expected schema; actual CapnoBase files still need to be inspected after access terms are confirmed. Do not commit the benchmark files to this repository.


## CapnoBase benchmark runner

After the official data terms are confirmed and all 42 original files are placed in a local directory outside the repository, run:

```matlab
options = struct('expectedRecordCount',42);
results = runCapnoBaseBenchmark('path/to/capnobase', ...
    'results/capnobase',options);
```

The runner uses frozen Elgendi parameters and independent 20-second windows. It writes per-record and pooled cohort summaries. The all-data score includes artifact windows; the clean score conservatively excludes every window intersecting a PPG artifact interval. Incomplete final windows and windows with non-finite PPG samples are reported, not silently scored. It also reports all records, adults (age >= 18), and children separately. Do not tune parameters on CapnoBase.
