# Protocol of V2.5-HF2: two mechanisms kept apart

Written on 2026-12-29 13:54:43 UTC, **before** any value of A or B was computed for a stored run. The runs themselves are known from V2.4-HF (jolts per minute, percentiles, warnings), so
nothing here is an independent confirmation. Accepted and untouched: V2.1, V2.4-HF R2, weights, controllers, stored runs.

The two mechanisms are the author's concepts (`AUTHOR_ANSWERS.md`). Formulas, values, expectations and tests are AI work (Claude). No people were tested.

## Events

A jolt is an episode of |jerk| above 2 m/s³ as in V2.4-HF (pauses up to 1 s do not split it). Peak p. Duration d: time with |jerk| of at least p/2 around it, so that a larger
jolt of the same shape does not count as longer. T: time since the previous jolt, or since the start of the evaluation (4 s).

## A. Startle against the background: one value per jolt

- Calm grows: G(T) = 1 - 20^(-T/T10), which is 0 right after a jolt and 0.95 at T10.
- Slight shaking reduces it: K = max(0, 1 - m/jc), m = mean |jerk| over the last T10 seconds, or since the previous jolt if that is shorter. No reset.
- Context S = G K, from 0 to 1. It uses the past only.
- Size M = (p/2)(d/1 s)^beta with beta below 1.
- **A = M (1 + g S). The factor g is unknown.** No value is chosen. Results are given for g from 0 to infinity, and the g at which a ranking would turn.

## B. Recurrence: one value per jolt, 0 for the first

B = sum over earlier jolts i of q_i (1 - 20^(-D/Tb)) exp(-D/tau), D = pause between the two jolts, q = ratio of the smaller to the larger peak if the direction is the same, otherwise 0.
Two jolts in quick succession count as one incident, very old ones are forgotten. B does not depend on the size of the jolts or on the ride between them.

B is a stand-in for "it happened again". **It is not a scale of worry, not a probability of a fault and not a diagnosis.** A and B are never added: how they would combine is not known.

## Candidates

| Symbol | Main | Also | Source |
|---|---|---|---|
| T10 | 10 s | 5, 7.5, 15, 20 | author's prior (Q3) |
| curve G | exponential | hyperbola, straight ramp | form: Q1, Q2 |
| jc | 2 m/s³ | 1, 4 | AI |
| beta | 0.5 | 0, 0.25, 0.75 | below 1: Q5; value: AI |
| first jolt of a run | T counted from the start | calm before the start | AI |
| Tb | 10 s | none, 3, 20 | after Q8 |
| tau | 60 s | 20, 180, none | AI |
| same kind | direction and peak | direction only, any | after Q8 |
| jolt limit | 2 m/s³ | 1.5, 3 | V2.4-HF |

**All combinations are computed** (A: 1080, B: 144) and the share with each ranking is reported. No value is changed after the results.

## Invented pairs

120 s, the same samples in another order, so that every measure that ignores order is equal by construction. Speed and acceleration return to zero.

| Pair | Changed | A | B |
|---|---|---|---|
| P1 | slight shaking before the jolts, or after them | differs | equal |
| P2 | the long pause comes first, or last | equal | differs |
| P3 | four jolts in a burst, or 12 s apart | differs | differs: **the two cannot be told apart** |
| P4 | jolts of one direction, or alternating (mirrored) | equal | differs |
| 2 x 2 | target jolt after calm or shaking, with or without earlier jolts | first factor only | second factor only |

## Expectations for the stored runs

Preview = accepted controller. Difference to the reactive one, cars resampled (2000 times), US-101 = C and C2, I-80 = I1 to I3. Block B only for checking the code.

| | Expectation | Refuted if |
|---|---|---|
| HA1 | Jolts of the preview come after a calmer ride: mean S is higher | the 95 % interval does not lie above 0 on both roads |
| HA2 | The ranking by A does not depend on the unknown g | it turns at some g of 0 or more on either road |
| HA3 | A says something new: over runs with a jolt, the rank correlation of the sum of M S per minute with every measure of V2.4-HF is below 0.9 | any is 0.9 or more, for either controller |
| HB1 | The preview has more recurrence (B per minute) on US-101 | the interval does not lie above 0 |
| HB2 | B says something new: over runs with two jolts or more, its rank correlation with jolts per minute is below 0.9 | it is 0.9 or more, for either controller |
| HW1 | A warning 3 to 5 s ahead is feasible with the GRU: recall and precision at least 0.5 on all test runs | any part fails, judged per controller |
| HW2 | Half the forecast error would be enough for the reactive controller | recall or precision is below 0.5 |

B is called **not assessable** where fewer than 20 runs of a controller have two jolts or more. Then no ranking by B is stated, whatever the interval says.

## Warning 3 to 5 s ahead

Stored look-ahead of V2.4-HF, unchanged: a warning is issued if the largest jerk expected 3 to 5 s ahead exceeds a threshold. The threshold is the lowest with at most one warning per minute on block B.
Main rule with the 1 s tolerance of amendment 1 of V2.4-HF, strict rule (3 to 5 s) also reported. The window 1 to 4 s must reproduce the accepted numbers of HF3.
**The failure of HF3 stays as it is.**

*Which forecast would be needed?* Blocks B and C, both controllers: the forecast speed of the followed car is mixed with its true future, error 0, 25, 50, 75 and 100 % of the GRU. This uses the future on purpose. It is a
calculation of requirements, not a warning system.

Nothing here shows that a warning reduces fright.

## What would refute A and B as models of people

| | Needed observation, same people, order balanced | Refuted if |
|---|---|---|
| A1 | fright by the same jolt after 2, 5, 10, 20 s of calm | it does not rise, or rises after 10 s as much as before |
| A2 | same jolt after 10 s of slight shaking | not between "right after a jolt" and "after calm" |
| A3 | peak 20 % larger against duration 20 % longer | duration counts as much or more |
| B1 | worry about the car after the same jolt with and without earlier ones, equal calm | no difference |
| B2 | earlier jolts of the other direction, or with a visible cause | as much worry as for the same kind |
| A and B | the 2 x 2 design above, fright and worry asked separately | history changes only fright, or calm changes only worry |

## Amendment 1 (2026-12-29 13:56:19 UTC, before any stored run was evaluated)

The invented pairs showed that the formula for B did not do what the text says. In a burst of four jolts, the first and the last are far enough apart to count as separate incidents, so that a burst
got almost the same B as four jolts 12 s apart (3.84 and 4.11). New formula, same parameters: every jolt has a weight U = 1 - 20^(-T/Tb), T = pause since the jolt just before it, U = 1 for the first.
B(k) = U(k) times the sum over earlier jolts i of U(i) q_i exp(-D/tau). In P2 the first pause of both partners now also contains the quiet tail that every later pause has, so that A is exactly equal.
The duration d now counts all samples of at least p/2 that are not more than 1 s apart. The first program stopped at the first zero crossing, so that a jolt 1.5 times as large counted as longer, against the text.

## Amendment 2 (2026-12-29 14:04:10 UTC, after the results were seen)

- The strict window (3 to 5 s) punishes every method: a jolt enters the look-ahead at 5 s, the warning is issued at once and is a little too early. Even the yardstick with the true future then reaches a recall of 0.11 only.
  Added: a warning if the jolt is expected 3 to 4 s ahead, right if it comes 3 to 5 s later. HW1 and HW2 are still judged by the main rule above.
- B with "no pause needed" was undefined for a pause of zero and is now 1. This concerned only the table of all combinations.
- No value of a candidate was changed.
