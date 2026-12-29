> **Final status update (29 Dec 2026):** The older status and author-exercise text below is historical. Actual MATLAB HF (10 tests) and HF2 (16 tests + both hand checks) passed. The author completed the HF2 contribution and supplied the final interpretation; the earlier HF exercise remains historically blank. See the root `docs/FINAL_RESULTS_AND_CONTRIBUTION.md`. The project is not yet submitted.

# V2.4-HF: lasting jerk, jolts and warnings

An add-on to Honest Horizons. It is **one new folder, `hf/`**. Unpack it into the project folder of V2.1, V2.2 or V2.3. No existing file is replaced.

**Result in three lines.** The preview controller has less lasting jerk, but on US-101 more jolts than the reactive one, and rms jerk hides that. The jolts come from the braking guard.
Warning of them from the stored forecast does not work. Details: [docs/REPORT_HF.md](docs/REPORT_HF.md) (also as PDF).

## Run

In the project folder, MATLAB (base product is enough) or Octave:

```matlab
addpath('hf'); startup_hf
hf_run_all                 % tests, tables, figures from the stored runs; no Simulink
author_test                % the author's own part, still empty
```

Expected: `HF TESTS PASSED`, then `HF ADD-ON FINISHED`. About 3 minutes in Octave. Random numbers differ between MATLAB and Octave, so interval limits and chance values may differ
slightly. All other numbers should agree. **Run in Octave 8.4 so far, not in MATLAB.**

The stored runs can be repeated: `hf_make_traces('C',1,8)` to `('C',8,8)` with the package, the other blocks with the files of the V1 package, then `hf_collect`.

## Files

| Path | Content |
|---|---|
| `docs/PROTOCOL_HF.md` | questions and candidates, written before the test blocks were run, and one later amendment |
| `src/hfCandidates.m` | every parameter in one place |
| `results/*.csv` | all numbers of the report |
| `data/hf_traces.mat` | 1092 closed-loop runs, derived from NGSIM (CC BY-SA) |
| `tests/hf_tests.m` | ten checks, among them: no warning uses the future |
| `author/` | exercise for the author: **empty on purpose** |

## Who did what

| Part | By |
|---|---|
| Research direction and views on ride comfort: lasting discomfort, fright at a sudden jolt after calm, early warning | **the author**, from their own riding and test driving |
| Passing these ideas on and helping to structure them; operating MATLAB and the simulation; cutting the recording | Dot (AI assistant, OpenAI) |
| Making the ideas measurable: definitions, limits, HF1 to HF3, code, tests, analysis, figures, text. This includes the outline and the tests in `author/` | Claude (AI assistant, Anthropic), **not yet reviewed by the author** |
| `author/authorJoltContrast.m`, the expected values in `author_test.m`, the decision record | **open, the author** |

Full record: [docs/CONTRIBUTIONS_HF.md](docs/CONTRIBUTIONS_HF.md). Passages for the main `AI_USAGE.md` and the author's checklist: [docs/AI_USAGE_insert.md](docs/AI_USAGE_insert.md).

*Revision 2, 29 December 2026: contributions separated as the author asked. Only texts and comments changed, no number and no line of code.*

## Does the film need a change?

Not now. According to the V2.2 script, the film says that the preview lowers rms jerk by 29 % and that the guard "costs comfort". Both stay true: the 29 % belong to the controller without the guard, which also has fewer jolts. One caption in the stress scene could become more exact without extra time:
*"A guard on the measured braking helps, but adds jolts: 0.56 instead of 0.19 per minute on US-101."* Decide after the author's module is finished, so that the film is rendered only once.
