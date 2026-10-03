# Recap of every experiment, 2 to 3 October 2026

Written by Claude Code for Sara. Every number comes from a file in this folder, named under each table. The question throughout is the same. A simulation fails. Can a language model tell whether the fault is in the design or in the testbench? The judge is MAGE's own judge prompt, used unchanged, and it answers `tb_needs_fix` true (testbench) or false (design).

## The short version

| Step | Cases | What the judge can compare the design with | Result |
|---|---|---|---|
| 1. Pilot | 80 single modules, one changed line each | A full reference module, visible in the testbench | 6 of 16 models at 95% or more, weak models miss testbench faults |
| 2. Wording check | The same 80 cases, one line added to the prompt | The same | 10 weaker models rise from 625 to 690 of 800 |
| 3. Bigger designs, versions 1 to 3 | 20 designs of 6 to 12 modules | Nothing, the reference is hidden | Never judged. Each version let a simple rule guess the side |
| 4. Bigger designs, version 4 | 40 designs of 6 to 12 modules, 80 cases | Nothing, the reference is hidden | 9 of 10 models blame the design almost every time. GPT-6.1 Sol gets 79 of 80 |

The drop from step 1 to step 4 has several causes that these runs cannot separate. The designs are bigger, the reference is hidden, the modules are rewritten, harmless edits are added and the mix of faults is chosen on purpose.

## 1. Pilot, single modules with a visible reference

**How the cases were built.**
- Source. VerilogEval, the spec-to-RTL set. Each problem has a spec, a correct module (RefModule) and a testbench that runs the design next to RefModule and counts mismatches.
- The 40 largest problems were used, 20 combinational and 20 sequential.
- One line was changed in a correct module with `inject.py` (a constant, an operator, a negation, an index, a case arm, a reset value).
- Each problem gives two cases. In the design-side case the changed line is in the design. In the testbench-side case the same change is in the RefModule inside the testbench, and the design is correct.
- The judge sees the spec, the simulation log, the design and the testbench. The testbench holds the whole reference module, so a judge can compare two nearly identical modules line by line.

**Results.** 16 models, 80 cases each (40 per side), answer limit 2,000 tokens. From `results/summary.csv`. Easy means at least 90% on both sides. Gap means below 75% on one side, or a strong lean to one answer.

| Model | Overall | Design side | Testbench side | Reading |
|---|---|---|---|---|
| Grok 4.7 | 99% | 98% | 100% | Easy |
| Gemini 3.1 Pro | 98% | 95% | 100% | Easy |
| Gemini 3.8 Flash | 96% | 98% | 95% | Easy |
| GPT-6 Astra | 96% | 92% | 100% | Easy |
| GLM 5.3 | 95% | 98% | 92% | Easy |
| GPT-6.1 Sol | 95% | 90% | 100% | Easy |
| MiMo V2.6 Pro | 92% | 98% | 88% | Unclear |
| Qwen 3.8 27B | 88% | 90% | 85% | Unclear |
| GPT-6 Luna | 86% | 98% | 75% | Unclear |
| Qwen 3.8 Flash | 80% | 88% | 72% | Gap |
| MiniMax M3 | 79% | 92% | 65% | Gap |
| Kimi K3 | 78% | 100% | 55% | Gap |
| DeepSeek V4.1 Flash | 71% | 90% | 52% | Gap |
| GLM 5.3 Flash | 71% | 90% | 52% | Gap |
| Kimi K2.6 | 70% | 68% | 72% | Gap |
| DeepSeek V4 Pro | 66% | 95% | 38% | Gap |

**What it showed.** Strong models are close to perfect when they can compare the design with a visible reference. Weaker models are fine on design faults and miss testbench faults.

## 2. Wording check, the same cases with one extra line

**What changed.** One line was added to the prompt, saying that "the testbench" means the whole `tb.sv` file, including the reference module inside it. Everything else stayed the same. The 10 weaker models were run on all 80 cases, first the 40 testbench-side cases and then the 40 design-side cases as a control. This check was exploratory and not pre-registered.

**Results.** Correct answers out of 80. From `cowork_handoff/WORDING_CHECK.md`.

| Model | Before | After | Change | Reading before | Reading after |
|---|---|---|---|---|---|
| DeepSeek V4 Pro | 53 | 67 | +14 | Gap | Unclear |
| DeepSeek V4.1 Flash | 57 | 64 | +7 | Gap | Unclear |
| GLM 5.3 Flash | 57 | 73 | +16 | Gap | Unclear |
| GPT-6 Luna | 69 | 68 | -1 | Unclear | Unclear |
| Kimi K2.6 | 56 | 67 | +11 | Gap | Unclear |
| Kimi K3 | 62 | 74 | +12 | Gap | Unclear |
| MiMo V2.6 Pro | 74 | 75 | +1 | Unclear | Easy |
| MiniMax M3 | 63 | 68 | +5 | Gap | Unclear |
| Qwen 3.8 27B | 70 | 72 | +2 | Unclear | Easy |
| Qwen 3.8 Flash | 64 | 62 | -2 | Gap | Unclear |
| Total, 800 answers | 625 | 690 | +65 | | |

**What it showed.** The testbench side gained 81 correct answers and the design side lost 16. So most of the gain is real, not just a lean towards "testbench". Part of the weak models' trouble in the pilot was not knowing that a fault in the reference counts as a testbench fault. GPT-6 Luna only shifted its answers.

## 3. Bigger designs, versions 1 to 3, built but never judged

**The idea.** Make bigger designs by wiring several VerilogEval modules together, and hide the reference, so a judge can no longer compare two near-identical files.

**How a design is built** (`compose.py`).
- 6 to 12 VerilogEval modules that each pass their own test are renamed `block1`, `block2` and so on.
- A new top module holds them all. Each block input is driven by a top-level input or by an output of an earlier block. Outputs that no later block uses become top-level outputs.
- The spec is a generated header, a list of every connection, and then each block's own VerilogEval spec.
- The reference is built the same way from the correct modules. The judge never sees it.

**Why each version was not judged.** Before spending on judges, each version was checked for shortcuts, meaning simple rules that guess the side without understanding the circuit.

| Version | What was new | Why it was dropped |
|---|---|---|
| 1 | The testbench runs the design next to a hidden reference. A testbench fault is a wrong hookup of one of the two | Comparing the two hookups inside the testbench gave the side in 40 of 40 cases |
| 2 | The testbench only checks the design against expected values recorded from the hidden reference. A testbench-side case records them from a reference that carries the fault | The design code gave the side away. A lint of the generated code reached 30 of 40, and remembered VerilogEval solutions up to 40 of 40 |
| 3 | Modules rewritten by Claude Sonnet 5.5, logic faults only, a lint that rejects faults leaving visible marks | Rules written by separate "hunter" agents and scored once on 90 held-out pairs. 10 of 12 beat the 60% limit, the best at 92% |

**Version 3 hunter rules on the 90 held-out pairs.** From `results/hunt_rules_v3/scores.json`.

| Rule | What it reads | Score |
|---|---|---|
| spec_1 | Spec and code | 92% |
| code_1 | Code only | 87% |
| code_6 | Code only, general marks | 82% |
| spec_5 | Code only | 79% |
| 6 more rules | | 62% to 67% |
| spec_6 | Spec keywords | 54% |

On modules rewritten by Gemini, which the rules had never seen, the best rules fell to 61 to 65%. So most of their strength came from knowing what the clean modules look like.

## 4. Bigger designs, version 4, the run that was judged

**How the cases were built** (`compose_expected.py --v4 --wrong-signal`, `select_a2.py`).
- 150 designs of 6 to 12 modules, built as in step 3, with the modules rewritten by Claude Sonnet 5.5.
- Decoys. Each design gets 1 to 3 harmless one-line edits (two operands swapped, or a constant written in another number base). Yosys, a tool that proves two circuits behave the same, confirms each one changes nothing. Both cases of a pair carry the same decoys.
- A new fault kind, a wrong signal. A signal that is read is replaced by another signal of the same width, like a copy-and-paste slip.
- Filters on every fault. A lint rejects faults that leave a visible mark (an unread wire, a repeated operand, a name that breaks the pattern of its neighbouring lines and more). Yosys rejects faults that create a logic loop. The 9 code-only rules from version 3 must give the same answer on both cases of the pair.
- Twin logs. The two cases of a pair must have logs that are exact mirror images, with "Got" and "Expected" swapped and nothing else different.
- Two taggers (Claude Code and a separate agent, both Claude Opus 5.5) tagged each of 112 candidate faults as literal (the spec writes the right value outright) or behavioural (it has to be worked out). They agreed on 111.
- 40 pairs were chosen by a rule written down beforehand, 20 behavioural and 20 literal, in 25 modules, at most two faults per module. The cases are in `cases_composed_v4/`.
- 15 checker agents confirmed all 40 faults against the spec, each with a logged mismatch worked through by hand.

**The shortcut check.** Three new hunter agents wrote 15 rules on the 80 cases. No rule that only reads the text found anything. The five such rules scored at most 56.8% on the Gemini held-out set, under the 60% limit (`results/a2_setup/`). The strong rules all rebuild the other half of the pair by trying the fault generator's own edits until one reproduces the log. That is a flaw of this case set that no judge can use, since no judge has the edit list. Those rules are still being scored. One caution for anyone who reuses these 80 cases. On the judged cases themselves, the rule log_4, which only compares the sizes of the Got and Expected numbers in the log, is right on 57 of 80 and on 31 of the 40 behavioural cases. The cue belongs to these rewritten modules, since the same rule gets 39.8% on the Gemini held-out set. GPT-6.1 Sol's result holds against it. It is right on all 40 behavioural cases, including the 9 where log_4 is wrong.

**Main results.** 10 models, 80 cases each (40 per side), answer limit 6,000 tokens, pre-registered in `prereg_composed_v4.md`. From `results/composed_summary.csv`. An answer that could not be used counts as wrong and is noted in brackets.

| Model | Overall | Design side | Testbench side | Reading | Step 1 overall |
|---|---|---|---|---|---|
| GPT-6.1 Sol | 79 of 80 | 40 of 40 | 39 of 40 | Easy | 95% |
| GPT-6 Luna | 46 of 80 | 37 of 40 | 9 of 40 | Gap | 86% |
| GLM 5.3 | 45 of 80 | 39 of 40 | 6 of 40 (20 unusable, cut off or empty) | Gap | 95% |
| MiMo V2.6 Pro | 42 of 80 | 35 of 40 (2 unusable, cut off) | 7 of 40 (8 unusable, cut off) | Gap | 92% |
| DeepSeek V4 Pro | 41 of 80 | 39 of 40 | 2 of 40 | Gap | 66% |
| Qwen 3.8 27B | 41 of 80 | 38 of 40 (2 unusable) | 3 of 40 (5 unusable) | Gap | 88% |
| Gemini 3.1 Pro | 40 of 80 | 40 of 40 | 0 of 40 | Gap | 98% |
| Gemini 3.8 Flash | 40 of 80 | 39 of 40 (1 unusable) | 1 of 40 (5 unusable, cut off) | Gap | 96% |
| GLM 5.3 Flash | 40 of 80 | 39 of 40 | 1 of 40 (3 unusable, empty) | Gap | 71% |
| MiniMax M3 | 38 of 80 | 37 of 40 (3 unusable, empty) | 1 of 40 (8 unusable, cut off or empty) | Gap | 79% |

"Unusable" means the model hit the 6,000-token answer limit, mostly while still reasoning, or returned text that could not be read as an answer.

**By kind of fault.** Correct answers out of 20. From `results/composed_breakdown.csv`.

| Model | Literal, design side | Literal, testbench side | Behavioural, design side | Behavioural, testbench side |
|---|---|---|---|---|
| GPT-6.1 Sol | 20 | 19 | 20 | 20 |
| GPT-6 Luna | 17 | 7 | 20 | 2 |
| GLM 5.3 | 19 | 3 | 20 | 3 |
| MiMo V2.6 Pro | 16 | 7 | 19 | 0 |
| DeepSeek V4 Pro | 20 | 1 | 19 | 1 |
| Qwen 3.8 27B | 18 | 2 | 20 | 1 |
| Gemini 3.1 Pro | 20 | 0 | 20 | 0 |
| Gemini 3.8 Flash | 19 | 1 | 20 | 0 |
| GLM 5.3 Flash | 19 | 0 | 20 | 1 |
| MiniMax M3 | 18 | 1 | 19 | 0 |

Only GPT-6.1 Sol counts as doing more than surface reading. The test, fixed beforehand, is that its score on the 40 behavioural cases must be clearly above 56.8%, the best text-only rule.

**Extra 1, unusable answers sent again with a 16,000-token limit.** Not pre-registered. From `results/a2_setup/resend_extra.txt`. 57 calls, $1.38. 19 still gave no usable answer, and those stay wrong.

| Model | Unusable before | Still unusable | Testbench side before | Testbench side after |
|---|---|---|---|---|
| GLM 5.3 | 20 | 10 | 6 of 40 | 7 of 40 |
| MiniMax M3 | 11 | 4 | 1 of 40 | 1 of 40 |
| MiMo V2.6 Pro | 10 | 2 | 7 of 40 | 10 of 40 |
| Qwen 3.8 27B | 7 | 1 | 3 of 40 | 3 of 40 |
| Gemini 3.8 Flash | 6 | 1 | 1 of 40 | 1 of 40 |
| GLM 5.3 Flash | 3 | 1 | 1 of 40 | 1 of 40 |

The answer limit does not explain the low testbench-side scores.

**Extra 2, more frontier models.** Not pre-registered. The pre-registration left these out, Grok 4.7 because it screened the modules for spec problems, GPT-6 Astra for cost, Claude because Claude Sonnet 5.5 wrote the modules. From `results/smoke_20261003_154507Z`, `smoke_20261003_154842Z` and `smoke_20261003_155232Z`.

| Model | Cases | Design side | Testbench side | Note |
|---|---|---|---|---|
| Grok 4.7 | all 80 | 40 of 40 | 25 of 40 | Literal 13 of 20, behavioural 12 of 20 on the testbench side. $3.94 |
| NVIDIA Nemotron 3 Ultra (open weights) | all 80 | 38 of 40 | 2 of 40 | Literal 2 of 20, behavioural 0 of 20 on the testbench side. $0.51 |
| GPT-6 Astra | 10 (designs D02 to D06) | 5 of 5 | 5 of 5 | Too few cases to measure. $1.33 |
| Claude Opus 5.5 | 10 | no answer | no answer | The provider blocked every call |
| Claude Sonnet 5.5 | 10 | no answer | no answer | The provider blocked every call |

Grok 4.7 sits between the two groups. It never misses a design fault and gets 25 of 40 testbench faults, 65 of 80 overall.

**What it showed.** With the reference hidden, nine of ten models name the design in almost every case. They are right when the design is at fault and wrong when the testbench is. Three models that read Easy in step 1 read Gap here, Gemini 3.1 Pro at 0 of 40 on the testbench side. GPT-6.1 Sol alone handles both sides, and GPT-6 Astra did on its 10 cases.

## Money

| Run | Cost |
|---|---|
| Steps 1 and 2, the spec check and the module rewrites (key usage before version 4) | $14.12 |
| Version 4 smoke test | $0.40 |
| Version 4 judge run | $8.74 |
| Unusable answers sent again | $1.38 |
| Extra models (Grok 4.7 on 80 cases, GPT-6 Astra on 10, Nemotron 3 Ultra on 80) | $5.78 |
| Total | $30.42 of the $35 limit |

## What is still open

- The scores of the 10 hunter rules that run the design or use the generator's edit list.
- Reading the wrong answers, to see why nine models blame the design.
- The repair test in Cowork's Review 25, which Sara set aside as the place to pick up later.
