> **Final status update (29 Dec 2026):** The older status and author-exercise text below is historical. Actual MATLAB HF (10 tests) and HF2 (16 tests + both hand checks) passed. The author completed the HF2 contribution and supplied the final interpretation; the earlier HF exercise remains historically blank. See the root `docs/FINAL_RESULTS_AND_CONTRIBUTION.md`. The project is not yet submitted.

# Who contributed what (V2.5-HF2)

As of 29 December 2026.

| Part | By |
|---|---|
| **Concepts:** fright that grows with calm and levels off after about 10 s; slight shaking reduces it without a reset; the peak counts more than the duration; recurrence after calm makes one think of a fault, as a **mechanism of its own**; the first factor cannot be quantified; reliable warning 3 to 5 s ahead, too early makes tense | **the author**, own answers and explanations from own riding and test driving, no company data |
| Clarification that "three times or stronger" includes the worry about repeated jolts and is no factor for one fright | **the author** |
| Coordination: questionnaire, passing on the meaning of the answers, work order; run of V2.4-HF R2 in MATLAB R2026b | Dot (AI assistant, OpenAI) |
| Formulas of A and B, candidate values, invented signals, 2 x 2 design, expectations HA1 to HW2, protocol, code, tests, runs in Octave, figures, all texts, the exercise and its checker | Claude (AI assistant, Anthropic) |
| Confirmation of the answers and of the four points that were not asked | **open, the author** |
| Calculation by hand and own change in `author/hf2AuthorChoice.m` | **open, the author** |

- The author has not written any code of this add-on so far. The file for the author's change contains the AI candidates and says so.
- The expectations were worded by the AI. A refuted one is no verdict on the author's concepts, which are about people and were **not tested**.
- "The author's own" means: from the author's experience, not from an AI. Similar ideas may exist in the literature; that has not been checked.
- Who worded the questions of the questionnaire, the author or Dot, is not known to Claude. **AUTHOR: ______**

## Author extension completed in the private chat, 29 Dec 2026
The questionnaire prompts were written by Dot (AI): the author supplied every response and the open-ended interpretation. The author personally selected `c.kind = 0` rather than the AI candidate 2 (any recurrent jolt counts, regardless of direction/peak similarity), retained `c.tau = 60 s` as about 95% decay after 180 s, and chose 95% adaptation at 10 s. The author supplied the six hand-calculated values M/S/B = 2.372/0.621/0.571, and 2.372/0.621/0.714 for the changed model, explaining the 25% increase. Dot entered the author-specified line and values into the private project and extended the exercise checker to recognize kind; neither the author nor Dot claims the author manually edited the project file. The author distinguishes a single jolt whose concern recedes with time from repeated intermittent jolts that may generate conditioning and escalating worry; this is a subjective research hypothesis, not a diagnosis or a measured psychological effect. The original candidate protocol/results stay frozen; the author variant is a separately labelled post-candidate sensitivity check. MATLAB HF2 technical verification and author-variant run are still pending. No human study was conducted and first-jolt gain remains unidentified.
