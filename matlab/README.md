# MATLAB Implementation

## First step: load and visualize the selected record

1. Download s1_sit.csv from the [PhysioNet dataset page](https://physionet.org/content/pulse-transit-time-ppg/1.1.0/).
2. Place it at data/raw/s1_sit.csv.
3. Open the repository folder in MATLAB.
4. Run:

```matlab
run('matlab/main.m')
```

The script loads the selected PPG channel, derives a relative time axis from the 500 Hz sampling frequency, and plots:

- PPG waveform against time in seconds.
- ECG waveform with the supplied ECG R-peak annotations.

The ECG annotations are not PPG systolic-peak annotations. The script does not claim to detect PPG peaks or produce validated PPG-based heart-rate results yet.

Change ppgChannel near the top of main.m to inspect another PPG channel.