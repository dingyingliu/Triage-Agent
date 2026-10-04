# RTL triage pilot: handoff

Written 2 October 2026 by Claude Code for Dingying (Sara). Read this file first. Everything you need is in this folder:

`C:\Users\dingy\VScode Projects\Triage Agent\cowork_handoff\`

## 1. What happened

A collaborator argued that a general-purpose LLM can easily decide whether a failing RTL simulation is the design's fault or the testbench's fault. He pointed to the judge agent in MAGE (arXiv 2412.07822). This pilot tested that claim by running MAGE's judge prompt, word for word, on 80 cases with known answers.

- **Cases.** 40 problems from VerilogEval v2 spec-to-rtl: the largest 20 combinational and 20 sequential. Each problem gives two cases. One has a fault injected into the design. The other has the same fault, on the same line, injected into the testbench's reference model (RefModule). Faults are single-line deterministic mutations, such as a swapped operator, a changed constant, a negated condition or a deleted case item. Every case compiles and fails simulation.
- **Models.** 16 models through OpenRouter, one call per case, thinking off or at the lowest setting allowed, output capped at 2,000 tokens.
  - Claude models were dropped because Anthropic's filter blocked MAGE's prompt.
  - Gemini 4 Argon was requested but isn't on OpenRouter.
- **Scoring.** The rules were written down before any judge call (`prereg.md`). Invalid answers count as wrong.
  - Easy: at least 90% on both sides.
  - Gap: below 75% on either side, or blames the testbench in under 35% or over 65% of its valid answers.
  - Unclear: anything else.
- **Spend.** About $10.30 in total, out of a 15 USD run budget.

## 2. Results in short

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

1. **6 of 16 models read as Easy**, including every frontier model except Kimi K3. With 40 cases per side the 95% intervals are about 10 to 15 points wide, so the top six can't be told apart.
2. **The most common error is blaming the design when the testbench is wrong.** Most Gap models score high on the design side and low on the testbench side. Kimi K3 is the clearest case: 40 of 40 on the design side, 22 of 40 on the testbench side.
3. **Kimi K2.6 is the exception.** 22 of its 80 answers were cut off at the 2,000-token cap, which mostly explains its score.
4. **Errors cluster.**
   - Sequential designs are missed more than combinational ones: about 23% versus 9% wrong across models.
   - A few problems trip even the top models: Prob149 (water tank), Prob144 (Game of Life), Prob140 and Prob156.
   - Testbench-side cases are missed more often when VerilogEval's log contains a hint blaming the design.

## 3. Limitations that matter

- **Comparison shortcut.** The design and the reference model are identical except for the one mutated line, so a model can find the fault by comparing the two modules. Real triage doesn't offer this shortcut.
- **Narrow fault model.** Only single injected faults, one sample per case, and 40 cases per side.
- **Thinking was off or minimal**, and the minimal setting differs between providers.
- **The 40 problems are the largest ones**, not a random sample.
- **Unretried truncations.** Answers cut off at the 2,000-token cap count as wrong and were not rerun.

## 4. What to read next, in this folder

1. `REPORT.md`: the full report, with setup, the main table with confidence intervals, the pre-registered reading per model, error examples per model, and limitations.
2. `summary.csv`: one row per model with every metric, cost, tokens and latency.
3. `errors.csv`: every wrong answer (192), with the model, case, true side, the model's answer, the one-line fault and the start of the model's reasoning.
4. `breakdown.csv`: accuracy by fault operator, by combinational versus sequential, and by whether the log blames the design.
5. `review_sample.md`: 10 hand-checked cases explaining why each fault breaks the spec.
6. `prereg.md`: the decision rules, fixed before any judge call.
7. `DEVIATIONS.md`: every change from the original plan.

**Column meanings in the CSVs**
- `acc_design` and `acc_tb`: accuracy on the 40 design-fault and the 40 testbench-fault cases.
- `acc_overall`: accuracy on all 80. It equals balanced accuracy here because both sides have 40 cases.
- `tb_share_valid`: share of usable answers that blamed the testbench. A perfect model scores 50%.
- `pair_*`: per-problem outcome across the twin cases. The four outcomes are both right, both said design, both said testbench, and both wrong.
- `invalid`: answers with no usable verdict (cut off, broken JSON, or empty). These count as wrong.

## 5. Where everything else is

The full project is the parent folder, `C:\Users\dingy\VScode Projects\Triage Agent\`:
- `handoff.md.md`: the original plan.
- `cases/`: all 80 cases, each with spec, design, testbench, simulation log and metadata.
- `results/full_*/` and `results/retry_*/`: raw model responses, never edited.
- `PROGRESS.md`: step-by-step log.
- `inject.py`, `build_cases.py`, `judge_prompt.py`, `run_judge.py` and `analyze.py`: the code.

No recommendations were made about the research direction. That's Dingying's decision.
