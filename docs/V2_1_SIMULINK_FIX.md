# V2.1: repair of the Simulink signal sizes

**State: confirmed in real Simulink on 29 December 2026.** Dot ran V2.1 in the author's MATLAB Online session (R2026b Update 2): precheck 74 ports, 0 wrong;
T7 24 runs, largest deviation 7.1e-15; wrong actuator lag 3.8e-2; `SIMULINK ACCEPTANCE PASSED`. Transcript: `results/logs/v2_1_tum_R2026b_reported.txt`.
The sections below were written before that run.

## What happened

V2 was run in MATLAB R2026b Update 2 (TUM campus licence). T0-T6 and T8 passed. T7 built the model but did not compile it
(`results/logs/v2_tum_R2026b_reported.txt`). Inside the predictor `z` had one element instead of 25, so `[z g1 g2 g3 g4]` had 5 and
not 29 columns.

## Why

The predictor is only the place where the fault shows. `features` computes `z` correctly as 1 x 25, but Simulink can
analyse that block only when the sizes of **all** its inputs are known. Two of them, `gap` and `vE`, come from the vehicle:

```
controller -> [lag error -> 1/tau -> accel -> back to lag error] -> speed -> position -> gap, vE -> features -> z -> predictor -> controller
```

The integrators start from a scalar, and a scalar initial value may be expanded to any size. Nothing in this loop stated a size. V2 had
Signal Specification blocks behind its 8 unit delays only. The evidence fits: a missing size falls back to a scalar.

`tests/traceSizes.m` passes sizes through the recorded diagram with these rules. On the original V2 it leaves 37 ports open, among
them `z`, `p`, `half`, `gap` and `vE`, while `H` is known. Calling `hhStepPredictor` with a scalar `z` and otherwise correct inputs gives the same error in the same line
(1 x 5 against 1 x 29, line 34). A repair of `z` alone would have left the other ports to the same fallback.

## What changed

| File | Change |
|---|---|
| `simulink/build_hh_model.m` | 14 Signal Specification blocks: every output of the estimator, features, predictor, monitor, controller, vehicle and gap subsystems has a fixed size and type |
| `simulink/portSizes.m` (new) | one table with the size of all 74 ports of the six MATLAB Function blocks |
| `simulink/setPortSizes.m` (new) | declares the array ports in the blocks themselves, second safeguard |
| `simulink/precheck_simulink.m` (new) | build, compile, then compare all 74 ports of the compiled model with the table; prints all nested causes |
| `tests/traceSizes.m` (new), `tests/dryrun_model.m`, `tests/mock_simulink/` | the Octave dry run now fails if a size is open, and proves that it would have caught V2 |

**Not changed, byte for byte:** all `hhStep*.m`, the network, the reference loop, `run_simulink.m` (24 runs, tolerance 1e-6, negative control),
`compareLoop.m` and `tum_acceptance.m`.

## Feedback initialisation, checked against the table

| State | Initial value | Size |
|---|---|---|
| X, c, trk | zeros | 4 x 6, 1 x 5, 1 x 5 |
| H | zeros | 8 x 31 |
| lq | `P.lq0` | 1 x 5 |
| B | zeros | 50 x 11 |
| miss, aPrev | `P.alpha`, 0 | scalar |
| accel, speed, position | 0, `acc.v0`, `acc.s0` | scalar, now stated at the outputs |

## Search for the next compile errors

| Question | Result in Octave |
|---|---|
| Is a size still open? | no: 215 ports known, 0 open, also with only one of the two safeguards (Signal Specification alone) |
| Do the arriving values have the size and type of the table, in every step? | yes, 8 cases of 110 samples |
| Does a variable of a step function change its size or class (forbidden in generated code)? | no; 74 to 78 variables per controller mode, 8 cases of 75 samples |
| Does the diagram still equal the reference loop? | yes, deviation 0; wrong actuator lag still detected (2.4e-2) |

What this cannot show: Simulink's own order of propagation, C code generation, rounding of generated code, the log format of To Workspace. `gapcalc`,
`features`, `monitor` and `controller` have no confirmed compilation yet, because Simulink stopped at the predictor.

## Repeat it

```matlab
precheck_simulink     % about the first two stages of T7, plus measured sizes
tum_acceptance        % the complete test
```

In Octave: `startup_hh; dryrun_model`. The patch for an unpacked V2 is built with `python3 tools/make_patch.py V2_FOLDER OUT_FOLDER`.
