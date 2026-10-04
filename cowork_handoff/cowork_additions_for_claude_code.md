# Additions to the project context, from the Cowork session

Written 2 October 2026 by the Cowork session that went through the pilot's raw answers with Sara. Read this after `cowork_handoff/DESKTOP_HANDOFF.md`. It adds what the terminal session did not know. Some points repeat what the handoff already says, on purpose.

Everything here is post hoc and exploratory. None of it changes the pre-registered readings in REPORT.md. Cowork changed no files in the project folder. It ran two clean simulations in its own workspace, described in section 1.2.

## 1. What the raw answers show beyond REPORT.md

### 1.1 The top six models made almost no real attribution errors

The six Easy models (Grok 4.7, Gemini 3.1 Pro, Gemini 3.8 Flash, GPT-6 Astra, GLM 5.3, GPT-6.1 Sol) gave 17 wrong or invalid answers out of 480. Read one by one, they split as follows.

- **5 are on Prob149**, where VerilogEval's own spec contradicts its reference (section 1.2). These are GPT-6.1 Sol, Grok 4.7, Gemini 3.1 Pro and GPT-6 Astra on Prob149_design, and GLM 5.3 on Prob149_tb.
- **4 are the design twins of Prob141 and Prob156** (GPT-6.1 Sol and GPT-6 Astra on both). VerilogEval's own testbench times out on these even with correct RTL, so "the testbench needs a fix" is a correct answer to MAGE's question as worded (section 1.2).
- **4 are truncations** at the 2,000-token cap (Gemini 3.1 Pro on Prob144_design, Gemini 3.8 Flash on Prob070_tb, Prob141_design and Prob149_tb).
- **4 remain.**
  - GPT-6.1 Sol and GLM 5.3 on Prob144_design both claimed that RefModule contains the same mutated neighbour index as the design. It does not. Line 227 of `cases/Prob144_design/tb.sv` has the original `(i+1)`. Both models noticed that their reading contradicted the log and still answered "testbench".
  - GLM 5.3 on Prob140_tb trusted a wrong reference ("per reference").
  - GLM 5.3 on Prob132_tb, where the spec does not decide the answer (section 1.2).
- So Grok 4.7, Gemini 3.1 Pro, Gemini 3.8 Flash and GPT-6 Astra made no attribution error on any problem with a sound label. GPT-6.1 Sol made one. GLM 5.3 made two, plus its Prob132 answer.

### 1.2 At least 4 of the 40 problems are defective in VerilogEval itself

**Prob149 (ece241_2013_q4). The spec contradicts the reference.**
- The spec says the supplemental valve (dfr) should open "If the sensor change indicates that the previous level was lower than the current level", which means rising water. The same sentence is in both VerilogEval datasets (spec-to-rtl and code-complete).
- The golden RefModule asserts dfr in states B2 and C2. From its transitions, B2 is entered when s[1] drops (from C1 or C2) and C2 is entered when s[2] drops (from D1), so both are falling-water states. B1 and C1 are the rising states. The reference opens the valve on falling water, the opposite of the spec text. A2, the reset state with no sensors, also asserts dfr, which matches the spec's rule for water below the lowest sensor.
- The injected fault is at C1 (`4'b0010` to `4'b0011`) on both twins. At the mismatch site the mutated side always agrees with the spec text, so a judge that follows the spec gets both twins wrong by the label.
- Grok 4.7, GPT-6.1 Sol and GPT-6 Astra traced the state machine, found the reversed polarity and answered "testbench" on both twins, consistently. Gemini 3.1 Pro also answered "testbench" on both twins but gave contradictory reasons. The labels score each of them one out of two.
- Across all 16 models, 18 of the 192 wrong answers are on Prob149 (7 on the design twin, 11 on the testbench twin).

**Prob141 (count_clock) and Prob156 (review2015_fancytimer). The testbench times out on correct RTL.**
- VerilogEval's test harness has an unconditional timeout at 1,000,000 ps that fires before its own stimulus ends.
- The pilot's own clean runs already show this. `work/Prob141_count_clock/clean/sim.log` and `work/Prob156_review2015_fancytimer/clean/sim.log` both print TIMEOUT followed by 0 mismatches in 200,000 samples.
- `build_cases.py` accepts a clean case when the status is "ran" and the mismatch count is 0. The status only catches the 30-second wall-clock limit, so the testbench's own TIMEOUT line passed the filter.
- Cowork reran both clean cases in Icarus Verilog 12.0 with the pilot's flags (`iverilog -Wall -Winfloop -Wno-timescale -g2012 -s tb`), using `Prob141_tb/TopModule.sv` as the clean design, `Prob141_design/tb.sv` as the clean testbench (same for Prob156), and the `#1000000` timeout raised in a copy of tb.sv. The full stimulus needs 1,762,066 ps for Prob141 and 1,177,236 ps for Prob156. So the harness cuts off about 43% of Prob141's stimulus and about 15% of Prob156's.
- Both twins of each problem show TIMEOUT, so the defect does not depend on the injected fault.
- GPT-6 Astra estimated "over 1759500 ps" for Prob141 just from reading the code, and GPT-6.1 Sol estimated "over 1,170,000 ps" for Prob156. Both models also found the RTL bug and said both sides need changes.

**Prob132 (always_if2). The spec does not decide the answer.**
- The spec shows a buggy module with latches and says only "Unfortunately, this module has a bug. Implement a new version of this module that fixes the bug." It never says what keep_driving should be when arrived is 1. The reference sets it to 0, and the twin's mutation sets it to 1. Stopping on arrival is the sensible reading, but the spec text does not state it.
- The spec also introduces the module as "the following adder-subtractor with a zero flag", which is a copy error in VerilogEval.

**What to do with these**
- Keep the pre-registered numbers unchanged.
- If Sara agrees, add a post hoc sensitivity table that leaves out the Prob149 pair, the Prob132 pair and the Prob141 and Prob156 design twins (or both twins), and gives the readings again.
- For any future build, reject a clean case whose log contains TIMEOUT, and check each problem's spec against its reference before using it. A frontier model can flag candidates for a person to confirm.

### 1.3 Why the weaker models blamed the design

Across all 16 models, 119 of the 141 valid wrong answers blamed the design when the fault was in the testbench. 22 went the other way. Cowork read all 119 and sorted them by hand into three groups. This is one reader's judgement, so treat the counts as approximate.

- **27 found the bug in RefModule and still answered that the testbench needs no fix.** They treated the reference model as separate from "the testbench". By model, DeepSeek V4 Pro 10, Kimi K3 7, GLM 5.3 Flash 4, DeepSeek V4.1 Flash 3, MiniMax M3 2 and GPT-6 Luna 1. Kimi K3 on Prob146_tb wrote "The reference module's logic appears inverted relative to the spec, but the task is to judge whether the TESTBENCH needs modification."
- **64 trusted RefModule as ground truth** and asked for the RTL to be changed to match it. Qwen 3.8 27B put it as "the reference model is the source of truth for the test".
- **28 never weighed which side was right.** They checked that the testbench compiled and looked well formed, and stopped there. MAGE's extra instruction about testbench syntax errors may push models toward this reading.

Even counting the 27 as correct, Kimi K3 (29 of 40) and DeepSeek V4 Pro (25 of 40) stay under 75% on the testbench side.

### 1.4 The wording check, read against these groups

Cowork checked the wording run (`results/wording_tb_20261002_225507`) against the three groups, using the raw prediction field.

- Of the 27 that found the bug but said no fix, 25 now answer correctly. Only Kimi K3 on Prob146_tb and MiniMax M3 on Prob079_tb stayed wrong. This group misread what "testbench" covers, and the added line fixed it.
- Of the trusting group, 61 of the 64 were rerun (GLM 5.3 was not in the check). 42 are now correct, 16 still wrong and 3 invalid.
- Of the 28 that never compared the sides, 13 are now correct, 14 still wrong and 1 invalid.

The first group is clean evidence of a scope misreading. For the other two groups the rise could be better judgement or a plain shift toward answering "testbench". Running the same line on the design-side cases is the control that decides this, and it should come before any claim about the weaker models.

### 1.5 Other patterns

- **Near-identical files confuse readers.** 27 answers across all models claim that RefModule is a copy of the design or carries the same bug, and 18 of those answers are wrong. In this pilot the two modules always differ by exactly one line, so the claim is never true. Examples are Prob070_design (DeepSeek V4 Pro, Qwen 3.8 27B, MiMo v2.6 Pro) and Prob144_design (GPT-6.1 Sol, GLM 5.3). The count comes from a text search, so it is approximate.
- **VerilogEval's Hint lines hurt the weaker models.** On testbench-side cases the Gap models were right 40% of the time when the log had a Hint line addressing the design (14 of 35) and 61% without one (149 of 245). The Easy models were unaffected (97% and 98%).
- **Sequential problems are harder** for every group. Testbench-side accuracy was 68% on sequential cases against 88% on combinational, and design-side accuracy 88% against 97%. This is the same finding as the 23% against 9% wrong already in the handoff.
- **Bookkeeping.** `errors.csv` has 192 rows for 16 models. Recounting from the raw jsonl files gives 193, because one raw record (GLM 5.3 Flash on Prob081_design) is marked unparseable there and the fixed parser in `analyze.py` recovers it. The official count is right.

## 2. How MAGE actually runs, and what it means for testbench faults

- MAGE's README example configuration sets `use_golden_tb_in_mage` to True. `tests/test_top_agent.py` then passes the VerilogEval test file as `golden_tb_path` and the VerilogEval reference as `golden_rtl_blackbox_path`.
- In that mode the testbench agent only "improves" VerilogEval's golden testbench. `agent.py` builds the simulator with the reference as a separate golden file, and the judge is called as `sim_judge.chat(spec, sim_log, rtl_code, testbench)`. The judge sees the testbench, which instantiates RefModule, but never sees the reference source.
- MAGE's golden testbench prompt in `tb_generator.py` tells the agent "If the golden testbench contradicts the input_spec, ALWAYS FOLLOW the golden testbench". So MAGE's authors already knew that VerilogEval's spec and harness can disagree, as they do in Prob149.
- In the other mode the testbench agent writes a self-checking testbench from the spec, which prints "SIMULATION PASSED" or "SIMULATION FAILED - x MISMATCHES DETECTED, FIRST AT TIME y".
- **Consequences for this project.**
  - In MAGE a testbench fault comes from the agent's edits to the harness, never from the reference. The pilot's testbench faults, all inside a visible RefModule, have no direct counterpart in MAGE's documented setup.
  - The visible RefModule is also what made the one-line comparison possible. Future cases should hide the reference and put testbench faults in the harness code (stimulus, checker, sampling edge, timeout).
  - MAGE's question, "Please judge whether the TESTBENCH need to be modified", is not exclusive. When both sides need changes, as in Prob141 and Prob156, the correct answer is True. A design-or-testbench label is not always defined. Future labels should allow design, testbench, both, and spec unclear.

## 3. The question the next experiments must answer

Wei Li (NUS) raised two objections on 2 September. First, that a general-purpose LLM "is already able to do such a triage easily", citing MAGE's `sim_judge.py`. Second, why attribution should be an explicit step rather than a decision made inside an end-to-end repair agent.

On 18 September Sara proposed a three-condition comparison (an implicit agent that can edit either side, MAGE-style judge routing, and an oracle told the true side). Wei replied that the comparison "is sensible", but that he would need both of the following to hold, and doubted both could.

1. The oracle repairs much better than the implicit agent.
2. MAGE's routing is much worse than the oracle.

The pilot measured routing accuracy, which bears only on condition 2. For frontier models on small single faults, routing is about as good as the oracle, so condition 2 fails there. Condition 1 is untested. Sara sees condition 1 as the important question.

Sara's research goal is methods work, a triage agent that gathers evidence with simulation probes and learns from fault-injected cases. Frame next steps as tests of that method, not only as benchmarks.

## 4. A concrete test of condition 1 (closed-loop repair)

This makes the terminal session's closed-loop repair test specific. It is a proposal and is not approved.

- **Same agent, same tools, same failing cases, four versions.**
  1. Implicit. RTL and testbench are both editable, with no triage step.
  2. Routed. MAGE's judge (verbatim prompt) picks the side, and only that file is editable.
  3. Oracle. The agent is told the true side, and only that file is editable.
  4. Implicit plus a triage skill. A SKILL.md inside the same agent sets a triage procedure (check the harness first, compare against the spec, run probe simulations, then decide which file to edit). This answers Wei's second objection in the form the CUDA Agent paper favours (section 6).
- **Enforce editability with file permissions**, not only with instructions, as CUDA Agent does with its checking scripts.
- **Score every repair against hidden golden files** kept outside the agent's sandbox. Never score with the testbench the agent can see or edit.
  - A design fix must pass the original golden testbench.
  - A testbench fix must pass with the golden RTL and still fail designs known to be wrong. The other single-line mutants that `inject.py` produces for the same problem can serve as those designs. A testbench fix must also keep its stimulus length and its checks.
- **Record** true repair, false repair (the visible test passes but the golden check fails), no repair, which files were edited, turns, tokens and cost.
- **Score the final state the agent submits**, not the best state it reached along the way.
- **What to expect.** Little gap for a frontier model on the 80 small cases, since triage was easy there. A gap for weaker models on testbench-fault cases, where the 119 design-blame answers suggest they will change a correct design to match a wrong reference. Most of any gap should show up as false repairs.
- **Start small.** Use the 80 existing cases with one frontier and one weaker model (Sara chooses), then move to bigger cases. Report Prob149, Prob132 and the Prob141 and Prob156 design twins separately.
- **Cost.** Multi-turn agent runs cost far more than one judge call. Estimate from a short smoke run and ask Sara before spending.

## 5. Bigger designs, alongside the terminal session's advice

**Agreement with the terminal session.** On bigger designs the comparison shortcut disappears, and triage becomes localization plus attribution plus deciding what evidence to gather, which makes it an agent problem. The costs are asymmetric. Wrongly blaming the testbench lets an agent rewrite tests to match a buggy design, which hides the bug. Labels can come from open-source hardware bug-fix histories or from faults injected into checker logic.

**Two separate things made the pilot easy.** The designs were small, and the judge could see a reference that differed from the design by one line. Bigger designs alone do not remove the second. Hide the reference, as MAGE's golden mode does, and put testbench faults in the harness code.

**Option A. Compose verified modules (the CUDA Agent approach).**
- Wire several VerilogEval or RTLLM modules that pass their own tests into one larger design. A composition of correct modules is still correct, so labels stay exact.
- Let an LLM propose compositions, then keep only those that pass execution filters.
  - Compiles in Icarus.
  - Gives the same result on repeated runs.
  - The injected fault reaches the top-level outputs.
  - The clean run finishes without a TIMEOUT line.
  - Simulation time stays within a set range (CUDA Agent kept tasks between 1 and 100 ms of runtime for the same reason).
  - Not too similar to any evaluation problem.
- Mix sizes, from two modules up to five or more, to get a spread of difficulty.

**Option B. CVDP from NVIDIA (arXiv 2506.14074).**
- The paper has 783 problems in 13 categories, written by experienced hardware engineers, in non-agentic and agentic (multi-file, Docker) formats. Top models solved at most 34% of its code-generation problems on the first try.
- The relevant categories are cid16 debugging and bug fixing (36 non-agentic, 11 agentic), cid12 testbench stimulus generation (68 and 18), cid13 testbench checker generation (53 and 18) and cid14 assertion generation (68 and 30).
- The public release (`nvidia/cvdp-benchmark-dataset`, version 1.1.0, Apache-2.0 licence, 749 rows) includes the test harnesses (Docker Compose, cocotb 2.0.1, pytest, Icarus Verilog 13, Yosys, Verilator) but withholds the reference solutions to limit contamination (the patch field is empty). 20 datapoints were left out for harness or licensing reasons. Some tasks need the commercial Cadence Xcelium simulator.
- So design-side cases can be real. RTL written by a model that fails the public harness is a design fault, since the harness was written and checked by engineers.
- Testbench-side cases have to be injected. Take a model-written design that passes the clean harness and inject faults into the cocotb checker code. Model-written checkers cannot be labelled, because the reference RTL needed to check them is withheld. Cowork suggested that route to Sara earlier, and it does not work with the public release. The terminal session's note that references are withheld is correct.
- In CVDP the testbench is Python (cocotb), so triage spans SystemVerilog and Python, which is closer to modern verification practice.

**Option C. Real bug-fix histories (the terminal session's suggestion).** Mine commits in open-source hardware projects that fixed a failing test by changing the RTL against those that changed the testbench. These give real labels. Many large projects verify with UVM (Universal Verification Methodology), which generally needs a commercial simulator, so check each project's simulator needs before choosing it.

**RTLLM** is about the same size as VerilogEval, as the terminal session found, so on its own it does not help with size.

## 6. Notes from the CUDA Agent paper, and what to take from it

**The paper.** CUDA Agent (arXiv 2602.24286, February 2026), titled "Large-Scale Agentic RL for High-Performance CUDA Kernel Generation", from ByteDance Seed with Tsinghua University's Institute for AI Industry Research (AIR). Sara asked Cowork to read it in full, and Cowork read every section and appendix from the arXiv source files.

- **Task.** One agent writes CUDA kernels that must be at least 5% faster than torch.compile. It uses ordinary coding tools (bash, read, write, edit, grep, glob) in a ReAct-style loop modelled on OpenHands, plus a SKILL.md that sets the workflow. Profile the PyTorch model, write kernels, compile, verify, profile again, repeat.
- **Data.** 6,000 training tasks (CUDA-Agent-Ops-6K). Seed operators come from torch and transformers. An LLM stacks up to five torch operators into one task, because fused operators create new optimization problems. About 84% of tasks are two-operator compositions. A task is kept only if it runs in eager and compile mode, is deterministic, gives outputs that are neither constant nor nearly identical across inputs, and runs between 1 and 100 ms in eager mode. Tasks with abstract syntax tree similarity above 0.9 to any KernelBench problem are removed.
- **Protecting the checker.** Verification and profiling scripts are protected by file permissions. Fallbacks to torch.nn.functional are blocked during execution. Correctness is checked on five random inputs. Profiling uses synchronization, warm-up and repeated measurements. The agent has no web search.
- **Reward.** Minus 1 if the kernel is wrong, 1 if correct, 2 if more than 5% faster than eager PyTorch, 3 if also more than 5% faster than torch.compile. Using raw speedup as the reward instead lowered the share of kernels faster than torch.compile from 96.8% to 60.4%.
- **Training.** Seed1.6 (a mixture-of-experts model with 230B total and 23B active parameters), 128k context, up to 150 turns in training and 200 in evaluation, batch size 1024, 150 steps, and a pool of 128 H20 GPUs for verification and profiling.
  - The first reinforcement learning (RL) run collapsed after 17 steps. They trace this to CUDA being under 0.01% of pretraining data, which produces very low-probability tokens whose importance-sampling ratios become unstable when training and inference use different numerical precision.
  - The fix was a single-turn PPO (Proximal Policy Optimization) warm-up, then rejection-sampling fine-tuning (RFT) on agent runs that earned a positive reward and showed no bad patterns, then value pretraining for the critic, then agentic PPO with asymmetric clipping (0.2 and 0.28).
- **Results on KernelBench (250 problems).** 98.8% pass and 96.8% faster than torch.compile overall, against 66.4% for Claude Opus 4.5 and 69.6% for Gemini 3 Pro. On the hardest level, 90% against 50% and 52%.
- **Ablations.** Without the agent loop (one-shot generation) the faster-than-compile rate fell to 14.1%. Without RFT, or without value pretraining, training collapsed (49.8% and 50.9% before collapse).
- **Things to keep in mind.** They score the best kernel found anywhere in each run (the maximum speedup over the trajectory), which is generous. They criticize other work for training on data derived from KernelBench. A footnote says GPT-5 series models declined CUDA prompts, much like the Claude models being blocked by Anthropic's filter in this pilot.

**What to take from it for this project.**

1. **The checker problem is reversed.** CUDA Agent can lock its checker because the checker is ground truth. In an RTL loop the testbench is written by another agent and may be the faulty side, so it cannot simply be locked. Deciding whether to trust the checker is the problem CUDA Agent never faces, and it is the problem this project is about. The hidden golden scoring files should still be locked the same way.
2. **Composition for bigger designs.** Their data pipeline (seed crawl, LLM composition, execution filters, decontamination) maps directly onto Option A in section 5.
3. **Anti-hacking checks have RTL versions.** Their rule that outputs must change with the inputs becomes a check that an edited testbench still fails known-wrong designs. Their fallback ban becomes a ban on deleting checks, shortening the run or loosening tolerances. Their five random inputs become reruns with several random seeds.
4. **Milestone rewards beat raw scores.** For scoring repairs now, or as a reward later, use levels such as false repair, no repair, true repair, and true repair that touched only the faulty side.
5. **A triage skill.** Their SKILL.md suggests writing triage as a skill inside the agent (version 4 in section 4). The frontier models already found the Prob141 and Prob156 timeouts by reading code, so a skill that says to check the harness first would make that routine.
6. **Wei's objection appears in this paper too.** The introduction and Appendix C argue for one agent that decides when to use its tools, over fixed pipelines with a separate judge role (CudaForge). The fair answer is to test both, a separate judge (version 2) and triage inside one agent (version 4).
7. **Multi-turn feedback matters.** One-shot generation lost most of the gains in their ablation. MAGE's judge is one-shot. An agent that can run extra simulations before deciding is Sara's active-probe idea, and it may matter most on bigger designs.
8. **Evaluation discipline.** Score the final submitted state, run all models in the same loop (they did), and split training and evaluation by problem rather than by case, with decontamination.
9. **For later training.** Verilog is also rare in pretraining data, so expect the same instability. Copy their order (warm-up, RFT on filtered successful runs, value pretraining, then RL).
10. **Scale.** Their compute is far beyond this project. Take the design ideas, not the scale.

## 7. Working with Sara (may repeat auto memory)

- Never read or print `.env`. The API key never goes into files, logs, commits or chat.
- Reply first and edit only when she says go. Change only what she names. Never edit a file she has not named.
- Ask before anything that costs money or changes what is measured.
- She is the only commit author, with no co-author line. Keep code simple.
- Handoffs go in one local folder with a HANDOFF file and a short paste-in message, and are never pushed.
- When writing for her, use plain, literal words, write acronyms in full at first use, put the main points first in long answers, and use no semicolons, colons or em dashes.

## 8. Open decisions for Sara (none approved yet)

1. Run the wording line on the 40 design-side cases (about $1). This is the control for section 1.4.
2. Add the post hoc sensitivity table from section 1.2 to the report.
3. Fix the clean filter to reject TIMEOUT, and add a spec-against-reference check before any new build.
4. Run the closed-loop repair test in section 4 on the 80 cases.
5. Choose the route to bigger designs (section 5).
