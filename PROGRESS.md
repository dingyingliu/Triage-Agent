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
