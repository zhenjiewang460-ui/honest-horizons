# V2 stress protocol (written before any V2 run)

All blocks have been seen in V1. Everything here is therefore a **stress test or an audit, not a
new confirmation**. The verdicts H1-H8 of V1 are not replaced. What is fixed in advance: data,
cases, metrics, and what would count as a problem. Models, calibration and gains are those of V1.

| | Test | Data | Counts as a problem if |
|---|---|---|---|
| S1 | Smallest distance from the first sample on. V1 measured it from 4 s on, after the start-up phase | C2 (60 leaders), I-80 (90) | the repaired controller comes closer than the tuned reactive one |
| S2 | Ablation of the repaired controller: without bound, without fallback, fixed instead of online intervals, one visible leader instead of four | same | not a pass/fail test. A part is called useful if removing it raises the number of runs below 1.5 m or raises rms jerk by 5 % |
| S3 | Other training seeds (2 and 3) in the repaired controller | same | the H8 rule fails for a seed |
| S4 | Injected hard braking: at 15 s the recorded leader brakes with 2, 4, 6 or 8 m/s² to a stop. All other cars keep their recorded path | block C, leaders with at least 3 m/s at 15 s | more contacts than the tuned reactive controller |
| S5 | Injected cut-in: at 15 s a 4.5 m car appears 2 m behind the leader and copies its motion | block C, leaders with at least 6 m/s at 15 s | more contacts than the tuned reactive controller |
| S6 | Reverse transfer: train on I-80 16:00 (I1), test on I-80 17:15 (I3) and US-101 (C); one seed | I1, I3, C | not a pass/fail test |
| S7 | Error tails: 95th and 99th percentile, share of the squared error in the worst 1 % of the windows, implausible forecasts | C, I1-I3 | reported |
| S8 | Independent audit with separate code (Python, NumPy): units against the original files in feet, forward pass of the network, coverage, cars shared by blocks, origin of the normalisers | raw files, A, B, C | any disagreement |
| S9 | Edge cases: NaN and missing sensors, very short tracks, standstill, extreme controller inputs, mixed-up tracks | synthetic numbers, labelled | not finite, limits violated |

S4 and S5 mix recorded traffic with an invented event. They show how the controllers react, not how
often such events happen, and they are no safety assessment.

## Addendum, 28 December 2026, written after S4 was seen on block C and before the repair was tested

**Seen.** With injected braking of 4 m/s², the repaired preview controller touched its leader in several
runs on block C, the tuned reactive controller in none. The same happens on development block B.

**Cause, from traces on block B.** The network keeps forecasting the usual flow: 1.6 s after the start of braking it expects 25 m in the
next 3 s (median), while the leader covers 1.8 m. The lower end of the interval is wrong as well, because its width was learned from
normal traffic, and the online update is too slow. The constraint does not act and firm braking (-2 m/s²) starts 0.6 s later than with the reactive controller.

**Repair (guard).** The tuned reactive law runs next to the preview law. If it asks for less than
`aGuard`, or if the monitor has withdrawn its trust, the lower of the two commands is used. The forecast may
smooth gentle following; it can no longer cancel hard braking.

**Choice of `aGuard`, block B only.** Candidates -0.5, -1.0, -1.5 and -2.0 m/s², 24 leaders. Admissible: with injected
braking of 2, 4, 6 and 8 m/s² and with the cut-in, no more contacts than the tuned reactive controller; in
recorded traffic a smallest distance not shorter than the reactive one. Among the admissible values, the one with the lowest rms jerk.

**Test (S10), once, with the chosen value.** Recorded traffic: C2 (60 leaders) and I-80 (90), the four conditions of
H8. Injected events: block C, S4 and S5. The repair fails if a condition of H8 fails or if there are more contacts than
with the reactive controller at any level. All data had been seen with other controllers, so this is a stress test of
a repair and not an independent confirmation.

**First design rejected on block B.** No test data were used. The rule would select -0.5 m/s², with no contact, but rms jerk
doubles from 0.35 to 0.74 m/s³ and is worse than the reactive controller (0.50). The reactive law wants a larger gap than the
preview law, so it interferes in normal following, and each switch is a step in the command. Numbers: `results/v2_guard_choice_1.csv`.

**Second design: stopping-distance guard.** Suppose the leader brakes with `bL` from now on until it stops. The guard computes the constant
deceleration `aReq` with which the ego car stops `s0` behind it. Above `aOn` the guard does nothing. From `aOn` to
`aOn` - 1 m/s² the upper limit of the command moves linearly from the largest acceleration to `aReq`, below that it is `aReq`. It uses distance
and speeds only, no forecast, and has no step.

Candidates on block B: `bL` 4 and 6 m/s², `aOn` -2, -2.5 and -3 m/s². Admissibility as above, plus rms jerk in recorded traffic at least
20 % below the reactive controller (the condition of H8). Lowest rms jerk wins. If nothing is admissible, no repair is claimed.
S10 is unchanged.

**Second design: no admissible candidate.** Settings without contact raise rms jerk above the reactive controller,
settings that keep the comfort still touch the leader at 6 or 8 m/s² (`results/v2_guard_choice_2.csv`). Distance and
speeds alone cannot tell normal stop-and-go traffic from an emergency.

**Third and last design: guard on measured braking.** The estimator already delivers the acceleration `aT` of the leader. The guard
computes the constant deceleration needed to stay `s0` behind a leader that keeps its speed and, if `aT` is below
`aB`, behind one that keeps braking at `-aT` until it stops. The larger demand is `aReq`. It limits the command as before,
linearly from `aOn` to `aOn` - 1 m/s².

Candidates on block B: `aB` -1 and -2 m/s², `aOn` -1, -1.5 and -2 m/s². Same rule, same data. If nothing is admissible, the problem is reported as unsolved.

**Outcome.** No admissible candidate, again. The closest one, `aOn` -1.5 and `aB` -1, misses the comfort condition by a hair
(19 % instead of 20 % less jerk) and still has 2 contacts in 23 runs at 8 m/s². No further design was tried, because more trials on
the same 24 leaders would fit the block and not the problem. **The problem is reported as reduced, not solved.** S10 in its planned
form was therefore not run. That candidate is scored once on C, C2 and I-80, marked **exploratory**, to show the price and the gain.
