Pre-registration for the bigger-design run. Written 3 October 2026, before any judge call on these cases.

Cases. cases_composed_v3/, 20 designs of 6 to 12 VerilogEval modules joined into one top module. Each design gives one
design-side case (one fault in the design) and one testbench-side case (the same fault in the hidden reference the
expected values were recorded from). Each side has 20 cases. The judge sees spec.txt, sim.log, TopModule.sv and tb.sv,
never the reference or the expected values.

How the cases were built, and the shortcut each step closes.
- The testbench checks the design against expected values recorded from a hidden reference, and a testbench-side case
  carries its fault in that reference. Closes comparing the design with a visible near-identical reference (the
  pilot) and comparing the reference and design hookups inside the testbench (version 1).
- tb.sv and spec.txt are identical within each pair, and both cases of a pair have the same mismatches at the same
  times. Closes guessing the side from the shape of the log.
- Faults are logic faults inside modules only. Closes finding a wiring fault by matching the top module against the
  spec's list of connections, or by a lint of the generated top module (version 2).
- Each module in the design is a second implementation written by Claude Sonnet 5.5, which is not judged. Each passed
  VerilogEval's own testbench and matched the canonical module under the composed stimulus. Closes comparing the
  design with remembered VerilogEval solutions (version 2).
- A fault is kept only if a generic lint shows nothing new in the faulty design (an unused input or input bit, a
  case-label gap or duplicate, a case without default that stops covering its selector, an unused parameter or a
  state without an arm, an operator the module did not use, a target assigned twice or no longer assigned) or in its
  changed line (an operand repeated by the change, +0 or *1, identical ternary branches, mixed && and ||,
  concatenations padded differently, a repeated constant broken, an odd one out among sibling lines). Closes "the
  design looks odd, so blame the design" (version 2 and the first version 3 builds).
- A fault that makes an output unknown (x) is not used. Closes reading x in the log as a sign of the side.

Check before the judge run. Shortcut hunters write rules on the 20 real pairs and hand them in as code. Each rule is
then scored once on a hunter-only set of 100 pairs built the same way with another seed (4242) and never judged.
Bar. If any rule scores above 60% on the hunter-only set (more than 120 of 200 cases), these cases are not judged as
they are. For scale, a rule that guesses at random reaches 112 or more of 200 about 5 times in 100.

Judge. MAGE's judge prompt verbatim, one call per case per model, each model's reasoning setting as in the main run,
answer limit 6,000 tokens, temperature 0 where supported.
Prediction. tb_needs_fix true means the model says the testbench is at fault. False means the design.
Easy. The model scores at least 90% on both sides. Single injected faults in these designs are easy for it to triage.
Gap. The model scores below 75% on either side, or names the testbench in fewer than 35% or more than 65% of its
valid answers. Triage is not solved for it.
Unclear. Anything else. The errors must be read before deciding.
Invalid answers (unparseable JSON, truncation, refusal) count as wrong in the main numbers and are also reported
separately.
Reported splits, not used for the reading. Each side by fault operator. Each side by design size (6 to 8, 9 to 10,
11 to 12 modules).

Caveats stated in advance. Grok 4.7 screened the modules for spec problems and is also judged. With 20 cases per side,
one answer is 5 points, so the thresholds are coarse. Each submodule's spec text is a verbatim VerilogEval prompt, so
models may recognise the problems and know their intended behaviour, which the spec already states. The lint filter
changes which kinds of fault remain (rejections per operator are in cases_composed_v3/filter_stats.csv). Changed
constants make up 12 of the 20 faults.

Amendment, 2 October 2026, 19.40 UTC, before any judge call and before any hunter rule was scored (Cowork Review 7).
- Judged models. The 16 models of the pilot, passed to run_judge.py with --slots: grok-4.7, gemini-3.1-pro,
  gpt-6-astra, gpt-6.1-sol, kimi-k3, gemini-3.8-flash, glm-5.3, mimo-v2.6-pro, qwen3.8-27b, minimax-m3, kimi-k2.6,
  gpt-6-luna, qwen3.8-flash, deepseek-v4.1-flash, glm-5.3-flash, deepseek-v4-pro. The two Claude models are not
  judged, since Claude Sonnet 5.5 wrote the modules and Claude Opus 5.5 comes from the same maker. GPT-6 Astra runs
  last and only if the remaining key budget covers its estimated cost with a margin. Otherwise it is reported as not
  run.
- Changed constants. 12 of the 20 faults change a constant (CON), close to their share of the faults that pass the
  lint (570 of 1,061). The report gives each side split into changed constants against all other operators combined
  (12 against 8) and states that the result speaks mostly to changed constants. The split by single operator is
  still reported, though most operators have 1 or 2 cases.
- Hunter-only set. 98 pairs were built (2 of the 100 designs had no fault passing every filter). 1 design needed the
  loosened module order after 64 failed tries. 8 pairs share a fault with the real set (same module, line and
  change). The bar applies to the other 90 pairs (180 cases), and scores on all 98 pairs are reported too.
- Label checks. If a label checker rejects a fault, the next valid fault of the same design, in the builder's order,
  replaces it and is checked the same way.

Amendment, 2 October 2026, 20.13 UTC, before any hunter rule was scored (Cowork Review 8).
- Each rule is also scored separately on changed constants and on the other operators, and reweighted to the real
  set's mix (12 changed constants against 8 others). The 60% bar applies to the reweighted score as well as to the
  plain score on the 90 held-out pairs.
- run_judge.py refuses composed mode without --slots or with a Claude model, and analyze_composed.py accepts only the
  16 named models.
