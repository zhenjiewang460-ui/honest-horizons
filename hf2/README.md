> **Final status update (29 Dec 2026):** The older status and author-exercise text below is historical. Actual MATLAB HF (10 tests) and HF2 (16 tests + both hand checks) passed. The author completed the HF2 contribution and supplied the final interpretation; the earlier HF exercise remains historically blank. See the root `docs/FINAL_RESULTS_AND_CONTRIBUTION.md`. The project is not yet submitted.

# V2.5-HF2: fright and recurrence, kept apart

One new folder, `hf2/`. It needs the project (V2.1 or later) and the accepted folder `hf/` (V2.4-HF R2). It changes neither.

**Result in four lines.** The author's two concepts can be measured apart with signals built for it. In the stored rides, fright against the background (A) ranks the controllers like the plain size of the jolts.
Recurrence (B) is too rare on US-101 to be judged. A warning 3 to 5 s ahead does not work with the present forecast, and HF3 stays a failure. Nobody was tested.
Report: [docs/REPORT_HF2.md](docs/REPORT_HF2.md), also as PDF.

## Run

In the project folder, MATLAB (base product is enough) or Octave:

```matlab
addpath('hf2'); startup_hf2
hf2_run_all                % tests, all tables, figures; no Simulink, no toolbox
```

| Expected | Value |
|---|---|
| Tests | 16 lines with `PASS`, then `HF2 TESTS PASSED` |
| Author's part | `NOT DONE YET` until the author has done it. This is correct |
| End | `HF2 ADD-ON FINISHED` |
| Time | about 2 minutes in Octave |

Random numbers differ between MATLAB and Octave: interval limits and chance values may change slightly, all other numbers should agree with `results/`.

| Message | Meaning |
|---|---|
| `folder hf/ (V2.4-HF R2) is missing` | unpack V2.4-HF R2 next to `hf2/` |
| test "files of V2.4-HF R2 unchanged" fails | a program or data file in `hf/` was edited; unpack R2 again |
| test "HF3 repeated" fails | the stored runs or `hf_warning` rules differ from R2; do not use the results |

`hf2_make_need('C',1,3)` to `('C',3,3)` repeats the only new simulation data (about 1.5 minutes each). Block B needs the file of the V1 package. It stops if the stored look-ahead of V2.4-HF is not reproduced.

## Files

| Path | Content |
|---|---|
| `docs/AUTHOR_ANSWERS.md` | the author's answers and what was not concluded from them |
| `docs/PROTOCOL_HF2.md` | formulas, candidates, expectations, two dated amendments |
| `src/hf2Startle.m`, `src/hf2Recurrence.m` | mechanisms A and B |
| `src/hf2Candidates.m` | every parameter in one place |
| `results/verdicts.csv` | the expectations and what became of them |
| `docs/TEST_REPORT.md` | what ran where |
| `author/练习说明.md` | exercise for the author: **open** |

## Who did what

Concepts: **the author**. Coordination: Dot (AI). Formulas, code, tests, texts: Claude (AI). Details: [docs/CONTRIBUTIONS_HF2.md](docs/CONTRIBUTIONS_HF2.md), passages for the main documents: [docs/AI_USAGE_insert_HF2.md](docs/AI_USAGE_insert_HF2.md).

## Does the film need a change?

No. The result about controllers is the one of V2.4-HF, and nothing here was tested with people.
