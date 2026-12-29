> **Final status update (29 Dec 2026):** The older status and author-exercise text below is historical. Actual MATLAB HF (10 tests) and HF2 (16 tests + both hand checks) passed. The author completed the HF2 contribution and supplied the final interpretation; the earlier HF exercise remains historically blank. See the root `docs/FINAL_RESULTS_AND_CONTRIBUTION.md`. The project is not yet submitted.

# Text for the main documents

This add-on replaces no file of the project. The author copies these passages into the final repository after checking them. V2.3 exists only on the author's machine and
was not seen here, so some passages may already be there in another form.

## 1. `docs/AI_USAGE.md`, table "What was used": replace the row "Dot"

| Tool | Used for |
|------|----------|
| Dot (AI assistant, OpenAI), December 2026 | passed on the author's own ideas on ride comfort and helped to structure them; helped to turn them into a work order; operated MATLAB R2026b in the author's session (acceptance tests, model build, Scope, 117.6 s simulation) and reported the results; cut the recording for the film. The author started and stopped the screen recording |
| Claude Code (Anthropic), V2.4-HF | definitions, protocol, code, tests, runs in Octave, analysis, figures and text of `hf/` |

## 2. `docs/AI_USAGE.md`, section "Author's own work": add

> **Human factors direction (V2.4-HF).** The research direction and the views on ride comfort are the author's own, from riding and test driving (no company data): a rare jolt in a smooth
> ride is more comfortable overall than lasting slight shaking, which keeps a person tense; a sudden jolt after calm feels stronger than it is; a timely warning could avoid the fright.
> AI tools did not come up with these ideas. Dot passed them on. The measures, limits, code, tests and texts made from them are AI work. They are hypotheses from one person's experience and were not tested with people.
> Details: `hf/docs/CONTRIBUTIONS_HF.md`.

## 3. `docs/AI_USAGE.md`, section "Mistakes the assistant made": add

> 16. **A scoring rule with an edge error.** Correct warnings that came 0.1 to 0.5 s early were counted as false. It was noticed because even the yardstick with the true future did badly. Both rules are reported.
> 17. **An incomplete record of contributions.** The first version of the add-on did not mention Dot's role as intermediary, and it did not say that HF1 and HF2 were worded by the AI. Corrected after the author's clarification.

## 4. `docs/作者审定与投稿清单.md`，第 1 节「对话记录能支持的」：增加

| 贡献 | 依据 |
|---|---|
| 提出人机工程方向和乘坐舒适性观点：持续轻微颠簸使人紧张不适；平顺后突然顿挫的冲击被放大；可预知时适当预警可能避免惊吓；个人倾向「整体平顺、偶尔一次顿挫」 | 作者本人的真实乘坐和路测体验，2026-12-29 说明并澄清；Dot 只是转述和帮助结构化 |

同一节的「Dot 是谁」一项改为：

- [ ] Dot 是 OpenAI 的 AI 助手，已写入 `AI_USAGE.md`。仍需核对：比赛规则和 TUM 许可是否允许 AI 代为操作 MATLAB。
