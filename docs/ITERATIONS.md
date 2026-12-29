# Three iterations: what was tried, what failed, what was changed

Every number on this page is from **development block B**. Results of the locked test
block are in the README and in `results/final_C_*.csv`. RMSE is measured along the road.

## Iteration 1 - Make the comparison honest before making it better

**Question.** How much of a good score comes from the evaluation and not from the model?

**Built.** Data audit, causal Kalman filter, ten forecasters (constant speed, constant
acceleration, IDM platoon, Newell wave with 1-4 leaders, nearest neighbours, ridge
regression, GRU with 0-4 leaders), leakage audit with equal training size and equal test
windows, unit tests.

| Leak | GRU, change of the 5 s RMSE | 95 % interval [m] |
|------|---:|---:|
| Random windows instead of an earlier time block | -8.1 % | -0.59 to -0.10 |
| Random vehicles from the same minutes | -2.6 % | -0.14 to -0.03 |
| Inputs smoothed with a zero-phase filter, 1.1 s | -8.7 % | -0.37 to -0.25 |
| the same, 2.1 s | -15.4 % | -0.64 to -0.47 |
| the same, 4.1 s | -25.0 % | -0.95 to -0.77 |

**Expected** the split to matter most. **Found** that smoothing matters more. At 1 s the
zero-phase filter (2.1 s) even cuts the error by 65 %.

**Control.** Is the filter just better at removing noise? One-sided fits with the same
polynomial windows do not help (ridge, 5 s: 3.91 and 3.97 m, Kalman 3.87 m, zero-phase 3.55
and 3.36 m). The gain comes from the future samples.

**Failed and fixed.** Absolute-spacing Newell model (replaced); numeric precision in the
GRU gradient; a "no leader" ablation that still contained the leader (5 s RMSE of the ridge
model without a leader: 4.89 m before the fix, 6.52 m after it).

**Null result.** Adding the wave forecast to the GRU ("hybrid") changes the 5 s RMSE from
3.41 to 3.39 m. The network finds the wave information in the leader states by itself.

## Iteration 2 - From a point to a statement one can rely on

**Questions.** Does a 90 % interval contain 90 % of the outcomes when traffic changes?
What happens with noisy sensors or missing radio? Is "driving style" a usable input?

**Built.** Error-scale model, split-conformal calibration that counts vehicles instead of
windows, online tracking whose feedback arrives only when the outcome is known, training
with random leader drop-out and noisy copies.

**Found.**

- Fixed intervals calibrated on part of block A cover too much on block B (0.93-0.94 at
  5 s). The online version returns to 0.91 with about 10 % narrower intervals.
- The plain GRU is fragile: 0.3 m of added position noise doubles its error (3.48 to 7.33 m
  at 5 s). Training with noise costs 0.17 m on clean data and limits the damage to 0.31 m.
- Of five style descriptors only the time gap is similar in both halves of a passage
  (r = 0.70 after adjusting for traffic). The others reach 0.21 at most. Clusters of
  drivers do not survive the split (ARI 0.15 or less). The plan to feed a "style class" into the
  forecaster was therefore **dropped**. The model already sees the gap itself.

## Iteration 3 - Does the forecast help a vehicle?

**Question.** Does the better forecast improve a following car, and is the comparison fair?

**Built.** Step functions for Simulink, a script that builds the model, a reference
simulation, wiring check, ACC with forecast preview and lower conformal bound.

**Failed and fixed.**

1. A forecast constraint added to a standard ACC gave no gain. Moving the ACC law one
   second ahead (preview) did.
2. The baseline got its own search over the gains. It first won on comfort by stopping
   0.1-0.8 m behind its leader. The time-gap metric cannot see that. The smallest distance
   became a metric and a hard rule. 45 of 182 reactive settings pass it
   (`results/dev_acc_grid.csv`).
3. On clean data the bound adds little to the preview controller: rms jerk 0.343 with it and
   0.346 without it. Its benefit is distance (2.4 m instead of 1.6 m closest approach).

**Then** the protocol, the decision rules and file hashes were frozen, and block C was
scored once. H1-H4 and H6 held. **H5 failed**: 29 % less jerk, but one run came within 0.8 m
of the leader (tuned reactive ACC: 1.9 m).

**After the test (exploratory, block C has been seen).**

- *Cause.* No forecast exists in the first 4 s of a track. The controller then used the reactive
  law with the soft preview gains. That combination fails the distance rule in the grid of
  block B. It had been tested as part of the whole, never as a mode of its own.
- *Repair.* The tuned reactive gains are used until the forecast is ready. Closest approach
  2.0 m, rms jerk 0.34 m/s3, no run below 1.5 m (`results/posthoc_C.csv`).
- *Side result.* Without the conformal bound the repaired controller still comes within
  0.4 m. The interval is needed for distance, not for comfort.
- *Confirmation.* The original files of I-80 and of the last minutes of US-101 became
  available only then. An addendum to the protocol was written first (H8, pooling rule for
  H7), then both were scored. H7 and H8 held. The unrepaired controller failed again.
- *Bad news from I-80.* The lead over ridge regression shrinks to 0.10-0.32 m, the wave
  hybrid is worse than the plain GRU, and the GRU without leaders loses against constant speed.

## V2 - Attack the result

**Question.** What breaks if somebody who does not believe the numbers looks at them?

- *Review of the MATLAB and Simulink code.* Six weak points: random selection of cars, signal sizes in loops, variables outside the
  model, NaN handling, a wrong release number, one assumed GRU convention. All changed. None of it had run in MATLAB at that time.
- *Independent audit.* A separate program confirms units, targets, network output and errors.
- *Injected braking.* The preview controller fails: contact in 11, 9 and 6 of 55 runs at 4, 6 and 8 m/s². The forecast and its interval do not know emergencies.
- *Three repairs, block B only.* Switching to the reactive law works but doubles the jerk. A guard on stopping distance cannot tell traffic
  from an emergency. A guard on the measured braking of the leader comes close to the rule and misses it. Reported as reduced, not solved.
- *Data faults.* 26 of 90 followed cars on I-80 jump by metres in the recording. The comparison survives their removal.
- *Less than hoped.* Online intervals and radio range contribute little to the ride itself.

## V2.1 and V2.2 - Real Simulink

- *First run in R2026b.* T7 failed. The model was built but not compiled, because the loop through the vehicle stated no signal size.
- *Repair, V2.1.* Sizes stated at every subsystem output. The dry run learned to look for open sizes and finds 37 in V2. No algorithm, tolerance or test was changed.
- *Second run.* Accepted: 24 runs, largest deviation 7.1e-15, negative control detected.
- *V2.2.* Records, author checklist and recording plan. No code, weight or data file differs from V2.1.
