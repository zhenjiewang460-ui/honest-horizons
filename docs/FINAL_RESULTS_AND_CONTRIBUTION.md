# V2.5 HF2: final verified results and author contribution

**29 December 2026 / MATLAB R2026b Update 2.** This is a private review candidate for public release, not a submitted project. Results are computational and simulation results, not tests of passengers or a certification of safety.

## Technical acceptance

| Stage | Actual outcome | Evidence |
|---|---|---|
| V2.1 baseline, MATLAB + Simulink | 9 passed, 0 failed, 1 optional check not run; 24 matched runs, max difference 7.1e-15; negative control 3.8e-2 | `evidence/v21_acceptance/` |
| V2.4 HF, MATLAB | 10 tests passed; stored reference checks and 4000-case calculation ran; 3 figures | `evidence/hf_matlab_r2026b_evidence_20261229.zip` |
| V2.5 HF2, MATLAB | 16 technical tests passed, including frozen HF checks; both author hand calculations passed; author change checked | `evidence/hf2_matlab_author_evidence_20261229.zip` |

These are three separate actual executions, not a single combined acceptance count. The genuine rebuilt Simulink model is in `simulink/hh_closed_loop.slx`; its separate later rebuild archive is retained in `evidence/`. The film contains real model and Scope screen captures, clearly labelled static acceptance evidence, and visualisations from public data.

## Author-originated mechanism and direct contribution

The human author, Zhenjie Wang, proposed separating long-duration comfort from sudden surprise and recurring worry, based on his own riding experience. He distinguished a single unexpected event (surprise can subside) from frequent intermittent events (which may cause increasing concern about an unknown underlying problem). These are subjective design hypotheses, not general human constants or novelty claims. Dot (OpenAI AI assistant) wrote the questionnaire prompts, coordinated the work, and facilitated the technical verification. Claude (Anthropic AI assistant) developed the mathematical proxies, implemented most of the code, designed tests and analyses, and drafted the documents. The author supplied the questionnaire answers, selected the alternative recurrence definition, calculated both outcomes, clarified limitations, initiated and ended the screen recording, and interpreted the final computational comparison. Dot applied the author's explicit code instruction and extended the exercise checker to recognize `kind`; the author did not directly edit the local project file.

- Instantaneous impact proxy: M; smooth-background context proxy: S. The first-jolt gain remains unidentified.
- Recurrence proxy B: any frequent above-threshold jolt counts regardless of direction or magnitude similarity (`c.kind = 0`, rather than the AI candidate `c.kind = 2`). The author retained tau = 60 s (approximately 95% decay after 180 s) and selected 95% adaptation at 10 s. These parameters are design assumptions, not empirically calibrated human constants.
- The author supplied M=2.372, S=0.621, B=0.571 for the AI candidate and M=2.372, S=0.621, B=0.714 for his change. For the matched example, B = (1 - 20^(-0.5)) exp(-5/60) = 0.714316; the earlier factor 0.8 gives 0.571453, a 25% increase when it is removed. MATLAB checked both sets of hand values.

### Author-variant sensitivity analysis (real MATLAB output)

All values below are preview/reactive controller ratios, not measured passenger outcomes.

| Road | AI candidate M | Author M | AI candidate M*S | Author M*S | AI candidate B | Author B |
|---|---:|---:|---:|---:|---:|---:|
| US-101 | 1.550 | 1.550 | 1.534 | 1.534 | 1.881 | 1.064 |
| I-80 | 0.814 | 0.814 | 0.819 | 0.819 | 1.585 | 1.015 |

Source: exact `hf2/author/author_result.csv` in the MATLAB evidence archive. The author variant is a separately labelled post-candidate sensitivity analysis. The initial candidate hypotheses, data and test decisions were retained.

### Author's interpretation (English summary of his supplied explanation)

The large difference in the recurrence proxy between the preview and reactive controllers is sensitive to the earlier definition that required similar direction and peak. The magnitude and context terms were not directly altered. Under the author's broader definition of repeated jolts, the ratios move close to one, showing a greatly reduced relative distinction under that metric definition. This does not mean absolute recurrence scores declined, that the controllers create equal real-world worry or comfort, or that either controller is uniformly better. It cannot establish that the broader definition is more correct, or that magnitude and smooth background are unimportant. The results are conditional on this definition, these simulated runs and the absence of subjective human-observer calibration. The project does not establish a general psychological or safety outcome.

### Negative findings and checks that still matter

HA1 was refuted, and the US-101 recurrence comparison HB1 was not assessable: only 9 and 19 of 120 runs contained at least two qualifying jolts, and the candidate difference interval crosses zero. The 3–5 s GRU warning hypothesis was refuted (reactive recall 0.12, precision 0.10; preview recall and precision 0.09). Even the 50%-remaining-error case did not meet the warning criterion (reactive recall 0.58, precision 0.45). The original guard stress limitations and two-road dataset limits remain. A broader recurrence metric is not a guard or a real-world warning system. No new human trials were conducted.

## Reproduction and version history

Run `tum_acceptance`, then `addpath('hf'); startup_hf; hf_run_all`, then `addpath('hf2'); startup_hf2; hf2_run_all` from the root using MATLAB, with Simulink for the baseline. The HF2 run checks the author's change and hand values. The previous HF-specific `author_test` exercise remains deliberately uncompleted and is superseded by the completed HF2 exercise; it is not represented as a pass. Older report/protocol files are historical frozen working records; this file supersedes their status statements. The real MATLAB logs are preserved separately from Octave outputs.

## Source correction and provenance

NGSIM: U.S. DOT Federal Highway Administration (2016), Next Generation Simulation (NGSIM) Vehicle Trajectories and Supporting Data, DOI https://doi.org/10.21949/1504477, official metadata https://data.transportation.gov/api/views/8ect-6jqj identifies CC BY-SA 3.0. Original US-101 and I-80 data are adapted as described in `data/README.md`. The MIT code licence does not cover NGSIM-derived data; those remain CC BY-SA 3.0, https://creativecommons.org/licenses/by-sa/3.0/.

The fourth-power jerk statistic here is a comparative research proxy, not the standardized whole-body-vibration VDV (which is defined using acceleration). The earlier Southampton appendix link requires access and was not independently read by Dot. Reference for acceleration-based VDV: official government guide to whole-body vibration, https://www.mlsi.gov.cy/mlsi/dli/dliup.nsf/All/BD78D46BA36D6EB7C2257E0A003E51DB/%24file/vibrations_final_guides_EN.pdf#page=95. No ISO 2631 conformity is claimed.

Kuiper, O. X., Bos, J. E., Diels, C. & Schmidt, E. A. (2020). Knowing what's coming: Anticipatory audio cues can mitigate motion sickness. Applied Ergonomics, 85, 103068. https://doi.org/10.1016/j.apergo.2020.103068. This was an experiment concerning motion sickness with reliable anticipatory cues, not verification of our specific startle/worry proxies or desired 3–5 s alert window. We do not redistribute the paper.

Final video candidate: `video/Honest-Horizons-V2.5-Demo-Final-Candidate.mp4` (297 s / 1920x1080 / 20 fps, silent English captions). The first 273 seconds retain the previous footage and visualizations; final 24 seconds present the author mechanism, real sensitivity comparison, and explicit AI roles. `#GlobalStudentChallenge2026` is included. Original clip provenance and prior cut remain in the private evidence record.

The later final screening version adds an original low-volume procedural instrumental score with AI assistance, no external recordings or samples. The video frames and compressed video packets are identical to the validated silent cut. YouTube video and AI description: https://youtu.be/s5wze_cVEpE (unlisted, link accessible; checks passed).
