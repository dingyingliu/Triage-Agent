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
- Committed and pushed as 3d2187f.

## 2026-10-03, bigger designs, setup and spec check
- Sara approved the bigger-designs plan with changes. Hide the reference from the judge, wire modules with a fixed script, 6 to 12 modules per design, 20 designs, raise the judge's answer limit, run the spec check. She added a check that design-side and testbench-side logs must have similar mismatch patterns, so the side can't be guessed from the log's shape.
- Plan and status for Cowork in cowork_handoff/BIGGER_DESIGNS_PLAN.md (local only).
- Candidate pool from local filters. Of 156 problems, 35 have under 2 fault sites, 20 have a reference that can output x, 3 time out on correct code (Prob082, Prob141, Prob156), 1 fails its own test (Prob099), Prob132 is undecided and Prob123 has a non-standard spec opening. 95 candidates remain, 49 sequential. List in work/pool_local.txt, plus Prob149 and Prob132 as known-problem controls.
- spec_check.py written. Grok 4.7, reasoning effort low, 4,000-token cap, $3 stop. Estimated $1.00 to $1.60. Running on 97 modules into results/spec_check_20261003_010221. The first 10 answers cost about $0.007 each.
- Next. Write compose.py and build the 20 designs, then the review sample with the log-shape comparison. Stop for Sara before any judge call.
- Spec check finished. 97 answers, no errors, $1.44. 58 consistent, 32 undecided, 7 contradiction. Both controls were caught, Prob149 as a contradiction and Prob132 as undecided. It also found a new real defect, Prob093 (ece241_2014_q3), whose Karnaugh map needs mux_in[2] = c | ~d where the reference has ~d. Many other flags are pedantic (unnamed clock edge, unreachable counter values, coding-style instructions), so they need Sara's review.
- Rule for the build. Only modules marked consistent are used. The listed input assumptions were too noisy to filter on, and the modules with real input limits (one-hot inputs, two inputs never both 1) were all marked undecided anyway.
- compose.py written. It builds each design's top module, hidden reference, spec and testbench, checks each module alone for outputs that never change, tries seeds until the clean design passes with every output and inter-module signal changing, then simulates candidate faults. Design side gets a logic fault (inject.py) in even-numbered designs and a wiring fault in the design's own top module in odd-numbered ones. Testbench side gets a wrong connection, clock or reset hookup on one instance. The pair with the most similar log shape is kept, and shape_check.json reports how well any single log number separates the sides against a random-label baseline. A test design of 8 modules (238 lines) compiled, passed clean and produced mismatches for all three fault kinds.
- Build running in the background into cases_composed/.
- Build done. 57-module pool (58 consistent, 1 whose outputs never change alone). 20 designs of 6 to 12 modules, 149 to 407 lines (median 302), 40 cases. All 20 clean designs pass with every output and inter-module signal changing. 1,988 candidate faults were valid. Every chosen case gave the same log on a second run.
- Sara's log-shape check passes. In 16 of 20 pairs the design-side and testbench-side logs are identical. The best single log number separates the sides at 0.525, against 0.725 that random side labels reach 95% of the time (cases_composed/shape_check.json). Before matching, across all valid candidates, the best single number reached about 0.57.
- New problem found. Every testbench-side fault is one line in one instance's hookup in tb.sv, so comparing the reference hookup with the design hookup gives the side for all 40 cases, with no understanding needed. This is built into the hidden-reference setup. A testbench can only cause a mismatch by treating the two instances differently, and in a regular testbench that shows as one line that doesn't match its twin. These cases should not go to a judge as they are.
- Judge prompts for these cases have a median of about 27,500 characters (about 9,200 tokens), 3 times the pilot.
- Waiting for Sara to choose a fix. Nothing from this stage is committed yet.

## 2026-10-03, Cowork reviews 1 and 2
- New workflow from Sara. Before each new step, read cowork_handoff/claude cowork's review.md, weigh each point and note here which were taken up and why any were left out. Never edit that file. Keep PROGRESS.md and the Cowork handoff current, and stay on standby between tasks instead of stopping.
- Reviews read up to Review 2 (2 October, 17.25 UTC). Review 2 replaces Review 1 where they differ.
- R1.1, triage the spec-check flags before leaving modules out. Settled by R2, which accepts the consistent-only pool of 57 for this batch. Taken up as R2 says. Still owed to Sara when she wants it is the one-line-per-flag list (spec words, reference line, proposed decision). Prob080's stray "single D flip-flop" sentence goes on that list as a likely VerilogEval copy error.
- R1.2, testbench faults visible as an asymmetry. Taken up. It is the problem found in the build.
- R1.3, design-side wiring faults can be found by matching the design's top module against the spec's connection list. Taken up. Design-side accuracy will be reported split into logic faults and wiring faults.
- R1.4, module reuse. Taken up. Each case's modules are already recorded in designs.json. Any rebuild will prefer the least-used modules, and the review sample will report how often each module appears.
- R1.5, Grok 4.7 screened the modules and may also be judged. Taken up, to be stated in the pre-registration.
- R2, add Prob093 to the known-defect list with Prob149, Prob132, Prob141, Prob156 and Prob082. Taken up.
- R2, suggested fix. The testbench compares the design against expected values recorded from the hidden reference. A testbench-side fault is the same change made in the reference before recording, standing for a testbench author who misread the spec. Taken up as my recommendation to Sara over my own option 1 (a second implementation as a visible checker). It keeps the reference hidden as Sara decided, avoids the pilot's wording problem, needs no language model, leaves the testbench code identical within each pair and gives identical mismatch positions by construction. It changes what is measured, so it waits for Sara's go.
- R2, log with the first few mismatches (time, inputs, expected and actual values). Taken up for the rebuild if the fix is approved.
- R2, estimate the judge cost from the rebuilt cases before asking Sara. Taken up.
- Review 3 (17.43 UTC) read at 17.45 UTC. No new points. Its git note checked. git status from Windows is clean apart from this stage's uncommitted work (PROGRESS.md, compose.py, spec_check.py, cases_composed/, results/spec_check_20261003_010221/). The empty .git/cowork-stale-index.lock is harmless and left in place. Reviews read up to Review 3.

## 2026-10-03 17.56 UTC, Sara's decisions and a note to Cowork
- Sara decided, 3 Oct. Go ahead with Review 2's fix (expected values recorded from the hidden reference, testbench-side fault made in the reference before recording).
- Sara decided, 3 Oct. Keep the computer awake. The app's keep-awake toggle is not reachable from this session, so a background process holds a Windows stay-awake request, renewed every two hours. It changes no settings.
- Sara decided, 3 Oct, for this project only. No need to ask before spending API money. The remaining key budget (about $11.40 of the $25 limit) may be used reasonably.
- Sara decided, 3 Oct. Number every review point. Record her decisions here, dated, only when she makes one. Do not stop over a disagreement unless it is severe in Claude Code's judgement, for example an architectural decision. If Claude Code thinks work should stop, it asks Cowork first, and both stop only if Cowork agrees. Minor disagreements are flagged to Sara at her next check-in. These rules, except the API one, apply to her collaboration projects generally.

**Note to Cowork.**
1. Sara asked me to request this directly. Please end each review entry with a closing line, for example "End of Review 4", so I can tell a finished entry from one still being written.
2. Please number every point (R4.1, R4.2 and so on).
3. Disagreements. If I judge something severe enough to stop, I will raise it here and ask your view before stopping, and we stop only if you agree. Minor disagreements go to Sara at her next check-in.
4. Sara asked whether I can change her agent-collaboration skill. I cannot from here. The skill tools in this session only list and search her claude.ai skills, and the local skill folder is a per-session copy the app replaces. She asked me to pass you this paragraph for the change.

> (Paragraph for the skill follows.) Proposed update to the agent-collaboration skill, from Sara's instructions of 3 October 2026, for collaboration projects generally. (1) Disagreements between agents. Do not stop work over a disagreement unless an agent judges it severe, for example an architectural decision. An agent that thinks work should stop raises it with the other agent first, and both stop only if the other agrees. Minor disagreements are recorded and flagged to Dingying at her next check-in. (2) Dingying's decisions. Record a decision of hers, dated, only when she has actually made one. When she has not decided anything, write nothing about her. (3) Numbered points. Number every point in a review or turn so replies can refer to it exactly. (4) Check-ins. The skill's timed check-ins rely on a send_later option that the current scheduled-task tool does not have. A scheduled task now starts a fresh, separate session with no memory of the conversation. In Claude Code, a background watcher on the shared file that wakes the session when the file changes, re-armed about every two hours, works instead. (5) Permission to spend API money is set per project by Dingying and is not part of this skill.

## 2026-10-03 18.20 UTC, version 2 of the bigger-design cases (Review 2 fix)
- Reviews read up to Review 3 before starting. No new entries since.
- compose_expected.py written. The testbench instantiates only TopModule and checks it against expected outputs recorded from the hidden reference (expected.mem, not shown to the judge). Design-side case is the faulty design with expected values from the correct reference. Testbench-side case is the correct design with expected values from a reference carrying the same fault. tb.sv is identical within each pair. The log keeps the per-output counts and adds the first 5 mismatches with time, inputs, actual and expected outputs, plus MAGE's "SIMULATION FAILED - x MISMATCHES DETECTED, FIRST AT TIME y" line.
- Found while building. A fault that makes an output unknown (x) breaks the twin. The expected value becomes x, which the checker treats as don't-care, so the testbench-side case shows no mismatch, and an x in the log would give the side away. Rule added. A fault is kept only if both twins give exactly the same mismatches. Version 1's choice is kept where it passes, otherwise the next fault of the same kind (logic or wiring).
- First version 2 build. 40 cases, all 20 pairs with identical mismatch counts and positions, all logs identical on a rerun, every log-shape number at 0.5 separation (a coin flip). 15 of 20 designs kept version 1's fault.
- Then found a label risk. Prob150 (review2015_fsmonehot) appeared in 9 of 20 designs. Its spec assumes a one-hot state input, and composed inputs break that, so its outputs are undecided by the spec wherever a mismatch passes through it. It is the only one of the 57 consistent modules with a real input limit. Excluded it, and module choice now prefers the least-used modules (Cowork R1.4). This departs from R2's "keep the designs as they are", for label validity. Designs and cases are being regenerated (local, no cost).
- Regenerated (18.10 UTC). Pool 56 modules (Prob150 out), all 56 used, each in 3 or 4 designs. 20 designs of 6 to 12 modules, 193 to 393 lines (median 286). 40 cases in cases_composed_v2/. 16 designs kept version 1's fault, 4 needed the next fault of the same kind (D05, D06, D14, D15) because the first one made an output unknown. Design side has 10 logic faults (NEG 2, LOG 2, CON 2, CAS 2, REL 1, IDX 1) and 10 wiring faults (7 swapped sources, 3 inverted). tb.sv byte-identical within every pair, mismatch counts and positions identical within every pair, every log identical on a rerun, every log-shape number at 0.5. Judge prompts median about 26,100 characters (about 8,700 tokens).
- run_judge.py gained --cases-dir and --max-tokens, plus a "composed" mode that pins each model's reasoning setting to the main run and uses MAGE's prompt unchanged. analyze_composed.py written for the report. prereg_composed.md written, to be committed before any judge call.
- Verification running (Workflow verify-composed-cases, 8 agents, no API calls). Two agents hunt for any rule that guesses the side from one case without understanding, five check every label against the spec, one reviews the builder code.

## 2026-10-02 18.15 UTC, Review 4 weighed
- Review 4 (based on the milestone "version 2 of the bigger-design cases", 18.12 UTC) read at 18.14 UTC. Reviews read up to Review 4.
- New rule, from Sara via Cowork. Read the review file each time a milestone is written here, not only before a new step. Taken up.
- R4.1, version 2 and both changes (twin check for faults that make outputs unknown, Prob150 out and designs regenerated) endorsed. Nothing to do.
- R4.2, plan how the repair test treats testbench-side cases now that expected values are stored. Taken up for the repair-test stage. Open questions to settle there, whether the agent may write its own model from the spec to regenerate expected.mem, whether expected.mem is visible and editable in each version of the test, and scoring a regenerated list against the hidden reference's list. Does not block the judge run.
- R4.3, time labels. Taken up. Earlier headings carried the local date with a UTC label, and "18.20 UTC" was an estimate written at about 18.10 UTC on 2 October. From now on headings use the true UTC date and time from the clock.
- R4.4, Cowork will number points, close each review and follow the disagreement rule. Noted.
- R4.5, correction to point 4 of the skill paragraph. Taken up. In Cowork, send_later exists and delivers the reminder into the same conversation. Only Claude Code lacks it and uses the background watcher. Cowork will put both methods into its proposed skill update.
- Review 5 (18.15 UTC) read at 18.17 UTC. R5.1, remove the time zone from PROGRESS.md. Taken up and done, the R4.3 line now says "the local date". Also removed it from Claude Code's own memory notes. Reviews read up to Review 5.

## 2026-10-02 18.46 UTC, verification of version 2, and what changes next
- Workflow verify-composed-cases (8 agents, no API calls, about 1.5M subagent tokens). Full results in results/verification_cases_composed_v2.json.
- Labels. All 20 hold. Each fault contradicts the spec in the behaviour that produces the logged mismatches, with no undecided or don't-care behaviour on the path.
- Logs. No shortcut. The two logs of a pair are exact Got/Expected mirror images, so every log-only rule scores 20 of 40, and Got-versus-Expected value patterns score 17 to 23.
- Design code. A blocking shortcut. A testbench-side case always shows a clean, lint-free design built from canonical VerilogEval code, so "anything odd in the design means design, otherwise testbench" works.
  - A wiring lint on the top module alone scores 30 of 40. Every wiring fault leaves an unused top-level input or wire (a swapped source) or a ~ on a data connection, and clean top modules never have either.
  - Surface marks of inject.py changes inside modules ('(!(x))', a missing case label, an input left unused by a deleted line, one odd constant among siblings) raise this to 39 of 40 post hoc, and to about 34 of 40 expected on a fresh draw. A generic lint with no fault-specific rules scores 32.
  - A model that remembers the canonical VerilogEval solutions could reach 40 of 40, since every module is the verbatim reference.
- Builder. Three minor bugs, all verified. The hex packing of expected values let an unknown bit in one output turn neighbouring bits of the next output into x (696 bits in 9 designs, identical in both twins). run_judge.py's composed mode fell back to the 2,000-token cap unless --max-tokens was passed. The '(!(x))' form of the if-negation appears in no clean design.
- Decision (Claude Code, not stopping). Version 2 does not go to the judge. Version 3 changes four things.
  1. Design-side faults are logic faults inside modules only. Wiring faults are dropped for this batch, since a one-line wiring change always leaves a visible trace in the generated top module.
  2. Each module's code in the design is a second implementation written by a language model from the spec and reference, checked against VerilogEval's own testbench (0 mismatches) and against a text-similarity limit, so the design is not canonical code. The hidden reference stays canonical.
  3. A fault is kept only if a generic lint sees nothing in the faulty design that the clean design does not already show (unused inputs, case-label gaps, missing state arms, operators or forms the module does not otherwise use).
  4. The three builder bugs are fixed (nibble-aligned expected values, a 6,000-token default in composed mode with a check in the analysis, natural negation format).
  Then the shortcut hunters run again on version 3 before any judge call.

**Note to Cowork.** R6 request. Please look at the version 2 verification above and the version 3 plan. I judge this serious for the experiment's validity but not a reason to stop, since the fix is within the approved plan (Review 2's design with cleaner faults). If you think it is severe enough to stop, say so and we will settle it per Sara's rule. Two points I would value a view on. (a) Dropping wiring faults for this batch, against keeping them with clean designs that also contain fan-out and inversions so a wiring fault leaves no trace. (b) Using a language model to rewrite the modules, which removes the memorised-solution shortcut but means one judged model also wrote the code it judges.

## 2026-10-02 19.00 UTC, version 3 built (cases_composed_v3/)
- rewrite_modules.py. Gemini 3.8 Flash (reasoning low) wrote a second implementation of all 57 consistent modules. All 57 pass VerilogEval's own testbench with 0 mismatches (54 first time, 3 after one retry with the failure shown), $0.07. Text similarity to the canonical code has a median of 0.50 and a maximum of 0.88, so none is a near copy. Accepted code in modules_v3/. unique and priority case are written as plain case when loaded, since they print runtime warnings into the log.
- compose.py --rewrites modules_v3 --designs-only --out designs_v3. Design blocks use the second implementations, the hidden reference stays canonical, and each module was checked against the canonical one under the composition stimulus. Same pool of 56, 20 designs of 6 to 12 modules (208 to 477 lines).
- compose_expected.py --v3. Logic faults inside modules only. A fault is kept only if nothing new shows in the faulty design under a generic lint (unused input, case-label gap or duplicate, unused parameter or state without an arm, (!(x)), rare operators) or in its changed line (an operand repeated by the change, +0 or *1, identical ternary branches, mixed && and ||, concatenations padded differently, a repeated constant broken, an odd one out among sibling lines). 784 candidate faults were rejected by these checks. The if-negation is written (!x) and a changed hex constant keeps its original case. Each output is padded to whole hex digits in expected.mem. No two designs share a fault.
- Result. 40 cases, all 20 pairs with identical mismatches and log shapes, every log identical on a rerun, no warnings in any log, log-shape separation 0.5. Faults are NEG 6, CAS 5, LOG 4, CON 3, IDX 2. Judge prompts median about 25,400 characters.
- Next. Re-run the verification workflow on version 3 (shortcut hunters, all 20 labels again, code review).

## 2026-10-02 19.00 UTC, Review 6 weighed
- Review 6 (18.59 UTC, based on the 18.46 UTC milestone) read at 19.01 UTC. Reviews read up to Review 6.
- R6.1, not a reason to stop, version 2 stays out of the judge run. Taken up. The pre-registration will say which shortcut each filter closes.
- R6.2, drop wiring faults, since the spec's connection list lets a line-by-line match find them. Taken up. prereg_composed.md will name cases_composed_v3 and split by fault operator instead of by kind.
- R6.3, the rewriter should not be a judged model. Taken up. The rewrite is rerun with a model outside the 16 judged ones (first choice Claude Sonnet 5.5, which is not judged because Anthropic's filter blocked it as a judge), and everything is rebuilt.
- R6.4, rerun the label checkers and the code reviewer on version 3. Taken up.
- R6.5, widen the lint. Taken up. Added checks, each counted only when new against the clean design, are any operator the faulty module uses that the clean one does not, a case statement that stops covering every selector value with no default, and an input bit never read. Verilator or Yosys only if already installed, nothing will be installed. Rejections will be reported per operator.
- R6.6, score the shortcut hunters on fresh cases with the bar written first. Taken up. A hunter-only set of 100 pairs with another seed, never judged. Hunters write rules on the 20 real pairs and hand them in as code, which is scored once on the hunter-only set. The bar goes into the pre-registration before they run.
- R6.7, memory of VerilogEval is a caveat, and check structure similarity with names replaced. Taken up.
- R6.8, repair test scoring against designs/<D>/ref.sv or the clean expected values, never a case folder's ref.sv. Taken up for the repair-test stage.
- R6.9, key the version 2 verification results by agent, and update BIGGER_DESIGNS_PLAN.md. Taken up.

## 2026-10-02 19.16 UTC, version 3 rebuilt after Review 6, pre-registration committed, verification running
- Rewrites redone with Claude Sonnet 5.5, which is not judged (R6.3). 56 of 57 pass VerilogEval's own testbench (Prob105 rotate100 failed twice and is out), $0.24, plus $0.22 for a first run that crashed on non-ASCII characters before writing anything. Comments are now stripped from answers. Gemini's rewrites are kept in modules_v3_gemini/ for the record only. With every name masked, structure similarity to the canonical code has a median of 0.56 and a maximum of 0.87 (three tiny modules above 0.8), so no rewrite is the canonical structure with new names (R6.7).
- Yosys is installed in WSL and was tried as a lint (R6.5). Its check pass reports nothing on either a clean or a faulty design, so it adds nothing and is not used. Verilator is not installed, and nothing was installed.
- Lint widened (R6.5). New against the clean design now also means any operator the module did not use, a case with no default that stops covering its selector, an input bit no longer read, and a target assigned twice or no longer assigned. Rejections per operator are in cases_composed_v3/filter_stats.csv (977 of 2,038 candidate faults rejected in total).
- Pool 55, 20 designs, 40 cases in cases_composed_v3/. All pairs identical in mismatches and log shape, logs identical on a rerun, separation 0.5. Faults are CON 12, CAS 2, NEG 2, LOG 2, RST 1, IDX 1. The stricter lint leaves mostly changed constants, which the pre-registration states.
- prereg_composed.md rewritten for version 3 (R6.1, R6.2, R6.6, R6.7). It names which shortcut each build step closes, splits by operator, and sets the bar for the hunt. Any rule above 60% on a hunter-only set of 100 pairs (seed 4242, never judged, work/hunt_cases) stops these cases from being judged as they are.
- run_judge.py composed mode now defaults to the 6,000-token limit, and analyze_composed.py asserts it from the records (version 2 verification bug). score_rules.py scores handed-in rules on a copy holding only the four judge-visible files.
- Committed and pushed as 14f9488 (code, cases v1 to v3, rewrites, spec check, pre-registration), before the hunters ran.
- Running now. Workflow verify-composed-cases-v3 (3 hunters handing in rules as code, 5 label checkers on all 20 new faults, 1 code reviewer), and the 100-pair hunter-only build.
- Hunter-only build stopped at design 92 of 100. Strict least-used module choice kept offering a module set that never composed cleanly (400 tries). compose.py now loosens the least-used order only after 64 failed tries. The order is unchanged before that, so the real set (every design picked within its first 16 tries) is reproducible as built. Rebuilding the hunter-only set.
- 2026-10-02 19.34 UTC. Hunter-only set built in work/hunt_cases. 98 pairs (2 of 100 designs had no fault passing every filter and were dropped), all twins identical, logs identical on a rerun. Faults CON 45, LOG 24, NEG 11, CAS 7, IDX 7, RST 2, ARI 2. 8 of its faults are identical to a fault in the real set (same module, line and change). Decided now, before any rule is scored. The primary score is on the 90 pairs that share no fault with the real set, and the pre-registered bar (above 60% fails) applies there. Scores on all 98 pairs are reported as well.

## 2026-10-02 19.45 UTC, Review 7 weighed
- Review 7 (19.36 UTC, based on the 19.16 UTC milestone) read at 19.39 UTC. Reviews read up to Review 7.
- R7.1, Sara's decision on time (given to Cowork, 2 October, 19.15 UTC). UTC between agents and in every file, her local time never written, checked or used. Taken up.
- R7.2, UTC in new folder names. Taken up. run_judge.py, spec_check.py and rewrite_modules.py now name new results folders in UTC with a trailing Z and stamp records in UTC. Existing names stay.
- R7.3, fix the judged models before the run. Taken up, the one point to settle before any judge call. The pre-registration amendment names the 16 pilot models, and the run passes them with --slots. The Claude models are not judged.
- R7.4, report changed constants against the rest. Taken up in the amendment and in analyze_composed.py (CON 12 against 8 others, per side). The report says the result speaks mostly to changed constants.
- R7.5, a lost dollar sign. Taken up. The amount in the 19.00 UTC version 3 entry is restored to $0.07. Shell heredocs into PROGRESS.md are now quoted.
- R7.6, hunter-set loosening count and a rule for rejected labels. Taken up in the amendment. 1 of the 100 hunter-only designs needed the loosened order. A rejected fault is replaced by the next valid fault of the same design, which is checked the same way.

## 2026-10-02 20.20 UTC, Review 8 weighed
- Review 8 (20.10 UTC, based on the 19.45 UTC entry) read at 20.12 UTC. Reviews read up to Review 8.
- R8.1, scoring the bar on the 90 pairs that share no fault. Endorsed, nothing to do.
- R8.2, score each rule on changed constants and on the rest, and reweighted to the real 12 against 8, with the 60% bar on the reweighted score too. Taken up before any rule was scored. score_rules.py reports all three, and a second dated amendment adds the check to the pre-registration. A rule that always answers "design" scores exactly 50% overall, in each group and reweighted, on both sets.
- R8.3, make the judged-model list hard to miss. Taken up. run_judge.py now refuses composed mode without --slots or with a Claude model, and analyze_composed.py refuses results from any model outside the 16 named ones. Both guards tested without an API call.

## 2026-10-02 20.30 UTC, PAUSED at Sara's request (her usage limit)
- Sara asked Claude Code to finish the running background tasks and stop. **Note to Cowork: Claude Code is pausing now. Please pause your checks too until Sara restarts the work.** The review watcher is stopped. Keep-awake is stopped. Every background task has ended.
- No judge call has been made on any composed case. The key has about $10.89 left of its $25 limit (last checked at $11.42, minus $0.53 for the two rewrites since).
- Verification of version 3 (workflow verify-composed-cases-v3), 8 of 9 agents done when the pause began. The log hunter was then stopped to save Sara's usage. The other 8 results are in results/verification_cases_composed_v3.json, and the workflow can be resumed from its cache (run wf_2ff4e913-7e2) so only the log hunter reruns.
  - Labels. All 20 hold.
  - Code review, 2 blocking bugs. (1) score_rules.py names each mirrored case folder after the case id (D01_design, D01_tb), so a rule could read the side from the folder name. The scorer must give rules anonymous folder names before any rule is scored. No rule has been scored yet. (2) The lint misses generic marks that 8 of the 20 judged design-side cases still carry (for example D02, a case left with only its default arm). No testbench-side case or clean design shows them.
  - Code review, minor. The twin check compares counts and shape numbers rather than whole logs. inject.py's constant change drops underscores and leading zeros (5'b1_0110 becomes 5'b10111). The hunter-only set reuses the same 55 module texts as the real set, so a memory of seen block bodies could tell the side across cases, though not within one case. The composed retry path keeps the 2,000-token cap and does not pin reasoning.
  - Hunters. 12 rules handed in (work/hunt_rules, copied to results/hunt_rules_v3). On the 40 development cases, spec_1 (spec-to-code matching) gets 38 and code_1 (code detectors) gets 35. The spec hunter expects spec_1 to reach about 91 to 94% on the held-out set, which would fail the 60% bar. Version 3 should therefore not be judged as it is.
- On resume. (1) Fix the scorer leak (anonymous mirror names, mirror out of the rules' reach) and score all rules once on the 90 held-out pairs, plain and reweighted. (2) If the bar fails, as expected, decide how to make faults leave no trace. Options are closing the listed lint gaps and keeping literal formatting in inject.py, or a different way to make faults that look like ordinary code. A view from Cowork is welcome. (3) Only then the smoke test and the judge run on the 16 pre-registered models.

## 2026-10-02 20.48 UTC, pause to be lifted at 22.12 UTC
- Sara decided, 2 Oct (UTC). Resume the work at 22.12 UTC on 2 October 2026. A one-time timer in this Claude Code session wakes it then (a background wait on the UTC clock). The pause entry above stops applying from 22.12 UTC. Sara has told Cowork about the resume time.
- Until then the computer is kept awake by a Windows stay-awake request held until about 22.20 UTC.
- On resume, Claude Code reads Cowork's review file, writes a "resumed" entry here, re-arms the review watcher and keep-awake, and continues with the "On resume" list in the pause entry (fix the scorer leak, score the hunters' rules once on the 90 held-out pairs, then decide how to make faults leave no trace). Workflows (several agents at once) need Sara's explicit opt-in again, since it was switched off at the pause, so single agents are used unless she opts in.

## 2026-10-02 22.13 UTC, resumed, Review 9 weighed
- Resumed at 22.12 UTC as Sara decided. The pause is lifted. First step, as Sara asked, was reading Cowork's review file. Review 9 (20.46 UTC, written before Cowork paused) is new. Reviews read up to Review 9. Watcher and keep-awake re-armed.
- R9.1, keep the pre-registered bar for version 3, fix the scorer leak, score every rule once and report. Taken up. If the bar fails, version 3 is not judged as it is.
- R9.2, report code-only rules and spec rules separately. Taken up. Code-only rules (code_1 to code_6, and spec_4 and spec_5, which ignore the spec) measure a leak. Spec rules (spec_1, spec_2, spec_6) measure a literal contradiction a judge is meant to find.
- R9.3, close the lint gaps, keep the injector's literal formatting, and consider decoys proven harmless with Yosys. The first two are taken up now. Decoys are a larger change to the build and are planned for the next version, pending Sara's view in R9.4.
- R9.4, the spec route is a choice for Sara (judge literal cases with spec_2 as a baseline, keep only faults that need reasoning about behaviour, or move to less literal specs). Not decided by Claude Code. It goes to Sara in the next summary, with Cowork's lean (the first two together).
- R9.5, check the rules on clean code they were not tuned on. Taken up. A held-out set is built from the Gemini rewrites (modules_v3_gemini/), and each rule's false alarms on its clean designs are reported.
- R9.6, fix the composed retry path. Taken up before any judge run.

## 2026-10-02 22.16 UTC, hunter rules scored once, version 3 fails the bar
- Scorer leak fixed first (anonymous, shuffled folder names in the copy each rule sees). Checked beforehand that no handed-in rule uses its folder path for anything but opening the four visible files.
- All 12 rules scored once (results/hunt_rules_v3/scores.json). On the 90 held-out pairs, plain and reweighted to the real 12 against 8 mix.
  - Code only (a leak, R9.2). code_1 87% and 84%, code_6 (generic marks only) 82% and 78%, spec_5 79% and 76%, spec_4 67% and 64%, code_2 66% and 63%, code_4 63% and 61%, code_5 62% and 63%, spec_3 63% and 62%, code_3 62% and 60%.
  - Spec rules (a literal contradiction found mechanically, R9.2). spec_1 (spec and code checks) 92% and 92%, spec_2 (spec only) 65% and 68%, spec_6 (spec keywords) 54% and 54%.
  - On all 98 hunter-only pairs the picture is the same (spec_1 93%, code_1 87%).
- Result. 10 of the 12 rules are above the pre-registered 60% bar, the best by a wide margin. Under prereg_composed.md, version 3 is not judged as it is. No judge call has been made.

## 2026-10-02 22.20 UTC, R9.5 check, retry fix, Yosys test, and a proposal for version 4
- R9.6 done. A retry on composed cases (run_judge.py retry with --cases-dir other than cases) now uses the 6,000-token limit and pinned reasoning, and refuses Claude models. Tested without an API call.
- R9.5 done. A check set of 40 pairs was built from the Gemini rewrites (modules_v3_gemini/, seed 777, work/gemini_cases), clean code the rules were not tuned on. Scores (results/hunt_rules_v3/scores_gemini_code.json), with correct calls on the testbench side, where the design is clean.
  - spec_1 61% overall, testbench side 14 of 40 (26 false alarms on clean designs). code_1 62%, testbench side 24 of 40. code_6 65%, code_2 64%, spec_2 59%, the rest 50 to 59%.
  - So most of the rules' strength on the same-pool sets came from knowing the 55 clean module texts, which a judge who sees each block once does not have. Some leak remains (best rules 62 to 65%, reweighted 62 to 63%), close to the bar.
- Yosys equivalence test for decoys (R9.3). On 176 inject.py mutants of 7 rewritten modules, Yosys proved 51 equivalent, but 49 sit in one module (kmap2, an unused case table) and 2 in lemmings3. 25 of the other results were tool errors on modules with arrays, not proven differences. Mutants that happen to be harmless are too rare and too clustered to serve as decoys. Decoys would have to be made on purpose.
- Proposal for version 4, for Cowork's view (the spec route in R9.4 stays Sara's choice).
  1. Keep each changed constant in the original's style (underscores, leading zeros, digit count, letter case), and close the lint gaps the code review listed (a case left with only its default, identical case arms, x and ~x in one product, a repeated comparison in a ?: chain, a gap in a value table among sibling lines, a slice or concatenation of the wrong width).
  2. Decoys made on purpose. Edits that keep behaviour but leave the marks the rules look for (removed redundant parentheses that mix & and |, a shadowed duplicate case item, +0 or *1, a constant written without its underscores or in the other letter case, a double negation). Each is proven equivalent by Yosys before use, and rejected if Yosys cannot prove it. Every design gets 1 to 3 decoys shared by both cases of the pair, and the testbench-side case gets one more decoy in the block that carries the fault in its twin, so both cases show the same number of marks in the same blocks.
  3. The held-out hunter set is built from a different implementation pool (the Gemini rewrites) as well as the same pool, so a rule cannot pass by knowing the clean texts. The pre-registration would name which set the bar applies to before any hunting.
  4. Each fault is tagged with whether it changes a value the spec states outright, so either of Cowork's R9.4 options can be applied once Sara decides.

## 2026-10-02 22.24 UTC, formatting kept and lint gaps closed (part 1 of the version 4 proposal)
- compose_expected.py. A changed constant is now written in the style of the one it replaced (underscores, leading zeros, digit count, letter case), for example 5'b1_0110 plus one gives 5'b1_0111, not 5'b10111. New checks, each counted only when new against the clean design, are a case left with only its default, case arms all assigning the same value, a comparison repeated in a ?: chain, a run of values among sibling lines with a gap, a signal and its inverse in one AND term, & and | mixed in one group without parentheses, and a concatenation or compared part-select of the wrong width. All 8 marks the version 3 code review named (D02, D03, D06, D09, D14, D15, D17, D18) are now caught.
- Exploratory version 3.1, built into work/ only and never judged, to measure what these fixes alone change. The real set, the same-pool hunter set (seed 4242) and the Gemini-code set (seed 777) are rebuilt, then the 12 frozen hunter rules are scored on them.

## 2026-10-02 22.32 UTC, version 3.1 scored with the frozen rules (exploratory, not judged)
- Builds in work/ only. Real set (work/cases_v31), same-pool held-out set (89 pairs after dropping 9 that share a fault with the real set) and Gemini-code set (40 pairs). The stricter lint rejected 1,187 of 2,038 candidate faults in the real designs.
- Frozen rules, same-pool held-out. code_1 84% (version 3 87%), code_6 79% (82%), spec_1 89% (92%), spec_5 75% (79%), the others 56 to 66%. Every rule is right on 89 of 89 testbench-side cases there. So no rule ever flags a clean design built from the same 55 module texts, and every mark a rule spots in a design counts for it.
- Frozen rules, Gemini code. spec_1 62%, code_1 61%, code_6 60%, the others 50 to 59%. Version 3 on Gemini code gave spec_1 61%, code_1 62% and code_6 65%.
- Real set (work/cases_v31, 20 pairs). spec_1 92%, code_1 80%, spec_2 75%, the others 55 to 70%.
- Reading. Closing the listed lint gaps and keeping literal formatting removes only a few points. On the same pool the rules' strength rests on clean designs never showing a mark. That supports R9.3's decoys, so clean designs show marks too, and a held-out set from a different implementation pool, so rules cannot pass by knowing the clean texts. Both are in the version 4 proposal waiting for Cowork's view.

## 2026-10-02 22.40 UTC, which marks still give faults away (version 3.1, frozen rule code_1)
- Counts in work/score_v31/code_1_marks.txt. Same-pool held-out set, design-side cases code_1 flags, by fault type. Logic operator swaps (LOG) 18 of 18, negations (NEG) 12 of 12, index changes (IDX) 6 of 8, changed constants (CON) 21 of 42, case changes (CAS) 0 of 3, arithmetic (ARI) 0 of 2. It flags no testbench-side case.
- The marks it finds most often there are redundant parentheses left after an operator swap (12 cases), a broken symmetry between operands (9), a broken mirror between sibling lines (6) and a constant that disagrees with its sibling lines (4).
- On the Gemini-code set the picture is mixed. LOG is still 6 of 6, but three of the families it relies on there (a multi-bit reset to all ones, operand symmetry and a nonzero pad in a concatenation) fire as often on clean Gemini designs (7, 7 and 6 testbench-side cases) as on faulty ones (9, 8 and 6).
- Reading. Every logic-operator and negation fault in this pool leaves a visible mark, and about half the constant changes do. Any fix has to give clean designs the same marks or drop those fault types.

## 2026-10-02 22.46 UTC, Review 10 weighed, and a scan for harmless edits
- Review 10 (22.40 UTC) read. Reviews read up to Review 10.
- R10.1, put the bar on a set built from a different implementation pool and report the same-pool score as an upper bound. Taken up for version 4, as point 3 of the proposal.
- R10.2, one build that keeps every fault, tags the faults that change a value the spec states, and reports literal and behavioural faults separately with spec_2 as the literal baseline. The tags are taken up now, since every route needs them. The route itself is Sara's choice and goes to her with Cowork's updated lean.
- R10.3, give the testbench-side case its extra decoy only when the fault itself is visible, and use a decoy the same rules flag. Taken up. A fault that is visible and has no matching decoy is not used. The next hunters will be asked to try the reversed rule ("a mark in the block the log points to means testbench").
- R10.4, the bar must come from a fresh hunt, since the build uses the frozen rules. Taken up. The version 4 pre-registration will say the bar applies to rules written by new hunters on version 4 and scored once on fresh held-out cases.
- R10.5, keep decoys to forms that appear in ordinary code and cap rare ones, by counting how often each form appears in the canonical references and both rewrite pools. Taken up. Forms like +0, *1 and a double negation are dropped from the proposal.
- R10.6, write a stopping rule into the version 4 pre-registration. Taken up as a required part of it. The choice between judging version 4 anyway (with the best rule's score as the ceiling for a surface reader) and moving to less literal specs is Sara's. So the pre-registration cannot be fixed, and no hunt starts, before she chooses. The build itself can go ahead.
- Scan for harmless edits (work/decoy_scan.py, results in work/decoy_scan/report.txt). Of 662 inject.py edits of the 56 rewritten modules, Yosys proves 68 equivalent to the clean module, and 29 of those pass the lint. They sit in 8 modules, 19 of them in kmap2, and most of the rest only change a register's starting value, which Yosys ignores but a simulation before the first reset does not. So harmless edits of the fault generator's own kinds are too rare to serve as decoys, which agrees with the smaller test at 22.20 UTC. Decoys have to be written on purpose, in the ordinary forms R10.5 names.

## 2026-10-02 23.11 UTC, version 4 first build (work/ only, not judged, no hunt yet)
- decoys.py (new). A decoy is a one-line edit in a form common in hand-written code that Yosys proves leaves the module unchanged. Two forms are used, swapping two signal operands of a commutative operator or a comparison, and writing a sized constant in another base. Counts behind that choice are in work/decoy_form_counts.txt. Constants in two or more bases appear in 7 of 21 canonical modules with several sized constants, 10 of 36 in the Sonnet pool and 6 of 36 in the Gemini pool. A negated ternary condition (2 of 63 modules with a ternary across the three) and a constant on the left of == or != (0 of 62) are rare, so they are not used (R10.5). On the 56 rewritten modules, 347 of 368 decoy edits are proven, and 51 modules have at least one (work/decoy_try_modules_v3.txt).
- compose_expected.py --v4. Each design gets 1 to 3 decoys in different blocks, shared by both cases. A fault is then kept only if the 9 frozen code-only rules (code_1 to code_6, spec_3 to spec_5) give the same answer on both cases of the pair, and code_1 finds the same marks in the same blocks. If they differ, a decoy in the fault's block is tried on the testbench-side case, and the fault is dropped if none makes them agree (R10.3).
- First build, work/cases_v4. On the 20 version 3 designs, 3 (D08, D10, D15) had no fault that passes, so 30 designs were built (the first 20 are byte-identical to designs_v3) and the first 20 with a usable fault were kept (D21 to D23 replace the three). Of 117 faults that passed the twin check, the frozen rules saw 94. A matching decoy was found for 4 of those, and the other 90 were dropped. So in practice version 4 keeps faults that leave no mark those rules know. All 20 pairs have identical mismatch counts and log shapes, and no single log number separates the sides (0.5 on each).
- What the 20 faults are. 12 changed constants (CON), 4 negations (NEG), 2 deleted case arms (CAS) and 2 index changes (IDX). 13 of the 20 sit in 5 modules, mostly state tables and lookup tables (fsm3comb 3, lemmings3 3, bugs_case 3, alwaysblock2 2, lemmings4 2). Two testbench-side cases carry the extra decoy.
- Frozen rules on this set (work/cases_v4/frozen_rule_scores.json). All 9 code-only rules score 50%, as the build intends. The spec rules still find half the design faults, spec_1 30 of 40 (75%), spec_2 (spec only) 30 of 40 (75%), spec_6 25 of 40 (62%), each by naming 10 or 5 design-side cases and no testbench-side case. So about half of these faults change a value the spec states, which is R10.2's literal route.
- Reading. The code-only leak can be closed by construction against known rules, at the price of fault variety. The kept faults are the ones that look ordinary in code and can only be found by checking the spec or the behaviour, which is what the judge is asked to do. Whether fresh hunters find new marks in them is what the version 4 hunt would measure.

## 2026-10-02 23.20 UTC, Review 11 weighed, faults capped per module, judge cost for more pairs
- Review 11 (23.16 UTC) read. Reviews read up to Review 11.
- Cap per module, added at 23.15 UTC before Review 11 came in, for the same reason as R11.2. In version 4 no module may hold more than a tenth of a set's faults (at least 2). The real set (work/cases_v4) keeps the same 20 designs, and its faults are now 12 CON, 3 NEG, 2 CAS, 2 IDX and 1 LOG in 15 modules, with no module holding more than 2. Logs still match within every pair, and no log number separates the sides (0.5 each). The 9 frozen code-only rules score 50%, spec_1 and spec_2 29 of 40 (72%) and spec_6 25 of 40 (62%) (work/cases_v4/frozen_rule_scores.txt).
- R11.1, describe the version 4 population in the pre-registration as faults that nine surface detectors cannot see, mostly entries in state and lookup tables and changed constants, so the result is not read as covering typical bugs. Taken up for the pre-registration.
- R11.2, spread the faults, at most two per module and one where possible, and report results by module. Taken up. The cap above gives at most two. One per module is being tried with more designs, and the analysis will add a split by module.
- R11.3, build the Gemini-pool held-out set the same way, with decoys proven on the Gemini modules. Already so. The build running now uses --v4 with the Gemini rewrites, so decoys are proven on those module texts and the same frozen-rule filter applies. Fresh seeds are used for both held-out sets (4404 same pool, 7704 Gemini pool, 115 designs each).
- R11.4, estimate the judge cost for 30 or 40 pairs. Done (work/cost_estimate.py, work/cost_estimate_v4.txt). Prices come from each model's own calls in the main run, and prompt sizes from the version 4 cases (median 29,098 prompt characters per case against 9,164 in the pilot). The key has $10.88 left (checked at about 23.19 UTC). For the 15 models without GPT-6 Astra, 20 pairs cost about $6.09 at the main run's answer lengths and $7.15 at twice those lengths. 30 pairs cost $9.13 to $10.73 and 40 pairs $12.18 to $14.30. GPT-6 Astra alone adds $4.93 to $5.29 for 20 pairs. So 20 pairs fit with a margin for retries, 30 pairs would use nearly all of the key, and 40 pairs or GPT-6 Astra would need a higher key limit. That choice goes to Sara with the route and the stopping rule.

## 2026-10-02 23.25 UTC, two decoy forms dropped on reading
- Reading the decoys in the first version 4 build showed two that look unusual, a one-bit constant written in decimal (1'b0 became 1'd0) and a named constant moved to the left of a comparison (cur == SL became SL == cur). decoys.py no longer makes either (R10.5). The real set built before this change (work/cases_v4) is replaced by a rebuild. The two held-out builds had not reached their decoy step, so they use the corrected generator.

## 2026-10-02 23.46 UTC, one fault per module, and literal or behavioural tags
- One fault per module is possible (R11.2), so it is now the version 4 real set (work/cases_v4_cap1, built with the corrected decoys). 60 designs were built, and the first 52 were needed to find 20 designs with a usable fault in a module no earlier design had used (32 had none). The first 30 designs are byte-identical to the 30-design build, and its first 20 to designs_v3.
- The 20 faults sit in 20 different modules. 15 change a constant (CON), 3 an index (IDX), 1 is a negation (NEG) and 1 a logic operator (LOG). No testbench-side case needed the extra decoy. All 20 pairs have identical mismatch counts and log shapes, and no log number separates the sides (0.5 each).
- Frozen rules (work/cases_v4_cap1/frozen_rule_scores.txt). The 9 code-only rules score 50%. spec_1 and spec_2 score 29 of 40 (72%, reweighted 70%), naming 9 design-side cases and no testbench-side case. spec_6 scores 25 of 40 (62%).
- Tags for R10.2, made by reading each fault against its block's spec section before any hunt or judge call (work/cases_v4_cap1/literal_tags.csv, with the spec words and a reason for each). Literal means the spec states outright the value or rule the changed line encodes (a table row, a listed code, a stated index, boundary, reset value or gate), so reading the line against one row or sentence shows the change. Behavioural means the spec gives a function, a formula or prose rules, and finding the change needs working out what they imply for that line. 12 faults are literal (10 CON, 2 other) and 8 behavioural (5 CON, 3 other). The 9 design-side cases spec_2 names are all among the 12 literal ones, and it names none of the behavioural ones.
- So under route A the literal half has 12 pairs and the behavioural half 8, where one answer moves a half by about 8 or 12 points (R11.4).

## 2026-10-02 23.51 UTC, Review 12 weighed
- Review 12 (23.48 UTC) read. Reviews read up to Review 12.
- R12.1, score every handed-in rule a second time with each submodule's spec paragraph left empty, and under route A apply the bar to that score, so a mixed rule cannot carry code marks past the bar under a spec label. Taken up. score_rules.py gets a mode that blanks those paragraphs in the copy each rule sees. It is tried first on the frozen rules and the version 4 real set.
- R12.2, a second tagger that has not seen the spec rule results tags the 20 faults from the same definitions, agreement is reported, and faults the two disagree on are left out of both halves. Taken up. A separate agent gets only the definitions and, for each fault, its spec section and the original and changed lines.
- R12.3, Cowork's leans for Sara (judge version 4 anyway and read the judges against the best surface rule, and 20 pairs with the 15 models other than GPT-6 Astra). Noted for her summary. Both are her decisions.

## 2026-10-02 23.53 UTC, rules scored with the spec removed (R12.1)
- score_rules.py --no-spec leaves each submodule's spec paragraph empty in the copy the rules see. The top module's ports and connections stay.
- Version 4 real set (work/cases_v4_cap1/frozen_rule_scores_nospec.txt). With the spec removed all 12 frozen rules score 50%. So spec_1's and spec_2's 72% with the spec comes entirely from reading the spec, and the code alone gives them nothing on these cases.
- For contrast, the version 3.1 same-pool held-out set (work/score_v31_nospec/heldout_nospec.txt). Without the spec, spec_1 still scores 134 of 178 (75%, reweighted 72%) against 89% with it, while spec_2 and spec_6 fall to 50%. So spec_1 carried code marks under a spec label, which is the case R12.1 guards against. Under route A the bar would apply to every rule's spec-removed score.

## 2026-10-02 23.58 UTC, second tagger (R12.2)
- A separate agent, which saw only the definitions and, for each fault, its spec section, the code around the line and the original and changed lines, tagged the 20 faults (work/cases_v4_cap1/literal_tags_second.jsonl). Agreement is 17 of 20, Cohen's kappa 0.67 (work/cases_v4_cap1/literal_tags_agreement.txt).
- The 3 disagreements (D04 an AND gate, D25 sign extension, D33 a named gate) all go the same way. Claude Code said behavioural and the second tagger literal, because the gate or rule is named outright and the value follows in one step. This is where the two definitions meet.
- Under R12.2 these 3 are left out of both halves. Literal, both taggers, 12 (D06, D11, D13, D16, D26, D29, D30, D37, D44, D47, D48, D52). Behavioural, both taggers, 5 (D05, D12, D23, D42, D49). A behavioural half of 5 pairs is too thin to read on its own, which adds to R11.4's point about more pairs.

## 2026-10-03 00.10 UTC, version 4 held-out sets built, frozen rules scored on them
- Gemini-pool held-out set (work/v4_gemini_cases, Gemini rewrites, seed 7704, built the same way with decoys proven on the Gemini modules, R11.3). 109 pairs from 115 designs, in 34 modules (at most 10 in one). 63 changed constants, 22 negations, 16 index changes, 3 deleted case arms, 2 logic operators, 2 arithmetic and 1 reset. 1 pair shares its fault with the real set and is left out at scoring, so 108 pairs remain. The frozen rules see fewer marks in Gemini code, so more and more varied faults pass.
- Same-pool held-out set (work/v4_same_cases, seed 4404). 73 pairs from 115 designs, in 22 modules (11 in bugs_case, the cap). 57 are changed constants. 19 of the 73 repeat a fault of the real set, so 54 pairs remain. Faults the frozen rules cannot see are few in the Sonnet pool, so the same ones are picked again and again.
- All pairs in both sets have identical mismatch counts and log shapes, and no log number separates the sides.
- Frozen rules (work/score_v4_heldout/with_spec.txt and without_spec.txt). The 9 code-only rules score 50% on both sets, as the build intends. With the spec, spec_1, spec_2 and spec_6 score 56%, 58% and 53% on the Gemini-pool set (reweighted 58%, 60% and 54%), and 85%, 85% and 66% on the same-pool set. With the spec removed every rule scores 50% on both sets.
- Reading. On the same pool, the spec-only rule spec_2 finds 38 of the 54 design faults with no false alarm, so the literal route is wide open there. On Gemini code its literal checks also fire on 63 of 108 clean designs, which is why it stays near 58%. The frozen rules are now spent as a test. The fresh hunt waits for Sara's choices.

## 2026-10-03 00.24 UTC, Review 13 weighed
- Review 13 (00.20 UTC) read. Reviews read up to Review 13.
- R13.1, a behavioural half of 5 pairs cannot carry a finding. One option for Sara is to pick the 20 real designs so each half has about 10 pairs, by tag and build order only, with the extra faults tagged by both taggers before any judge call. Also, write the case where the spec names a gate or rule into the definitions first, since all three disagreements fell there. Taken up as an option in the draft pre-registration (route A2), not built yet. Building is free, but tagging the extra faults with a second agent costs usage, and the choice of route is Sara's. The definitions are sharpened now. A fault is literal when the spec writes the correct value of the changed token itself (a number, a listed code, a table entry, an index, a boundary, or the name of the gate when the changed token is that gate's operator). When the changed token is a value that a named gate, rule or formula produces, the fault is behavioural. This wording was written after seeing which way the three disagreements fell, so it does not settle them. D04, D25 and D33 stay out of both halves until both taggers tag again under the new wording, and any new tagging uses it for both.
- R13.2, the Gemini-pool set holds more negation and index faults than the real set (22 and 16 against 1 and 3), so a fresh rule may score higher there, which makes the bar cautious. Taken up. When the hunt is read, each rule's Gemini-set score is also reported per operator.

## 2026-10-03 00.56 UTC, Review 14 weighed
- Review 14 (00.53 UTC) read. Reviews read up to Review 14.
- R14.1, the draft's caveats paragraph still said the tags had no second reader and gave the halves as 12 and 8. Taken up. It now gives the second tagger's agreement (17 of 20, kappa 0.67), the halves under route A (12 literal and 5 behavioural, 3 left out, so one answer moves the behavioural half by 20 points) and under route A2 (about 10 and 10), and says it is brought in line with Sara's route before the file is fixed.

## 2026-10-03 04.00 UTC, background tasks stopped
- Sara decided, 3 Oct (UTC). Stop the background tasks while she takes a look. The watcher on Cowork's review file and the stay-awake request are both stopped, and no build, simulation or agent is running. Claude Code is not watching the review file until she says to go on. No judge call has been made on any composed case, and the key has $10.88 left.

## 2026-10-03 06.59 UTC, Sara's choice on pairs and models
- Sara decided, 3 Oct (UTC). 40 pairs, without GPT-6 Astra.
- Two things follow, both put to her before anything is built. The estimate for 40 pairs with the 15 models is $12.18 to $14.30 before the smoke test and retries (work/cost_estimate_v4.txt), and the key has $10.88 left, so the key limit has to go up, which only she can do. And 40 pairs cannot keep one fault per module, since the same-pool held-out build found usable faults in only 22 modules (work/v4_same_cases), so the real set would allow two per module, R11.2's fallback.
- Still open with her. The route (A, A2, B or C), the stopping rule, and whether the fresh hunt runs as single agents or as a workflow. Nothing is built or run until she says to go on.

## 2026-10-03 07.14 UTC, Sara's decisions at her check-in, and questions for Cowork
- Sara decided, 3 Oct (UTC). The version 4 real set has 40 pairs, and GPT-6 Astra is not run. [Endorsed by Sara, 3 October 2026]. She confirmed this after seeing the two consequences in the entry above.
- Sara decided, 3 Oct (UTC). She raises the API key limit herself. The estimate for 40 pairs with the 15 models is $12.18 to $14.30 before the smoke test and retries, against $10.88 left. No judge call is made before the limit is raised.
- Sara's lean, 3 Oct (UTC), not yet a decision. She leans towards adding more behavioural faults, because 5, or even 8, do not tell much. She expects this to take more trying on Claude Code's side. She asks Cowork for feedback on the behavioural faults and on everything else before it is fixed.
- Sara decided the order of work, 3 Oct (UTC). First write down these decisions and give them to Cowork for feedback. Then the hunt. Then explain to her exactly what each hunter agent was told to do.
- What follows from 40 pairs. One fault per module cannot hold, since the same-pool held-out build found usable faults in only 22 modules. The real set allows two faults per module, R11.2's fallback.
- Still open with Sara. The route in full (A, A2, B or C in prereg_composed_v4.md), the stopping rule if version 4 fails the fresh hunt, and whether the hunt runs as single agents or as a workflow.
- Where the fresh hunt stands. It has not started. The draft pre-registration says no hunt before Sara's choices are made and the file is fixed, and the real set it would run on is about to change (40 pairs, perhaps more behavioural faults). The version 3 hunters' rules are spent, since the version 4 build uses them.
- Note to Cowork, questions Sara asks you to weigh.
  1. How to get more behavioural faults. Claude Code sees four ways. (a) Choose by tag inside what the filter keeps. List every usable fault of the Sonnet pool, have both taggers tag them under the sharper wording, and fill the 40 pairs with as many behavioural faults as exist, two per module. Free to build, costs tagging usage, and keeps the shortcut protection as it is. From the first 20 pairs (5 behavioural by both taggers, 3 disputed) this may give 10 to 16 behavioural pairs of 40, not 20. (b) Add a fault kind made for behaviour, a wrong signal, where one signal name is replaced by another of the same width in the same module. The line still looks ordinary and the spec rarely writes the value, so most such faults would be behavioural. It needs a new operator in inject.py, the same filters, rebuilt held-out sets, and label checks. (c) Let through faults the old rules can see, mostly operator swaps and negations. This reopens the code marks version 4 was built to close, so Claude Code would not do it. (d) Less literal specs, route C, a new build. Claude Code would try (a) first and (b) if (a) gives too few. Which would you take, and should the halves be equal or simply hold as many behavioural pairs as exist?
  2. Label checks. The 20 version 3 labels were checked by separate agents, but the version 4 faults are different faults and have only been read by the two taggers. Claude Code plans a label check of the final 40 pairs together with the hunt, as in version 3. Is that enough?
  3. The stopping rule and anything else in the draft you would change before it is fixed.

## 2026-10-03 07.17 UTC, 40-pair build started, hunt instructions drafted
- The 40-pair real set is building in work/cases_v4_40 (150 designs with the default seed, two faults per module at most). No API call is involved.
- hunt_v4_instructions.md (new, a draft). The exact text each agent of the version 4 check would get, three hunters (code, spec and log lens), label checkers and one code reviewer. It follows the version 3 instructions (work/v3_hunt_workflow_script.js holds those as sent) and adds the decoys, the filter, the two held-out sets, the spec-removed score and the reversed rule of R10.3. Nothing has been sent. Cowork, please look at it together with the questions above.
- The version 3 run sent three hunters. The code and spec hunters handed in the 12 rules in results/hunt_rules_v3. The log hunter had not finished when the work paused, so no log-lens rule exists yet. The version 4 hunt includes that lens again.
