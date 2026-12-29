---
title: "Lasting jerk, jolts and warnings"
subtitle: "Honest Horizons, human factors add-on V2.4-HF. Exploratory, AI-assisted, not a study with people"
---

**Summary.** The add-on asks whether one number, rms jerk, hides a difference between two rides. It does. Whether passengers would notice the difference is not known.

1. The accepted preview controller has less lasting jerk than the reactive one on both roads. On US-101 it also has **more** jolts: 0.56 instead of 0.36 per minute.
2. The additional jolts come from the braking guard that V2 added against hard braking. Without it there are fewer jolts than with the reactive controller.
3. **Warning of a jolt from the stored forecast is not feasible.** For the accepted controller it is no better than chance.

Nothing in the accepted project was changed: weights, controllers, Simulink model, T0 to T9 and the locked conclusions stay as they are.

## 1. The question

The direction of this add-on and the ideas behind it are the author's own, from riding and test driving (general experience, no company data):

- **Lasting discomfort.** Lasting slight shaking keeps a person tense. A smooth ride with a rare strong jolt is more comfortable overall.
- **Fright.** A sudden jolt after a calm phase feels stronger than it is.
- **Early warning.** If a jolt can be foreseen, a suitable warning might avoid the fright.

These are **hypotheses from one person's experience**. They decide what is measured here. They are not results. AI tools passed them on (Dot) and turned them into
measures, code and text (Claude); see `CONTRIBUTIONS_HF.md`. The expectations HF1 to HF3 below were worded by the AI and are about controllers and a forecast, not about
people. **Where one of them is refuted, the author's hypotheses are not.** Those need a study with people.

A simulated longitudinal jerk is not a ride. Road roughness, vertical and lateral motion, the seat and the person are missing. All limits below are
candidates without human evidence. The protocol was written after block B had been seen and before the other blocks were run (`PROTOCOL_HF.md`).

## 2. Why rms is not enough: invented signals

| 60 s of jerk | rms | time above 0.3 | longest episode | peak | jolts | mean | fourth-power mean |
|---|---:|---:|---:|---:|---:|---:|---:|
| 1a two jolts in a calm ride | 0.40 | 5 % | 1.8 s | 2.9 | 2 | 0.09 | 0.95 |
| 1b lasting slight jerk | 0.40 | 53 % | 59.2 s | 0.8 | 0 | 0.34 | 0.49 |
| 3a jolt right after a rough phase | 0.36 | 19 % | 31.4 s | 3.0 | 1 | 0.17 | 0.82 |
| 3b the same jolt after 13 s of calm | 0.36 | 19 % | 29.0 s | 3.0 | 1 | 0.17 | 0.82 |

![The upper pair has the same rms, the lower pair even the same samples](../figures/hf1_same_rms.png)

- **1a and 1b have the same rms and are different rides.** The mean prefers the jolts, the fourth power prefers the lasting jerk. Fourth-power averaging is the idea behind
  the vibration dose value [1]. If people share the author's preference at equal rms, that rule would point the wrong way here. Only a study with people can tell.
- **3a and 3b show a gap in this add-on.** No descriptor used here measures how abrupt a jolt is *after calm*, the second half of the author's observation. This part was left to the author
  (`hf/author/`). It is **not done yet**.

## 3. The two controllers in the same traffic

Same recorded leader, same samples. US-101: 120 runs, 145 min. I-80: 90 runs, 111 min.

| | US-101 reactive | US-101 preview | US-101 guard off | I-80 reactive | I-80 preview | I-80 guard off |
|---|---:|---:|---:|---:|---:|---:|
| rms jerk [m/s³] | 0.48 | 0.37 | 0.34 | 0.64 | 0.51 | 0.45 |
| time above 0.3 m/s³ | 46 % | 31 % | 30 % | 50 % | 34 % | 34 % |
| time in episodes of 5 s or more | 39 % | 15 % | 15 % | 43 % | 28 % | 25 % |
| 99th percentile | 1.45 | 1.31 | 1.12 | 2.27 | 2.10 | 1.70 |
| jolts per minute above 1.5 | 1.29 | 0.87 | 0.44 | 2.90 | 1.76 | 1.15 |
| **jolts per minute above 2** | **0.36** | **0.56** | **0.19** | **1.32** | **1.15** | **0.49** |
| jolts per minute above 3 | 0.06 | 0.28 | 0.06 | 0.40 | 0.74 | 0.25 |

![Left: both groups of descriptors. Right: values below 1 mean smoother than the reactive controller](../figures/hf2_lasting_or_jolts.png)

**HF1, "less lasting jerk but more jolts": refuted as written.** It holds on US-101 (+0.20 jolts per minute, 95 % interval 0.06 to 0.33) and fails on I-80 (-0.17, interval -0.42 to 0.10). The answer
depends on the limit: above 1.5 m/s³ the preview has fewer jolts on both roads, above 3 m/s³ it has more on both.

**HF2, "the guard causes the additional jolts": supported.** Without the guard there are fewer jolts than with the reactive controller (US-101 -0.17, interval -0.30 to -0.06; I-80 -0.83,
interval -1.05 to -0.59). Smoothing the recorded positions removes only a small part of the jolts (block C: 0.61 to 0.52 per minute), so measurement noise is not the main reason.
**This is no advice to remove the guard.** In V2 it reduced the runs with contact behind an invented emergency stop from 13, 10 and 9 to 0, 0 and 2 of 23. It is a trade between rare emergencies and
everyday jolts that rms jerk did not show.

**No weighting of people was invented.** The right figure shows the generalised mean of |jerk| for many exponents. On US-101 the preview is smoother up to exponent 3, undecided at 4 and rougher from 5 on. On I-80 it is smoother at
every exponent. So the ranking on US-101 depends on how strongly people weigh jolts, which is unknown.

**Negative results.** Rms is not useless: over windows of 20 s it ranks almost like the time above 0.3 m/s³ (rank correlation 0.84) and the peak (0.83 and 0.90). But in 81 of 352 windows on
US-101 with lower rms for the preview, its peak was higher. And the jerk of the *recorded drivers* cannot be used: its rms falls from 5.6 to 1.1 m/s³ when the smoothing window grows from
1.1 to 4.1 s. The video positions are too coarse for a third derivative.

**What this adds to V2.** V2 reported 20 to 23 % less rms jerk for the accepted controller. The numbers stay true. They should no longer be quoted without the jolts.

## 4. Could the car have warned?

At every moment t0 the frozen control law is run 5 s ahead behind an assumed motion of the leader. It uses the state, the command, the forecast and the interval known at t0. A warning is issued if a jerk
above a threshold is expected 1 to 4 s ahead. The threshold is the lowest with at most one warning per minute on block B. The recorded future decides only whether a warning was right.

| All test runs, 257 min | Reactive: recall | precision | chance | Preview: recall | precision | chance |
|---|---:|---:|---:|---:|---:|---:|
| Constant speed | 0.17 | 0.17 | 0.09 | 0.16 | 0.11 | 0.12 |
| Constant acceleration | 0.17 | 0.15 | 0.11 | 0.12 | 0.08 | 0.11 |
| **GRU** | **0.23** | **0.20** | 0.11 | **0.07** | **0.10** | 0.10 |
| **GRU with interval** | **0.22** | **0.18** | 0.13 | **0.09** | **0.08** | 0.12 |
| True future of the leader (yardstick) | 0.84 | 0.64 | 0.15 | 0.45 | 0.38 | 0.16 |

*Amended scoring, 0.65 to 1.0 warnings per minute. Chance: recall of the same number of warnings at randomly shifted times. The median lead of the few correct GRU warnings is about 3 s.*

![Dashed: the minimum required by the protocol](../figures/hf3_warning.png)

**HF3, "a warning is feasible": refuted for both controllers.** Required were 0.5 recall and 0.5 precision. As first written, the protocol gives 0.13 and 0.17 for the GRU with the reactive controller, 0.06 and 0.08 with the
preview. It had an edge error that punished warnings issued slightly early. The table uses the corrected rule, which is kinder to the warning and was set **after** the results had been seen. No threshold, no horizon
from 2 to 4 s and no jolt limit from 1.5 to 3 m/s³ changes the verdict (`warning_curve.csv`, `warning_horizon.csv`).

**Where it fails.** The look ahead itself is exact: with the later measurements and forecasts it reproduces the later jerk to 1e-15.

- *Reactive controller:* the missing piece is the leader. The expected jerk correlates 0.91 with the real one if the leader's future is known, 0.33 with the GRU. An error of 3.4 m at 5 s is good for a position and
  far too coarse for a third derivative.
- *Preview controller:* even the true future of the leader gives only 0.63. The rest is its own reaction to measurements and forecasts that do not exist yet, including the guard.

**Counterexample.** If the leader brakes without warning to a stop (invented, 4 or 8 m/s²), the jolt follows 0.5 to 0.9 s later (medians). No warning came before the cause, and only 0 to 29 % came at least 1 s before
the jolt. One second is a candidate for the shortest useful time, taken from a study on motion sickness that gave sound cues 1 s ahead [2]. Fright was not its subject.

**The author's idea of a warning is not refuted.** Only this forecast fails to supply one in time. A warning would also not make the ride smoother: it leaves the jolt as it is. Whether it reduces fright or only annoys (here about four of five or more would be false) can only be shown with people.

## 5. Limits

- Exploratory. All blocks had been used in V1 and V2 for other questions. One training seed. The leader does not react.
- Jolts are few: 28 to 147 per road and controller in section 3. The intervals resample cars, not roads.
- Limits, bridge times and the 1 s lead are candidates. `ride_sensitivity.csv` shows other values.
- 26 of the 90 I-80 cars have tracking faults. Without them HF1 still fails on I-80 (-0.05, interval -0.37 to 0.28) and HF2 still holds.
- Computed in GNU Octave 8.4 from the MATLAB sources. **The add-on has not been run in MATLAB yet.**
- No participants, no comfort rating, no safety assessment, no use in a car.

## 6. What would come next

1. The author's own measure for a jolt after calm (`hf/author/`).
2. A study with people, after ethical approval: equal rms, jolts against lasting jerk, with and without a cue. It would measure what section 3 leaves open.
3. Asking a smaller question than "when is the next jolt", for example whether the next 10 s will be calm.

## Sources

Read only as search summaries, not in the original. **To be checked by the author before they are cited in the submission.**

1. Government guide to whole-body vibration, acceleration-based VDV: https://www.mlsi.gov.cy/mlsi/dli/dliup.nsf/All/BD78D46BA36D6EB7C2257E0A003E51DB/%24file/vibrations_final_guides_EN.pdf#page=95. The fourth-power jerk measure here is not VDV or an ISO compliance metric.
2. Kuiper et al. (2020), Knowing what's coming: anticipatory audio cues can mitigate motion sickness. Applied Ergonomics 85, 103068. https://doi.org/10.1016/j.apergo.2020.103068. Motion sickness, not the proposed startle/recurrence model; see final source notes.

Traffic data: NGSIM, U.S. DOT, CC BY-SA, see `data/README.md`. The stored runs in `hf/data` are derived from it and carry the same licence.
