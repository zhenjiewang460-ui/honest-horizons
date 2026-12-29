> **Final status update (29 Dec 2026):** The older status and author-exercise text below is historical. Actual MATLAB HF (10 tests) and HF2 (16 tests + both hand checks) passed. The author completed the HF2 contribution and supplied the final interpretation; the earlier HF exercise remains historically blank. See the root `docs/FINAL_RESULTS_AND_CONTRIBUTION.md`. The project is not yet submitted.

# Who contributed what (V2.4-HF)

As of 29 December 2026. The author set out their own part that day at 12:14 UK and clarified it at 12:20 UK. Dot passed both statements on.

**In one sentence.** The research direction and the views on ride comfort are the author's own. AI tools passed them on, made them measurable, wrote the code and the text, and ran it.

## 1. The author's own concept, direction and observation

From the author's own riding and test driving. General experience, no company data.

| | The author's statement | Kind |
|---|---|---|
| A1 | A ride that is smooth apart from a rare strong jolt is more comfortable overall than lasting slight shaking | observation and personal preference |
| A2 | Lasting slight shaking keeps a person tense and uncomfortable (**lasting discomfort**) | observation |
| A3 | A sudden jolt after a smooth phase feels stronger than it is (**fright at a sudden jolt**) | observation and hypothesis |
| A4 | If a jolt can be foreseen, a timely and suitable warning could raise attention and avoid the fright (**early warning**) | hypothesis |
| A5 | Sudden events should still be avoided as far as possible | preference |
| A6 | To study ride comfort with lasting discomfort, fright at sudden jolts and early warning as its subjects | research direction |

The English wording is a short translation by Claude; the author corrects it where it misses the meaning. No AI tool came up with A1 to A6. "Own" means that they come from the author's experience. It does not mean that nobody described something similar before; the literature has not been checked in the original yet.

## 2. What the AI tools did

| Tool | Part |
|---|---|
| **Dot** (AI assistant, OpenAI) | *Intermediary:* passed on the author's statements and helped to structure them. *Assistance:* helped to turn them into a work order; operated MATLAB R2026b in the author's session (acceptance test, rebuilt model, Scope, 117.6 s simulation); cut the recording for the film |
| **Claude** (AI assistant, Anthropic) | exact definitions and candidate limits; wording of HF1, HF2 and HF3; protocol, invented signals, code, tests, runs in Octave, analysis, figures, all documents of this folder; choice of the small module left to the author, its outline, `author_test.m`, `author_run.m` and the exercise |

The work order reached Claude as one text. It already named measures such as time above a limit, length of episodes, percentiles and signals of equal rms. Claude cannot tell which of these
the author named and which Dot added. **AUTHOR: add what is yours:** ______

The specific technical implementation was made with AI. It is not presented as work done by hand.

## 3. From the author's idea to a number, and what was really tested

| Author | Made measurable as (AI) | What the result says | What stays open |
|---|---|---|---|
| A1, A2 | two groups of measures: lasting jerk and jolts; signals of equal rms | rms cannot tell the two rides apart | whether people share the preference, and whether they are tense: **not tested** |
| A3 | signals 3a and 3b; no measure of this add-on covers it | shows the gap | the measure itself (**the author's module**) and the feeling: **not tested** |
| A4 | HF3: can the stored forecast announce a jolt at least 1 s ahead? | not with this forecast and these controllers | whether a warning reduces fright: **not tested, neither confirmed nor refuted** |
| A5 | jolts per minute for each controller | the braking guard adds jolts | how to avoid them without losing the guard |

**HF1 and HF2 are not hypotheses of the author.** Claude worded them as expectations about the two controllers after looking at block B. That HF1 was refuted says nothing against A1 to A5.

## 4. Open, only the author can do it

An empty line means "not done".

- AUTHOR - read and corrected this record, date: ______
- AUTHOR - `authorJoltContrast.m`, the two values worked out by hand and the decision record: ______
- AUTHOR - decisions about the candidate limits (kept, changed, why): ______
- AUTHOR - further substantive changes made by hand, and their effect: ______
- AUTHOR - parts read and explained without notes: ______
- AUTHOR - where the original messages with A1 to A6 are kept (they show whose idea it was): ______
