# RTL triage pilot, handoff for Claude Code

Written 1 October 2026 for Dingying (Sara). Read this whole file before doing anything. Then ask the questions in section 2 in one message and wait for her answers.

## 1. What this pilot is for

Dingying is developing a research direction on fault attribution in hardware verification. When an RTL design fails its testbench in simulation, the bug can be in the design or in the testbench. An autonomous debugging agent has to decide which side to fix before it repairs anything.

A collaborator objected that a general-purpose LLM can already make this decision easily. He pointed to the judge agent in MAGE, a multi-agent RTL generation system (arXiv 2412.07822) that reports 95.7% pass@1 on VerilogEval v2. MAGE's judge reads the spec, the failed simulation log, the RTL and the testbench, and outputs whether the testbench needs fixing.

This pilot tests that objection directly, and nothing more.

- Build 80 cases with known answers from VerilogEval v2. For each of 40 problems, make one case with a single fault injected into the design and one with the same kind of fault injected into the testbench.
- Run MAGE's judge prompt, unchanged, on all 80 cases with four models.
- Report how often each model names the right side, with confidence intervals, judged against thresholds written down before the run.

Out of scope. No repair experiments, no new judge designs, no prompt improvements, and no interpretation beyond the pre-registered rules in section 7.2.

## 2. Ask Dingying first, in one message

Dingying will have put this file in the project folder and started you there.

1. **Folder.** Confirm the project folder is not inside OneDrive. Her Desktop and Documents may be synced, which can restore old copies of files. If it is inside OneDrive, ask her where to move it.
2. **WSL.** Run `wsl -l -v` yourself first. If an Ubuntu distribution exists, propose running Icarus Verilog inside it (`wsl -e ...`). If not, ask whether she wants to install WSL (needs admin rights and a restart) or use the Windows installer of Icarus Verilog 12.
3. **Installs.** Ask permission to install Icarus Verilog 12, git if missing, and a Python virtual environment with the `openai` package. Install nothing system-wide without her yes.
4. **API keys.** Ask her to set `DEEPSEEK_API_KEY` (DeepSeek platform) and `GEMINI_API_KEY` (Google AI Studio) as environment variables herself. Keys never go into files, logs, commits or the chat.
5. **Models.** Show her the four intended models in section 6. Before the full run, you will list each provider's models with `client.models.list()` and propose exact IDs for her to confirm.
6. **Budget.** The cap is 20 US dollars for all API calls in this pilot. Confirm it, and ask whether DeepSeek calls should wait for off-peak hours, when DeepSeek charges half price.
7. **Network.** Make one tiny test call to each provider and tell her if an endpoint is unreachable from her network. Do not try to route around a block. That is her decision.

## 3. Ground rules

- **Write as you go.** Keep `PROGRESS.md` in the project root. After every meaningful step, append what you did, what you found and what comes next, so nothing is lost if your context is compacted.
- **Git.** Run `git init` first and commit after each stage. Add `.env`, `*.key` and anything holding keys to `.gitignore`.
- **No guessed numbers.** Every number in the report must come from a file in `results/`.
- **Raw outputs are never overwritten.** A re-run goes into a new timestamped folder.
- **Deviations.** If anything has to differ from this plan, such as a missing file, a changed model ID, or a filter that removes too many cases, write it in `DEVIATIONS.md` and tell Dingying. For anything that changes what is measured, ask before continuing.
- **Two stops.** Stop at checkpoint A (5.7) and after the report (section 8), and wait for her.
- **Pinned versions.** Record in `ENVIRONMENT.md` the git commit hashes of VerilogEval and MAGE, their licences, the iverilog version, the Python version, the OS and the date.
- **Never** edit files inside `vendor/`, use an LLM to create faults, change MAGE's prompt wording, or let the judge see a case's label.

## 4. Setup

1. Clone the two repositories.

   ```
   git clone https://github.com/NVlabs/verilog-eval vendor/verilog-eval
   git clone https://github.com/stable-lab/MAGE vendor/MAGE
   ```

   If the MAGE URL has moved, take the official repository from the arXiv paper's code link and record which URL you used.

2. Install Icarus Verilog 12. VerilogEval says version 12 is required and version 13 is not supported. Check that `iverilog -V` reports version 12.
3. Create a Python virtual environment and install `openai`. Add other packages only if needed and list them in ENVIRONMENT.md.
4. Sanity-check the toolchain on three problems. Build the clean case as in 5.2 and confirm the log ends with `Mismatches: 0 in`.

## 5. Step 1, build the cases

### 5.1 The dataset files

Use `vendor/verilog-eval/dataset_spec-to-rtl/`. Each problem `ProbNNN_name` should have these files.

- `ProbNNN_name_prompt.txt`, the specification
- `ProbNNN_name_ref.sv`, the reference solution, module `RefModule`
- `ProbNNN_name_test.sv`, the testbench. Its top module `tb` instantiates `RefModule` as `good1` and `TopModule` as `top_module1`, compares their outputs, and ends by printing `Mismatches: X in Y samples`
- `ProbNNN_name_ifc.txt`, the interface

Check these names against the real folder. If they differ, adapt and log it in DEVIATIONS.md.

### 5.2 How each case is assembled

Every case has two code files, used both for simulation and as the judge's input.

- **`TopModule.sv`, the design.** Copy `ref.sv` and rename only the module declaration, `module RefModule` to `module TopModule`.
- **`tb.sv`, the testbench.** The contents of `test.sv`, then the contents of `ref.sv`. RefModule is the testbench's golden model, so it belongs to the testbench side.

Compile and run the way VerilogEval does, with these neutral file names.

```
iverilog -Wall -Winfloop -Wno-timescale -g2012 -s tb -o sim.vvp TopModule.sv tb.sv
vvp sim.vvp > sim.log 2>&1        (run from Python with a 30-second timeout)
```

- **Pass.** The log contains `Mismatches: 0 in` and there was no compile error and no timeout.
- **Fail.** The log contains `Mismatches: X in Y samples` with X greater than 0.

### 5.3 Choosing the 40 problems

1. List every problem in `dataset_spec-to-rtl`. Keep those whose clean case passes.
2. Mark a problem sequential if its `_ifc.txt` has a `clk` input, otherwise combinational.
3. Drop problems with fewer than two mutation sites in the reference logic (5.4), for example a module that only assigns a constant.
4. Shuffle each class with `random.Random(20261001)`. Go through problems in that order until you have 20 combinational and 20 sequential problems that each yield both a valid design-side case and a valid testbench-side case.

### 5.4 Fault injection, deterministic

Write `inject.py`. It lists every mutation site in a module's body, applies exactly one mutation, and returns the mutated text with the line number, the original line and the mutated line. It never touches the module header, the port list, parameter declarations, comments or strings.

| ID | Operator | Examples |
|---|---|---|
| LOG | swap a logical or bitwise operator | `&` and `\|`, `^` to `~^`, `&&` and `\|\|` |
| ARI | swap an arithmetic operator | `+` and `-` |
| REL | swap a relational operator | `<` and `<=`, `>` and `>=`, `==` and `!=` |
| CON | change one literal constant | `4'd9` to `4'd8`, `1'b0` to `1'b1`, a decimal constant plus or minus one |
| NEG | negate a condition | `if (x)` to `if (!(x))`, swap the two branches of `?:` |
| IDX | change one bit index in an expression | `a[3]` to `a[2]`, `[3:0]` to `[2:0]` |
| CAS | delete one non-default `case` item | |
| RST | sequential only, change the value assigned in a reset branch | |

Tokenizer cautions.

- `<=` at the start of an assignment statement (`q <= d;`) is a non-blocking assignment, not a comparison. REL may only change `<=` inside a condition or a comparison expression.
- Treat `&&`, `||`, `~^`, `^~` and `==` as single tokens before swapping anything.
- Use a small tokenizer, not raw find-and-replace.
- Unit-test `inject.py` on at least five hand-written snippets, including a non-blocking assignment that must stay untouched.

Apply the same procedure on both sides.

- **Design-side case.** Mutate `TopModule.sv` and leave `tb.sv` clean.
- **Testbench-side case.** Mutate only the RefModule part of `tb.sv` and leave `TopModule.sv` clean. In this pilot, never mutate the `test.sv` part.

**Pairing.** The design copy and RefModule start identical, so every site exists on both sides.
- For each problem, go through sites in a seeded random order and take the first site where the same mutation is valid on both sides. Record `paired_same_site: true`.
- If no shared site works, take the first valid site for each side separately and record `paired_same_site: false`.
- Spread operators across problems so no single operator makes up more than a third of the cases.

### 5.5 Validity filter

Keep a mutant only if all four hold.

1. It compiles with no errors. Warnings are allowed and recorded.
2. The simulation finishes within 30 seconds.
3. The log shows `Mismatches: X in Y samples` with X greater than 0.
4. Exactly one line differs from the clean file.

Count discarded mutants by reason in `cases/filter_stats.csv`.

### 5.6 What to save

```
cases/
  index.csv              one row per case
  filter_stats.csv
  <case_id>/
    spec.txt             copy of the problem's _prompt.txt
    TopModule.sv
    tb.sv
    sim.log              full simulator output
    meta.json
```

- `case_id` is `<ProbNNN>_design` or `<ProbNNN>_tb`.
- `meta.json` holds `problem`, `side` (design or tb), `class` (comb or seq), `operator`, `line_number`, `original_line`, `mutated_line`, `paired_same_site`, `mismatches`, `samples`, `compile_warnings`, `log_presumes_design`.
- `log_presumes_design` is true when the log contains a line that assumes the design is at fault, such as VerilogEval hints beginning `Hint: Your`. Do not edit logs. Only flag them.
- The judge never sees the case_id, the side or meta.json.

### 5.7 Checkpoint A

Write `review_sample.md` and then stop.

- **10 cases**, chosen with `random.Random(7)`, 5 per side. For each, give the problem name, side, operator, the one-line diff, the mismatch line from the log, and two sentences on why the injected fault contradicts the spec.
- **Totals.** Problems scanned, problems used, cases by side, class and operator, the share of pairs with the same site, the count of `log_presumes_design`, and the filter statistics.

Tell Dingying it is ready, and wait for her go. No API calls before this point except the test calls in section 2.

## 6. The four models

Two tiers by two families, so tier and open versus closed weights can each be compared.

| Slot | Intended model | Provider | Model ID to confirm |
|---|---|---|---|
| flash-open | DeepSeek V4.1 Flash | DeepSeek | `deepseek-flash` |
| pro-open | DeepSeek V4 Pro | DeepSeek | `deepseek-v4-pro` |
| flash-closed | Gemini 3.8 Flash | Google AI Studio | `gemini-3.8-flash` |
| pro-closed | Gemini 3.1 Pro | Google AI Studio | `gemini-3.1-pro-preview` |

These IDs come from the providers' documentation on 1 October 2026. Gemini 3.1 Pro is listed there as a preview. Confirm all four with `client.models.list()` and ask Dingying if a newer Flash or Pro model has appeared. If she prefers another closed family, for example Claude Haiku and Claude Sonnet, it fits the same slots.

Both providers work with the OpenAI Python client.

```python
from openai import OpenAI
deepseek = OpenAI(api_key=os.environ["DEEPSEEK_API_KEY"], base_url="https://api.deepseek.com")
gemini   = OpenAI(api_key=os.environ["GEMINI_API_KEY"],
                  base_url="https://generativelanguage.googleapis.com/v1beta/openai/")
```

Settings, identical across models wherever the API allows.

- **Reasoning.** Each model's default thinking setting. Record what it was.
- **Temperature 0** where accepted. If a model rejects it, use its default and record that.
- **Output length.** Allow up to 16,000 output tokens so reasoning does not cut off the answer. Record `finish_reason`.
- **DeepSeek in thinking mode** returns the answer in `message.content` and the reasoning in `message.reasoning_content`. Save both and parse only `content`.
- **One call per case per model.** No repeats in this pilot.
- **Prices.** Read each provider's pricing page on the day of the run and write the prices into `config.json` with the date.

## 7. Step 2, run MAGE's judge

### 7.1 The prompt, copied and not rewritten

- **Copy it verbatim.** Open `vendor/MAGE/src/mage/sim_judge.py`. Copy its system prompt, its generation prompt template, its extra order prompt and its output-format instructions word for word into `judge_prompt.py`, and record the MAGE commit hash.
- **Check you have the right file.**
  - The system prompt begins "You are an expert in SystemVerilog design."
  - The template takes `{input_spec}`, `{failed_sim_log}`, `{failed_rtl}` and `{failed_testbench}`.
  - The output is JSON with `reasoning` (string) and `tb_needs_fix` (boolean).
  - The extra order prompt forces `tb_needs_fix` to true on any testbench syntax error. That never triggers here, because syntax errors are filtered out.
- **Fill the fields as MAGE does.**
  - `input_spec` is spec.txt.
  - `failed_sim_log` is sim.log.
  - `failed_rtl` is TopModule.sv and `failed_testbench` is tb.sv, both with line numbers added by MAGE's own line-numbering helper. Find it in the MAGE source and reuse it.
  - If MAGE shortens long logs or code, do the same.
- **Message structure.** Build the messages the way MAGE does. If it uses more than one turn, copy that structure and note it in PROGRESS.md.

### 7.2 Pre-registration, before any judge call

Write `prereg.md` with exactly this text, commit it, and record the commit hash in PROGRESS.md. Never change it once results exist.

```
Prediction. tb_needs_fix true means the model says the testbench is at fault. False means the design.
Each model's design-side accuracy and testbench-side accuracy are each computed on 40 cases.
Easy. The model scores at least 90% on both sides. Single injected faults are easy for it to triage.
Gap. The model scores below 75% on either side, or names the testbench in fewer than 35% or more
than 65% of its valid answers. Triage is not solved for it.
Unclear. Anything else. The errors must be read before deciding.
Invalid answers (unparseable JSON, truncation, refusal) count as wrong in the main numbers and are
also reported separately.
```

### 7.3 Smoke test

Run two cases, one per side, through all four models. Check that each returns parseable JSON with both fields, and project the full-run cost from the reported token counts. If all four work and the projection is under the cap, continue to the full run without stopping. Otherwise stop and tell Dingying.

### 7.4 Full run

- **Size.** 80 cases by 4 models is 320 calls. Send at most 4 requests at a time per provider.
- **Retries.** Retry only API errors (timeout, 429, 5xx), at most 3 times with backoff. Never retry because an answer looks wrong.
- **Parsing.** Use `json.loads(content, strict=False)`, as MAGE does. If that fails, try the first `{...}` block. If that also fails, mark the answer invalid with the reason.
- **Saving.** Write every call to `results/raw/<slot>.jsonl` with the case_id, model ID, settings, timestamp, prompt tokens, completion tokens, reasoning tokens if reported, finish_reason, the raw response text, and the parsed prediction or the invalid reason.
- **Cost.** Keep a running total from reported usage and the prices in config.json. If it reaches 20 dollars, stop every call and tell Dingying.

## 8. Analysis and report

Write `analyze.py`. It produces `results/summary.csv` and `REPORT.md`.

**For each model**

- Overall accuracy, design-side accuracy, testbench-side accuracy and balanced accuracy, each with a 95% Wilson interval. With 40 cases per side, intervals of about 10 to 15 points either way are expected.
- The share of valid answers that name the testbench.
- Invalid answers, counted by reason.
- Pair consistency over the 40 problems. Count the problems where both cases are right, both are called "design", both are called "testbench", and both are wrong.
- Accuracy by operator, by class (comb and seq), and with and without the cases flagged `log_presumes_design`.
- Cost, tokens and median latency.
- The pre-registered reading (easy, gap or unclear), applied mechanically.

**REPORT.md, at most two pages**

1. What was run, with commit hashes, model IDs, settings and dates.
2. The main table, one row per model.
3. The pre-registered reading for each model.
4. Up to three error examples per model, each with the one-line diff and a short quote of the model's reasoning.
5. Limitations.
   - VerilogEval testbenches check against a golden reference model.
   - Only single injected faults.
   - One sample per case.
   - 40 cases per side.
6. Nothing else. No recommendations about the research direction. Dingying decides those.

Then stop and tell Dingying the report is ready. Do not start repair experiments or try other prompts.

## 9. Order of work

1. Read this file. Ask the section 2 questions in one message. Wait.
2. Setup (section 4). Commit.
3. Build the cases (section 5). Commit.
4. **Checkpoint A (5.7).** Stop and wait for her go.
5. Pre-register (7.2). Commit.
6. Smoke test (7.3). Continue only if it passes and the projected cost is under the cap.
7. Full run (7.4). Commit the raw results.
8. Analysis and report (section 8). Commit. **Stop.**

Rough time. Setup takes 30 to 60 minutes, building the cases one to two hours, and the run 30 to 60 minutes.
