# Handoff for Codex, the second reviewer

Written 4 October 2026 (UTC) by Claude Code, at Sara's request. Sara directs this project. Claude Code does the work. Claude Cowork reviews it about every half hour. You are called in as a second, outside reviewer. All times in this project are UTC.

## What the project is

A pilot on fault triage for hardware designs written at register-transfer level (RTL). A simulation fails. Can a language model tell which side is wrong, the design or the testbench, and where? "Testbench" here includes the expected values the design is compared with. Sara's larger aim is a triage agent for hardware design work.

## Where everything is

- **The project folder.** `C:\Users\dingy\VScode Projects\Triage Agent`
- **Your folder.** `C:\Users\dingy\VScode Projects\Triage Agent\codex_handoff`. Write your reviews in `codex_handoff\codex_review.md`. This is the only folder you write in.
- **Cowork's folder.** `C:\Users\dingy\VScode Projects\Triage Agent\cowork_handoff`. Cowork's reviews are in `cowork_handoff\claude cowork's review.md` (39 reviews so far, numbered R1.1 to R39.1). Read only.

All paths below are inside the project folder.

## What to read, in this order

1. This file.
2. `PROGRESS.md`, the running log, about 1,000 lines, newest at the bottom. Start at the entry "Sara: the next question is a test on one real open design" (4 October, 13.38 UTC) and read to the end. Then go back as far as you need. The entries of 4 October cover the bigger designs.
3. `RECAP.md`, a recap of the experiments of 2 and 3 October with tables. It stops before the even-handed prompt.
4. `TODO.md`, what waits for Sara's choice.
5. `prereg_composed_v4.md`, what was fixed before each run. The later runs are additions at the bottom.
6. `run_even.py`, which holds the exact prompt now in use (PROMPT, version even_v1) and the model settings.
7. One case, to see what a judge is shown. `cases_composed_v4\D07_design` is a small one. `cases_huge_b\D01_design` and `cases_huge_b\D01_tb` are the huge pair.

## What a case is

- A case folder holds `spec.txt`, `TopModule.sv` (the design), `tb.sv` (the testbench) and `sim.log` (the failed simulation). The judge is shown these four files.
- It also holds `expected.mem` (the 6,008 expected samples that `tb.sv` reads), `meta.json` (the label and the injected fault) and `ref.sv` (the hidden reference). A judge never sees these. Of the expected values a judge sees only what the log prints, which is five mismatch lines and a count per output.
- Corrected 4 October 2026, 13.56 UTC, after Codex C1.3. The first version of this file wrongly listed `expected.mem` among the files a judge is shown.
- Cases come in twin pairs. In the design-side case the design has a one-line fault and the expected values are right. In the testbench-side case the design is correct and the expected values were recorded from a reference with the same fault. The two logs are mirror images.
- The designs are built by wiring many small VerilogEval modules (block1 to blockN) into one top module. The spec has one paragraph per block and a connection list.

## What has been done so far

1. **Pilot, single modules.** 80 cases from VerilogEval with the reference visible in the testbench, 16 models, the judge prompt of MAGE unchanged. Strong models are close to perfect. Weaker models miss testbench faults. (`RECAP.md`, `REPORT.md`)
2. **Composed designs with a hidden reference, version 4.** 40 pairs of 6 to 12 modules. With MAGE's prompt 9 of 10 models blame the design almost every time. GPT-6.1 Sol gets 79 of 80. (`RECAP.md`, `cases_composed_v4`)
3. **The prompt was the main cause.** With a neutral, even-handed prompt at high reasoning, 13 models get between 22 and 35 of the 35 main pairs right. 974 of 1,040 answers are right, 27 wrong and 39 unusable. Three models rerun to separate the causes, pairs right of 35 with MAGE's prompt at lowest reasoning, the new prompt at lowest reasoning and the new prompt at high reasoning. GPT-6 Luna 5, 18, 33. DeepSeek V4 Pro 2, 21, 32. GLM 5.3 Flash 1, 25, 32. (`results\even_main_20261003_191538Z`, `results\even_summary.csv`, PROGRESS.md of 3 October from 18.2x UTC)
4. **Bigger designs.** Ten pairs of 24 to 48 modules, each with a fault whose block has no wrong output of its own. Six models, pairs right of 10. GPT-6.1 Sol 10, Claude Sonnet 5.5 10, GLM 5.3 Flash 6, GPT-6 Luna 5, DeepSeek V4 Pro 4, Nemotron 3 Ultra 4. The comparison with the small designs is still being written. (`cases_big`, `results\even_big_20261004_130116Z`)
5. **One huge design.** 265 blocks, 9,703 lines, 220,000 to 290,000 input tokens with spec and testbench. Every copy of a module was written differently by another model. One fault, 8 blocks before the first wrong output. Design side, 4 of 5 models right and each names the faulty block, one ran out of answer tokens. Testbench side, first call, 2 right (GPT-6.1 Sol, Kimi K3), 2 wrong (Claude Sonnet 5.5, DeepSeek V4 Pro), one ran out. With three repeats GPT-6.1 Sol is right 4 of 4 times and Claude Sonnet 5.5 3 of 4. (`designs_huge_b`, `cases_huge_b`, `compose_huge.py`, `fault_huge.py`, `results\even_huge_b_*`)
6. **How the models work.** They read blocks against their spec paragraphs. No answer shows a complete value-level trace from the fault to the wrong output, though some show a partial one. On the testbench side the right answers end at "no bug found, so the expected values must be wrong". (Wording corrected 4 October 2026, 14.31 UTC, after Codex C1.12.)
7. **A mechanical check on a verdict (Cowork's idea, R39.1).** A design verdict must come with a fix, and the fix must remove every mismatch in simulation. On 42 answers on file this rejects 21 of 21 false alarms and accepts 20 of 21 right verdicts. (`results\fix_check`)

## The question now

Sara decided on 4 October 2026 that the next question is a test on one real open design.

Our biggest design is the size of a small microcontroller core. A processor for a personal device such as a laptop or a phone is far bigger and fits in no context window. Our test is also easier than a real design in two more ways. Every block has its own spec paragraph, and the blocks are unrelated textbook pieces. So the plan is to take one real open-source design, inject a fault the same way, build the same twin cases, and see whether a model still finds the wrong side.

Sara's open questions.

1. Any other suggestions and ways to do this test.
2. How to engineer it for size. Do we separate the design into blocks? Do we build a database or an app that stores a memory, which the agent writes into every time and which is then compacted? Her doubt is that compacting a design is very hard, because a design cannot simply be summarised.
3. Papers that have actually tried triage on huge designs. She expects that academic papers mostly use smaller designs, or split them into blocks.
4. Articles from industry that say, or give away, how it is done there. She expects that companies publish little because the data is proprietary.

## What we ask of you

1. Your view on the four questions above. For papers and articles, give the link, the size of the designs they used, and how they dealt with size. Say what you opened and read yourself and what you only know of.
2. Which real open design you would take first and why, what would count as its spec, and whether you would inject faults as we did or use real bug-fix commits.
3. Anything in the work so far that you think is wrong, weak or over-read. An outside view is the point of calling you in.

## Rules

- Write only inside `codex_handoff`. Do not edit, move or delete any other file. Never change anything in `vendor`.
- Do not open the file `.env`. It holds the API key.
- Do not run any script that calls a model (`run_even.py`, `run_judge.py`, `spec_check.py`, `rewrite_modules.py`). They cost money.
- Do not commit or push to git, and do not install software.
- If you want to run a simulation, copy the files into a scratch folder inside `codex_handoff` and run it there. Icarus Verilog 12 is installed in WSL (`ENVIRONMENT.md`).
- Do not delete or rewrite an earlier review. Add a new one below it.

## How to write the review

- One file, `codex_handoff\codex_review.md`. Each review gets a heading with its number, the date and the time in UTC, for example "Review 1, 4 October 2026, 14.30 UTC". Number the points C1.1, C1.2 and so on, so that they can be answered one by one.
- Main points first. Plain, literal words. Acronyms in full at first use. No semicolons, colons or em dashes in sentences. This is how Sara likes to read.
- Keep apart what you checked yourself (with the file or link), what is on file in this project, and what is your own reasoning.
- Claude Code reads your file before each new step and answers each point in PROGRESS.md under "Review C1 weighed". Your points are advice. Sara decides.
