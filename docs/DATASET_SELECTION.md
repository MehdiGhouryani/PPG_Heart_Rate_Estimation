# Dataset Selection and Validation Decision

## Decision in one line

Use the current PhysioNet record for pipeline development, seek the original Elgendi PPG-CBR records for exact reproduction, and use CapnoBase only as a separate held-out external validation set after its access terms are confirmed.

## 1. Original Elgendi study — exact-reproduction target

Elgendi et al. (2013) used:
- 40 healthy emergency responders.
- 160 PPG recordings: four conditions per participant.
- 20-second recordings sampled at 367 Hz.
- Physician-annotated PPG systolic peaks.

The article does not provide a direct download link for the raw PPG-CBR records and annotations. The corresponding author listed on the article is Mohamed Elgendi (moe.elgendi@gmail.com). Request the original records and annotation files if exact numerical reproduction is required.

Do not call a result on another cohort an exact reproduction of the paper.

## 2. Current starter dataset — development only

data/raw/s1_sit.csv contains six PPG channels and ECG. Its peaks column contains ECG R-peak annotations, not PPG systolic-peak labels.

Use it for:
- checking the MATLAB pipeline;
- signal visualization against time;
- algorithm execution and diagnostic plots;
- preliminary PPG-derived versus ECG-derived HR comparison.

Do not use it for PPG systolic-peak TP/FP/FN, Sensitivity, or Positive Predictivity.

## 3. CapnoBase — preferred external PPG-peak benchmark

The IEEE TBME Respiratory Rate Benchmark contains 42 eight-minute PPG/ECG/capnography records from 29 pediatric and 13 adult patients. Expert PPG pulse-peak labels are described in the dataset record. Published descriptions report native PPG acquisition at 100 Hz with upsampling to 300 Hz in the distributed benchmark. Use each MAT file's actual param.samplingrate.pleth; do not hardcode the rate.

The known MAT fields are:

| Purpose | MAT field |
|---|---|
| PPG waveform | signal.pleth.y |
| PPG sampling rate | param.samplingrate.pleth |
| PPG systolic-peak labels | labels.pleth.peak.x |
| PPG artifact intervals | labels.pleth.artif.x |
| ECG R-peak labels | labels.ecg.peak.x |

A public MATLAB loader uses labels.pleth.peak.x directly as sample indices. An independent public loader reports that peak labels are 1-based and that PPG artifact labels are interleaved start/end intervals. These are strong schema leads, not a substitute for inspecting the authorized original files. The repository includes loadCapnoBaseRecord.m to validate these fields and preserve the original 1-based sample indices.

### Access and usage gate

The NLM Dataset Catalog reports that rights information is not provided and directs users to contact the repository owner. A CC BY 4.0 notice on a third-party documentation site applies to that documentation; it does not establish the CapnoBase data license.

Do not download, commit, or redistribute CapnoBase files until the official Borealis terms and access conditions are confirmed. The benchmark description says it is for testing/comparison and should not be used to train or tune algorithms.

The University of Ulm identifies CapnoBase as actively maintained by its biomedical engineering group and hosted on Borealis. Prof. Walter Karlen is listed at walter.karlen@uni-ulm.de.

### Frozen external-validation protocol

After authorized files are available:

1. Audit all 42 original *_8min.mat files before running the detector.
2. Verify PPG sample rate, signal length, labels.pleth.peak.x, and artifact interval semantics on the real files.
3. Freeze the paper settings: 0.5–8 Hz, second-order zero-phase Butterworth, W1=111 ms, W2=667 ms, beta=0.02, and ±50 ms one-to-one matching.
4. Process fixed 20-second windows independently, matching the original study's recording duration. Keep each window's absolute sample offset.
5. Report results on all valid annotated data and a separately identified artifact-clean subset. Never silently discard artifact intervals.
6. Report pooled and per-record TP/FP/FN, Sensitivity, Positive Predictivity, the mean of Sensitivity and Positive Predictivity, and timing error.
7. Report all 42 records and the 13-adult subset separately.
8. Do not tune any detector parameter on CapnoBase.

CapnoBase is an external clinical validation cohort, not the original heat-stress cohort. It cannot verify exact reproduction of the paper's 160-record result.

## 4. Datasets not selected for direct PPG peak scoring

| Dataset | Why it is not the primary peak benchmark |
|---|---|
| BUT PPG | Contains PPG, ECG QRS positions, HR and signal-quality annotations; the documented labels are not expert PPG systolic-peak indices. Useful for HR-level analysis, not direct PPG peak scoring. |
| BIDMC / MIMIC PERform | Common beat references are ECG-derived QRS detections. They are useful for beat/HR comparisons but are not interchangeable with physician-marked PPG systolic peaks. |
| CSL Pulse Oximetry Artifact Labels | Includes PPG systolic-peak annotations, but the documented cohort is very small (two pediatric cases); suitable only as a supplementary check. |

## 5. Reporting integrity

Keep these evidence categories separate:
- Synthetic regression tests: software correctness only.
- Starter-record diagnostics: pipeline execution and indirect HR agreement.
- CapnoBase results: external peak-level validation, subject to access and annotation audit.
- Original PPG-CBR results: exact reproduction only if the original cohort and annotations are obtained.

The Elgendi article's Abstract and Conclusion reverse the headline Sensitivity and Positive Predictivity values. The Abstract reports 99.84% Sensitivity and 99.89% Positive Predictivity; the Conclusion reports 99.89% Sensitivity and 99.84% Positive Predictivity. Preserve this source inconsistency and do not silently select one pair as a guaranteed target.

## Sources

- Elgendi et al. (2013), original article: https://doi.org/10.1371/journal.pone.0076585
- CapnoBase DOI: https://doi.org/10.5683/SP2/NLB8IT
- NLM Dataset Catalog: https://datasetcatalog.nlm.nih.gov/dataset?q=0000127980
- University of Ulm CapnoBase page: https://www.uni-ulm.de/in/bmt/daten-tools/datenbanken-benchmarks/
- Public MATLAB collator: https://raw.githubusercontent.com/peterhcharlton/info/master/collating_datasets/collate_capnobase_dataset.m
- Public MATLAB field-path example: https://github.com/dge996/BR-estimation-with-KS/blob/9681f7a3a8a400fb1c780e5929a0e1c648ff1be4/loads/load_capno.m
- Independent CapnoBase schema and artifact audit: https://github.com/parag0hz/ppg2ecg/blob/main/src/ppg2ecg/data/capnobase.py
- BUT PPG dataset: https://www.physionet.org/content/butppg/2.0.0/
