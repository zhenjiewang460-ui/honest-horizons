# Acceptance in real MATLAB and Simulink

**State on 29 December 2026: ACCEPTED in MATLAB R2026b Update 2** (TUM campus licence, MATLAB Online), 9 passed, 0 failed, T9 not run.
The first run, with V2, had failed in T7. V2.1 repaired it.

| Run | Package | Verdict | T7 | Transcript |
|---|---|---|---|---|
| 29 Dec 2026, 00:40:37 | V2 | **FAILED**, 8 / 1 / 1 | built, did not compile | `results/logs/v2_tum_R2026b_reported.txt` |
| 29 Dec 2026, 01:49:50 | V2.1 | **ACCEPTED**, 9 / 0 / 1 | 24 runs, largest deviation 7.1e-15; negative control 3.8e-2 | `results/logs/v2_1_tum_R2026b_reported.txt` |

**Source.** Dot ran both tests in the author's MATLAB Online session and reported them. The original folder is
`acceptance/20261229_014950_MATLAB_R2026b` in the author's MATLAB Drive. It is not part of this package, and neither is the `.slx` file.
V2.2 has the same code, weights and data as V2.1 (`docs/v2_1_accepted.sha256`). It was not run in MATLAB separately.

**What T7 proves.** The Simulink model and the reference loop compute the same. Both call the same step functions, so an error in those would
not show here. The unit tests, the independent audit and T8 are the checks for that. T7 is no statement on safety.

## One command

```matlab
tum_acceptance            % T0-T8; T9 is skipped
tum_acceptance('full')    % also T9, needs blocks A and B from the V1 package in data/processed
```

or a double click on `tum_acceptance.bat` (Windows) or `tum_acceptance.sh` (macOS, Linux). The command
writes `acceptance/<date>_<release>/` with `report.md`, `summary.csv` and `log.txt`. User names
in paths and the licence number are left out, so the folder can go into a public repository.

| Verdict | Meaning |
|---|---|
| `ACCEPTED` | T0 to T8 were executed and passed |
| `FAILED` | at least one check failed; `report.md` names a first step for each |
| `INCOMPLETE` | nothing failed, but something was not executed. Octave can never get further than this |

`precheck_simulink` runs the first two stages of T7 alone and then measures the size of all 74 block ports. Use it first after any change of the model.

## Checklist

| ID | Check | Expected output | Octave 8.4 | MATLAB R2026b Update 2 |
|----|-------|-----------------|---|---|
| T0 | Environment | products and versions; for T7 a C compiler (not needed in MATLAB Online) | passed | passed (V2 and V2.1) |
| T1 | Syntax of all files with `checkcode` | `0 with syntax errors` | not run | passed (V2 and V2.1) |
| T2 | Unit tests | 12 lines `PASS`; without the V1 data `tEmbargo` says `skipped` | passed | passed (V2 and V2.1) |
| T3 | Edge cases, future scrambling | `edge cases PASSED`, input change exactly 0 in line 1 | passed | passed (V2 and V2.1) |
| T4 | Closed loop against stored V1 numbers | `24 runs`, largest difference below 1e-6 | passed, 5e-9 (rounding of the file) | passed (V2 and V2.1) |
| T5 | Demo | 5 s errors 8.02, 5.34, 3.71 m, three times `ok`; three figures in MATLAB | passed | passed (V2 and V2.1) |
| T6 | Locked test from frozen weights | 7.434, 4.699, 3.745, 3.373 m, each within 0.01 m | passed | passed (V2 and V2.1) |
| T7 | Simulink model | `stage 1 build ok`, `stage 2 compile ok`, `24 runs, largest deviation` below 1e-6, control deviation about 1e-2, `SIMULINK ACCEPTANCE PASSED` | not run | V2 **failed** (compile); V2.1 **passed** |
| T8 | Own network against `gruLayer` | one of two printed differences below 1e-4, the other clearly larger | not run | passed (V2 and V2.1) |
| T9 | LSTM from the toolbox | 5 s error on block B below 4.5 m; the own GRU reaches 3.41 m there | not run | not run, optional |

T7 leaves in the result folder: `simulink_acceptance.csv` (one line per run and signal), `simulink_model.png`,
`simulink_vs_reference.png`, `simulink_log.mat`. The model itself is `simulink/hh_closed_loop.slx`.

## If something fails

Start with the *first* failed check. T7 cannot pass if T4 fails.

| Message or symptom | Cause | What to do |
|---|---|---|
| "compiler", "mex" in T7 | no C compiler | MATLAB Online needs none. Windows: Add-On "MATLAB Support for MinGW-w64". macOS: `xcode-select --install`. Then `mex -setup C` |
| T7 or T8 `NOT RUN` in MATLAB | product missing or not licensed | `license('test','Simulink')` must give 1. Add the product in the installer |
| T7, stage 1: block or parameter not found | library path or parameter name differs in this release | the message names the block; compare with the Library Browser or `get_param(block,'DialogParameters')`, correct `simulink/build_hh_model.m` |
| T7, stage 2: dimensions | a signal arrives with another size | Debug > Information Overlays > Signal Dimensions. Behind each state sits a block `size_...` with the size it must have |
| T7, stage 2: algebraic loop | a state does not pass its Unit Delay | function `state` in `build_hh_model.m` |
| T7, stage 3: `first deviation at sample k in "..."` | the named signal is the first wrong one in causal order | `estimator state`: sensor block or time stamps, compare one sample earlier or later. `forecast`: weights or feature block. `interval`: monitor block. `command`: controller parameters. `speed`, `gap`: vehicle block |
| "values logged, ... expected" | stop time or sample time | stop time is (n-1)·0.1 s, all `To Workspace` blocks at 0.1 s |
| T7, stage 4 does not deviate | the comparison does not see the model | the variables are taken from the base workspace instead of the model workspace; check `get_param(mdl,'ModelWorkspace')` |
| T4 fails, difference 1e-6 to 1e-3 | rounding in a long loop | note the value, do not raise the limit silently |
| T4 or T6 fails with a larger difference | a function behaves differently in MATLAB | compare with the Octave log in `results/logs/v2_acceptance_octave.txt` |
| T8: neither convention matches | gate order or activation differs | report both numbers. This does not affect the results, the project does not use `gruLayer` |
| "Permission denied" | folder is read only | unpack the ZIP into your own folder, do not start it inside the ZIP viewer |

## Two copies of the project on the path

MATLAB warns if `hh_closed_loop.slx` exists in two folders of the path (V2 and V2.1). The runner uses the copy in its own folder, and `stage 1` prints
which one. To silence the warning, take the other copy off the path for this session. Nothing has to be deleted:

```matlab
bdclose('all'); r = pwd; p = strsplit(path,pathsep);         % start in the project folder
q = p(contains(p,'honest-horizons') & ~(strcmp(p,r) | startsWith(p,[r filesep])));
if ~isempty(q), rmpath(q{:}); end
startup_hh; which -all hh_closed_loop                        % one line, in this folder
```

## What the checks in Octave do and do not show

`tests/dryrun_model.m` runs `build_hh_model.m` against stand-ins for `add_block`, `add_line` and
`set_param` and executes the recorded graph. It shows that every port is connected once, that all state
signals have the declared size, that the variables stored in the model are sufficient, and that the wiring
reproduces the reference loop. With a wrong actuator lag it fails, as it should. It does **not** show that
Simulink accepts every block parameter or that the MATLAB Function blocks pass code generation. Only T7 does. V2 is the example: dry run passed, T7 failed.
