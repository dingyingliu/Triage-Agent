# RTL triage pilot: results handoff for Cowork

Written 2 October 2026 by Claude Code for Dingying (Sara). Short version of the results, then where to find everything.

## What was tested

A collaborator argued that a general-purpose LLM can easily decide whether a failing RTL simulation is the design's fault or the testbench's fault, pointing to the judge agent in MAGE (arXiv 2412.07822). This pilot ran MAGE's judge prompt, word for word, on 80 cases with known answers.

- **Cases.** 40 VerilogEval v2 spec-to-rtl problems (the largest 20 combinational and 20 sequential). Each problem gives two cases: one fault injected into the design, and the same fault on the same line injected into the testbench's reference model (RefModule). Faults are single-line, deterministic mutations (swapped operators, changed constants, negated conditions, deleted case items, and so on). Every case compiles and fails simulation.
- **Models.** 16 models through OpenRouter, one call per case, thinking off or at the lowest setting allowed, output capped at 2,000 tokens. Claude models were dropped: Anthropic's filter blocked MAGE's prompt. Gemini 4 Argon was requested but is not on OpenRouter.
- **Scoring.** Pre-registered before any judge call (`prereg.md`). Invalid answers count as wrong. Easy = at least 90% on both sides. Gap = below 75% on either side, or blames the testbench in under 35% or over 65% of valid answers. Unclear = anything else.

## Results in short

| Model | Tier | Combined /80 | Design side /40 | Testbench side /40 | Reading |
|---|---|---|---|---|---|
| grok-4.7 | frontier | 99% | 39 | 40 | Easy |
| gemini-3.1-pro | frontier | 98% | 38 | 40 | Easy |
| gemini-3.8-flash | mid | 96% | 39 | 38 | Easy |
| gpt-6-astra | frontier | 96% | 37 | 40 | Easy |
| glm-5.3 | mid | 95% | 39 | 37 | Easy |
| gpt-6.1-sol | frontier | 95% | 36 | 40 | Easy |
| mimo-v2.6-pro | mid | 92% | 39 | 35 | Unclear |
| qwen3.8-27b | mid | 88% | 36 | 34 | Unclear |
| gpt-6-luna | cheap | 86% | 39 | 30 | Unclear |
| qwen3.8-flash | cheap | 80% | 35 | 29 | Gap |
| minimax-m3 | mid | 79% | 37 | 26 | Gap |
| kimi-k3 | frontier | 78% | 40 | 22 | Gap |
| deepseek-v4.1-flash | cheap | 71% | 36 | 21 | Gap |
| glm-5.3-flash | cheap | 71% | 36 | 21 | Gap |
| kimi-k2.6 | mid | 70% | 27 | 29 | Gap |
| deepseek-v4-pro | cheap | 66% | 38 | 15 | Gap |

The main facts:

1. **6 of 16 models read as Easy**, including every frontier model except Kimi K3. With 40 cases per side the 95% intervals are about 10 to 15 points wide, so the top six can't be told apart.
2. **The dominant error is blaming the design when the testbench is wrong.** Most Gap models score high on the design side and low on the testbench side. Kimi K3 is the clearest case: 40 of 40 on the design side and 22 of 40 on the testbench side.
3. **Kimi K2.6 is the exception.** 22 of its 80 answers were cut off at the 2,000-token cap, which mostly explains its score.
4. **Errors cluster.** Sequential designs are missed more than combinational ones (about 23% versus 9% wrong across models). A few problems (Prob149 water tank, Prob144 Game of Life, Prob140, Prob156) trip even the top models. When VerilogEval's log contains a hint blaming the design, testbench-side cases are missed more often.
5. **Total spend: about $10.30** of a 15 USD run budget.

## Limitations that matter for interpretation

- **Comparison shortcut.** The design and the reference model are identical except for the one mutated line, so a model can find the fault by comparing the two modules. Real triage doesn't offer this shortcut.
- **Narrow fault model.** Only single injected faults, one sample per case, and 40 cases per side.
- **Thinking was off or minimal**, and the minimal setting differs between providers.
- **The 40 problems are the largest ones**, not a random sample.
- **Unretried truncations.** The 2,000-token cap truncated some answers (mostly Kimi K2.6). These count as wrong and were not rerun.

## Where to look

Project folder: `C:\Users\dingy\VScode Projects\Triage Agent`. Also on GitHub (private): https://github.com/dingyingliu/Triage-Agent

| File | What it holds |
|---|---|
| `REPORT.md` | Full report: setup, main table with confidence intervals, pre-registered readings, error examples per model, limitations |
| `results/summary.csv` | One row per model: every metric, cost, tokens, latency |
| `results/breakdown.csv` | Accuracy by fault operator, by combinational vs sequential, and by whether the log blames the design |
| `results/errors.csv` | Every wrong answer (192): model, case, true side, model's answer, the one-line fault, start of the model's reasoning |
| `results/full_*/`, `results/retry_*/` | Raw model responses, never edited |
| `review_sample.md` | 10 hand-checked cases with an explanation of why each fault breaks the spec |
| `prereg.md` | Decision rules, committed before any judge call (commit ebeb3af) |
| `DEVIATIONS.md` | Every change from the original plan (OpenRouter, model list, thinking off, largest problems, Claude block, retries, parser fix) |
| `handoff.md.md` | The original plan this pilot followed |

No recommendations were made about the research direction; that's Dingying's decision.
