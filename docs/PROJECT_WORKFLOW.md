# Three-stage workflow

1. **Data:** load HUSM waveform + manual peak CSV, validate all records, select record and time window; plot all three phases of the selected subject against seconds with reference labels.
2. **Algorithm:** run the fixed Elgendi procedure on each complete record. See [ALGORITHM.md](ALGORITHM.md) for all parameters and detailed flowchart. Derive BPM from consecutive peaks.
3. **Evaluation:** match detection indices against the provided manual labels at ±50 ms, export per-record and pooled results by group and phase; plot reference and detected peaks together.

Run matlab/main.m. Data and results paths are configured at the top. The prior ECG-based diagnostic is legacy only. All HUSM records are test data; no parameter tuning.
