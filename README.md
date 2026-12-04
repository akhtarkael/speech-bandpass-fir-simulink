# Speech Filtering with a Band-Pass FIR Filter in Simulink

Course project for Signal Processing, Computer Engineering, Faculty of Computer Science, Universitas Brawijaya.

We built a Simulink model that filters a noisy speech recording with a band-pass FIR filter (300–3400 Hz), then compared the spectrum before and after filtering and listened to the result. The test recording has a loud 14 kHz whistle added to it.

![Spectrum before and after filtering](docs/media/spectrum_comparison.png)

**Audio samples:** [before filtering](https://drive.google.com/file/d/1vyUiitAAZzZvU96ikZiRgjrFc_iSubCg/view?usp=drive_link) | [after filtering](https://drive.google.com/file/d/1fT7Dozxvy1yg5siNdEJ1AKB_vEV8xVOJ/view?usp=drive_link)

## Background

Speech recordings often pick up noise, for example low-frequency hum from a poor-quality microphone. A band-pass filter keeps the frequencies where speech lives and removes the rest.

We used the telephone voice band, **300–3400 Hz**, as the passband. This is the band used in telephone systems (ITU-T G.712), and it is enough for speech to stay clear and intelligible.

We chose an **FIR filter** because it has linear phase: every frequency is delayed by the same amount, so the speech waveform is not distorted. The filter is designed with a **Hann window** and **order 100**.

## Filter parameters

The audio is sampled at 48 kHz, so the Nyquist frequency is 24 kHz. The filter design block takes frequencies normalized to Nyquist:

| Parameter | Calculation | Normalized |
|---|---|---|
| Center frequency | (300 + 3400) / 2 = 1850 Hz | 1850 / 24000 ≈ **0.0771** |
| Bandwidth | 3400 − 300 = 3100 Hz | 3100 / 24000 ≈ **0.1292** | 

## Simulink model

![Simulink model](docs/media/simulink_model.png)

| Block | Setting |
|---|---|
| From Multimedia File | Reads `14000hz.m4a`, frame-based output |
| Bandpass FIR Filter Design | Hann window, order 100, center frequency 0.0771, bandwidth 0.1292 |
| Discrete FIR Filter | Coefficients from the input port, "Columns as channels (frame based)" so both stereo channels are filtered |
| Spectrum Analyzer | Two-sided spectrum, before and after filtering |
| To Multimedia File | Saves the result as `SuaraHasil1.wav` |

## Results

- **Before filtering** (yellow and blue lines): the stereo input shows a very high, sharp spike at 14 kHz, which is the added whistle.
- **After filtering** (orange and green lines): the 14 kHz spike drops to the bottom of the plot (around −140 to −160 dBm) on both channels.
- **Listening test:** the whistle is gone, and the speech is still complete, clear, and easy to understand.

## Notes

- We only tested a 14 kHz whistle. Low-frequency hum, which was the original motivation, has not been tested yet.
- With order 100, the cutoff around 300 Hz is probably not very sharp, so low frequencies may only be partly removed. A higher order would make the edges sharper.
- The results are from the spectrum plot and listening. We did not measure the attenuation in dB.

## How to run

1. Open the Simulink model in MATLAB/Simulink (DSP System Toolbox is needed).
2. Set From Multimedia File to `audio/14000hz.m4a`.
3. Run the simulation and compare the two spectra in the Spectrum Analyzer.
4. Listen to `SuaraHasil1.wav`.

To reproduce the normalized parameters:

```matlab
fs = 48000;
fcNorm = ((300 + 3400)/2) / (fs/2)   % 0.0771
bwNorm = (3400 - 300) / (fs/2)       % 0.1292
```

## Files

```text
├── simulink/       Simulink model (.slx)
├── audio/          14000hz.m4a (input), SuaraHasil1.wav (output)
├── report/         LaTeX report (Indonesian)
└── docs/media/     Screenshots
```

## Team

- Akhtar Kael
- Jennifer Jestina

Thanks to Purnama Ramadhansyah, Stefanus Evan Anggawardhana, Muhammad Dzakwan Ikram, Lutfi Maulana, and Boyjes Sam Domu Situngkir for their help.

## References

1. ITU-T Recommendation G.712, *Transmission performance characteristics of pulse code modulation channels*. https://www.itu.int/rec/T-REC-G.712
2. A. V. Oppenheim and R. W. Schafer, *Discrete-Time Signal Processing*, 3rd ed. Pearson, 2010.
