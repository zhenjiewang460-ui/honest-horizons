# Protocol of the human factors add-on (V2.4-HF)

Written on 29 December 2026 after looking at development block B and **before** the runs on blocks C, C2, I1, I2 and I3.
Exploratory: V1 and V2 have already used all of these blocks for other questions, so nothing here is an independent confirmation.

**Frozen, not touched:** weights, controllers, Simulink model, T0-T9, locked tables, all conclusions of V1 to V2.3.

## Starting point

An observation of the author from riding and test driving (no company data): a ride that is smooth apart from a rare strong jolt feels better overall than
lasting slight shaking; but a jolt after a calm phase feels stronger than its size, and a warning might take away the fright. This is **a hypothesis of one
person**, not a finding. A simulated longitudinal jerk is not a ride: no road roughness, no vertical or lateral motion, no seat, no person.

## Candidate parameters (no human evidence behind the exact values)

| Symbol | Meaning | Main | Also reported |
|---|---|---|---|
| jS | slight but lasting jerk above | 0.3 m/s³ | 0.15, 0.5, 0.9 |
| bridge | pause that does not end an episode | 1.0 s | 0.5, 2.0 |
| minLen | shortest long episode | 5 s | 3, 10 |
| jJ | jolt above | 2.0 m/s³ | 1.0, 1.5, 3.0 |
| sep | pause between two jolts | 1.0 s | - |
| Lmin | shortest useful warning time | 1.0 s | 0.5, 2.0 |
| H | look ahead | 4 s | 2, 3, 5 |

2.0 m/s³ was set on block B: 0.5 to 0.9 jolts per minute there, so it is "rare". 0.3 m/s³ is close to the middle of the distribution on B.

## Controllers and data

1 reactive, tuned. 2 preview with GRU, bound, fallback and guard: the accepted controller. Both follow the same recorded car over the same samples, from 4 s on.
3 is controller 2 without the braking guard of V2. It is a diagnosis, not a proposal. B: 24 cars. C, C2: 60 each. I-80: 90. Resampling is by followed car.

## Questions

| | Expectation written before the runs on C, C2 and I-80 | Refuted if |
|---|---|---|
| HF1 | Controller 2 has less lasting jerk but more jolts than controller 1 | either part fails on US-101 (C and C2 together) or on I-80 |
| HF2 | The braking guard causes the additional jolts: controller 3 has no more jolts than controller 1 | controller 3 has more on US-101 or I-80 |
| HF3 | A warning from the stored forecast is feasible: on C, C2 and I-80 together, recall and precision are both at least 0.5 at the threshold set on B, and recall is above that of the same number of randomly shifted warnings | any part fails, judged per controller |

No combined comfort score is formed. How much a jolt counts against lasting jerk is a question for people. Instead, the generalised mean of |jerk| is given for
exponents from 1 to 12: at which exponent does the ranking of the controllers turn?

## Warning

At every sample t0 the future jerk of the ego car is computed by running the frozen control law and the actuator lag 5 s ahead behind an **assumed** motion of the
followed car. Known at t0: own state, issued command, estimated state of the followed car, stored forecast and interval. Assumed: the forecast comes true, no later
measurement brings news. The score is the largest |jerk| expected between t0+Lmin and t0+H.

| Score | Assumption about the followed car | Role |
|---|---|---|
| jerk now | none, present jerk of the ego car | baseline |
| leader now | none, present measured acceleration of the followed car | baseline |
| constant speed / constant acceleration | as named | baselines |
| GRU | stored forecast | candidate |
| GRU with interval | largest of forecast, lower and upper 90 % bound | candidate |
| true future | recorded motion of the followed car | **yardstick only, impossible in reality** |

*Issue.* A warning is issued if the score exceeds the threshold, no earlier warning is still valid (H) and no jolt is under way.
*Right* if a jolt begins between t0+Lmin and t0+H, otherwise false. *Recall*: share of jolts with such a warning. *Burden*: warnings per minute.
Jolts and warnings without a complete window are not scored. The true future decides only whether a warning was right, never whether it is issued (tested by scrambling the future).

*Threshold.* Per score and controller the lowest one with at most 1 warning per minute on block B. It is then used unchanged on C, C2 and I-80.

*A warning changes nothing in the ride.* All numbers describe warnings that the simulated car would have issued. Whether they reduce fright, or annoy, needs a study with people.

## Amendment 1 (after the results of C, C2 and I-80 were seen)

The first evaluation had an edge error. The expected jerk often rises 0.1 to 0.5 s before the jolt limit is crossed. A warning was then issued just outside the window,
counted as false **and** blocked the next one while it was valid. A correct look ahead was punished: even the yardstick that knows the true future reached a recall of 0.18 to 0.33
only. Amended rule: a warning stays valid for H + 1 s, and a jolt in this longer window counts. The threshold is set on B again. **Both versions are reported.** HF3 is judged by
the protocol as first written; the amended version is more favourable to the warning.

## Note on authorship (added last, changes no rule)

The hypotheses in "Starting point" and the direction are the author's own. HF1, HF2 and HF3, all parameters and all rules were worded by the AI assistant (Claude). A verdict on HF1 to HF3 is no verdict on
the author's hypotheses. See `CONTRIBUTIONS_HF.md`.
