> **Final status update (29 Dec 2026):** The older status and author-exercise text below is historical. Actual MATLAB HF (10 tests) and HF2 (16 tests + both hand checks) passed. The author completed the HF2 contribution and supplied the final interpretation; the earlier HF exercise remains historically blank. See the root `docs/FINAL_RESULTS_AND_CONTRIBUTION.md`. The project is not yet submitted.

# Use of generative AI

This file follows the *Generative AI Guidelines* of the MATLAB and Simulink Challenge
Project Hub: AI use is disclosed, every generated part has a check that can fail, and the
author has to be able to explain and change the code.

## What was used, and for what

| Tool | Used for |
|------|----------|
| Claude Code (Anthropic), cloud session, December 2026 | literature and rule search, data audit, MATLAB code, the Simulink builder script, tests, experiments, figures, first draft of all documents and of the video |
| Dot (OpenAI AI assistant) | Passed on the author's own human-factors observations and research direction, helped structure and operationalize them; operated the author's MATLAB Online session (acceptance tests, rebuilt model, Scope, simulation); reported genuine results, trimmed and assembled the private video candidate. |
| Claude Code (Anthropic), V2.4-HF | Formulated precise candidate metrics/thresholds, HF1–HF3, protocol, code, tests, Octave runs, report, and exercise scaffold. |

The assistant had no MATLAB licence. It executed the `.m` files in GNU Octave 8.4. It
never opened MATLAB or Simulink. Dot ran the acceptance test in the author's MATLAB Online session (R2026b) and reported
the results, see `ACCEPTANCE_TESTS.md`.

## Brief given to the assistant (translated and shortened)

> Build, do not only plan, a complete project on traffic data analysis for the prediction
> of traffic scenarios. Real MATLAB and Simulink, no Python substitute. Public and legal
> trajectory data only, no employer data. Compare behaviour models and predictions without
> leakage (split by trajectory, site and time), with baselines, errors, uncertainty,
> robustness and repeatable experiments. Three substantive iterations of your own. Do not
> invent `.slx` files, screenshots or results; mark what remains to be tested under my own
> licence. No safety certification, no invented human trials.

## How AI output was checked

| Risk | Check that can fail | Where |
|------|--------------------|-------|
| Hand-written back-propagation is wrong | analytic against numeric gradient | `tGradient` |
| Inputs contain the future | randomise everything after t0, inputs must stay bit-identical | `tCausal` |
| That test is blind | the same test must fail for a zero-phase filter | `tLeaky` |
| "No leader" model still sees a leader | change all leaders, inputs must not move | `tBlank` |
| Simulink functions differ from the batch code | same vehicle through both paths | `tKalmanTwin`, `tStepTwin` |
| Model wiring is wrong | execute the recorded block graph against the reference loop | `dryrun_model` |
| Results tuned to the test data | protocol, decision rules and file hashes frozen first | `PROTOCOL.md`, `protocol_freeze.sha256` |

## Mistakes the assistant made, and how they surfaced

These are kept on purpose. They show why the checks above exist.

1. **Wrong column.** The first converter read the time stamp as a coordinate. The residual
   of the road-geometry fit exposed it. An assertion on that residual now guards it.
2. **Wrong model form.** The first Newell model needed absolute spacing and did badly. The
   displacement form has no spacing parameter and is the one reported.
3. **Broken gradient.** Rounding the hidden state to single precision gave a gradient error
   of 2e-2. It is 3e-11 after the fix.
4. **A leak in the ablation.** The "no leader" ridge model scored exactly like the
   one-leader model. Leader information was still in the history channels. The error at 5 s
   rose from 4.89 m to 6.52 m after the fix, and `tBlank` was added.
5. **A wrong expectation.** The assistant expected the random split to be the largest leak.
   The measurements say the smoothing filter is. The text follows the measurements.
6. **Closed loop first got worse.** A forecast constraint alone did not improve the ACC.
   The baseline then received its own gain search, so that the comparison is fair.
7. **A metric that hid a problem.** That gain search picked a baseline which stopped 0.2 m
   behind its leader. The time-gap metric is blind to standing cars. The smallest distance
   became a metric and a hard selection rule, before the test block was scored.
8. **An untested fallback.** The locked test refuted H5. In one run the preview controller
   came within 0.8 m of a stopping leader. During the first 4 s, before a forecast exists, it
   used gains that the assistant had never tested alone. The verdict stayed as it was. The
   repair is reported separately and marked as exploratory.

9. **Too narrow a test.** V1 judged the controller on recorded traffic only. The first invented emergency in V2 broke it. A
   90 % interval had been trusted in a situation that its calibration data did not contain.
10. **A first repair that made things worse.** Switching between two control laws removed the contacts and doubled the jerk. It was
    caught on the development block, because the rule asked for comfort as well.
11. **Undisclosed data faults.** V1 did not check the recorded leaders for impossible jumps. 26 of 90 cars on I-80 have one.
12. **A threshold that found too much.** The first rule for such faults reacted to position noise. It was replaced by one with a physical meaning.
13. **Numbers from memory or from one trace.** Two clock times in the V2 protocol were estimates, and the braking delay was first
    read from a single run (0.8 s). The times were removed, the delay was measured (median 0.6 s).

14. **A repair that covered only part of the problem.** The assistant expected size errors in Simulink loops and secured the unit delays, but not the loop through
    the vehicle. The dry run did not look for open sizes and passed. The run in R2026b found it. V2.1 repairs it, the dry run now checks it, and the second run in R2026b passed.
15. **A wrong attribution.** V2.1 said that the author had run the MATLAB test. The messages say that Dot did. Corrected in V2.2.

V2 added checks that can fail: an independent audit in Python, edge cases, stored reference runs and a negative control for the
Simulink comparison. Python checks numbers and assembles the video. It is not part of the solution.

## Author's own work

**Documented in the project conversation** (AUTHOR: strike out what is not right):

- chose the topic (project 222) and registered for the challenge
- set the rules of the study: public data only, no employer data, split by trajectory, site and time, baselines, uncertainty, robustness, stated limits
- required real MATLAB and Simulink, and that nothing untested is presented as tested
- asked for the V2 review: stress tests, ablation, leakage, transfer between roads, failures
- provided the MATLAB licence and had the acceptance test run; passed on the errors with the observation that `z` arrives as a scalar
- limited the repair: no change of algorithm, tolerance, number of runs or negative control

**AUTHOR: fill in, do not leave to an AI tool.** An empty line means "not done".

- AUTHOR - acceptance log read in the original (`acceptance/20261229_014950_MATLAB_R2026b`), date: ______
- AUTHOR - parts of the code read line by line and explained without notes: ______
- AUTHOR - at least one substantive change made by hand, and its effect: ______
- AUTHOR - disagreements with the assistant and how they were settled: ______
- AUTHOR - link to or export of the full prompt log: ______

## Recording and editing, 29 December 2026

The user personally started and stopped the Windows screen recording; Dot operated the real Simulink model and its Scope in MATLAB R2026b. Dot trimmed the 109.23-second recording to 14.5 seconds, removed the entire audio stream, and cropped unrelated UI. The 24-second replacement scene includes actual model and Scope footage (14.5 s) and the original acceptance plot/log visual (9.5 s), explicitly labelled as static evidence. No GRU subsystem recording was captured; no static evidence is called a screen recording. The analogous HF2 exercise and final interpretation were completed later; see the final results document.

## V2.4-HF human-factors direction and attribution

The qualitative observations and direction are the human author's own, from his experience: a smooth ride with infrequent jolts may feel more comfortable overall than continued small disturbances; a sudden jolt after calm can feel amplified and frightening; a suitable warning might improve preparedness and reduce surprise. These are personal observations/hypotheses, not validated human-subject results or claims that the ideas were historically unprecedented. Dot passed them on, proposed temporal exposure/percentile/matched-RMS analysis and helped formulate the work order. Claude operationalized and implemented the specific metrics, tests and analyses. The controlled hypotheses HF1–HF3 are AI-formulated engineering hypotheses, not direct tests of the author's feelings. No company data was used. The author's own metric implementation remains blank until genuinely completed. See hf/docs/CONTRIBUTIONS_HF.md and the final author contribution document.

16. A warning-scoring edge error was found and corrected; the two rules are reported in the HF add-on.
17. The initial contribution record omitted Dot's intermediary role; corrected after the author's clarification.

The independent HF add-on was run in Octave by Claude, and later passed its 10 tests in actual MATLAB R2026b operated by Dot. The frozen V2.1 baseline acceptance results are separate.

## Author extension completed in the private chat, 29 Dec 2026
The questionnaire prompts were written by Dot (AI): the author supplied every response and the open-ended interpretation. The author personally selected `c.kind = 0` rather than the AI candidate 2 (any recurrent jolt counts, regardless of direction/peak similarity), retained `c.tau = 60 s` as about 95% decay after 180 s, and chose 95% adaptation at 10 s. The author supplied the six hand-calculated values M/S/B = 2.372/0.621/0.571, and 2.372/0.621/0.714 for the changed model, explaining the 25% increase. Dot entered the author-specified line and values into the private project and extended the exercise checker to recognize kind; neither the author nor Dot claims the author manually edited the project file. The author distinguishes a single jolt whose concern recedes with time from repeated intermittent jolts that may generate conditioning and escalating worry; this is a subjective research hypothesis, not a diagnosis or a measured psychological effect. The original candidate protocol/results stay frozen; the author variant is a separately labelled post-candidate sensitivity check. MATLAB HF2 technical verification and author-variant run subsequently passed on 29 December 2026. No human study was conducted and first-jolt gain remains unidentified.
