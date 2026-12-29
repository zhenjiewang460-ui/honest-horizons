---
title: "Fright and recurrence, kept apart"
subtitle: "Honest Horizons, human factors add-on V2.5-HF2. Exploratory, AI-assisted, not a study with people"
---

**Summary.** The author described two different effects of a jolt. This add-on gives each one a measure of its own: **A**, the fright of a sudden jolt after a calm ride, and **B**, the worry that something
is wrong because it happens again.

1. **A and B can be separated**, but only with the right comparison. Invented signals with the same rms, percentiles, peak and number of jolts change one and leave the other equal.
2. **In the stored rides, A changes nothing.** The context of a jolt is the same for both controllers, so A ranks them as the plain size of the jolts does.
3. **B cannot be judged on US-101**, because too few runs have two jolts. On I-80 it points to the preview controller, but the interval includes zero.
4. **A warning 3 to 5 s ahead is not feasible** with the present forecast. For the reactive controller more than half of the forecast error would have to go. For the accepted controller even the true future is not enough.

Nobody was tested. A and B are candidates that a study could refute. The accepted project and V2.4-HF R2, including the failed HF3, are unchanged.

## 1. From the author's answers to two measures

The concepts are the author's own: nine answers and explanations from 29 December 2026 (`AUTHOR_ANSWERS.md`). The formulas, values, code and this text were made with AI (Claude). Dot (AI) coordinated.

| | A: fright against the background | B: recurrence |
|---|---|---|
| Author's concept | sudden and unknown; stronger the longer it was calm, levels off after about 10 s; slight shaking reduces it a little; the peak counts more than the duration | it comes again after a calm phase: is something wrong with the car? |
| Measure | A = M (1 + g S) | B = U times the sum over earlier jolts of (U, likeness, memory) |
| Parts | size M = (peak/2)·√duration; context S = G K; calm G = 1 - 20^(-T/10 s); shaking K = 1 - mean jerk/2 | U: 0.95 after a pause of 10 s; likeness: same direction, similar peak; memory: 37 % left after 60 s |
| First jolt | has a value | always 0 |
| Not known | **the factor g** | how B relates to worry |

**"Three times or stronger" is not used as a number.** The author explained that this answer included the worry about repeated jolts. In these formulas, a second jolt after 10 s of calm can be "three times" as strong with any g
from 0 to about 2, if B is given a matching weight. One answer cannot fix two unknowns. So g is varied from 0 to infinity, and A and B are never added.

**B is not a scale of worry, not a probability of a fault and not a diagnosis.**

## 2. Signals that separate the two

| 120 s, partners have the same samples | rms | p99 | peak | jolts | A: size | A: context | B |
|---|---:|---:|---:|---:|---:|---:|---:|
| P1 shaking before the jolts | 0.45 | 1.69 | 3.0 | 3 | 4.02 | **3.42** | 1.90 |
| P1 the same shaking after them | 0.45 | 1.69 | 3.0 | 3 | 4.02 | **3.97** | 1.90 |
| P2 long pause first | 0.41 | 2.36 | 3.0 | 4 | 5.37 | 5.21 | **4.08** |
| P2 long pause last | 0.41 | 2.36 | 3.0 | 4 | 5.37 | 5.21 | **3.06** |
| P3 four jolts in a burst | 0.41 | 2.36 | 3.0 | 4 | 5.37 | **2.64** | **1.48** |
| P3 the same jolts 12 s apart | 0.41 | 2.36 | 3.0 | 4 | 5.37 | **5.21** | **4.08** |

![Same samples in another order. Above only A changes, below only B](../figures/hf2_1_pairs.png)

- **The case the author described is P3.** A jolt that returns after a calm phase raises A and B together. From this comparison nobody can tell which of the two people feel.
- **A 2 x 2 design can tell.** The same jolt after calm or after shaking, with or without earlier jolts: A follows only the first factor (context S 0.99 or 0.78), B only the second (0 or 1.07). All four signals have the same samples. This is the
  proposal for a study with people.
- Of the measures of V2.4-HF only the length and share of long episodes can differ within a pair. Rms, percentiles, peak and number of jolts are equal by construction.

## 3. The stored rides

Unchanged closed loops of V2.4-HF. Accepted preview controller against the reactive one, same cars, same samples.

| | US-101 reactive | US-101 preview | I-80 reactive | I-80 preview |
|---|---:|---:|---:|---:|
| rms jerk [m/s³] | 0.48 | 0.37 | 0.64 | 0.51 |
| jolts per minute | 0.36 | 0.56 | 1.32 | 1.15 |
| A: size per minute | 0.42 | 0.65 | 1.85 | 1.51 |
| A: context S at a jolt (0 to 1) | 0.75 | 0.75 | 0.53 | 0.54 |
| B per minute | 0.03 | 0.06 | 0.20 | 0.32 |
| runs with two jolts or more | 9 of 120 | 19 of 120 | 41 of 90 | 36 of 90 |

| Expectation, written before the calculation | Verdict |
|---|---|
| HA1 Jolts of the preview come after a calmer ride | **refuted**: S differs by +0.004 [-0.07, 0.06] and +0.007 [-0.05, 0.07] |
| HA2 The unknown g does not change the ranking | holds: for no g from 0 to infinity |
| HA3 A is more than an old measure under a new name | holds: largest rank correlation 0.60 and 0.69 |
| HB1 The preview has more recurrence on US-101 | **not assessable**: 9 and 19 runs, 20 were required |
| HB2 B is more than the number of jolts | holds, narrowly: rank correlation 0.72 and 0.89 (limit 0.9) |

**Why HA1 failed.** The preview rides smoother on average, but not in the seconds before a jolt. Traffic is already unsettled then, for both controllers (shaking factor K 0.84 and 0.86 on US-101).

**HA2 is good and bad news.** The unknown factor does no harm here. For the same reason, these rides cannot tell anything about it.

**B on I-80, not planned.** The preview has fewer jolts but a higher B: 1.6 times, difference +0.12 per minute [-0.02, 0.29]. Its jolts are more often of one kind: 88 % in the direction of braking, 65 % for the reactive controller. This is a hint, not a result.

## 4. Does the answer depend on the chosen values?

All 1080 combinations for A and 144 for B were computed (`multiverse_*.csv`).

![Bars: smallest to largest ratio of all combinations, A at g = 1](../figures/hf2_2_combinations.png)

- **The limit that defines a jolt decides, not the author's parameters.** At 1.5 m/s³ the preview is better in A and B on both roads. At 3 m/s³ it is worse on both. V2.4-HF found the same for the plain number of jolts.
- At the main limit of 2 m/s³ A is worse for the preview on US-101 in every combination and better on I-80 in 90 %. Settling time, curve, weight of the duration and shaking limit move the ratio, but rarely the ranking.
- The unknown g turns the ranking in 11 % of the combinations on US-101 at 1.5 m/s³ and in 14 % on I-80 at 2 m/s³, elsewhere in none.
- For B "same kind" matters: if every earlier jolt counts, the ratio on I-80 falls below 1 in more than half of the combinations.

## 5. A warning 3 to 5 s ahead

The author's ideal is a **reliable** warning 3 to 5 s ahead; too early makes tense. Same stored look-ahead and rules as HF3, only the window is new.

| All test runs | Reactive: recall | precision | false per right one | Preview: recall | precision | false per right one |
|---|---:|---:|---:|---:|---:|---:|
| HF3 again, 1 to 4 s, GRU | 0.23 | 0.20 | 3.9 | 0.07 | 0.10 | 9.3 |
| 3 to 5 s, GRU | 0.12 | 0.10 | 8.9 | 0.09 | 0.09 | 9.7 |
| 3 to 5 s, GRU with interval | 0.19 | 0.10 | 9.1 | 0.10 | 0.12 | 7.1 |
| 3 to 5 s, true future (yardstick) | 0.78 | 0.68 | 0.5 | 0.30 | 0.31 | 2.3 |

**HW1 is refuted for both controllers.** Required were 0.5 and 0.5. The later and more comfortable window is harder than the one of HF3. A stricter window and a fairer one, added after the results, give the same verdict (`warning.csv`).

**The burden.** Over all test runs the accepted controller produces 0.82 jolts per minute. A warning with recall 0.5 and precision 0.5 could afford one false alarm in about 2.5 minutes. The GRU gives one in about 90 s and announces one jolt in eleven. Nine of ten
warnings would put a passenger on alert for nothing.

![Error of the forecast reduced with the true future, block C, main window](../figures/hf2_3_forecast_needed.png)

**Which forecast would be needed?** Here the forecast was improved with the true future on purpose. With a quarter of the error left, the reactive controller reaches 0.90 and 0.59. With half of it, 0.58 and 0.45: **HW2 is refuted, narrowly**, and the fairer window just
passes (0.52 and 0.55). Only 31 jolts stand behind these numbers. For the accepted controller no forecast of the car ahead is enough: with the true future 0.36 and 0.36. A warning system for it would also have to know its later reactions, or the controller would have to
announce its own plan.

**None of this shows that a warning reduces fright.** That was not tested.

## 6. Where A and B fail

| Counterexample (`counterexamples.csv`) | Result | Meaning |
|---|---|---|
| Peak 1.99 or 2.01 m/s³ | A = 0 or 0.90 (size) | a hard limit for a soft experience |
| 60 s of slight shaking, no jolt | A = 0, B = 0 | **lasting discomfort is not covered**; the measures of V2.4-HF stay necessary |
| Six stops in a queue | B = 8.7 | B grows although everybody sees the cause; two unexplained jolts give 0.8. The author's concept is about an *unknown* cause, the formula does not know the difference |
| Same ride cut into two halves | B = 1.6 instead of 4.1 | stored runs last about 74 s, too short for B |
| Jolt 2 s after the start | context 0.63 or 1.28 | the ride before the recording is unknown |

They may be used to plan a study and to describe simulated longitudinal rides next to rms and the measures of V2.4-HF. They must not be used to rate a real car, to detect a fault, or to claim comfort or safety. Road bumps, lateral and vertical motion, the seat, what the passenger sees and
expects are all missing.

## 7. Limits of this work

- One person's judgement, passed on in meaning by an AI tool. Four points were not asked and were set by the AI (`AUTHOR_ANSWERS.md`).
- All blocks were known from V1, V2 and V2.4-HF. The protocol fixed formulas and expectations before A and B were computed, but the jolts per minute were already known.
- The formula of B and the measurement of the duration were corrected on the invented signals before any stored ride was evaluated (amendment 1). One window was added after the results (amendment 2).
- Computed in GNU Octave 8.4. **V2.5-HF2 has not been run in MATLAB yet.** V2.4-HF R2 has, see `TEST_REPORT.md`.
- The author has not yet confirmed the formulas or made their own change (`../author/`).

Traffic data: NGSIM, U.S. DOT, CC BY-SA. The files in `hf/data` and `hf2/data` are derived from it and carry the same licence.
