---
title: "Honest Horizons, V2"
subtitle: "Engineering review, stress tests and what they changed"
---

*28 December 2026. Supplement to the main report (`REPORT.md`), whose results stay valid as published. All numbers were
computed with GNU Octave 8.4 or, where stated, with an independent NumPy checker. **MATLAB and Simulink were not
executed.** No `.slx` file exists yet. No human took part, and nothing here is a safety assessment.*

*Addition of 29 December 2026: MATLAB and Simulink have run since, see section 6. The text above and sections 1 to 5 describe the state of V2 and were not changed.*

## 1. Result in brief

- **The V1 numbers hold.** An independent program that starts from the original files in feet reproduces targets,
  network output and error tables. No leak was found.
- **The V1 controller has a serious weakness that V1 did not test.** If the leader brakes to a stop with 4 m/s²,
  the preview controller touches it in 11 of 55 runs. The tuned reactive controller never does.
- **A guard reduces this but does not remove it.** On the test block no contact remains in 220 braking runs. On
  the development block 2 of 23 runs at 8 m/s² still end in contact. The comfort gain shrinks from 27-30 % to 20-23 %.
- **26 of the 90 cars followed on I-80 contain a tracking fault of the recording.** The comparison does not depend on them,
  but V1 should have said so.
- **The MATLAB and Simulink code was repaired without being run there.** Six weak points were changed, and one
  command now runs the whole acceptance test. Whether it passes is open.

Everything in this supplement uses data that had been seen before. It is a stress test, not a new confirmation. Cases and rules
were written down before the runs, with time stamps (`PROTOCOL_V2.md`, `protocol_v2.sha256`).

## 2. Round 1: MATLAB and Simulink code

The review compared the code with the known behaviour of MATLAB and Simulink. Most of these points cannot be seen in Octave.

| Finding | Consequence | Change |
|---|---|---|
| Followed cars were drawn with `randperm`. MATLAB and Octave draw differently | the closed-loop tables could not be reproduced in MATLAB | the 210 cars are listed in `data/loop_vehicles.csv` |
| Signal sizes inside feedback loops were left to Simulink | "cannot determine size" is likely at compile time | a Signal Specification block fixes size and type behind each of the 8 states |
| Model variables lived in the base workspace, one was called `sim` like the function | the saved model does not open on its own | variables are stored in the model, with a demonstration scenario |
| One NaN from a sensor stayed in the estimator for good | the ego car stops without a message; it ended 576 m behind its leader | a value that is not finite counts as a drop-out |
| `minibatchpredict` needs R2024a, the text said R2023b | confusing error | requirement corrected |
| The toolbox check assumed one definition of the GRU update gate | false alarm possible | both definitions are tested and named |

The acceptance test also has a negative control now: with a wrong actuator lag (0.41 instead of 0.40 s) the comparison **must** fail.
In the Octave dry run it does. With the guard switched off, 24 closed-loop runs agree with stored V1 output (5·10⁻⁹, the rounding of the stored file).

**Entry points.** `tum_acceptance` runs ten checks and marks each as PASS, FAIL or NOT RUN. In Octave six pass and four are
NOT RUN: syntax check, Simulink model, `gruLayer` comparison and toolbox LSTM.

## 3. Round 2: audit, transfer and stress

### 3.1 Independent audit

`tools/audit_independent.py` shares no code with the project.

| Check | Result |
|---|---|
| Targets rebuilt from the original files in feet (C, I1, I3; 321,616 windows) | largest difference 0.64 mm |
| Speed input against the speed column of the US-101 file | slope 1.004, median difference 0.000 m/s |
| Network output from stored weights | largest difference 0.02 mm |
| RMSE at 5 s: constant speed and GRU on C (original file), I1, I3 | 7.426 / 3.363, 7.291 / 4.165, 6.269 / 3.458 m, as published |
| Gap between the usable parts of A and B, B and C | 61 s and 223 s |
| Cars that could give windows to both A and B | none found by matching; at most 5 of 2,169 without any matching |
| Input normalisers | from block A only |

Scrambling all data after a point in time changes no input at or before it (9,037 windows, difference exactly 0). The same
test fails for zero-phase inputs, as it should.

### 3.2 Where the forecast fails

| | C | I1 | I2 | I3 |
|---|---:|---:|---:|---:|
| Median error at 5 s [m] | 2.0 | 2.4 | 2.0 | 1.9 |
| 95 % / 99 % of the errors are below [m] | 6.6 / 10.0 | 8.1 / 12.6 | 6.9 / 10.9 | 6.7 / 10.2 |
| Largest error [m] | 44 | 53 | 65 | 99 |
| Share of the squared error in the worst 1 % of the windows | 17 % | 18 % | 20 % | 19 % |
| Windows with a tracking fault | 0.8 % | 5.3 % | 2.0 % | 1.7 % |
| RMSE at 5 s, all windows / without faults [m] | 3.38 / 3.35 | 4.11 / 3.98 | 3.55 / 3.45 | 3.40 / 3.32 |

GRU, first training seed. A tracking fault is a recorded position that would need more than 10 m/s² over one second (a first rule based on
0.4 s reacted to position noise and was replaced; it gave the same ranking). The errors of 65 and 99 m are of this
kind: the recorded car moves 13 or 20 m within one second and 1 to 9 m in the seconds around it. Of all errors above 20 m, 5 % (C) to 28 % (I1) lie in faulty windows. The others are
real failures. Free driving (C, I1) and accelerating cars (I2, I3) are over-represented among the worst 1 %. In 0.3 to 2.3 % of the forecasts the car moves backwards by more than 5 cm between two steps. Forbidding that changes
the RMSE by 0.004 m at most, so the frozen model was left as it is.

### 3.3 Transfer in both directions

| RMSE at 5 s [m] | Tested on US-101 (C) | Tested on I-80 (I3) |
|---|---:|---:|
| Ridge, trained on US-101 (A) | 3.74 | 3.78 |
| Ridge, trained on I-80 (I1) | 3.77 | 3.49 |
| GRU, trained on US-101 (A) | 3.38 | 3.40 |
| GRU, trained on I-80 (I1) | 3.43 | 3.16 |

One training seed. Training on the other road costs the GRU 1.5 % on US-101 and 7.6 % on I-80. The ranking is the same in all four cases.

### 3.4 Which parts of the controller matter

Repaired controller of V1, recorded traffic. Distances count from the first sample here, in V1 from 4 s on; the V1 numbers do not change.

| | US-101 (C2), 60 runs: jerk, runs below 1.5 m | I-80, 90 runs: jerk, runs below 1.5 m |
|---|---:|---:|
| Reactive, tuned | 0.48, 0 | 0.64, 0 |
| **Repaired controller** | **0.35, 0** | **0.45, 0** |
| without the bound | 0.35, 3 | 0.48, 10 (one contact) |
| without the tuned fallback | 0.37, 2 | 0.45, 2 |
| fixed instead of online intervals | 0.35, 0 | 0.46, 0 |
| one visible leader instead of four | 0.36, 0 | 0.48, 0 |
| training seeds 2 and 3 | 0.37 and 0.35, 0 | 0.45 and 0.45, 0 |

- **Bound and fallback are both needed.** V1 could not separate them; the contact on I-80 happens without the bound even with the fallback.
- **Online intervals do not improve the controller** on clean data. Their value is honest coverage, see the main report.
- **Four leaders help the forecast far more than the ride.** With radar range only, jerk rises by 3 and 8 %. Most of the comfort
  gain needs no vehicle-to-vehicle radio.
- The rule of H8 holds for training seeds 1 and 2. Seed 3 meets it except for one detail on I-80: 0.002 % of the time is spent below a time gap
  of 0.9 s, with the reactive controller 0 %. Read strictly, that is a miss.
- Without the 26 cars with tracking faults, the reduction of jerk on I-80 is 32 % instead of 30 %.

### 3.5 Injected emergencies

Recorded traffic of block C with one invented event: 15 s into the run the leader brakes to a stop, or a car cuts in 2 m behind it. The other
cars keep their recorded paths. This shows how a controller reacts, not how often such events occur.

![Comfort and emergency](../figures/fig11_v2_emergency.png)

**What goes wrong.** The network has seen dense traffic, not emergencies. At 4 m/s², 1.6 s after the start of braking, the leader will stop within
1.8 m, but the network expects 25 m in the next 3 s (medians, block B). The 90 % interval is learned from the same traffic. The constraint does not act, and
firm braking (-2 m/s²) starts 0.6 s later than with the reactive controller. Without the bound the ego car creeps into the standing leader in 54 of 55 runs. The cut-in is harmless for all controllers
(47 runs, no contact).

This limits a claim of V1: coverage of 90 % on recorded traffic says nothing about rare events. A conformal bound is no
protection against a situation that was not in the calibration data.

**Three repairs were tried, on development block B only.**

| Design | Runs with contact at 4 / 6 / 8 m/s² (of 23) | Jerk against reactive | Verdict by the rule |
|---|---|---:|---|
| none (V1) | 13 / 10 / 9 | -30 % | - |
| 1. reactive law overrules the forecast below -0.5 m/s² | 0 / 0 / 0 | +47 % | rejected |
| 2. guard on stopping distance, best comfort without contact | 0 / 0 / 0 | +16 % | rejected |
| 3. guard on the measured braking of the leader | 0 / 0 / 2 | -19 % | misses both conditions narrowly |

No design met the rule (no extra contact **and** at least 20 % less jerk). The problem is therefore reported as **reduced, not solved**. Design 3 is part of
V2 and was then scored once, as an exploratory result:

| Design 3 | Contacts | Smallest distance [m], reactive in brackets | Jerk against reactive |
|---|---:|---:|---:|
| C2, recorded, 60 runs | 0 | 2.1 (1.6) | -23 % |
| I-80, recorded, 90 runs | 0 | 1.8 (1.6) | -20 % |
| C, braking with 2 / 4 / 6 / 8 m/s², 55 runs each | 0 / 0 / 0 / 0 | 1.4 / 0.8 / 0.6 / 0.4 (1.6 / 1.1 / 1.0 / 1.0) | - |

In an emergency the reactive controller still keeps more distance. Comfort and reserve pull in opposite directions, and this study found no setting that wins on both.

### 3.6 Edge cases

NaN, infinite and missing sensor values, a leader lost for 2 s, tracks of 1 to 45 samples, a standing leader, and 22,000 random inputs: all outputs
stay finite and within the limits (acceleration from -8 to 1.5 m/s², jerk up to 20 m/s³ in the emergency branch).

## 4. Round 3: check of the package

The compact package was unpacked into four empty folders, one of them with a space in its path, and `tum_acceptance` was run in Octave.

| Copy | Expected | Result |
|---|---|---|
| unchanged, twice | nothing fails | 6 passed, 0 failed, 4 NOT RUN, verdict `INCOMPLETE` |
| one controller gain changed by 0.1 %, one weight file exchanged | T4 and T6 fail | both failed |
| one file deleted, block C removed, NaN handling removed | T0 and T3 fail, T6 is NOT RUN | as expected |

The run takes 1 min 40 s on one core. V1 was not touched: the hash of its ZIP file is unchanged. The Simulink dry run (139 blocks, 153 lines, 8 cases) reproduces the
reference loop exactly. It is **not** a Simulink result. Logs: `results/logs/v2_*.txt`.

## 5. Still open

1. **Every MATLAB and Simulink check** (`ACCEPTANCE_TESTS.md`, T0-T9), under the author's own licence.
2. A controller that keeps the comfort and handles hard braking. It needs emergency data for calibration, or an independent emergency brake.
3. The official contest page could not be read by the cloud machine. Deadline, scoring and video length come from search summaries.
4. The Simulink scene of the video and all fields marked `AUTHOR`.
5. Both sites are Californian highways from 2005.

## 6. Addition: runs in real MATLAB and Simulink R2026b

Both runs took place on 29 December 2026 under the TUM campus licence (MATLAB Online, R2026b Update 2). Dot ran them in the author's session and reported the results. This package
holds transcripts, not the original logs.

| Check | V2 | V2.1 |
|---|---|---|
| T0-T6: syntax, unit tests, edge cases, 24 stored runs, demo, locked benchmark | passed | passed |
| T7: Simulink model | **failed**, built but not compiled | **passed** |
| - largest deviation from the reference loop, 24 runs (limit 1e-6) | not reached | 7.1e-15 |
| - negative control, actuator lag 0.41 instead of 0.40 s | not reached | detected, 3.8e-2 |
| T8: own network against `gruLayer` | passed, 4.17e-7 | passed, 4.17e-7 |
| T9: LSTM trained with the toolbox (optional, needs more data) | not run | not run |
| Verdict | FAILED | **ACCEPTED** |

**Why V2 failed.** The loop through the vehicle model stated no signal size, and the input `z` of the predictor became a scalar instead of 1 x 25. Section 2 claimed that the
sizes were fixed. That was true for the 8 unit delays only. V2.1 states the size of every signal between the subsystems and changes no algorithm, weight,
tolerance or test (`V2_1_SIMULINK_FIX.md`).

**What this shows.** The locked table, the stored closed-loop runs and the Simulink model agree in MATLAB and Octave. The model and the reference loop
share their step functions, so T7 confirms the implementation, not the quality of the controller. Training and the other tables were not repeated in MATLAB.
The weakness under hard braking (section 3.5) is unchanged. None of this is a safety certification.

**State of V2.2.** Code, weights and data are identical to V2.1. New are the records, the author checklist and the tool that puts a real screen recording into the video. The
recording itself does not exist yet. Of section 5, item 1 is done except T9; items 2 to 5 are open.
