> **Final status update (29 Dec 2026):** The older status and author-exercise text below is historical. Actual MATLAB HF (10 tests) and HF2 (16 tests + both hand checks) passed. The author completed the HF2 contribution and supplied the final interpretation; the earlier HF exercise remains historically blank. See the root `docs/FINAL_RESULTS_AND_CONTRIBUTION.md`. The project is not yet submitted.

# Text for the main documents (V2.5-HF2)

No existing file is replaced. The author checks these passages and copies them into the final repository.

**`docs/AI_USAGE.md`, table "What was used":**

| Tool | Used for |
|------|----------|
| Claude Code (Anthropic), V2.5-HF2 | formulas, candidate values, invented signals, protocol, code, tests, runs in Octave, analysis, figures and text of `hf2/` |
| Dot (AI assistant, OpenAI), V2.5-HF2 | questionnaire and passing on the meaning of the author's answers, work order, MATLAB run of `hf/`, later of `hf2/` (add when done) |

**`docs/AI_USAGE.md`, section "Author's own work":**

> **Two mechanisms (V2.5-HF2).** The concepts are the author's own: fright depends on how long the ride was calm, levels off after about 10 s and is reduced a little by slight shaking; a jolt that returns after calm raises
> a different worry, that something is wrong with the car. AI tools did not come up with them. The formulas, values, code, tests and texts are AI work. AUTHOR: own change in `hf2/author/hf2AuthorChoice.m`: ______ (empty means "not done")

**`docs/AI_USAGE.md`, section "Mistakes the assistant made":**

> - **A formula that did not do what its text said.** The first version of the recurrence measure counted a burst of jolts as several incidents. Invented signals showed it before any stored ride was evaluated.
> - **An expectation that was wrong.** The assistant expected the jolts of the smoother controller to come after a calmer ride. They do not.

## Author extension completed in the private chat, 29 Dec 2026
The questionnaire prompts were written by Dot (AI): the author supplied every response and the open-ended interpretation. The author personally selected `c.kind = 0` rather than the AI candidate 2 (any recurrent jolt counts, regardless of direction/peak similarity), retained `c.tau = 60 s` as about 95% decay after 180 s, and chose 95% adaptation at 10 s. The author supplied the six hand-calculated values M/S/B = 2.372/0.621/0.571, and 2.372/0.621/0.714 for the changed model, explaining the 25% increase. Dot entered the author-specified line and values into the private project and extended the exercise checker to recognize kind; neither the author nor Dot claims the author manually edited the project file. The author distinguishes a single jolt whose concern recedes with time from repeated intermittent jolts that may generate conditioning and escalating worry; this is a subjective research hypothesis, not a diagnosis or a measured psychological effect. The original candidate protocol/results stay frozen; the author variant is a separately labelled post-candidate sensitivity check. MATLAB HF2 technical verification and author-variant run are still pending. No human study was conducted and first-jolt gain remains unidentified.
