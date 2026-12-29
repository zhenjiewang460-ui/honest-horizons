# Evaluation protocol (frozen before the test block was scored)

| Block | Recording | Role |
|-------|-----------|------|
| A | US-101, 07:50-08:05 | training (stops 60 s before B starts) |
| B | US-101, 08:05-08:20 | all development decisions, later calibration |
| C | US-101, 08:20-08:35 | **locked temporal test** |
| I1-I3 | I-80, 16:00-16:15, 17:00-17:30 | **locked external site** (used only if the original files are available) |

Until this file was written, no forecast error, interval or controller had been
computed on C. What had been looked at: file size, number of vehicles, time stamps
and mean speed, during the data audit.

One change was made after the first version of this file and before C was scored: a
closer look at block B showed that the comfort-tuned reactive ACC stopped 0.1-0.8 m behind
its leader, which the time-gap metric does not show. The smallest distance was added as a
metric, both controllers were tuned again under the rule below, and H5 was extended by
the distance condition. Its time-gap condition became one-sided, because its purpose is to
exclude a win by keeping more distance. The complete evaluation script was rehearsed once on
block B (`results/logs/rehearsal_on_B.txt`) to find programming errors.
The file hashes in `protocol_freeze.sha256` were then renewed.

**Rule for ACC gains (block B, 20 vehicles).** Lowest rms jerk among settings that never
come closer than 1.5 m, spend at most 1 % of the time below a 0.9 s time gap and keep a
mean time gap of at most 2.0 s. The same rule applies to reactive and preview controllers.

Frozen choices: Kalman noise levels (block A), GRU size and training options, number of
leaders, masking and noise augmentation, conformal step size, ACC gains and conditions
(all block B).

## Hypotheses and what would refute them

| | Statement, scored on C | Refuted if |
|---|---|---|
| H1 | The GRU with four leaders beats ridge regression and IDM at 5 s | a paired 95 % interval includes 0 |
| H2 | Seeing four leaders instead of one lowers the 5 s RMSE by at least 10 % | reduction below 10 % |
| H3 | Zero-phase filtered inputs (2.1 s) make the same GRU look at least 10 % better at 5 s and 50 % better at 1 s | smaller effect |
| H4 | Online conformal intervals cover 88-92 % at 1, 3 and 5 s | any of the three outside |
| H5 | Preview with GRU and bound lowers rms jerk by at least 20 % against the tuned reactive ACC, with a mean time gap at most 0.1 s longer, no more time below 0.9 s, and a smallest distance over all runs that is not shorter | any part fails |
| H6 | Only the time gap is a stable style descriptor (split-half r >= 0.5 after adjusting for traffic); the other four stay below 0.5 and cluster labels agree with ARI < 0.3 | any part fails |
| H7 | On I-80, coverage of the static intervals is off by more than 3 points, the online ones stay within 3 points | either part fails |

Statistics: vehicles, not windows, are resampled (500 draws). Results are reported
whether or not they support the hypothesis.

## Addendum, 2026-12-27, 11:16 UTC, written before any of these data were scored

The original files became available after block C had been scored. Looked at so far: rows,
vehicles, time stamps, lanes, vehicle density and mean speed.

| Block | Recording | Role |
|---|---|---|
| I1, I2, I3 | I-80, 16:00-16:15, 17:00-17:15, 17:15-17:30 (original values, ITS DataHub) | external site |
| C2 | US-101, last 209 s of the 08:20-08:35 file, missing in the public mirror; starts 90 s after block C ends | second temporal test |

- Models, calibration quantiles and gains stay exactly as they were for block C.
- Upper time limits follow the old rule (last entry of a vehicle).
- **H7** is judged on coverage pooled over the windows of I1-I3. Single recordings are
  reported as well.
- **H8 (new).** With the tuned reactive gains as fallback, the preview controller with GRU
  and bound fulfils all four conditions of H5, clean sensing. Judged separately on C2 (up to 60 leaders) and on
  I-80 (30 leaders per recording). Refuted if any condition fails.
- H1, H2, H3, H4 and H5 are reported on the new blocks with unchanged rules. They describe
  transfer, they do not replace the verdicts from block C.
- `experiments/final_external.m` applies the rules mechanically.
