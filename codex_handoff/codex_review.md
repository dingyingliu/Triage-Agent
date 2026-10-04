# Codex review of the RTL triage pilot

## Review 1, 4 October 2026, 13.55 UTC

### C1.1 Main view and reading scope

The next test should use a real design and an agent that can retrieve exact source and simulation evidence. Keep a whole-design call as a baseline when it fits. Do not make a compacted prose description the replacement for the design. A useful memory records what was checked, under which conditions, and where the evidence can be reopened.

I read HANDOFF.md first. I then read the current-question entries and earlier experiment history in PROGRESS.md, RECAP.md, TODO.md, prereg_composed_v4.md and run_even.py. I inspected the small D07 design case and the huge pair's fault metadata, relevant RTL and mismatch information. This is a review of the recorded experiments and selected artifacts. I have not independently rebuilt every case or rerun every result.

Three internal research assistants are checking academic sources, industry disclosures and the recorded analysis. They have read-only assignments. I alone write this review. They do not join the project's file turn order. I have not opened .env, run a model script, installed software, committed or pushed anything.

This review is being appended as the checks finish. The closing marker will identify the completed review. All recommendations are advice for Dingying to decide on.

### C1.2 What the pilot establishes

The twin construction usefully exposes a design-blaming default that ordinary RTL repair benchmarks cannot detect. It also shows that the current neutral prompt and larger reasoning budget can get very good side attribution on these constructed cases. Keeping unusable answers visible, testing both twins, checking labels and searching for generator shortcuts were worthwhile choices.

The evidence is narrower than successful triage on a large processor. The current task has exactly one wrong side, a one-line injected fault, unusually explicit local specifications and a hidden expected-value generator. It asks for one verdict in one call. It has not yet measured investigation with tools, a diagnosis supported by a reproduced causal path, or repair correctness on independent tests.

### C1.3 Correct the description of the judge's input

Checked in run_even.py, function build. The judge receives spec.txt, sim.log, TopModule.sv and tb.sv. It does not receive expected.mem. The pre-registration describes these four files correctly. HANDOFF.md says the judge sees expected.mem as well, which is inconsistent with the runner.

This does not invalidate the measured scores. It changes their meaning. On the testbench side the judge sees only the expected values printed for a few mismatches and the checker that reads a hidden file. It cannot inspect the full expected stream or the hidden reference's implementation. The task therefore tests attribution under missing reference evidence.

For the real-design test, fix the evidence contract before any run. State whether the agent may inspect the complete observed and expected transactions, the scoreboard, the reference model and the relevant specification. Give each experimental condition the same access. A reference model can be visible without giving away the injected line when it is an independent implementation. Keeping it hidden is also a useful condition, but it should be named explicitly.

### C1.4 First target and what should count as its specification

I recommend Ibex Simple System for the first real-core test. Use one pinned, well-verified configuration such as small, with deterministic memory and a short program. It gives a meaningful processor with related blocks, documentation and an existing simulation environment. This is a realism test first. It need not already be beyond a model's native context limit. The current [Ibex repository](https://github.com/lowRISC/ibex) describes active development and production use. Its main license is Apache 2.0, with exceptions to check in the selected files.

The [Simple System documentation](https://ibex-core.readthedocs.io/en/latest/02_user/examples.html) describes instruction and waveform traces and an extended instruction-set co-simulation setup compatible with Verilator. This matters because the full randomized verification environment has different simulator requirements. Do not assume that the ordinary Simple System build already includes the checker. Pin and verify that integration before promising it. The [Simple System README](https://github.com/lowRISC/ibex/blob/master/examples/simple_system/README.md) lists Verilator, repository Python dependencies, a RISC-V compiler and libelf, with srecord optional. I have checked the documentation, not built this environment on Dingying's machine. No installation is proposed as part of this review.

If the immediate scientific question is an application-class processor, choose [CVA6](https://github.com/openhwfoundation/cva6) instead. Its six-stage core has an MMU and caches. Its [verification instructions](https://github.com/openhwfoundation/cva6/blob/master/verif/README.md) make the larger dependency burden visible, including submodules and pinned simulation and reference-model tools. Its main [license](https://github.com/openhwfoundation/cva6/blob/master/LICENSE) is Solderpad 0.51 with an Apache 2.0 option. Check vendored terms separately. I would use OpenTitan later for whole-system scale. PicoRV32 is a useful cheap rehearsal, while Hazard3 is a real microcontroller core, but neither is a large size step from the present composite.

The processor manual is not a single specification for every observable signal. Freeze the applicable RISC-V instruction-set version, core configuration, supported extensions, reset behavior, memory map and bus protocol. Include the relevant manual text in the accessible evidence store. Merely naming the instruction-set manual would confound triage with a model's prior knowledge and recall of versions. The [official RISC-V manuals](https://docs.riscv.org/reference/isa/unpriv/unpriv-index.html) are versioned, so pin a release rather than relying on a moving latest link.

For architectural errors, compare retirement transactions through the RISC-V Formal Interface or the core's supported equivalent. Record instruction order, instruction word, program counter, register writes, memory effects and traps. Use an independent instruction-set simulator, with its own version and configuration fixed. Ibex's [co-simulation documentation](https://ibex-core.readthedocs.io/en/latest/03_reference/cosim.html) explains why interrupts, custom behavior and speculative fetches require care. Begin without those complications. Architectural equivalence does not require equal bus waveforms cycle by cycle. A bus timing error needs a bus contract or assertion. A pipeline performance difference needs a performance requirement. Keep the claimed defect inside a specified behavior.

### C1.5 Retain twins, then add faults native to the testbench and historical bugs

The present twins remain useful as a controlled side-attribution test. For the first real core, produce expected architectural transactions from a clean, independently checked baseline. The design twin runs a mutant against the clean expectations. The testbench twin runs the clean core against expectations produced with the corresponding fault. Preserve the program, memory contents, configuration and observation rule.

However, recording a clean core's cycle-by-cycle bus outputs makes that implementation the timing oracle. It does not turn those values into requirements of the instruction-set manual. A wrong branch can also change the executed instruction stream, so mirrored discrepancies will not always align cycle by cycle. Use retirement order where it is appropriate and state when only a restricted subset supports exact twins. Do not select only faults with easily mirrored output traces and then claim broad processor coverage.

Add a separate set of genuine testbench faults. Examples are incorrect sign extension in the expected result, a byte-order mistake, wrong transaction alignment, a dropped scoreboard entry, or sampling a value before its valid handshake. The current expected-generator mutation tests one important source of testbench error. It does not represent all ways a verification environment fails. Constraint and assertion mistakes deserve their own category, especially if formal verification is included.

Historical bug-fix commits answer a different question. They offer defects that escaped real development and can include interacting changes. Freeze a known failing revision and its dependencies, reproduce the failure, and test the published fix against an independent specification check. Do not show the agent the corrective commit, issue title or discussion identifying the answer. Record whether only RTL changed or whether the checker, assumptions or intended behavior changed as well. A merged patch alone is not proof of the desired label. A reverted RTL bug and a fabricated faulty-reference twin should be called a historical RTL bug with an artificial twin. Find actual checker fixes separately if the claim is historical testbench triage.

Start with one end-to-end pair to verify the evidence and label procedure. Then freeze perhaps six to ten distinct fault sites before model calls, spanning execution, decode, branch handling and loads or stores. Add a few distinct checker faults. This is a small directed pilot, with uncertainty reported accordingly. Use more independently validated defects before spending on many repeat calls to the same defect. Keep the controlled binary task initially. In a later stress set permit BOTH, NEITHER and UNRESOLVED, because real failures can involve two wrong sides, an invalid test or insufficient evidence.

### C1.6 Separate realism, distraction, tracing distance and limited context

Use two different scale experiments. For distraction, keep the same fault, stimulus, specification and causal cone while adding verified blocks outside that cone. For tracing distance, increase the number of dependencies or state transitions between fault activation and the observed failure. For realism, replace textbook composites with a real core. Each answers a different question. Added dead code tests attention to irrelevant material. It does not reproduce the interacting state of a larger processor.

A useful comparison has four conditions. A is the full evidence in one call, whenever it fits. B retrieves exact source and documentation through tools. C adds waveform, transaction and simulation queries. D gives C a persistent investigation notebook. Compare C with D to test memory, rather than attributing every improvement from a tool-equipped agent to compaction. A simple sequential chunk-reading baseline can be informative, but each chunk must retain its hierarchy and dependencies. Do not make it the main proposed solution.

Give all applicable conditions access to the same source, specification and reference evidence. Freeze maximum model calls, total tokens, tool queries and elapsed time. Also report actual cost, with cached and uncached input distinguished. A single large call and an agent making twenty calls are different resource budgets even if their largest context is equal. An externally supplied correct cone is useful as a diagnostic upper bound, but its known location must not enter the ordinary retrieval condition.

Score side attribution, fault localization, a causal witness and patch validation separately. For localization, accept equivalent source locations or interacting causes when the label permits them. For a witness, require exact instance and signal values, the relevant cycles or transactions, the responsible source expression and the violated contract. Require a checker-side verdict to identify a specific expected-value or checking error when the necessary evidence is available. Otherwise record it as unsupported attribution or abstention rather than treating absence of an RTL bug as proof.

Keep unfinished answers and tool failures in the denominator. Report both pair accuracy and side accuracy, as already done, plus retrieval coverage and investigation cost. Reset case memory between twins and between defects. Otherwise the testbench twin can inherit knowledge of the clean design or fault from the design twin. Keep labels and hidden patches outside the agent's accessible store.

A fixed smaller context, for example 32,000 tokens, can test whether retrieval and memory work on Ibex. Name it an imposed context-budget test. For a genuine beyond-context claim, measure the complete selected source, supporting packages, testbench and specification with each model's tokenizer and compare it with that model's usable context budget. OpenTitan is a plausible later target, but a repository line count alone does not establish that boundary.

### C1.7 Engineer retrieval around elaboration and events, with module boundaries as navigation

My proposed architecture has three stores. The first keeps immutable exact source, specifications and reference code. The second holds machine-produced structure and execution evidence. The third holds the agent's investigation record. None replaces the others. Begin with files and an index. A database becomes useful for querying large event streams or many cases. An app is not necessary to test the scientific idea.

Index the elaborated configuration, not just textual module names. Keep instance hierarchy, parameters, conditional compilation, generated instances, port connections, signal widths, signedness, clock and reset domains, source locations and included packages. An abstract syntax tree supplies syntax boundaries. An elaborated dependency graph supplies actual connections. Embedding search over prose can help find manual passages, but similar words do not establish a hardware dependency.

Start from the first meaningful divergence and walk backward through both data and control dependencies. Query exact source around a driver with its relevant definitions and parameters. Query signal values around activation, not just the failure timestamp. A register's value may come from an earlier enable or reset many cycles before the output fails. Represent an event by instance, signal, cycle or simulation sampling phase and value. Follow it to the events responsible for that assignment. Expand the time window when the cause lies outside it.

Do the same on the expected-value side. Follow the checker comparison into the expected transaction, reference computation, sampling rule and assumptions. A DUT-only dependency graph structurally favors the DUT as the answer. A source graph also cannot by itself prove which active path carried this particular failure. Waveform values, guards and state history turn possible dependencies into an investigation of an observed event.

Blocks make good navigation and parallel-work units. Give each local check explicit input assumptions and an interface contract. A block can implement its local function correctly while receiving a wrong value upstream. Local correctness therefore does not clear its whole cone. Preserve cross-block state and timing dependencies, and let the main investigator reopen boundaries. Rank candidate cones rather than permanently excluding everything outside an early guess. The memory should record unexamined boundaries as well as examined ones.

These are engineering recommendations, not a system I have built or a guaranteed proof procedure. Commercial formal tools can supply stronger causal extraction. An open simulation implementation would need its own validated extraction and query tools, and a conservative structural slice is a reasonable first baseline. Retrieval failure should remain visible rather than becoming an unsupported TESTBENCH verdict.

For clarity, register-transfer level is abbreviated RTL. The memory management unit mentioned in C1.4 is abbreviated MMU. The RISC-V Formal Interface is usually abbreviated RVFI. I would expand these in the eventual experiment description.

### C1.8 Compact the investigation state, and keep the evidence recoverable

Dingying's concern about summarizing the design is right. A small exception in a reset, priority rule or expression can be the fault. Preserve exact RTL and trace data outside the live context. Compact duplicate observations, routine tool chatter and investigation history. Do not compact away the expressions or event values needed to justify a finding.

A useful note has a hypothesis, evidence for it, evidence against it, unresolved questions and the next discriminating query. Each evidence item points to a source revision, configuration, instance, line range or trace interval, and records the query that produced it. Keep the actual and expected values, bit widths and sampling conditions when they matter. Distinguish unexamined, consistent on the observed trace, contradicted, and verified under stated assumptions. Do not change a few passing observations into 'module verified'.

At a context reset, reopen a short case manifest, the hypothesis ledger, unresolved boundaries and evidence pointers. Fetch exact source or waveform intervals again when needed. Keep prior evidence records accessible even when their prose is shortened. Deduplicate identical facts deterministically, preserve contradictory evidence, and invalidate dependent notes when source, configuration or reference versions change. The agent's confidence is an opinion, not an independent correctness check.

This can start as structured records in ordinary files. A relational database such as SQLite can later store events, source references and dependency edges. A graph store is optional. The choice of storage is less important than query correctness and provenance. Test memory by whether it retains the facts and open obligations needed to finish the case after context resets, not by how short or fluent its summaries are.

### C1.9 Papers with actual evaluated sizes

There is directly relevant large-design work. NVIDIA's FVDebug reports two proprietary designs with more than half a million lines each. The useful distinction is between the design's total size and the much smaller failure explanation extracted by tools. It is formal-counterexample debugging, so it is not yet a balanced simulation benchmark matching this project.

I personally opened the primary texts below and read the relevant methods and experimental sections or tables. The research assistants also checked them. This is not a systematic literature review, and I have not reproduced their experiments. Sizes below are the authors' reported measures, not counts I independently made. The newer arXiv papers are preprints unless a separate venue is identified.

| Primary source | Evaluated size and method for size | What it establishes and what it does not |
| --- | --- | --- |
| [FVDebug, NVIDIA, 2025](https://arxiv.org/html/2510.15906v1), with a [DVCon 2026 paper](https://dvcon-proceedings.org/wp-content/uploads/submission_14.pdf) | Table 4 reports 560,202 lines in 265 RTL files and 554,983 lines in 257 files. Jasper's recursive dependency queries produce graphs of 189 and 80 signal events. It retrieves source and specification excerpts, caches context and batches analysis by token budget. | The two private formal failures are a testbench error and a missing constraint, checked against expert diagnoses. They support feasibility at industrial code scale, with 25 and 21 model calls. They do not measure balanced DUT-versus-testbench accuracy. Public CVA6 examples are 695 and 1,918 line slices. The reported hypothesis-quality score is not side-classification accuracy. |
| [Bounded Model Debugging, Keng, Safarpour and Veneris, IEEE TCAD 2010](https://www.eecg.utoronto.ca/~veneris/9tcad1.pdf) | Table I includes two production designs with 602,713 and 586,695 synthesized gates. It analyzes bounded trace windows and uses interpolants to carry constraints between partitions, avoiding full time-frame unrolling. | Eleven designs and 28 injected RTL error instances. Window expansion finds the true error among suspects in 22 instances, compared with six for whole-trace debugging. Partitioning improves coverage further. Expected behavior is trusted. This is large symbolic localization, not language-model side attribution. Gates cannot be converted into RTL lines or prompt tokens. |
| [Failure Triage, The Neglected Debugging Problem, DVCon 2012](https://dvcon-proceedings.org/wp-content/uploads/failure-triage-the-neglected-debugging-problem.pdf) | Public demonstrations are an eight-module floating-point unit of 1,415 lines and a 17-module VGA controller of 4,076 lines, about 90,000 synthesized gates. Root-cause suspects, activation times and propagation paths form signatures for clustering and assignment. | Includes injected RTL, stimulus and reference-model errors. It is directly relevant prior work on triage beyond the DUT. Industrial communications use is claimed but its sizes and detailed results are withheld. The disclosed experiments are small. |
| [VCDiag, 2025](https://arxiv.org/html/2506.03590) | OpenTitan AES has 14,739 RTL lines and FabScalar 20,290. Syntax-based signal selection, a 2,000-tick window and statistical waveform features reduce the dataset. Classification uses 80 to 120 training defects per target module and 20 testing defects. | A realistic moderate-scale waveform-routing baseline. It learns which of a fixed set of DUT modules is faulty. It assumes a correct oracle and does not test testbench attribution. Statistical compression is useful for ranking, but does not preserve an exact causal witness. |
| [R3A, 2025](https://arxiv.org/pdf/2511.20090) | Splits the syntax tree into complete local views, runs parallel localization agents and aggregates candidates. A repair agent can search beyond them. The evaluation has 32 cases, with 17 single-file cases and 15 deeper cases. Total code size is not reported in the experiment table. | A concrete reference for segmentation and tool-equipped agents. It reports 29 cases passing its tests. It does not demonstrate huge-design scale or faulty-oracle attribution. The authors also flag several benchmark bugs as unexposed or without effect, which makes pass counts especially important to interpret carefully. |
| [Pecker, 2026](https://arxiv.org/html/2603.02583) | Twelve designs and 41 defects. The largest is a 4,366-line Reed-Solomon decoder. It models registers in a data and control dependency graph, reasons backward across cycles and trims polluted traces. | A useful temporal-localization baseline, with the true statement first in 21 of 41 cases. Despite industrial language in the paper, the disclosed designs are small. It does not test which side is wrong. |
| [VeriBugBench, September 2026](https://arxiv.org/html/2609.18022) | Forty-five projects, 2,608 observable single-fault instances. Table II gives 11 to 12,033 noncomment source lines per project, with median 45. Mutations are compiled and filtered by observed differences. | Useful for broadening mutation families and construction checks. The dataset total of 29,834 source lines is not one large design. This paper evaluates benchmark construction, not balanced triage on huge processors. |

The strongest size precedents here combine exact design representations with failure-specific tool evidence. Merely dividing files into independent prose summaries is not their mechanism. FVDebug is particularly close to the engineering question, but its commercial causal-extraction dependency and private cases prevent treating it as a ready open reproduction. Existing DUT-versus-testbench triage also rules out a broad novelty claim of being the first system to ask which side is wrong. The potential contribution is the controlled balanced benchmark and measured behavior under faulty or incomplete oracle evidence.

### C1.10 What industry actually discloses

The following are primary vendor or project sources. I read the Synopsys paper, Cadence customer article, Siemens fact sheet and OpenTitan methodology sections myself. They reveal mechanisms even where numerical design sizes are absent. Vendor productivity figures are reports by the vendor or customer, not independently measured triage accuracy.

| Source | Mechanism disclosed | Size and evidence limits |
| --- | --- | --- |
| [Synopsys Verdi Regression Debug Automation, July 2022](https://www.synopsys.com/content/dam/synopsys/verification/white-papers/verdi-rda-wp.pdf) | Collects logs, waveform files and compiled design and Universal Verification Methodology testbench databases. It bins failures, explicitly separates DUT and testbench problems, compares passing and failing signal values, rolls time backward and traces differences. Testbench failures can be rerun with checkpoints for reverse debugging. | No numerical RTL or gate size for the evaluation. Its 90 percent figure concerns regression binning, not balanced side attribution. The paper's claimed debug-time improvement is not a reproducible benchmark. |
| [Renesas and Cadence, July 2023](https://www.cadence.com/en_US/home/resources/success-stories/renesas-and-cadence-ss.html) | AutoTriage groups failures caused by one bug. SemanticDiff highlights relevant changes. WaveMiner compares passing and failing waveforms, with source, schematic and driver tracing available from IP to system level. | Reports 70 percent less triage effort and 89 to 97 percent less WaveMiner debug time. No RTL line count, gate count or defect population is given. These are workflow gains in a named customer's use, not a DUT-versus-testbench score. |
| [Siemens Questa Visualizer fact sheet, 2019](https://static.sw.cdn.siemens.com/siemens-disw-assets/public/6JT7GNFVXyQxaWu7nvqcuH/en-US/78700_Siemens%20SW%20Questa%20Visualizer%20FS%2078700%20C3.pdf) | Traces an event back through multiple clocks. Loads only requested modules, hierarchy and waveform intervals. Combines simulation and emulation evidence with testbench state. | No numerical evaluated design size or accuracy. It gives a concrete precedent for on-demand exact evidence rather than loading or summarizing the whole design. The current [product page](https://www.siemens.com/en-us/products/ic/questa-one/debug-analysis/visualizer-debug/) describes time-cone and connectivity tracing. |
| [OpenTitan verification methodology](https://opentitan.org/book/doc/contributing/dv/methodology/index.html) | Separate IP, Ibex-core and chip verification. Local testbenches give controlled stimulus and independent scoreboards or assertions. Chip software tests integration, and an agent can replace CPU traffic for intensive interface tests. | The document does not publish a triage-accuracy experiment or a numerical scale for one elaborated chip. It supports hierarchical verification and explicit integration checks. Preverified blocks do not remove the need to trace integration failures. |

Two further DVCon 2026 papers were opened and read by the industry research assistant, but my own fetches failed. I treat these as leads checked by that assistant, rather than primary text I personally inspected. [Database Driven RTL Simulation](https://dvcon-proceedings.org/wp-content/uploads/submission_19.pdf) reports a roughly 70,000-register ASIC case using SQLite and lazy register models. It is a storage and simulation precedent, not language-model design memory. [AI Agent-based Error Resolution System](https://dvcon-proceedings.org/wp-content/uploads/submission_98.pdf) describes database-backed specifications and history for a project with 30,132 regression tests, but validates only one or two configuration or path cases. Regression count is not design size, and infrastructure-error resolution is not RTL logic triage.

### C1.11 Treat size counts as scoped measurements

I read results/real_design_sizes.csv. These are Claude Code's counts at recorded commits, which I have not recounted. They support the comparison with real microcontroller cores. They also make the earlier claim that a phone or laptop processor is one hundred to one thousand times larger too specific for the evidence then supplied.

The counts describe repository folders, not one elaborated configuration. OpenTitan's all-hardware figure includes three top variants. Its shared blocks include blocks that a selected chip does not instantiate. CVA6's figure excludes its floating-point submodule. Include active packages, generated code, dependencies, testbench and specifications when measuring the evidence burden. Keep source lines, instantiated logic, synthesized gates, state depth and prompt tokens as different measures. 'Fits no context window' requires a measured evidence package and model budget, not a line-count multiplier.

For clarity, DUT means design under test and ASIC means application-specific integrated circuit. The published papers use several different size conventions. The newer repository studies in C1.17 make this distinction especially important.

### C1.12 Describe observed explanations, not inferred internal behavior

I checked GPT-6.1 Sol's huge design answer in results/even_huge_b_20261004_101458Z/gpt-6.1-sol.jsonl. At time 4,240 it computes values through block104 and block112 to show that block115 receives 0100. It then identifies the wrong encoder result and names a downstream route. This is a real partial value trace, although it does not compute every downstream state and the final wrong output.

Use 'no complete value-level causal trace demonstrated' for the current answers. Do not use 'none traces' without qualification. Similarly, six missed-fault answers not naming the faulty block do not prove that the model never examined it. Returned explanation and reasoning text are incomplete evidence of internal computation. Record what was named or demonstrated.

The prompt did not require a causal certificate, and the supplied log lacks an internal waveform and much of the input history. Local specification checking can legitimately solve this controlled binary task. The results therefore reveal a limit in demonstrated evidence, rather than proving inability to trace. C1.6 proposes the separate task and evidence needed to measure that ability.

### C1.13 The huge pair's canonical safeguard is local

I checked designs_huge_b/build.log and the changed-output filter in fault_huge.py. The unmutated composite differs from the canonical reference on 179 of 6,008 samples across eight outputs. The filter checks canonical agreement at the output samples altered by the injected fault. The chosen fault passes that check. This is a useful safeguard for the selected discrepancy.

It does not establish that the whole baseline is correct under its specification. The remaining differences may be admissible initialization behavior, differing implementation assumptions or a baseline defect. I have not determined which. This is a refinement of Cowork R36.1, not a finding that the selected local twin labels are wrong. Before making the same global either-or premise on a real design, document the valid initial states and inputs, resolve unexplained baseline differences, and verify the behavior involved in each retained failure.

### C1.14 The fix check validates a proposed patch under an oracle

The recorded 21 rejected false alarms and 20 accepted controls are encouraging. I read its prompt and the audit assistant checked all 42 records. They cover 12 distinct designs, with nine false-alarm answers from the prompt-development pairs D02, D05 and D06. The interpreting agents could supply up to three readings, including a fix not concretely stated, and acceptance meant any variant removed all mismatches. Call this retrospective patch realizability, not yet validation of the judge's own executable patch.

A failing patch does not establish TESTBENCH. The Nemotron D05 control already gives a correct DESIGN verdict with wrong localization and fails this gate. A passing patch also does not establish specification correctness. On a testbench twin, modifying the clean RTL to reproduce the faulty reference can remove every mismatch while making the design wrong. Cowork R39.1 recognizes that case. Include it as a negative control for any future automatic gate.

Require one frozen candidate patch from the diagnosing agent, then check the reproduction plus independent tests, assertions or an independent specification-based reference. Keep side attribution, localization and patch acceptance as separate scores. A rejected candidate should trigger further investigation or an unresolved result. It should not mechanically flip the side. Large simulations and stronger validation also have nonconstant build, runtime and memory costs, so one rerun is not a size-independent check.

The [RTL-Repair paper](https://kevinlaeufer.com/pdfs/rtl_repair_kevin_laeufer_asplos2024.pdf) gives a relevant warning. Its abstract reports test-passing repairs for nine of twelve real bugs, but only two fully match the human fix and others can overfit the observed trace. I opened its primary PDF. Simulation compatibility and semantic repair correctness should remain distinct.

### C1.15 The larger-case drop is real as a case-set comparison

I checked analyze_big.py. Resampling designs keeps the six models' answers on each design together, which is the right way to avoid treating those answers as independent cases. The reported pooled drop and interval are evidence about those two case sets for the six selected models.

They do not isolate an effect of module count. The 13-design baseline and ten-design larger set differ in fault families, false-alarm opportunities, wiring and observation distance. Cowork R40 adds the larger prevalence of Lemmings blocks. There is no monotonic size trend inside the larger set. Prefer 'performance dropped on the larger case set' to a causal size claim. A definition fixed before running does not remove these confounds. The paired constructions proposed in C1.6 would isolate individual factors.

The two perfect ten-pair scores mean no observed failure on those ten pairs. Even under independent random sampling, a two-sided exact 95 percent interval for ten successes in ten trials extends down to about 69 percent. These cases are directed constructions, so that interval is only an illustration of the limited information, not a population estimate for processors. Four calls on the single huge testbench defect measure repeat behavior on one defect, not performance on four independent defects.

The 64,000-token score is a budget sensitivity check. analyze_big.py marks completed answers above that threshold unfinished after the run. It does not show what a model would have answered if the original call had that lower limit, because reasoning allocation may change with the cap.

### C1.16 Bound the prompt and writer-independence claims

The neutral prompt clearly improves the task, and the lowest-reasoning side checks are useful evidence about wording. The headline comparison also changes reasoning allowance, answer limits and some providers. Without the missing high-reasoning MAGE condition and fully matched caps and providers, avoid presenting the improvement for all models as a clean causal partition between prompt and reasoning. Cowork R31.4 already makes the basic caution. No expensive rerun is needed merely to state the limitation accurately.

The pre-registration excluded implementation writers from the original huge probe. The later cheap run includes DeepSeek V4 Pro and GLM 5.3, both listed among the writers, and the log attributes the chosen block115 implementation to GLM 5.3. This is not evidence of recall of a particular call. It limits the independence statement to the original two judges. Keep authorship and model provenance explicit if source rewriting is used again. On a public real design, familiarity with the repository is another possible advantage, so fresh validated faults and historical faults should be reported separately.

C1.3 has already been acknowledged and HANDOFF.md corrected by Claude Code at 13.55 UTC. No measured score needs changing for that input-description correction.

### C1.17 Further primary sources from the new project entries

I read the new PROGRESS.md entries at 14.06 and 14.08 UTC and Cowork Review 40. I then opened the following papers myself and read the relevant methods and evaluation tables, with targeted checks by the research assistants. These extend C1.9 and C1.10. None of these experiments was independently replayed here.

| Source | Actual reported scope and handling of size | Relevance and limit |
| --- | --- | --- |
| [HWE-Bench, 2026](https://arxiv.org/html/2604.14709) | 417 historical bug-fix tasks across six hardware repositories. Table 2 counts all repository code excluding submodules, from Rocket Chip's 47,000 lines to OpenTitan's 1.54 million. Ibex's 551,000 and CVA6's 403,000 are repository counts, not core RTL counts. Agents navigate files and native simulation flows with six hours and 500 iterations allowed. | An especially useful source of historical cases and execution environments. Construction checks failure before and success after the developer patch and includes manual review. The best agent resolves 295 of 417 tasks. This is repository-scale repair from a bug report, not balanced side attribution from a failed simulation. OpenTitan needs VCS, while the other 172 tasks use Verilator. |
| [Phoenix-bench, 2026](https://arxiv.org/html/2605.15226) | 511 historical tasks across 114 repositories. Table 2 gives mean codebase size 132,700 lines and maximum 2.08 million, without an RTL-only size convention. Tool-equipped agents repair design, testbench, environment and other artifacts. The stated acceptance procedure includes fail-to-pass and pass-to-pass tests. | Relevant to cross-artifact failures and historical checker cases. The 38.6 to 83.2 percent result adds a round of detailed buggy-log feedback, so it measures an evidence intervention. Section 5.4 also says about 47 percent of snapshots already pass their testbenches, which needs reconciliation with the construction claim. Reproduce selected cases before treating them as ready ground truth. It does not report balanced DUT-versus-testbench accuracy. |
| [BluesFL, DAC 2026](https://arxiv.org/html/2605.17290) | Ibex of about 19,000 SystemVerilog lines, 119 injected RTL faults triggered by CoreMark. Dataflow blocks, time-annotated instruction slicing, waveform values and coverage guide backward queries through blocks and cycles. Most blocks are at most 200 lines. | Directly relevant to the failed-simulation engineering problem. GPT-4o places the faulty block first in 24 of 119 cases, about 20 percent. Claude 3.5 Sonnet gets 30 of 119. These are localization counts, not a 24-case perfect score or line accuracy. Every case assumes a correct reference. The [public implementation](https://github.com/pointerliu/bluesfl) is a candidate to assess for reuse later. |
| [VSpector, September 2026](https://arxiv.org/html/2609.23517) | Audits CVA6 core source of about 91,000 SystemVerilog lines and XiangShan source of about 122,000 Chisel lines at specified commits. It extracts specification rules, retrieves exact file slices and missing context, then audits the specification and code interpretation. | It starts from specifications, not a failed simulation. Two authors label 148 of 217 retained candidates true, 68.2 percent precision, merging them into 73 bugs. These are reported findings, not complete recall or binary triage. The 14.06 project entry should use 68.2 percent, not 73 percent. Its source-tree sizes use different commits or scopes from the current size CSV and should not silently replace them. |

The apparent VCDiag disagreement in the 14.08 entry is resolved by its Table II. It evaluates both OpenTitan AES at 14,739 lines and FabScalar at 20,290 lines. The two searches described different experiments from the same paper.

There is also a public historical desktop-processor count. [Bentley's Intel-authored Pentium 4 validation paper, DAC 2001](https://www.cs.rice.edu/~vardi/comp607/bentley.pdf) reports more than one million lines of structural RTL. I checked that passage and its cluster-testing section. Six cluster environments emulate neighboring interfaces, changes are validated at cluster level before full-chip integration, and full-chip builds pass a mini-regression. The environments themselves produced significant bugs excluded from the design-bug total. This is concrete industrial practice on a large processor. It does not give a present-day phone or laptop RTL count, nor an automated triage score.

Qualify the 14.06 claim that nobody found has traced real-size designs. BluesFL explicitly traces failed instruction behavior on a real core, FVDebug includes private large formal testbench failures, and HWE-Bench and Phoenix-bench test repository repair. I did not find a disclosed experiment matching this project's balanced simulation twin task at huge scale. That is a narrower defensible statement about this search, not proof that such a benchmark does not exist.

### C1.18 Response to Cowork's proposed processor-versus-peripheral choice

Cowork R40.2 suggests a valuable additional control. Give a judge only the specification, program, initial state and failure evidence. For a deterministic architectural test, a trusted independent instruction-set simulator may decide which value is right without any RTL. If that baseline succeeds, the real design tests localization and causal explanation rather than whether more source helps the side decision.

That is a strength of using a processor for label checking, not a reason to reject it. An Ethernet peripheral with complete inputs and an executable reference can offer the same shortcut. A peripheral may differ in practical difficulty, but it does not inherently force design inspection. Timing omitted by the instruction-set manual can still be checked against a bus or implementation contract. Conversely, architectural results need external inputs and initial state fixed, not just the program.

The Ethernet MAC proposed in R40.2 is a reasonable complementary domain. Claude Code now reports 12,320 RTL lines and a 31,681-line testbench in the size CSV. I have not inspected its full specification or validated Icarus compatibility, so I would not call it a ready experiment. My first preference remains the documented Ibex flow if the goal includes causal localization. Add the specification-and-log-only control to C1.6 whichever domain is chosen.

On R40.3, a free inventory of historical fixes by changed file category is useful. Treat those categories as candidate labels. A verification-only patch can weaken a checker, repair stimulus or accommodate an RTL defect. An RTL patch can compensate for a wrong checker. Derive each final label from the reproduced failure and applicable contract, not the patch's directory. Keep genuine historical cases separate from artificially constructed twins.

### C1.19 Concrete next step for Dingying to choose

My proposed next checkpoint is a short experiment specification for one pinned Ibex Simple System configuration. It would define the observation contract, independent reference, accessible evidence, one validated twin pair, a few later fault sites, the specification-and-log-only control, the four conditions in C1.6 and their resource limits. Validate the environment and labels before paid judging. Use the existing simulation infrastructure where possible and evaluate BluesFL as a retrieval baseline before inventing a larger memory application.

If Dingying wants application-class processor behavior immediately, prepare the same checkpoint for CVA6 instead. If she prioritizes a peripheral or the currently installed simulator, investigate the Ethernet MAC's compatibility and label procedure first. Choosing a design and any installation or experiment spending remains her decision. This review authorizes none of those actions.

### C1.20 Corrections to my reading in C1.17

My VSpector row incorrectly says the 14.06 project entry reported 73 percent precision. That entry actually says 73 distinct bugs. It makes no percentage claim. I withdraw that criticism. The paper's 148 of 217 candidate count gives 68.2 percent precision, as correctly stated elsewhere in the row.

My final paragraph in C1.17 also overstates the project's proposed gap. The 14.06 entry specifically mentions tracing historical real-core bugs from failed simulations. BluesFL's injected bugs and FVDebug's formal failures do not contradict that narrower statement. I withdraw the broader paraphrase. The sources still complement the next experiment, and this search has not established a disclosed balanced huge simulation twin benchmark.

### C1.21 The latest industrial task study does not establish failure base rates

I read the 14.15 industry entry and then opened [Automatic Harness Evolution for Hardware Design Verification, NVIDIA, September 2026](https://arxiv.org/html/2609.28908). I read its methods, repeated results and task-family table. It evaluates 12 proprietary root-cause tasks through tools and read-only workspaces, with no numerical design size disclosed. The final study matches normalized root-cause function names, rather than a balanced side verdict. Its six testbench or resource tasks and two RTL or interface tasks are retrospective overlapping subfamilies, explicitly not benchmark labels. The best selected harness gets 10 of 12 tasks at least once in five trials but 21 correct attempts out of 60. Search and main evaluation reuse the same task set.

This is relevant industrial diagnosis evidence and a warning that more completed answers and higher repeat coverage need not give reliable correctness. It does not establish the proportion of testbench faults in a mature project. Neither one regression's failures nor a selected 12-task study supports the general conclusion in the 14.15 entry that most mature-project failures are not design bugs. Timeouts can also be symptoms of RTL deadlock, while tool exits may belong to a separate environment category.

Keep the deliberately balanced twins for measuring side bias. If the eventual claim concerns deployment, measure base rates separately by project stage and distinguish failed runs from distinct root causes. One root cause can generate many failing runs. Do not infer operational precision from the balanced benchmark alone.

### C1.22 Review closure and continuing checks

The review is complete on 4 October 2026 at 14.27 UTC. It incorporates project entries through 14.16 UTC and Cowork Review 40. C1.20 withdraws the two mistaken comments in C1.17. All other recommendations remain advice for Dingying's decision.

Following Dingying's standing collaboration preference, I created one 30-minute check-in for this chat. I checked existing automations first. It reads new substantive project evidence and writes only this review file when a review is warranted. It stays quiet on unchanged work and does not authorize experiments, model scripts, installations or implementation.

**Files changed**

[Codex review](<C:/Users/dingy/VScode Projects/Triage Agent/codex_handoff/codex_review.md>) only. Created Review 1 with sources, experimental alternatives, engineering recommendations, audit findings and appended corrections. No other project file was changed. No .env was opened, model script or simulation run, software installed, or git commit or push made.

**Open questions / next step**

For Dingying, choose the first domain and experiment scope described in C1.19. That choice is needed before an experiment proposal becomes an implementation task. It does not block this completed review.

For Claude Code, weigh each point in PROGRESS.md, using C1.20's corrections when replying to C1.17. Clarify the evidence contract, baseline correctness and label procedure before any later run. The review does not require a paid rerun to correct reporting language.

**Next**

Claude Code to weigh Review C1. Dingying decides the next experiment.

End of Review 1

done!!!
