# Honest Horizons: what can really be predicted in dense traffic?

**MathWorks Challenge Project 222: Traffic Data Analysis for Modeling and Prediction of Traffic Scenarios**

This project predicts where a car on a crowded highway will be in the next one to five
seconds. It compares simple physics, driver models and a small recurrent network on
public trajectories of about 5,000 vehicles, says how sure each forecast is, and lets a simulated
cruise control use the forecast. Most of the work went into one question: how much of a
good score is real, and how much has leaked in from the future?

**V2.5 final review candidate.** Three real MATLAB R2026b executions verified the baseline simulation and both human-factors add-ons. The original 9 baseline tests passed (one optional check not run), HF passed 10 tests, and HF2 passed 16 tests plus two author hand-calculation checks. The author proposed the separate surprise and recurrence mechanisms and changed the recurrence rule; the AI candidate and author variant remain distinguishable. The exact final results, author contribution, AI roles, source corrections and evidence are in [Final results and contribution](docs/FINAL_RESULTS_AND_CONTRIBUTION.md). No human trials or real-road safety validation were performed. The [4:57 final demo video on YouTube](https://youtu.be/s5wze_cVEpE) contains recorded Simulink and Scope, clearly identified static evidence, the human-factor author comparison and an explicit human/AI contribution showcase. An original low-volume instrumental electronic score was added with AI assistance; the silent, visually identical review cut is retained [here](video/Honest-Horizons-V2.5-Demo-Final-Candidate.mp4).

![One forecast inside the recorded traffic of its lane](figures/fig1_forecast_in_traffic.png)

> **How the Simulink part got there.** V2 failed the first run in MATLAB: the model was built but did not compile. V2.1 repaired the
> signal sizes and passed ([docs/V2_1_SIMULINK_FIX.md](docs/V2_1_SIMULINK_FIX.md)). V2.2 changes documents and video tools only.
> Code, weights and data are byte for byte those of the accepted V2.1 (`docs/v2_1_accepted.sha256`).

> **V2, 28 December 2026.** An independent audit confirms the numbers below. A stress test found a weakness: when the
> leader brakes hard to a stop, the preview controller of V1 touches it in 11 of 55 runs, the reactive one never. A guard
> reduces this, it does not solve it. Details: [docs/REPORT_V2.md](docs/REPORT_V2.md).

## Findings on the locked test block

The hypotheses, their decision rules and hashes of the code were written down before the
test block was scored ([docs/PROTOCOL.md](docs/PROTOCOL.md)). One of them failed. H7 and H8 were tested
afterwards on recordings that nobody had scored before, under an addendum written in advance.

| | Hypothesis | Verdict | Evidence. H1-H6: US-101 08:20-08:35 (1,286 vehicles, 81,713 forecasts) |
|---|---|---|---|
| H1 | The network beats ridge regression and the IDM driver model at 5 s | supported | 3.37 m against 3.74 m and 4.70 m; paired 95 % intervals exclude zero |
| H2 | Four visible leaders instead of one cut the 5 s error by at least 10 % | supported | -27 % |
| H3 | Smoothing the inputs with a zero-phase filter fakes at least 10 % at 5 s and 50 % at 1 s | supported | -14 % and -66 % |
| H4 | Online 90 % intervals cover 88-92 % at 1, 3 and 5 s | supported | 89.9, 89.8 and 89.9 % |
| H5 | A cruise control with preview is smoother **and** never closer than a well-tuned reactive one | **refuted** | rms jerk -29 %, but one of 60 runs came within 0.8 m (reactive: 1.9 m) |
| H6 | Of five "driving style" descriptors only the time gap is stable | supported | split-half r = 0.71, the others 0.18 or less |
| H7 | On another road (I-80) the fixed intervals miss 90 % by more than 3 points, the online ones do not | supported | fixed 85 %, online 90 % (365,104 forecasts, three recordings) |
| H8 | After a repair, the preview controller passes every condition of H5 | supported | I-80, 90 runs: jerk -30 %, closest approach 1.8 m (reactive: 1.6 m). US-101, unseen minutes, 60 runs: -27 %, 2.1 m (1.6 m) |

![Error by forecast horizon](figures/fig2_error_by_horizon.png)

RMSE along the road in metres, block C. The range is a 95 % interval from resampling vehicles.

| Model | Visible leaders | 1 s | 2 s | 3 s | 4 s | 5 s |
|---|:-:|---:|---:|---:|---:|---:|
| Constant speed | 0 | 0.68 | 1.77 | 3.27 | 5.18 | 7.43 (7.34-7.53) |
| Newell wave model | 2 | 0.57 | 1.36 | 2.28 | 3.36 | 4.62 (4.56-4.70) |
| IDM platoon | 4 | 0.60 | 1.36 | 2.29 | 3.40 | 4.70 (4.63-4.77) |
| Ridge regression | 4 | 0.52 | 1.17 | 1.92 | 2.78 | 3.74 (3.67-3.82) |
| GRU | 0 | 0.55 | 1.52 | 2.87 | 4.61 | 6.69 (6.61-6.76) |
| GRU | 1 | 0.46 | 1.09 | 1.93 | 3.09 | 4.64 (4.57-4.70) |
| **GRU** | **4** | **0.46** | **1.04** | **1.71** | **2.48** | **3.37 (3.31-3.44)** |
| GRU + wave model | 4 | 0.46 | 1.04 | 1.71 | 2.48 | 3.36 (3.30-3.42) |

All rows, traffic regimes and lateral errors: [results/final_C_benchmark.csv](results/final_C_benchmark.csv).
The GRU rows average the squared errors of three training seeds.

### 1. The filter leaks more than the split

![Leakage audit](figures/fig3_leakage_audit.png)

Splitting windows at random is a known mistake. Here it lowers the 5 s error by 8 %.
Smoothing the *inputs* with a symmetric filter is easier to miss and does more damage: a
filter of 2.1 s lowers the same error by 15 % on the development block and 14 % on the test
block. A one-sided filter of the same length brings nothing, so the gain comes from the
future samples and not from less noise.

### 2. Information beats depth

![Value of visible leaders](figures/fig4_leaders.png)

Going from one visible leader to four lowers the error more than going from ridge
regression to a network. This is what vehicle-to-vehicle radio could add. After the third leader
the gain is small.

### 3. Intervals are honest until the sensor changes

![Sensor noise](figures/fig7_sensor_noise.png)

After calibration on the previous recording, fixed conformal intervals already cover
89.9 % on the test block. The online version is not better there. It matters when the
sensor degrades: with 0.6 m of extra position noise the fixed intervals cover 80 %, the
online ones 88 %. The online update waits until the outcome is known, as a car would have to.

### 4. A smoother ride, and a refuted hypothesis

![Closed loop](figures/fig8_closed_loop.png)

The preview controller applies the cruise-control law to the situation expected one
second ahead. Over 60 recorded leaders it lowers rms jerk from 0.49 to 0.35 m/s³ against a
reactive controller that was the best admissible one of 182 settings. In one run, however, it came within
0.8 m of a stopping leader. The cause was found afterwards: a forecast needs 4 s of
history, and until then the controller fell back to a reactive law with gains that had
never been checked on their own. With the tuned reactive gains as fallback, the closest
approach is 2.0 m and rms jerk 0.34 m/s³. On this block that repair is **exploratory**, because
the block had been seen by then. It was therefore tested again, as H8, on 150 leaders from
recordings that had not been scored, and passed. The verdict on H5 stays as it is.

### 5. Another road

![Error on other traffic](figures/fig9_transfer_error.png)
![Coverage on other traffic](figures/fig10_transfer_coverage.png)

Models trained on US-101 were applied to I-80 without any change.

- The order GRU, ridge, IDM stays the same. The lead of the GRU over ridge regression
  shrinks from 0.37 m to between 0.10 and 0.32 m. At 1 s it is gone in the first recording.
- Without a visible leader the network is *worse* than constant speed on I-80 (8.3 against 7.3 m
  in the first recording). On average it expects too much progress, because cars sped up more in
  the training block. With visible leaders it stays ahead of all baselines at 5 s.
- Fixed intervals that scale with the situation cover 81-86 %. Online updating brings them to
  89-90 % by making them wider. Plain constant-width intervals cover 89-93 % at 5 s but 84-89 % at 1 s.
- The bound matters: without it the controller touched its leader in one of 90 runs, with and without the repair.
- 26 of the 90 cars followed on I-80 contain a tracking fault of the recording. Without them the result is the same (V2).

## Quick start

Needed: MATLAB R2024a or later. The demo uses no toolbox. Simulink needs a C compiler for its
MATLAB Function blocks.

```matlab
tum_acceptance    % every check in one go, writes a report to acceptance/
run_demo          % one minute: forecasts on a sample, expected values, three figures
run_tests         % unit tests, each with a check that can fail
run_simulink      % builds hh_closed_loop.slx, compares it with the reference sample by sample
```

`tum_acceptance` also starts with a double click on `tum_acceptance.bat` or `tum_acceptance.sh`. The checklist, the expected
output and a table of faults are in [docs/ACCEPTANCE_TESTS.md](docs/ACCEPTANCE_TESTS.md).

**Data in this package.** To stay small, the package contains the sample and block C. That is enough for `tum_acceptance`,
which also repeats the locked error table. The commands below need the other six files of `data/processed` from the V1
package. Copy them into the same folder.

Repeat the locked test with the shipped models, or train everything again:

```matlab
startup_hh; restoreModels; final_evaluate('C'); make_figures
final_evaluate('I1'); final_evaluate('I2'); final_evaluate('I3'); final_evaluate('C2'); final_external
run_all           % training included; delete the cache folder first
```

| Task | Products |
|---|---|
| Demo, tests, benchmark, training | MATLAB |
| Closed loop | MATLAB, Simulink |
| Style clusters (`exp3_style`) | Statistics and Machine Learning Toolbox |
| Toolbox reference for the network | Deep Learning Toolbox (R2024a or later) |

## How it works

```mermaid
flowchart LR
  A[Recorded traffic] --> B[Sensor faults<br/>noise, V2X loss, latency]
  B --> C[Kalman estimator<br/>causal]
  C --> D[Features<br/>4 leaders, neighbours]
  D --> E[GRU predictor<br/>25 steps, 5 s]
  E --> F[Online conformal<br/>interval]
  F --> G[ACC with preview<br/>and lower bound]
  G --> H[Vehicle]
  H -->|gap, speed| D
  H -->|gap, speed| G
```

The same functions (`simulink/hhStep*.m`) run in the Simulink model, in the reference
simulation and in the unit tests. `build_hh_model.m` creates the model block by block, so
every parameter can be reviewed as text.

The network is written in plain MATLAB, with its own back-propagation. This keeps the project
free of toolboxes and makes each line explainable. `toolbox/checkToolboxTwin.m` compares it
with `gruLayer`, and `toolbox/trainLstmToolbox.m` trains an LSTM on the same windows.

| Folder | Content |
|---|---|
| `src` | data conversion, filters, windows, models, calibration, scores |
| `experiments` | one file per experiment, locked evaluation, figures |
| `simulink` | step functions, model builder, acceptance test |
| `toolbox` | Deep Learning Toolbox counterparts |
| `tests` | unit tests, edge cases, stored reference runs, wiring check |
| `data`, `models` | compact public data (CC BY-SA), frozen models |
| `results`, `figures` | tables, raw logs, figures |
| `docs` | [report](docs/REPORT.md), [V2 report](docs/REPORT_V2.md), [protocol](docs/PROTOCOL.md), [iterations](docs/ITERATIONS.md), [AI usage](docs/AI_USAGE.md), [acceptance tests](docs/ACCEPTANCE_TESTS.md) |
| `video` | draft video, script |

## Limits

- Two Californian highways in dense traffic, 2005. Free flow, other countries and newer
  sensors were not tested.
- Mirrors of blocks B and C end early (spreadsheet limit). Only complete minutes are used.
- The simulated follower reacts to recorded leaders that do not react back. Lane
  changes of the leader and road geometry are outside the study. Hard braking and cut-ins were only tested as
  invented events in recorded traffic (V2). The preview controller is worse than the reactive one there.
- Style stability was measured within one passage of about a minute, not across days.
- Published NGSIM scores use other splits, targets and filters. A direct comparison with
  the numbers here would be misleading, so none is made.
- The Simulink test shows that the model computes the same as the reference loop. Both use the same step functions, so it
  confirms the implementation, not the quality of the controller.
- No human took part in a trial. Nothing here is a safety assessment or certification.

## Generative AI

Claude (Anthropic) wrote most of the technical code and analysis; Dot (OpenAI) coordinated the author questionnaire, applied the author-specified change and ran MATLAB/Simulink. The author supplied the original human-factors direction, assumptions, variant, hand calculations and interpretation. See the [final author contribution](docs/FINAL_RESULTS_AND_CONTRIBUTION.md). What AI did, how it was checked, and
the mistakes it made are listed in [docs/AI_USAGE.md](docs/AI_USAGE.md).

## License and sources

Code: MIT ([LICENSE](LICENSE)). Data ([license and attribution](DATA_LICENSE.md)): U.S. DOT, *Next Generation Simulation (NGSIM) Vehicle
Trajectories and Supporting Data*, https://doi.org/10.21949/1504477, CC BY-SA 3.0, converted as described in
[data/README.md](data/README.md). References are in the [report](docs/REPORT.md).
MATLAB and Simulink are registered trademarks of The MathWorks, Inc.
