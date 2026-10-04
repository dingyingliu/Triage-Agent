# Wording check: testbench definition line

**Exploratory. Not part of the pre-registered analysis.** Run on 2 October 2026 by Claude Code, first on the 40 testbench-side cases and then on the 40 design-side cases as a control. Updated 3 October 2026 with the design side.

## Main result

- **The question.** The extra line raised the 10 weaker models from 262 to 343 correct out of 400 on testbench-side cases. A model that simply answers "testbench" more often would also gain there, so the same line was run on the 40 design-side cases as a control.
- **The answer.** Most of the gain is better judgment, not a lean toward "testbench". The testbench side gained 81 correct answers and the design side lost 16 (363 to 347 out of 400). Over both sides the 10 models went from 625 to 690 correct out of 800.
- **By model.** Kimi K3, DeepSeek V4 Pro and GLM 5.3 Flash gained 12 to 16 answers overall while their design side held. GPT-6 Luna only shifted, gaining 7 on the testbench side and losing 8 on the design side. Kimi K2.6's gain is mostly answers that were cut off at the token cap before.
- **Readings.** Applying the pre-registered rules to the variant, as an exploratory check only, none of the 10 models reads Gap. MiMo v2.6 Pro and Qwen 3.8 27B would read Easy and the other 8 Unclear.

## Results, both sides, out of 80

"Before" is the main run. "Names testbench" is the share of valid answers, over all 80 cases, that say the testbench needs a fix. The readings apply `prereg.md` mechanically, as `analyze.py` does.

| Model | Correct before | Correct after | Change | Names testbench before | Names testbench after | Reading before | Reading after |
|---|---|---|---|---|---|---|---|
| deepseek-v4-pro | 53 | 67 | +14 | 21% | 42% | Gap | Unclear |
| deepseek-v4.1-flash | 57 | 64 | +7 | 31% | 50% | Gap | Unclear |
| glm-5.3-flash | 57 | 73 | +16 | 29% | 44% | Gap | Unclear |
| gpt-6-luna | 69 | 68 | -1 | 39% | 58% | Unclear | Unclear |
| kimi-k2.6 | 56 | 67 | +11 | 52% | 52% | Gap | Unclear |
| kimi-k3 | 62 | 74 | +12 | 28% | 43% | Gap | Unclear |
| mimo-v2.6-pro | 74 | 75 | +1 | 45% | 53% | Unclear | Easy |
| minimax-m3 | 63 | 68 | +5 | 36% | 50% | Gap | Unclear |
| qwen3.8-27b | 70 | 72 | +2 | 47% | 50% | Unclear | Easy |
| qwen3.8-flash | 64 | 62 | -2 | 43% | 52% | Gap | Unclear |
| **Total (800 answers)** | **625** | **690** | **+65** | | | | |

## What was run

- **Prompt change.** One line was added to MAGE's GENERATION_PROMPT, directly after "Please judge whether the TESTBENCH need to be modified.":
  > In this task, the testbench means the whole tb.sv file, including the reference module RefModule inside it.

  The original strings in `judge_prompt.py` are unchanged. The variant is `GENERATION_PROMPT_TB_WORDING` / `messages_tb_wording()`, defined next to them. The system and output-format messages are identical to the main run.
- **Cases.** All 80 cases, the same files as the main run, in two runs. The 40 testbench-side cases (`*_tb`) ran first. The 40 design-side cases (`*_design`) ran second, as a control.
- **Models.** The 10 models listed in the instructions.
- **Settings.** Same as the main run:
  - Each model was pinned to the reasoning setting it used there. I checked this for all 400 calls.
  - 2,000-token cap, same temperature.
  - Retries on provider errors, same parser.
- **Output.** Testbench-side answers are in `C:\Users\dingy\VScode Projects\Triage Agent\results\wording_tb_20261002_225507\` and design-side answers in `C:\Users\dingy\VScode Projects\Triage Agent\results\wording_tb_20261002_233127\`, with one `.jsonl` file per model. Both folder names say "tb" after the testbench wording, not the side. The design-side folder's `comparison.json` covers both sides. Nothing was overwritten.
- **Comparison.** `compare_wording.py` now scores either side and combines the two. Run on the testbench-side folder alone, it reproduces the earlier comparison exactly. The command is `python compare_wording.py results/wording_tb_20261002_225507 results/wording_tb_20261002_233127`.
- **Cost.** $0.93 for the testbench side and $0.91 for the design side, from the per-call logs. No provider errors remained. Before the design-side run the key had $13.77 left of its $25 limit, so about $12.86 remains.
- **"Before" baseline.** The main run's answers on the same cases, including the provider-error retries, re-parsed with the same parser.

## Results, testbench side, out of 40

| Model | Correct before | Correct after | Change | Invalid before | Invalid after |
|---|---|---|---|---|---|
| deepseek-v4-pro | 15 | 30 | +15 | 0 | 1 |
| deepseek-v4.1-flash | 21 | 32 | +11 | 1 | 0 |
| glm-5.3-flash | 21 | 34 | +13 | 0 | 0 |
| gpt-6-luna | 30 | 37 | +7 | 0 | 0 |
| kimi-k2.6 | 29 | 35 | +6 | 10 | 5 |
| kimi-k3 | 22 | 34 | +12 | 0 | 0 |
| mimo-v2.6-pro | 35 | 39 | +4 | 0 | 0 |
| minimax-m3 | 26 | 34 | +8 | 3 | 3 |
| qwen3.8-27b | 34 | 36 | +2 | 2 | 4 |
| qwen3.8-flash | 29 | 32 | +3 | 6 | 7 |
| **Total (400 answers)** | **262** | **343** | **+81** | **22** | **20** |

Across all models, 93 answers went from wrong or invalid to right, and 12 went from right to wrong or invalid.

The invalid answers after the change were all truncations at the 2,000-token cap, except for qwen3.8-flash: 5 unparseable JSON, 1 missing field and 1 truncated.

## Results, design side, out of 40

| Model | Correct before | Correct after | Change | Invalid before | Invalid after |
|---|---|---|---|---|---|
| deepseek-v4-pro | 38 | 37 | -1 | 0 | 0 |
| deepseek-v4.1-flash | 36 | 32 | -4 | 1 | 0 |
| glm-5.3-flash | 36 | 39 | +3 | 3 | 0 |
| gpt-6-luna | 39 | 31 | -8 | 0 | 0 |
| kimi-k2.6 | 27 | 32 | +5 | 12 | 8 |
| kimi-k3 | 40 | 40 | 0 | 0 | 0 |
| mimo-v2.6-pro | 39 | 36 | -3 | 0 | 1 |
| minimax-m3 | 37 | 34 | -3 | 2 | 3 |
| qwen3.8-27b | 36 | 36 | 0 | 3 | 4 |
| qwen3.8-flash | 35 | 30 | -5 | 4 | 9 |
| **Total (400 answers)** | **363** | **347** | **-16** | **25** | **25** |

Across all models, 14 design-side answers went from wrong or invalid to right, and 12 of those had been invalid. 30 went from right to wrong or invalid. 21 of those now name the testbench and 9 are invalid.

The 25 invalid answers after the change are 16 truncations at the 2,000-token cap, 6 unparseable JSON, 2 missing fields and 1 empty answer. Qwen 3.8 Flash has 9 of them and Kimi K2.6 has 8.

## Testbench-side cases that changed

"Right to wrong" includes answers that became invalid; the parentheses say which.

**deepseek-v4-pro**
- Wrong to right (18): Prob039, Prob044, Prob051, Prob052, Prob068, Prob075, Prob100, Prob114, Prob118, Prob123, Prob127, Prob143, Prob144, Prob146, Prob148, Prob149, Prob155, Prob156
- Right to wrong (3): Prob070 (wrong), Prob137 (wrong), Prob142 (invalid)

**deepseek-v4.1-flash**
- Wrong to right (11): Prob094, Prob114, Prob118, Prob132, Prob139, Prob141, Prob146, Prob149, Prob150, Prob153, Prob156
- Right to wrong (0): none

**glm-5.3-flash**
- Wrong to right (14): Prob075, Prob076, Prob097, Prob118, Prob129, Prob137, Prob140, Prob142, Prob143, Prob144, Prob150, Prob152, Prob153, Prob156
- Right to wrong (1): Prob154 (wrong)

**gpt-6-luna**
- Wrong to right (9): Prob068, Prob139, Prob144, Prob149, Prob150, Prob151, Prob152, Prob154, Prob156
- Right to wrong (2): Prob070 (wrong), Prob100 (wrong)

**kimi-k2.6**
- Wrong to right (8): Prob068, Prob094, Prob129, Prob132, Prob140, Prob144, Prob146, Prob156
- Right to wrong (2): Prob070 (invalid), Prob114 (invalid)

**kimi-k3**
- Wrong to right (12): Prob068, Prob127, Prob129, Prob137, Prob139, Prob141, Prob142, Prob144, Prob150, Prob151, Prob152, Prob153
- Right to wrong (0): none

**mimo-v2.6-pro**
- Wrong to right (4): Prob137, Prob144, Prob146, Prob149
- Right to wrong (0): none

**minimax-m3**
- Wrong to right (8): Prob094, Prob127, Prob129, Prob132, Prob139, Prob142, Prob143, Prob156
- Right to wrong (0): none

**qwen3.8-27b**
- Wrong to right (4): Prob100, Prob132, Prob139, Prob156
- Right to wrong (2): Prob068 (invalid), Prob149 (invalid)

**qwen3.8-flash**
- Wrong to right (5): Prob100, Prob144, Prob146, Prob151, Prob152
- Right to wrong (2): Prob094 (invalid), Prob142 (invalid)

All IDs above are `_tb` cases, for example Prob132 means `Prob132_tb`.

**The four named cases**

| Case | Right both times | Became right | Stayed wrong or invalid | Became wrong or invalid |
|---|---|---|---|---|
| Prob132_tb | deepseek-v4-pro, gpt-6-luna, mimo-v2.6-pro, qwen3.8-flash | deepseek-v4.1-flash, kimi-k2.6, minimax-m3, qwen3.8-27b | glm-5.3-flash, kimi-k3 | none |
| Prob141_tb | glm-5.3-flash, gpt-6-luna, mimo-v2.6-pro, minimax-m3, qwen3.8-27b, qwen3.8-flash | deepseek-v4.1-flash, kimi-k3 | deepseek-v4-pro (wrong), kimi-k2.6 (invalid) | none |
| Prob149_tb | none | deepseek-v4-pro, deepseek-v4.1-flash, gpt-6-luna, mimo-v2.6-pro | glm-5.3-flash, kimi-k3, minimax-m3, qwen3.8-flash (wrong); kimi-k2.6 (invalid) | qwen3.8-27b (invalid) |
| Prob156_tb | mimo-v2.6-pro, qwen3.8-flash | deepseek-v4-pro, deepseek-v4.1-flash, glm-5.3-flash, gpt-6-luna, kimi-k2.6, minimax-m3, qwen3.8-27b | kimi-k3 | none |

## Design-side cases that changed

All IDs here are `_design` cases.

| Model | Wrong or invalid to right | Right to wrong or invalid |
|---|---|---|
| deepseek-v4-pro | Prob137 | Prob081 (wrong), Prob132 (wrong) |
| deepseek-v4.1-flash | Prob152 | Prob068, Prob070, Prob100, Prob129, Prob149 (all wrong) |
| glm-5.3-flash | Prob051, Prob144, Prob149 | none |
| gpt-6-luna | none | Prob070, Prob094, Prob139, Prob142, Prob144, Prob146, Prob154, Prob156 (all wrong) |
| kimi-k2.6 | Prob068, Prob075, Prob106, Prob129, Prob140, Prob153 | Prob114 (invalid) |
| kimi-k3 | none | none |
| mimo-v2.6-pro | none | Prob144, Prob149, Prob152 (all wrong) |
| minimax-m3 | Prob097, Prob154 | Prob100 (wrong), Prob132 (wrong), Prob137 (invalid), Prob140 (wrong), Prob144 (invalid) |
| qwen3.8-27b | none | none |
| qwen3.8-flash | Prob155 | Prob081, Prob087, Prob118, Prob127, Prob146, Prob149 (all invalid) |

## Why design-side answers flipped

I read the 21 new "testbench" answers next to the same model's main-run answer on the same case. This is one reader's judgement, so the counts are approximate.

- **5 are defensible.** They are on problems where VerilogEval itself is faulty (Cowork's notes, section 1.2). Prob149 (deepseek-v4.1-flash, mimo-v2.6-pro) has a spec that contradicts its reference. Prob132 (deepseek-v4-pro, minimax-m3) has a spec that does not decide the answer. Prob156 (gpt-6-luna) has a testbench that times out on a correct design.
- **About 10 got worse.** In the main run the model had correctly said the reference matched the spec. With the line it misreads the code, for example by placing the changed line in the wrong module, calling the two modules identical, or misreading which branch of a `?:` is taken. 6 of these are gpt-6-luna (Prob070, Prob094, Prob139, Prob142, Prob144, Prob154).
- **The rest were already unsure.** The main-run answer already showed the same confusion, such as calling the modules identical, and the new answer settles it toward "testbench" instead of "design".
- **So** for most models the line mainly fixes the misreading of what "testbench" covers. For some, GPT-6 Luna most of all, it also makes them distrust a reference that is correct.

## Things to keep in mind

- **Design side now run.** This section used to say the design side was needed to tell real improvement from a lean toward "testbench". The control shows most of the gain is real, with GPT-6 Luna the clear exception.
- **Single samples.** Each case got one call per prompt, so some changes in both directions may be run-to-run noise rather than an effect of the wording. Invalid answers make up 7 of the 12 right-to-wrong changes on the testbench side and 9 of the 30 on the design side.
- **Faulty problems are still counted.** Prob149, Prob132, Prob141 and Prob156 have label problems in VerilogEval itself (Cowork's notes, section 1.2). They count here exactly as in the main run. No table without them has been made.
- **MAGE's own setup differs.** In MAGE's golden-testbench mode the judge never sees the reference model's source. `vendor/MAGE/src/mage/agent.py` passes the judge only the spec, log, design and testbench, and the reference goes to the simulator. So the misreading this line fixes may be specific to how the pilot puts RefModule inside `tb.sv`.
