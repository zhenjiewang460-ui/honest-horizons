---
title: "Honest Horizons"
subtitle: "Leak-free prediction of traffic trajectories, and what a cruise control can do with it"
---

*Technical report, candidate version. Results were computed with GNU Octave 8.4 from the
MATLAB sources of this repository. The locked table and the Simulink model were later
confirmed in MATLAB R2026b (`REPORT_V2.md`, section 6).*

*This is the main study (V1). A later stress test found a weakness of the controller under hard braking and
tracking faults in 26 of the 90 cars followed on I-80. Read section 4.6 and 4.7 together with `REPORT_V2.md`.*

## 1. Question and contribution

Driver assistance reacts to what the car ahead does now. In dense traffic the reason lies
further ahead: a braking wave travels against the flow from car to car. A forecast of
the next seconds could make following smoother. Many forecasting models exist. Their
scores are hard to trust, because small choices in data preparation let information from the future
into the inputs.

This project contributes

1. a leakage audit that separates two effects, the split of the data and the smoothing of
   the inputs, on equal test windows and with equal training size;
2. a comparison of physical, statistical and learned models as a function of how many
   vehicles ahead are visible;
3. intervals that count vehicles instead of windows and learn only from outcomes that are
   already known;
4. a test of which "driving style" descriptors describe the driver at all;
5. a closed loop in which the forecast changes the control law, with a tuned baseline and
   with hypotheses fixed in advance;
6. a transfer test on a second highway without any retraining.

The parts are known. Their combination under one frozen protocol is the point. A protocol study for
vessel trajectories follows a related idea [9].

## 2. Data

NGSIM US-101 [1]: 640 m of a five-lane highway in Los Angeles, 15 June 2005, 10 Hz.

| Block | Time | Vehicles | Mean speed | Role |
|---|---|---:|---:|---|
| A | 07:50-08:05 | 2,169 | 11.4 m/s | training |
| B | 08:05-08:20 | 1,533 | 9.1 m/s | development, calibration |
| C | 08:20-08:35 | 1,298 | 7.7 m/s | locked test |

Two further sets were scored later, under an addendum to the protocol written before any
of them was scored: **C2**, the last 209 s of the third recording, which the first copy of the data lacked,
and **I-80** in Emeryville, 13 April 2005, three recordings (I1 16:00, I2 17:00, I3 17:15) with 5,602
scored vehicles.

The audit of the files changed the protocol. The recordings overlap by about 90 s, and
some vehicles appear in two files under different numbers, so training stops 60 s before
block B. Two of the mirrored files carried smoothed positions; the raw ones were restored
from global coordinates. The same two files end at a spreadsheet limit, and the incomplete
minutes are not used. The original files, obtained later, confirm the restored positions: the 5 s error of the GRU on
block C is 3.36 m with them and 3.37 m without. Details: `data/README.md`.

## 3. Method

**Inputs.** A Kalman filter with constant acceleration estimates position, speed and
acceleration of each vehicle from past samples only. A window holds 3 s of history of the
subject, up to four leaders, the follower and the neighbouring lanes. Targets are smoothed
with a symmetric 1.1 s filter, because they are the reference and not an input. Whether a window is used
depends on the present state only. Asking for "still visible in 5 s" would select slow
cars at the end of the section.

**Models.** Constant speed; constant acceleration; IDM [2] applied to the platoon; Newell's
wave model [3] in displacement form (the subject repeats the movement of its k-th leader
after k wave travel times); ridge regression; nearest neighbours (development only); a GRU with 48 units and one
hidden layer of 64 that predicts the deviation from constant speed at 25 steps up to 5 s.
"K leaders" means that all other leaders are removed from every input channel.

**Final pipeline.** One GRU trained with random numbers of visible leaders and with noisy
copies of the windows. A ridge model predicts the error scale. Conformal quantiles are
computed per vehicle. The online version adapts the quantile with a fixed step [4]. A
forecast for h seconds enters the update h seconds after it was issued.

**Closed loop.** The ego car follows a recorded vehicle. Baseline: constant time-gap
control. Preview: the same law evaluated for the gap and leader speed expected in one
second. Bound: for every horizon up to 4 s, the gap computed with the lower end of the
interval must stay above a minimum. Actuator lag 0.4 s, jerk limit 5 m/s³. Reactive gains
are the best of 182 settings under a rule that also limits distance and mean time gap.

**Statistics.** Windows of one vehicle are not independent. All intervals in this report
resample vehicles. A paired comparison uses the same vehicles for both models.

## 4. Results

### 4.1 Leakage (block B)

![Leakage audit on the development block](../figures/fig3_leakage_audit.png)

The random window split lowers the 5 s error of the GRU by 8.1 %. Zero-phase filters lower it by
8.7, 15.4 and 25.0 % for lengths of 1.1, 2.1 and 4.1 s. At 1 s the error drops from 0.48 to 0.30,
0.17 and 0.11 m. One-sided polynomial fits of the same length do not help. On block C the
2.1 s filter gives -14 % at 5 s and -66 % at 1 s.

### 4.2 Forecast error (block C)

![Error by horizon](../figures/fig2_error_by_horizon.png)

![Value of visible leaders](../figures/fig4_leaders.png)

At 5 s the GRU with four leaders reaches 3.37 m, 0.37 m less than ridge regression
(95 % interval 0.34 to 0.41) and 1.33 m less than the IDM (1.28 to 1.38). The first leader
is worth 2.05 m and leaders two to four together 1.27 m. Adding the wave forecast to the network
gains 0.02 m, which is of no practical use. The lateral error is about 0.44 m at 5 s for all
learned models and 0.47 m if the car simply keeps its lateral position. **None of the models
predicts lane changes in a useful way.**

### 4.3 Intervals (block C)

![Coverage minute by minute](../figures/fig5_coverage_over_time.png)

| Interval | Coverage at 1 / 3 / 5 s [%] | Width at 5 s [m] | Winkler score [m] |
|---|---|---:|---:|
| constant width | 91.4 / 93.3 / 94.6 | 13.5 | 15.9 |
| scaled, fixed | 90.0 / 89.7 / 89.9 | 11.0 | 15.2 |
| scaled, per regime | 90.4 / 90.3 / 90.3 | 11.2 | 15.2 |
| scaled, online | 89.9 / 89.8 / 89.9 | 11.0 | 15.2 |

Scaling the width makes the intervals about 18 % narrower. Online tracking changes nothing
here, because the calibration block B is similar to C. When calibrated on block A
instead, the fixed intervals covered 93 % on block B and the online ones 91 %.

### 4.4 Degraded sensing (block C)

![Added position noise](../figures/fig7_sensor_noise.png)

| Added noise [m] | RMSE at 5 s [m] | Fixed coverage [%] | Online coverage [%] |
|---:|---:|---:|---:|
| 0 | 3.52 | 90 | 90 |
| 0.3 | 3.81 | 87 | 89 |
| 0.6 | 4.63 | 80 | 88 |
| 1.0 | 5.83 | 68 | 86 |

Even the online intervals lose about four points at 1 m. The robust network pays for its
stability with 0.15 m on clean data (3.52 instead of 3.37 m). An unnoticed delay
of 0.2 s raises the 1 s error from 0.52 to 1.77 m. If the delay is known, reading the forecast
0.2 s later keeps it at 0.63 m.

### 4.5 Driving style (block C)

![Split-half stability](../figures/fig6_style_reliability.png)

Each passage was cut into two halves and five common descriptors were computed in both. Only
the time gap agrees (r = 0.71, also after removing the effect of traffic). Variability
of acceleration, relative speed, lateral wander and coupling reach 0.18 or less after the
adjustment. Clusters of drivers from the first half are not found again in the second (adjusted
Rand index 0.20 or less). For studies of driver behaviour this means: a style label from one
short observation mostly describes the traffic around the car.

### 4.6 Closed loop (block C, 60 recorded leaders)

![Closed loop](../figures/fig8_closed_loop.png)

| Controller | Rms jerk [m/s³] | Mean time gap [s] | Closest approach in any run [m] |
|---|---:|---:|---:|
| reactive, default gains | 0.75 | 1.85 | 1.7 |
| reactive, tuned | 0.49 | 2.04 | 1.9 |
| preview, constant speed | 0.66 | 2.04 | 0.9 |
| preview, GRU | 0.34 | 1.94 | 0.4 |
| preview, GRU + bound | 0.35 | 1.98 | 0.8 |
| *exploratory:* GRU + bound, tuned fallback | 0.34 | 1.99 | 2.0 |

Rms jerk falls by 29 % (paired difference -0.14 m/s³, interval -0.16 to -0.12). A preview
with constant speed is *worse* than the tuned reactive controller, so the gain comes from the
forecast and not from looking ahead as such. With noise, radio loss and latency the reduction is
40 %.

**H5 is refuted.** It also demanded that the preview controller never comes closer than the
baseline. In one run the leader stopped within the first 5 s. A forecast needs 4 s of
history. Until then the controller used the reactive law with the soft preview gains, a
combination that fails the distance rule on block B. This fallback had not been tested on its
own. Using the tuned reactive gains there removes the case. The repair was designed after the
failure was seen. It was therefore tested again on untouched recordings as hypothesis H8.

### 4.7 Another road and later minutes

![Error on other traffic](../figures/fig9_transfer_error.png)

![Coverage on other traffic](../figures/fig10_transfer_coverage.png)

| | C | C2 | I1 | I2 | I3 |
|---|---:|---:|---:|---:|---:|
| Forecasts | 81,713 | 25,512 | 98,551 | 124,268 | 142,285 |
| Constant speed, RMSE at 5 s [m] | 7.43 | 6.54 | 7.29 | 6.68 | 6.27 |
| GRU, no leader | 6.69 | 5.81 | 8.30 | 7.37 | 7.17 |
| IDM | 4.70 | 4.49 | 5.08 | 4.87 | 4.70 |
| Ridge, four leaders | 3.74 | 3.58 | 4.26 | 3.90 | 3.78 |
| GRU, four leaders | 3.37 | 3.30 | 4.16 | 3.60 | 3.46 |
| Fixed intervals, coverage at 5 s [%] | 89.9 | 90.9 | 81.5 | 85.8 | 86.4 |
| Online intervals | 89.9 | 90.4 | 89.0 | 90.1 | 89.7 |

**H7 is supported.** Pooled over I-80, fixed scaled intervals cover 85.0, 84.5 and 84.9 % at
1, 3 and 5 s, online ones 89.7, 89.7 and 89.6 %. One qualification: constant-width intervals, also fixed, cover
89.0 to 93.0 % at 5 s on I-80, because they were too wide on US-101. At 1 s they cover 83.7 to 88.8 %.

**H1 to H4 hold** on all four new sets. The advantage over ridge regression shrinks: it is 0.10 m on I1 and
about 0.3 m on I2 and I3. At 1 s ridge regression is slightly better on I1 (0.74 against 0.76 m). The
combination with the wave model, which gained 0.02 m on block C, *loses* 0.04 to 0.09 m on I-80.
Without leaders the network is worse than constant speed on I-80. Part of the reason is a bias:
its 5 s forecasts end on average 3.0 m too far on I1 and 2.8 m on I3 (1.7 m on C; first training seed). In the
faster training block cars gained 1.8 m on constant speed on average, on I1 only 0.2 m. The bias does not explain
everything, the spread of its errors is larger as well.

| Clean sensing | Runs | Rms jerk [m/s³] | Mean time gap [s] | Closest approach [m] |
|---|---:|---:|---:|---:|
| C2: reactive, tuned | 60 | 0.48 | 1.96 | 1.6 |
| C2: preview + bound, frozen | 60 | 0.37 | 1.86 | 0.7 |
| C2: preview + bound, repaired | 60 | 0.35 | 1.86 | 2.1 |
| I-80: reactive, tuned | 90 | 0.64 | 2.10 | 1.6 |
| I-80: preview without bound | 90 | 0.47 | 1.97 | contact in one run |
| I-80: preview + bound, frozen | 90 | 0.45 | 2.13 | 0.7 |
| I-80: preview + bound, repaired | 90 | 0.45 | 2.13 | 1.8 |

**H5 is refuted again** on both sets, for the same reason. **H8 is supported** on both: the
repaired controller lowers rms jerk by 27 and 30 % and stays further away than the baseline in the worst run.
The minimum of 60 or 90 runs is a rough statistic. It shows the absence of the old
failure, not a safety margin.

## 5. What this means, and what it does not

**For evaluation.** State whether inputs were filtered with future samples, next to the split. A
test that scrambles the future and compares the inputs takes a few lines (`tCausal`).

**For assistance systems.** Range matters more than model size. Three leaders give most of
the benefit. Fallback modes need the same tests as the main mode.

**Not shown.** Free flow, other countries, newer sensors, cut-ins, emergencies, reactions of surrounding drivers to the
ego car, human acceptance, safety. Lower jerk is a proxy for comfort, not a measurement of it.
NGSIM has known measurement errors [5-7]. The reference trajectory inherits part of
them, which matters most for the small errors at 1 s.

**Next steps.** A data set from another decade, for example a drone recording, a reacting traffic
environment, and a small human study of perceived comfort in a driving simulator with ethics
approval.

## 6. Reproduction

`run_demo` takes about one minute. `restoreModels; final_evaluate('C')` repeats the locked test, `final_evaluate('I1')` a transfer test.
`run_all` repeats everything including training. Seeds are fixed. MATLAB and
Octave use different random streams for some functions, so retrained errors may differ by about 0.1 m.
Raw logs are in `results/logs`, hashes of the frozen files in `docs/protocol_freeze.sha256`.

## References

1. U.S. Department of Transportation, Federal Highway Administration (2016). *Next Generation Simulation (NGSIM) Vehicle Trajectories and Supporting Data.* ITS DataHub. https://doi.org/10.21949/1504477
2. Treiber, M., Hennecke, A., Helbing, D. (2000). Congested traffic states in empirical observations and microscopic simulations. *Physical Review E* 62, 1805-1824.
3. Newell, G. F. (2002). A simplified car-following theory: a lower order model. *Transportation Research Part B* 36, 195-205.
4. Gibbs, I., Candès, E. (2021). Adaptive conformal inference under distribution shift. *NeurIPS* 34.
5. Punzo, V., Borzacchiello, M. T., Ciuffo, B. (2011). On the assessment of vehicle trajectory data accuracy and application to the NGSIM program data. *Transportation Research Part C* 19, 1243-1262.
6. Montanino, M., Punzo, V. (2013). Making NGSIM data usable for studies on traffic flow theory. *Transportation Research Record* 2390, 99-111.
7. Coifman, B., Li, L. (2017). A critical evaluation of the Next Generation Simulation (NGSIM) vehicle trajectory dataset. *Transportation Research Part B* 105, 362-377.
8. Deo, N., Trivedi, M. M. (2018). Convolutional social pooling for vehicle trajectory prediction. *CVPR Workshops.* (Window lengths of 3 s and 5 s follow this paper.)
9. Raisi & Nazarzehi Had (2026). Protocol before progress: Leakage-aware evaluation of AIS-based vessel trajectory prediction. arXiv:2609.25827. (Read as abstract and excerpts only.)
