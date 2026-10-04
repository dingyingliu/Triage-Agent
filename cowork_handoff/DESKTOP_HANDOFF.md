# Handoff to Claude Code (desktop): RTL triage pilot

Written 2 October 2026 by the Claude Code session that ran this project in the VS Code terminal. Read this whole file before doing anything.

## 1. Folder and environment

- **Project folder (request access to this whole folder):** `C:\Users\dingy\VScode Projects\Triage Agent`. Everything lives here: code, cases, results, logs and this handoff folder.
- **Auto memory** for this folder loads automatically when you open the same folder. It holds Sara's working preferences:
  - She must be the only commit author, with no Claude co-author line.
  - Keep code and files as simple as possible.
  - Handoffs go in one local folder with a HANDOFF file, plus a short paste-in message; they are never pushed.
  - The pilot's decisions.
- **Git:** a private GitHub repo, https://github.com/dingyingliu/Triage-Agent, branch `main`. Sara's git identity is already set.
  - Commit and push code and results after each stage.
  - Never commit `.env`, `vendor/`, `work/` or `cowork_handoff/`. The last one is excluded locally through `.git/info/exclude`.
- **Python:** `.venv` in the project (Python 3.13, `openai`, `python-dotenv`). Run scripts with `.venv\Scripts\python.exe`.
- **Simulator:** Icarus Verilog 12.0 inside WSL (Windows Subsystem for Linux) Ubuntu, called through `wsl -e ...`. `build_cases.py` does this itself.
- **API:** OpenRouter. The key is in the git-ignored `.env` as `OPENROUTER_API_KEY`.
  - Never print, log or commit it.
  - The key's limit reads 25 USD. Total spent so far is about $11.14.
- **Writing preferences:** Sara reads long research answers here. Explain plainly, write acronyms out in full at first use, and don't use em dashes.

## 2. Files to read, in this order

1. `PROGRESS.md`: the step-by-step log of everything done, with dates.
2. `handoff.md.md`: the original plan from a previous agent. It's the baseline the pilot followed.
3. `DEVIATIONS.md`: every agreed change from that plan (items 1 to 18).
4. `REPORT.md`: the main results for 16 models, including the pre-registered readings, error examples and limitations.
5. `cowork_handoff/WORDING_CHECK.md`: the exploratory wording check (testbench side only).
6. `results/summary.csv`, `results/breakdown.csv` and `results/errors.csv`: per-model metrics, breakdowns, and every wrong answer.
7. `prereg.md` and `review_sample.md`: the decision rules, and 10 hand-checked cases.
8. The transcript in section 5 below. It shows how decisions were made and what Sara asked for.

## 3. Code map, all in the project root

| File | Role |
|---|---|
| `inject.py` | Deterministic single-line fault injection (tokenizer, 8 operators) |
| `test_inject.py` | Unit tests for `inject.py`, run with `.venv\Scripts\python.exe test_inject.py` |
| `build_cases.py` | Builds the 80 cases from `vendor/verilog-eval` and simulates them in WSL. Writes `cases/` |
| `judge_prompt.py` | MAGE's judge prompt, verbatim, plus the exploratory `messages_tb_wording()` variant next to it |
| `run_judge.py` | Calls OpenRouter in `smoke`, `full`, `retry` and `wording_tb` modes. Writes new timestamped folders in `results/` and never overwrites. Has a budget stop |
| `analyze.py` | Builds `results/summary.csv`, `results/breakdown.csv` and `REPORT.md`. Usage: `python analyze.py results/full_20261002_021539 results/full_20261002_024711 results/retry_20261002_022933` |
| `compare_wording.py` | Before/after comparison for the wording check |
| `config.json` | Model slots, OpenRouter IDs and prices (dated 2026-10-02), `max_tokens` 2000, budgets |

**Data folders**
- `cases/`: the 80 cases, each with spec, design, testbench, simulation log and metadata, plus `index.csv` and `filter_stats.csv`.
- `results/full_20261002_021539`: the first 13 models.
- `results/full_20261002_024711`: GPT-6 Astra, Kimi K3 and MiMo v2.6 Pro.
- `results/retry_20261002_022933`: 25 provider-error retries.
- `results/wording_tb_20261002_225507`: the wording check.
- `results/smoke_*`: the smoke tests.
- `vendor/`: VerilogEval and MAGE clones, pinned in `ENVIRONMENT.md`. Never edit them.

**Rules from the original plan that still apply**
- Raw results are never overwritten.
- Never change MAGE's original prompt strings.
- Never let the judge see a case's label.
- Every number in a report must come from a file.
- Log every deviation in `DEVIATIONS.md`, and ask before anything that changes what is measured.

## 4. Where things stand and what's open

- **Main result (pre-registered):** the frontier models are near-perfect.
  - Easy: Grok 4.7, Gemini 3.1 Pro, Gemini 3.8 Flash, GPT-6 Astra, GLM 5.3, GPT-6.1 Sol.
  - Unclear: MiMo v2.6 Pro, Qwen 3.8 27B, GPT-6 Luna.
  - Gap: the rest. They mostly blame the design when the testbench is wrong.
- **Wording check (exploratory):** one sentence defining the testbench as the whole `tb.sv`, including RefModule, raised the 10 weaker models from 262 to 343 correct out of 400 on testbench-side cases. The design side hasn't been run with the variant yet, so it isn't known whether the line improves judgment or just shifts answers toward "testbench".
- **Next steps proposed to Sara, not yet approved:**
  1. Run the wording variant on the 40 design-side cases.
  2. Run a closed-loop repair test: let a MAGE-style loop fix the cases, then check whether the final passing design is still wrong.
  3. Build harder cases without the comparison shortcut: faults in the testbench's checking code, or bigger designs.
- **Wait for Sara's instruction before running anything that costs money.**

## 5. Transcript of the terminal session (condensed)

Sara's messages are kept close to her wording. Claude's replies are summarized to their content. Tool output is omitted.

**The complete, word-for-word record** of the terminal session, including every reply and tool output, is the session log at `C:\Users\dingy\.claude\projects\C--Users-dingy-VScode-Projects-Triage-Agent\1d689536-208c-4db1-8d9c-f4377df07c77.jsonl` (about 2 MB, one JSON object per line). Don't read it all. Search it for a specific exchange when the summary below isn't enough.

**User:** Read HANDOFF.md in this folder from top to bottom before doing anything, then follow it exactly. Start by asking me the questions in section 2 in one message.

**Claude:** Found the file as `handoff.md.md`. Checked the environment: the folder is outside OneDrive, WSL Ubuntu already has iverilog 12.0, git and Python 3.13 are installed, and no API keys were set. Asked the seven section 2 questions: folder, WSL, installs, API keys, models, budget, network.

**User:** Prefers OpenRouter over the DeepSeek and Gemini keys, and thinks the handoff's model choice isn't good. Budget 20 CAD, so 15 USD; test a broad range of models, not only expensive ones. iverilog inside Ubuntu is fine. Approved the Python virtual environment; no system-wide installs. Asked how to add the OpenRouter key, for a .gitignore, to add this to memory, to commit to GitHub, and whether she'd be the only commit author.

**Claude:** Ran `git init`, wrote `.gitignore`, an empty `.env` and `.env.example`, created `.venv`, and started `PROGRESS.md` and `DEVIATIONS.md`. Made the first commit, authored by her with no co-author line. Saved memories. Explained how to create the key with a 15 USD limit and paste it into `.env`, and asked for an empty private GitHub repo URL.

**User:** What is the .env example?

**Claude:** Explained it's a key-free template that would be committed.

**User:** Delete that. Keep things as simple as possible, especially code; this is my own testing, not for publishing.

**Claude:** Deleted it, committed, and saved "keep it simple" to memory.

**User:** Added the key (max spend 20 USD; test with 5, spend the rest). Gave the repo URL https://github.com/dingyingliu/Triage-Agent.git.

**Claude:** Pushed. At first `.env` turned out to be unsaved; once it was saved, the key worked (test call OK). Pulled OpenRouter's model list with prices and gave rough per-model cost estimates. Asked her to confirm the budget split.

**User:** Saved.

**Claude:** Key confirmed working. Presented a 15-model shortlist across frontier, mid and cheap tiers, and proposed smoke-testing them before choosing.

**User:** Download the repos first and check how big the inputs are, so the estimate is better.

**Claude:** Cloned VerilogEval and MAGE and pinned their commits. Found MAGE's judge passes everything without truncation. Simulated all 156 problems: 155 clean cases pass, and Prob099 fails. Median judge prompt is about 2,300 tokens, so output tokens dominate cost. Gave cost tables at 1k, 4k and 10k output tokens per call.

**User:** Why would it output that much? This is just an accuracy test of current frontier models; it doesn't need to output much. The inputs are smaller than I intended, so models will probably be very good; maybe fetch larger ones. You don't have to follow the handoff exactly.

**Claude:** Explained that output tokens are hidden thinking, and that turning thinking off matches MAGE's setup (Claude 3.5 Sonnet, no thinking). Checked RTLLM (same size as VerilogEval) and CVDP (references withheld). Pointed out the real reason the cases are easy: the design and RefModule differ by one line. Proposed plan 1: the largest 40 problems, thinking off, 15 models.

**User:** Go ahead with plan 1; the budget split is right.

**Claude:** Wrote `inject.py` with unit tests and `build_cases.py`. Built 80 cases from 40 problems (20 combinational, 20 sequential), all paired on the same site. Wrote `review_sample.md` and stopped at checkpoint A.

**User:** Carry out all 4 next steps together without stopping, and show everything at the end.

**Claude:** Committed `prereg.md` (commit ebeb3af). Wrote `judge_prompt.py`, extracted verbatim and checked against the source, plus `config.json` and `run_judge.py`. The first smoke run crashed; fixed it. In the second smoke run 13 models returned valid JSON, and both Claude models were blocked by Anthropic's filter ("reverse engineering or duplicating model outputs"). Projected about $4 for the full run.

**User:** Drop Claude, run all 13 models, do the full test now.

**Claude:** Ran 1,040 calls. Retried 25 provider errors, fixed the parser's fallback, and noted truncation at the 2,000-token cap (mostly Kimi K2.6). Wrote `analyze.py`, `REPORT.md` and the CSVs. Readings: 5 Easy, 2 Unclear, 6 Gap.

**User:** How much was the spend? And be clearer about all the ones it got wrong, and what the metrics in my files mean.

**Claude:** Spend was $5.16. Explained each metric with deepseek-v4-pro as the example: side accuracies, overall equals balanced, Wilson ranges, the "names testbench" share, invalid reasons, pair consistency and the reading rules. Wrote `results/errors.csv`. Most errors (96 of 165) were testbench faults blamed on the design.

**User:** Give me the balanced correct answer, combining both sides.

**Claude:** Gave a ranked table of combined accuracy out of 80, with ranges.

**User:** Test those on Gemini 4 Argon (is it on OpenRouter yet?), GPT-6 Astra, Kimi K3 and the latest MiMo, on all the questions.

**Claude:** Gemini 4 Argon isn't on OpenRouter. Ran GPT-6 Astra (96%, Easy, $4.20), Kimi K3 (78%, Gap: 40/40 design, 22/40 testbench) and MiMo v2.6 Pro (92%, Unclear) on all 80 cases. The report now covers 16 models; total spend about $10.30.

**User:** Write a handoff to the Cowork session where I discuss this: the results in short, and where to find the entire report.

**Claude:** Wrote `HANDOFF_COWORK.md` and pushed it to GitHub.

**User:** I didn't ask to push it to GitHub. Cowork can't access my GitHub. Next time, give it to me to paste, or write a file.

**Claude:** Apologized and saved the rule to memory. Recommended keeping the repo private.

**User:** Cowork has access to my laptop. For a handoff, put everything in one folder with a handoff file, and give me a few sentences telling it to read the handoff first. Try it now.

**Claude:** Created `cowork_handoff/` (excluded from git) with `HANDOFF.md` and copies of the reports and CSVs, and gave her the paste-in sentences. Updated memory with this process.

**User:** Can I use Claude Code in the desktop app? Is it the same, and how does memory work? How do I continue this task there?

**Claude:** Same agent and features. Auto memory and CLAUDE.md files load for the same folder, but the conversation itself doesn't carry over, so start by reading `PROGRESS.md`. The docs say the desktop app may be able to resume terminal sessions; not verified on Windows.

**User (relaying instructions from Cowork):** Exploratory wording check, not pre-registered. Rerun 10 models on the 40 testbench-side cases with one extra line after "Please judge whether the TESTBENCH need to be modified.": "In this task, the testbench means the whole tb.sv file, including the reference module RefModule inside it." Keep everything else the same. Write to a new folder, stop at $2, don't run the design side, report in `cowork_handoff/WORDING_CHECK.md`, keep the key out of everything.

**Claude:** Built the variant next to the original strings and pinned each model's reasoning setting to the main run. Ran 400 calls for $0.93. Testbench-side correct went from 262 to 343 of 400; every model improved; 93 answers changed wrong to right and 12 right to wrong (7 of those became invalid). Wrote `WORDING_CHECK.md` with per-model case lists and the four named cases. Noted that the design side is needed to separate real improvement from a shift toward "testbench".

**User:** Should I give up on this research direction? What are the top 5 things models can improve? I already knew models would do well (the professor's argument), but I was thinking about bigger designs: how models would triage, and what the agentic flow would be.

**Claude:** Don't give up the direction; drop the one-shot classification framing. Frontier models solve the small, single-fault, golden-reference version. The weaker models' failure is about which file they trust, not Verilog skill. Five areas models could improve:
1. Trusting the reference because of its label.
2. Checking the disputed line against the spec.
3. Reasoning across clock cycles (sequential designs: 23% wrong versus 9%).
4. Ignoring misleading log hints.
5. Committing cleanly, or saying the spec doesn't decide.

On bigger designs: the comparison shortcut disappears, and triage becomes localization plus attribution plus deciding what evidence to gather. That makes it an agent problem. The costs are asymmetric: blaming the testbench wrongly leads an agent to rewrite tests to match a buggy design, which hides the bug. That's measurable with a closed-loop repair test, and it connects to Sara's first North Star (how do we know what's improving when the agent can edit its own oracle). Labels can be constructed from open-source hardware bug-fix histories, or by injecting faults into checker logic. Suggested next steps: the design-side wording run, the closed-loop test, and shortcut-free cases.

**User:** Asked for this handoff.
