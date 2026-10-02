# Progress log

## 2026-10-02, section 2 answers and initial setup
- Done: read handoff; checked WSL (Ubuntu 26.04 has iverilog 12.0 stable), git identity (Dingying), Python 3.13.4.
- Dingying's answers: run iverilog in WSL; project `.venv` OK, no system-wide installs; switch to OpenRouter with a broad model range; cap 15 USD; key in git-ignored `.env`; commits authored by her only (no co-author line).
- Done: `git init` (branch main), `.gitignore`, empty `.env` + `.env.example`, `.venv` with `openai` 3.22.1 and `python-dotenv`. Logged in DEVIATIONS.md.
- Open: folder-not-in-OneDrive not explicitly confirmed (path is outside `C:\Users\dingy\OneDrive`); GitHub remote URL; model list.
- Next: Dingying adds key to `.env`; tiny OpenRouter test call; list models and propose a set; clone vendor repos (section 4).

## 2026-10-02, key test, clones, input-size measurement
- OpenRouter key works (tiny test call OK; key limit 20 USD, 0 used). Pushed repo to github.com/dingyingliu/Triage-Agent.
- Cloned VerilogEval and MAGE (hashes in ENVIRONMENT.md). 156 problems, no _ifc.txt (DEVIATIONS 6).
- MAGE judge: system prompt + one user turn (GENERATION_PROMPT with add_lineno on rtl and tb) + one user turn (ORDER_PROMPT + EXTRA_ORDER_PROMPT). No truncation of logs or code.
- Toolchain check: built clean cases for all 156 problems in WSL iverilog 12; 155 pass, Prob099_m2014_q6c does not (excluded by 5.3 step 1).
- Measured full judge prompt on clean cases: median 6,920 chars, p90 10,085, max 18,456 (about 2.3k / 3.4k / 6.2k tokens at chars/3). sim.log median 240 chars.
- Output tokens are the unknown and dominate cost for reasoning models; smoke test will measure.
- Next: Dingying confirms budget split and model shortlist; then build cases (section 5).

## 2026-10-02, cases built, checkpoint A
- Plan 1 agreed: largest 40 problems, thinking off, ~15 models; budget 5 USD testing + 15 USD run (DEVIATIONS 7-11).
- inject.py (tokenizer, 8 operators) with test_inject.py (6 groups, pass). build_cases.py builds and simulates in WSL (~1 min).
- Result: 80 cases from 40 problems (20 comb, 20 seq), all pairs on the same site, 9 logs flagged log_presumes_design, max operator share NEG 30%.
- review_sample.md written. STOPPED at checkpoint A, waiting for Dingying's go.
- Next after go: prereg.md (7.2), judge_prompt.py, smoke test on the shortlist.

## 2026-10-02, prereg, judge prompt, smoke test
- prereg.md committed at ebeb3af2f1a482156f0e239f65c1497ebb6c46a9 (text exactly as handoff 7.2).
- judge_prompt.py: MAGE strings extracted from source at MAGE 90c9636 and asserted identical; add_lineno copied; messages = system, user, user (as SimJudge.chat). No truncation in MAGE, none here.
- config.json: 15 slots, OpenRouter prices of 2026-10-02, max_tokens 2000, temperature 0 where supported.
- run_judge.py. First smoke run (results/smoke_20261002_015536) crashed on a response with no usage block; only 1 record saved, other answers lost though billed. Fixed (records written as they complete, unexpected shapes logged). Folder kept, not overwritten.
- Smoke run results/smoke_20261002_015636, cases Prob044_design + Prob052_tb (random.Random(20261002)): 13 models returned valid JSON on both cases; both Claude models blocked by Anthropic's content filter (DEVIATIONS 12).
- Projected full run for the 13 working models: about $4.05 (measured tokens, inputs scaled x1.24 to the 80-case mean). Key spent so far $0.149.
- STOPPED: Dingying picks the final model set before the full run.

## 2026-10-02, full run, analysis, report
- Dingying: drop Claude, run the other 13. Full run results/full_20261002_021539 (1,040 calls).
- 25 provider-error calls retried (DEVIATIONS 15); parser fallback fixed (DEVIATIONS 16); truncation noted (DEVIATIONS 17).
- analyze.py -> results/summary.csv, results/breakdown.csv, REPORT.md. Key spent in total: $5.15.
- Readings: Easy for grok-4.7, gemini-3.1-pro, gpt-6.1-sol, gemini-3.8-flash, glm-5.3; Unclear for qwen3.8-27b, gpt-6-luna; Gap for minimax-m3, kimi-k2.6, qwen3.8-flash, deepseek-v4.1-flash, glm-5.3-flash, deepseek-v4-pro.
- STOPPED after the report, waiting for Dingying.

## 2026-10-02, spend and error list
- Spend: key usage $5.16; logged per-call costs $5.08 (full $4.79, retries $0.22, smoke $0.07); the $0.08 gap is the first crashed smoke run plus the key test call.
- results/errors.csv: all 165 wrong answers, one row each (model, case, true side, answer or invalid reason, operator, diff, start of reasoning).

## 2026-10-02, second batch
- Ran gpt-6-astra, kimi-k3, mimo-v2.6-pro on all 80 cases (results/full_20261002_024711): 240 calls, no provider errors, no invalid answers. Gemini 4 Argon not on OpenRouter.
- REPORT.md, results/summary.csv, breakdown.csv, errors.csv now cover 16 models. Key spent in total: $9.68.
- Readings: gpt-6-astra Easy, mimo-v2.6-pro Unclear, kimi-k3 Gap.

## 2026-10-02, exploratory wording check (not pre-registered)
- Requested via Cowork. Variant prompt: one line after the TESTBENCH question defining the testbench as the whole tb.sv including RefModule (judge_prompt.py, original strings untouched).
- 10 models x 40 testbench-side cases, settings pinned to the main run; results/wording_tb_20261002_225507; compare_wording.py. Cost $0.93.
- Testbench-side correct across the 10 models: 262 -> 343 of 400; invalid 22 -> 20. Design side not run yet.
- Report: cowork_handoff/WORDING_CHECK.md (local only).

## 2026-10-03, wording check on the design side (exploratory)
- Sara approved the design-side control. Estimate $1.03, from each model's testbench-side wording cost scaled by its design-to-testbench cost ratio in the main run. Before the run the key had used $11.23 of its $25 limit, so $13.77 was left.
- Same 10 models x 40 design-side cases with the variant prompt, reasoning settings pinned to the main run, $2 stop. Folder results/wording_tb_20261002_233127 (ran late on 2 October). 400 calls, $0.91, no provider errors.
- compare_wording.py now scores either side, combines both sides and applies the prereg rules as an exploratory check. Run on the testbench-side folder alone, it reproduces the earlier comparison exactly.
- Design side correct 363 -> 347 of 400, testbench side 262 -> 343, both sides 625 -> 690 of 800. Exploratory readings for these 10 models go from 7 Gap and 3 Unclear to 2 Easy (MiMo v2.6 Pro, Qwen 3.8 27B) and 8 Unclear. GPT-6 Luna only shifted (+7 testbench side, -8 design side).
- Read cowork_handoff/cowork_additions_for_claude_code.md, Cowork's findings and plans. Its working rules and writing rules are saved to auto memory.
- Report updated in cowork_handoff/WORDING_CHECK.md (local only).
- Next. Sara decides on commit and push, and on the proposal for bigger designs.
