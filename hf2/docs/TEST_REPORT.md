> **Final status update (29 Dec 2026):** The older status and author-exercise text below is historical. Actual MATLAB HF (10 tests) and HF2 (16 tests + both hand checks) passed. The author completed the HF2 contribution and supplied the final interpretation; the earlier HF exercise remains historically blank. See the root `docs/FINAL_RESULTS_AND_CONTRIBUTION.md`. The project is not yet submitted.

# What ran where (29 December 2026)

| Part | Environment | Result | Evidence |
|---|---|---|---|
| **V2.5-HF2** `hf2_run_all` | GNU Octave 8.4, Linux, complete package freshly unpacked, folder with a space | 16 of 16 tests PASS, `HF2 ADD-ON FINISHED`, about 1 minute | `logs/hf2_run_all_Octave.txt` |
| **V2.5-HF2 in MATLAB** | - | **NOT RUN** | to be done in R2026b |
| V2.4-HF R2 `hf_tests` next to `hf2/` | Octave, same copy | 10 of 10 PASS | `logs/hf_tests_Octave.txt` |
| V2.1 acceptance `tum_acceptance` next to `hf/` and `hf2/` | Octave, same copy | 6 passed, 0 failed, 4 not run (need MATLAB) | as before |
| A and B recomputed from the text of the protocol | Python, independent program | equal to `results/ride.csv` in all three decimals | `logs/independent_check_Python.txt` |
| Look-ahead with 0 % and 100 % of the forecast error | Octave | equal to the stored look-ahead of V2.4-HF at every sample | `hf2_make_need` stops otherwise |
| Author's exercise | - | **NOT DONE YET**, as intended | - |

## Reported by Dot, not seen by Claude

V2.1 + V2.4-HF R2 in MATLAB R2026b Update 2, separate temporary folder: 10 HF tests PASS, 4000 controller cases with difference 0, 24 stored closed-loop runs with a largest difference of 5e-9, `HF TESTS PASSED`,
`HF ADD-ON FINISHED`, three figures drawn again, `author_test` NOT DONE YET. The original log is with the author.

## What the 16 tests check

Events, A and B against values worked out by hand; the author's answers Q1 to Q5 hold for the formulas; P1 changes only A, P2 and P4 only B, P3 both; the 2 x 2 design; partners have the same samples and the car returns to its speed;
larger jolts change A, not B; later samples change nothing; empty rides; 24 program and data files of R2 unchanged; the negative result of HF3 is reproduced.

## Failures on the way, kept

1. The first formula for B counted a burst as several incidents. Found with the invented signals (amendment 1).
2. The first duration depended on the size of a jolt. Found by a failing test (amendment 1).
3. B was undefined for a pause of zero in one variation. Found in the table of all combinations (amendment 2).
4. One counterexample cut the recording at a place where it lost nothing. Corrected.

## For the run in MATLAB

```matlab
addpath('hf2'); startup_hf2
diary('hf2_matlab_log.txt'); hf2_run_all; diary off
```

Compare `hf2/results/verdicts.csv` with the values in `logs/`. Interval limits and chance values may differ slightly (other random numbers), the verdicts should not. Please report every difference, do not correct it silently.
