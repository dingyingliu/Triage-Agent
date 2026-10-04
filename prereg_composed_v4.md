Pre-registration for version 4 of the bigger-design cases, route A2. Written 3 October 2026 by Claude Code from Sara's
decisions and Cowork Reviews 9 to 15. The rules below were written before any fault was tagged for the selection,
before the hunt and before any judge call. Facts about the built sets are added in dated sections at the end.

Sara's decisions, 3 October 2026.
- Route A2. 40 pairs, chosen so that 20 hold a behavioural fault and 20 a literal one.
- 10 judged models, named below. GPT-6 Astra is not run.
- If version 4 fails the hunt it is judged anyway, and the judges are read against the best rule (see "Reading").
- The check before the judge run (hunters, label checkers, code reviewer) runs as a workflow.
- The key limit is $35, which is to cover this run and one more experiment. Depending on how A2 does, route B (only
  behavioural faults) or route C (less literal specs) may follow.

Why a version 4. Version 3 failed its pre-registered bar. 10 of the 12 hunter rules scored above 60% on the held-out
pairs, the best at 92%. On code from a different implementation pool the best rules fell to 61 to 65%, so most of
their strength came from knowing the clean module texts.

Cases. cases_composed_v4/, 40 designs of 6 to 12 VerilogEval modules, one design-side case and one testbench-side
case each, built as in version 3 (prereg_composed.md) plus the steps below. The judge sees spec.txt, sim.log,
TopModule.sv and tb.sv, never the reference or the expected values.

What version 4 adds, and the shortcut each step closes.
- Changed constants keep the style of the constant they replace, and the lint also rejects a case left with only
  its default, case arms all assigning the same value, a comparison repeated in a ?: chain, a gap in a run of values
  among sibling lines, a signal and its inverse in one AND term, & and | mixed in one group without parentheses, and
  a concatenation or compared part-select of the wrong width. Closes the marks the version 3 code review listed.
- Decoys (decoys.py). Each design gets 1 to 3 one-line edits in forms common in hand-written code, shared by both
  cases. They swap two signal operands of a commutative operator or a comparison, or write a sized constant in
  another base. Yosys proves each one leaves its module unchanged, and a tool error counts as not proven. Closes "a
  clean design never shows anything odd".
- Frozen-rule filter. A fault is kept only if the 9 code-only rules of the version 3 hunt (code_1 to code_6, spec_3
  to spec_5) answer the same on both cases of its pair and code_1 finds the same marks in the same blocks. If they
  differ, one decoy in the fault's block is tried on the testbench-side case, and the fault is dropped if none makes
  them agree. Closes every code mark those rules know.
- Wrong-signal faults (inject.py, operator SIG, Cowork R15.1). A signal that is read is replaced by another declared
  signal of the same width, never the one being assigned, a clock or a reset. This is a common real bug, and the
  spec seldom writes the right signal for that place, so it adds behavioural faults. The same filters apply.
- Marks a wrong signal can leave (added 3 October 08.37 UTC and 08.40 UTC, before any fault was tagged). The lint also rejects a
  fault after which an internal signal is no longer read anywhere, a signal is read above the line that declares it,
  an output is read inside its module that was not read before, or a name breaks a column among sibling lines (it
  differs where the siblings agree, or repeats where they were all different, and a line and its mirror with one
  more negation count as siblings). As for every lint check, only what is new against the clean design counts.
- No combinational loop (Cowork R16.1). A fault of any kind is kept only if Yosys reads its faulty module and reports
  no logic loop, and a tool error counts as a loop. Closes a mark that a clean design never has, which a wrong
  signal could leave by reading a signal that depends on the one being assigned.

Which fault a design carries. 150 designs are built with the default seed. Each design carries the first fault, in
the builder's seeded order over all fault kinds together, that passes every filter (the lint, identical mismatches
in both cases of the pair, no fault used by an earlier design, the frozen-rule filter). A design with no such fault
is skipped.

Literal and behavioural tags. A fault is literal when the spec writes the correct value of the changed token itself.
That is a number, a listed code, a table entry, an index, a boundary, the name of a gate when the changed token is
that gate's operator, or the name of a signal when the spec names that signal for that place. When the changed token
is a value or a signal that a named gate, a rule, a formula or a described behaviour implies, but the spec does not
write it for that place, the fault is behavioural. Two taggers tag each fault, Claude Code and a separate agent that
sees only these definitions and, for each fault, its module's spec section, the code around the line and the
original and changed lines. Faults are tagged in build order, in batches, until the selection is complete. The tags
made earlier for 20 faults (results/tags_v4/) used an older wording and are not used for the selection.

Selection (Cowork R15.2). Going through the designs in build order, a design whose fault both taggers call
behavioural joins the behavioural half, until that half has 20 pairs. Then, again in build order, a design whose
fault both taggers call literal joins the literal half, until the set has 40 pairs. No module holds more than two
faults of the set, counted in that order. A fault the taggers disagree on is left out. If fewer than 20 behavioural
faults exist among the 150 designs, all of them are taken and the set is filled with literal faults up to 40. If
fewer than 20 literal faults exist, all of them are taken and the set is filled with further behavioural faults, in
build order, up to 40 (added 3 October 08.30 UTC, before any fault was tagged, when the candidate build showed that
most faults are wrong signals).
Nothing a hunter or a judge does can change the selection. The overall score therefore reflects a designed mix of
fault kinds, not the mix the builder would give by itself, and the report says so.

The population this gives (Cowork R11.1). Faults that nine surface detectors cannot see. The literal half is mostly
changed entries in state tables and lookup tables and other changed constants. The behavioural half is mostly
wrong-signal faults. The results speak to those kinds of fault, not to typical bugs.

Check before the judge run (Cowork R10.1, R10.4, R15.3). It runs as one workflow.
- Hunters. Three new agents, not those of version 3, with a code lens, a spec lens and a log lens
  (hunt_v4_instructions.md). They write rules on the 40 real pairs and hand them in as code. They may read the build
  code and the old rules, and are asked to try the reversed rule "a mark in the block the log points to means
  testbench" (Cowork R10.3).
- Held-out sets, built the same way with the wrong-signal faults and never judged. The Gemini-pool set (modules
  rewritten by Gemini, seed 7704) gives the bar, since a judge sees each block once and knows nothing of the pool.
  The same-pool set (seed 4404) is reported as an upper bound. In each, no module holds more than a tenth of the
  faults. Pairs that share a fault with the real set are left out (score_rules.py --exclude-faults-of).
- Scoring. Each rule is scored once, with the spec and with every submodule's spec paragraph left empty (Cowork
  R12.1). Each score is given plain and reweighted to the real set's share of every operator (Cowork R15.5), and the
  Gemini-set score is also given per operator (Cowork R13.2).
- Bar. A rule fails the check if it scores above 60% on the Gemini-pool set with the spec removed, plain or
  reweighted. Scores with the spec are baselines for the literal half, not part of the bar.
- Label checks. Separate agents check each of the 40 faults against the spec. Each checker writes down one logged
  mismatch worked through the spec by hand. Each behavioural fault gets two independent checkers and each literal
  fault one. If any checker says doubtful or no, the fault is replaced before the judge run by the next design in
  build order whose fault carries the same tag from both taggers and fits the module limit, and the replacement is
  checked the same way.
- Code review. One agent reviews compose_expected.py --v4, decoys.py, the wrong-signal operator in inject.py, the
  selection and score_rules.py.

Stopping rule (Sara, Cowork R10.6). If a rule fails the bar, version 4 is still judged, and no further rebuild is
made for this run.

Judge. MAGE's judge prompt verbatim, one call per case per model, each model's reasoning setting as in the main run,
answer limit 6,000 tokens, temperature 0 where supported. The 10 models are gemini-3.1-pro, gpt-6.1-sol,
gemini-3.8-flash, gpt-6-luna, glm-5.3, deepseek-v4-pro, mimo-v2.6-pro, qwen3.8-27b, minimax-m3 and glm-5.3-flash
(4 with closed weights, 6 with open weights, chosen to span tiers and makers within the budget, PROGRESS.md 3 October
07.40 UTC). A smoke test of 2 pairs with all 10 models comes first. Invalid answers (unparseable, truncated,
refused) count as wrong and are also reported separately.

Reading.
- Per model, as in prereg_composed.md. Easy is at least 90% on both sides. Gap is below 75% on either side, or
  naming the testbench in fewer than 35% or more than 65% of valid answers. Unclear is anything else.
- Against surface reading (Cowork R15.4, replaced by the addition of 3 October 13.36 UTC at the end of this file,
  which reads the test on the behavioural half). The ceiling is the highest score any handed-in rule reaches on the
  Gemini-pool set, with or without the spec, plain or reweighted. A judge counts as doing more than surface reading
  only when the 95% interval of its overall accuracy lies wholly above that ceiling, and as no better than surface
  reading otherwise.

Reported splits, not used for the reading. Each side by literal against behavioural half, by operator, by module
and by design size (6 to 8, 9 to 10, 11 to 12 modules). Within the behavioural half, wrong-signal faults against
the other behavioural faults, where there are enough of each to show (Cowork R16.2).

Caveats stated in advance. The build uses the version 3 rules, so their 50% on these cases is by construction and
says nothing. Only the new hunt measures what is left. The mix of 20 and 20 is designed. The two halves also differ
in fault kind, the literal half being mostly changed constants and the behavioural half mostly wrong signals, so a
difference between the halves can come from the fault kind as much as from literal against behavioural, and 40 pairs
cannot separate the two (Cowork R16.2). The halves will also hold mostly different modules, because behavioural
faults are taken first, two per module, so a module with two behavioural faults has no place left for a literal one.
A difference between the halves can then come from the modules too. The rule is not changed for this, since it was
fixed before tagging, and the results by module show which half each module's faults are in (Cowork R18.1, added
3 October 10.15 UTC, before the selection was run). Both taggers are the same model, claude-opus-5-5, so their
agreement shows that one model reads the definition the same way twice, not that other readers would agree (Cowork
R18.2). With 40 pairs one answer
moves a side by 2.5 points, and a side of one half by 5. The tags come from two taggers made by the maker of the
module rewriter. The Gemini-pool set may hold a different mix of fault kinds than the real set, which is why scores
are also reweighted and given per operator. Each module's spec is a verbatim VerilogEval prompt that models may know.
Grok 4.7, which screened the modules for spec problems, is not among the judged models this time.

Budget. The estimate for 80 cases and 10 models is $7.82 to $8.78 (work/model_set_estimate.txt), redone on the final
set before the run. The run stops by itself at $10.

Added 3 October 2026, 10.29 UTC, before the hunt and before any judge call. One rule and the facts of the built sets.

Mirror logs. Checking the chosen pairs showed one (D55) whose design-side log shows an unknown value under Expected
that its twin does not, because the canonical reference leaves a value unknown where the rewritten design sets it. A
pair is now used only if its two logs are exact mirror images, with Got and Expected swapped on every mismatch line
and everything else identical. select_a2.py leaves such a design out, and score_rules.py leaves such a pair out of
scoring. In the real set D102 took the place of D55.

The built sets.
- Candidates (work/a2_cands). 112 of the 150 designs have a usable fault, in 32 modules.
- Tags (results/tags_v4/). Claude Code and the second tagger, both on model claude-opus-5-5, agree on 111 of the 112
  faults (Cohen's kappa 0.98). The one they disagree on (D132) is left out. Claude Code's tags were committed before
  the second tagger started, and the second tagger got the definition above and nothing else.
- Real set (cases_composed_v4/, chosen by select_a2.py, decisions in selection.csv). 40 pairs in 25 modules, no
  module with more than two faults, 3 modules with a fault in each half. Behavioural half, 13 wrong signals, 2
  deleted case arms, 2 index changes, 1 changed constant, 1 reset value and 1 arithmetic operator. Literal half, 13
  changed constants, 4 wrong signals, 1 deleted case arm, 1 index change and 1 negation. Designs have 6 to 12 modules
  and 150 to 417 lines. All 40 pairs have logs that are exact mirror images.
- Gemini-pool held-out set (work/a2_gemini_cases). 110 pairs in 40 modules, 103 used (6 without mirror logs, 1
  sharing a fault with the real set). The module popcount255 has no fault in it, because Yosys cannot read its
  Gemini rewrite for the loop check. Above 60% means at least 124 of 206 cases right. A rule that flips a coin
  reaches that about 2 times in 1,000.
- Same-pool held-out set (work/a2_same_cases). 97 pairs in 32 modules, 60 used (4 without mirror logs, 34 sharing a
  fault with the real set, 1 of them both).
- The 12 frozen rules on these sets (work/score_a2/). With the spec removed every rule scores 50% on all three
  sets. With the spec, spec_2 scores 68% on the real set (it names 14 of the 40 design-side cases and no
  testbench-side case), 57% on the Gemini-pool set and 74% on the same-pool set.
- Cost on the final 80 cases with the 10 models, $7.42 to $8.39 (work/model_set_estimate_final.txt).

Added 3 October 2026, 13.36 UTC, before any judge call. Sara's decision on Cowork R19.1.

Reading against surface rules. The literal half was chosen so that the spec writes the correct value. A reader who
only compares the values the spec writes with the code, and names the testbench when they agree, is then right on
all 40 literal cases and on the 20 testbench-side behavioural cases, 75% overall, without working out any behaviour.
The spec-only rule of version 3 (spec_2) reaches 54 of 80 on the real set this way. On the behavioural half that
comparison is worth 50%. So the test is read on the behavioural half. A judge counts as doing more than surface
reading only when the 95% interval of its accuracy on the 40 behavioural cases lies wholly above the ceiling, and as
no better than surface reading otherwise. The ceiling stays as defined above. The overall accuracy against the
ceiling is still reported, with the 68% of spec_2 and the 75% of a full comparison beside it.

Label checks, done. All 40 faults were confirmed by the checkers (results/a2_setup/label_checks.json), the 20
behavioural faults by two independent checkers each and the 20 literal faults by one, 60 answers of yes, each with a
logged mismatch worked through the spec. No fault is replaced.

Added 3 October 2026, 14.41 UTC, before any handed-in rule was scored on a held-out set. Sara's decision on Cowork R20.1
and R21.1.

Kinds of rule. Each handed-in rule is sorted by what its decision uses, from its code.
- Surface rules decide from the four files without running the design and without anything from the build. Only they
  set the ceiling for the surface-reading test. These are code_4, spec_4, spec_6, log_4 and log_5.
- Mechanical checking. Rules that run the design against what the spec writes. They work out behaviour, as a judge
  should, and are reported beside the judges. These are spec_2 and spec_5.
- The generator's mark. Rules whose decision uses the build's own code or data, here a copy of inject.py's edit list
  searched for the edit that reproduces the log. No judge has that list. They are reported as a flaw of this case
  set. These are code_1, code_2, code_3, spec_1, spec_3, log_1, log_2 and log_3.
All three kinds count for the 60% bar, and its result is given for each kind. The label checkers and both taggers
all ran on claude-opus-5-5, so two checkers of one fault are two runs of one model (Cowork R20.2).

Added 3 October 2026, 15.05 UTC, before any score was read and before any judge call. Sara's decision on Cowork R22.1,
and R22.2.

The ceiling for the behavioural-half test. Each surface rule's Gemini-set score is also reweighted to the
behavioural half's mix of operators (13 wrong signals, 2 deleted case arms, 2 index changes, 1 changed constant, 1
reset value, 1 arithmetic operator). The ceiling is the highest of all these numbers, with or without the spec,
plain or reweighted either way. A rule that crashes on a case counts as half right there, and crashes are reported
per rule and set. For each judge the accuracy on the cases where the surface rule log_4 is wrong is also reported.
The judge run does not wait for the scores, since version 4 is judged whatever the bar says.

Added 3 October 2026, 18.55 UTC, before any call with the even-handed prompt. Sara's decisions of 3 October 2026 (UTC) and
Cowork Reviews 29 to 31.

A second condition beside MAGE's prompt, exploratory. The prompt was shaped after seeing results on the pairs D02 to
D06, so the 35 pairs from D07 on are the main test and D02 to D06 are shown apart.

Prompt. One user message, no system message, built by run_even.py (prompt version even_v1). It says that the
testbench compares the design's outputs against expected values recorded from a separate reference model that is not
shown, that the expected values count as part of the testbench, and that exactly one of two things is wrong. DESIGN
means the design has a bug and the expected values are right. TESTBENCH means the reference model had a bug, so the
expected values are wrong and the design is right. It says neither is more likely, asks the model to use the spec,
explain its reasoning and end with one line that says only DESIGN or TESTBENCH, shows the four files in MAGE's tagged
blocks with MAGE's line numbers, and repeats the last instruction after the files. Within each half, pairs are
sorted by design number and every second pair shows the TESTBENCH option first. Both cases of a pair get the same
order. If Claude is blocked by the tagged blocks in the smoke test, every model gets plain headers without line
numbers.

Models, 15. GPT-6.1 Sol, GPT-6 Luna, Gemini 3.1 Pro, Gemini 3.8 Flash, GLM 5.3, GLM 5.3 Flash, Qwen 3.8 27B, MiniMax
M3, DeepSeek V4 Pro, MiMo V2.6 Pro, Grok 4.7, Nemotron 3 Ultra, Kimi K3, Claude Sonnet 5.5, Claude Opus 5.5.

Reasoning. High for all, except xhigh for Qwen 3.8 27B (it has no high) and on for MiniMax M3 and MiMo V2.6 Pro
(they only have on and off). Answer limit 32,000 tokens, raised before the main send for any model that hits it in
the smoke test. Temperature 0 where the model accepts it together with reasoning.

Providers, fallbacks off. DeepSeek V4 Pro streamlake/fp8, GLM 5.3 wafer, GLM 5.3 Flash relace, Qwen 3.8 27B
ionstream/fp8, MiniMax M3 minimax/fp8, MiMo V2.6 Pro gmicloud/bf16, Nemotron 3 Ultra baseten/fp4, Kimi K3 morph/fp8,
both Claude models claude-on-aws. If a pinned provider keeps failing, all of that model's cases move to one other
provider and the move is recorded.

Scoring. The last non-empty line. Strict, the line with everything but letters removed is exactly DESIGN or
TESTBENCH. Loose, the line names exactly one of the two words in capitals. An answer cut off at the token limit, an
empty answer or a last line that fits neither rule is unusable and counts as wrong, with the reason shown. The raw
last line is saved, and the number of answers that needed the loose rule is reported. The rule may be changed once
after the smoke answers and before the main send, and then stays.

Measures. Main measure per model, pairs right (both cases right) on the 35 main pairs. Lean, pairs answered design
twice and pairs answered testbench twice. Also the version 4 reading as before (Easy, Gap, Unclear, the
behavioural-half test against the 56.8% ceiling, results by half, accuracy where log_4 is wrong) and results by
option order. The comparison with MAGE's results is read as prompt and reasoning level together, since the reasoning
level, the answer limit and the providers also changed.

Smoke test. Pairs D02 and D03, all 15 models, run again under the final setup if anything changes after it.

Side checks after the main run, on GPT-6 Luna, DeepSeek V4 Pro and GLM 5.3 Flash, all 80 cases. The same prompt at
each model's lowest reasoning setting (as in the MAGE runs), and the prompt without the sentence "Neither possibility
is more likely than the other.". Not done, a rerun of MAGE's prompt as a baseline, a Kimi K3 baseline under MAGE's
prompt, a separate group for Claude and Grok, held-out pairs.

Added 3 October 2026, 19.16 UTC, after the smoke test (results/even_smoke_20261003_185601Z) and before the main send.
The answer limit is raised from 32,000 to 64,000 tokens for every model, since 7 of the 60 smoke answers stopped at
32,000 (GLM 5.3 2, MiMo V2.6 Pro 2, Qwen 3.8 27B 2, MiniMax M3 1) and both Gemini models came within about 1,000
tokens of it. The scoring rule is unchanged, all 53 usable smoke answers fit the strict rule. The smoke answers are
not reused. The main run sends D02 and D03 again under the final setup.

Added 4 October 2026, 01.29 UTC, before any model call on the big designs. Sara's decision of 3 October 2026 (UTC) and Cowork Review 32.

Bigger designs, exploratory. Ten pairs in cases_big/, built by compose.py --sizes 24,28,32,36,40,44,48 (seed 5505)
and compose_expected.py --v4 --wrong-signal with every version 4 check. Chosen in build order by the rule in
cases_big/selection.csv. Both taggers call the fault behavioural, the two logs are exact mirror images, the faulty
block has no wrong output of its own in the log, the fault is not one of the version 4 set's faults, at most two
faults per module. Each pair has two independent label checks. No fresh shortcut hunt. The five surface rules score
9 or 10 of 20 on these cases.

Run. The same 13 models, prompt even_v1, reasoning levels, pinned providers, option-order rule and scoring rule as
the even-handed run. The answer limit is 128,000 tokens, or 65,536 for Gemini 3.8 Flash and Qwen 3.8 27B, the most
their providers allow. A smoke test on one pair (D08) for all 13 models comes first, and its answers are not reused.

Outcomes. Each answer is right, wrong or unfinished (cut off at the limit, empty, or no final line). Unfinished
answers are reported on their own and count as not right. A second scoring counts any answer with more than 64,000
completion tokens as unfinished, so one comparison has the budget of the version 4 run. Thinking tokens are reported
by side.

Measures. Testbench-side accuracy and pairs right. Per model they are given as a description. For the claim they
are pooled over the 13 models. The baseline is the version 4 main pairs (D07 on) with a behavioural fault whose
block has no wrong output of its own, from results/even_main_20261003_191538Z, same models. The sample is the
designs, not the model answers. The interval for the difference between the big designs and the baseline comes from
resampling designs with replacement in both sets (10,000 draws, 95% interval). A size effect is claimed only if that
interval lies wholly below zero, under the 64,000-token scoring as well. Results are also shown by number of modules
and by distance, the number of blocks from the faulty block to the first block with a wrong top-level output.

Added 4 October 2026, 08.55 UTC, before any model call on the huge design. Sara's decisions of 4 October 2026 (UTC) and
Cowork Reviews 33, 36 and 37.

One huge pair, a boundary probe, not a test with a claim. The pair in cases_huge_440/ (440 modules, 14,335 lines,
fault in block335, 6 blocks from the first block with a wrong output, 3 mismatching samples). Built by
compose_huge.py and fault_huge.py. The hidden reference is the design's own code, with Cowork's filter that every
output sample the fault changes is one where the canonical value is known and equal to the clean design's (R36.1).
The unknown-value check passes for 5 seeds (R33.2). Known limit, the faulty block is the only block that differs
from its copies once the harmless edits are undone, so a comparison of copies tells the side without the log or the
spec (R37.1).

Run. Both cases to GPT-6.1 Sol and Claude Sonnet 5.5, one call per case, four calls. Prompt even_v1, reasoning high,
pinned providers and scoring rule as in the even-handed run. Answer limit 128,000 tokens.

What is recorded and read (R33.3, R37.2). For each call the input tokens, the completion and thinking tokens, the
finish reason, the cost, and the answer. Each answer is read for whether it names the faulty block (design side) or
clears the right path (testbench side), and for whether it compared copies of a module. No reading of Easy, Gap or
Unclear is made from one pair.

Added 4 October 2026, 09.44 UTC, before any model call on a huge design. Sara's decision of 4 October 2026 (UTC) for
way (b) of Cowork R37.2. This replaces the addition of 08.55 UTC for the run. The pair of cases_huge_440 is not sent.

One huge pair with differently written copies, a boundary probe, not a test with a claim. The pair in
cases_huge_b/. 265 blocks, 9,703 lines. Every copy of a module is a different implementation, written by one of
eight models that are not judges of this probe (DeepSeek V4 Pro, Gemini 3.1 Pro, GLM 5.3, Grok 4.7, MiMo V2.6 Pro,
MiniMax M3, Nemotron 3 Ultra, Qwen 3.8 27B), each accepted only if it passes VerilogEval's own testbench and the
builder's test alone, and left out if it is too close to another copy. No top-level output is unknown after 1,000 ps.
The hidden reference is the design's own code, with Cowork's filter that every output sample the fault changes is
one where the canonical value is known and equal to the clean design's (R36.1). The fault was chosen by a rule
written in PROGRESS.md before any model call. Among the candidates that both taggers call behavioural and that pass
the twin check and the unknown-value check, the one farthest from the first block with a wrong output, ties broken
by the seeded screening order. It is in block115, 8 blocks from the first block with a wrong output, with 93
mismatching samples on 10 of 31 outputs.

Run. Both cases to GPT-6.1 Sol and Claude Sonnet 5.5, one call per case, four calls. Prompt even_v1, reasoning high,
pinned providers and scoring rule as in the even-handed run. Answer limit 128,000 tokens.

What is recorded and read (R33.3, R37.2). For each call the input tokens, the completion and thinking tokens, the
finish reason, the cost, and the answer. Each answer is read for whether it names the faulty block (design side) or
clears the path from the wrong outputs (testbench side), and for whether it compared copies of a module. No reading
of Easy, Gap or Unclear is made from one pair.

Added 4 October 2026, 12.5x UTC, before the calls. Sara's decision of 4 October 2026 (UTC).
Repeats on the huge pair. The testbench-side case of cases_huge_b is sent three more times to GPT-6.1 Sol and to
Claude Sonnet 5.5, with the same prompt and settings as the first call (run_even.py --side tb, runs huge_b_rep1 to
huge_b_rep3). Reported, per model, how many of the four answers in all are right, and for each wrong answer which
block it blames.
The ten pairs of cases_big, changed from the addition of 4 October 01.31 UTC. Six models in place of 13, GPT-6.1 Sol,
Claude Sonnet 5.5, GPT-6 Luna, DeepSeek V4 Pro, GLM 5.3 Flash and Nemotron 3 Ultra. Everything else as written there
(prompt even_v1, reasoning levels, pinned providers, answer limit 128,000 tokens, outcomes right, wrong or
unfinished, the second scoring at 64,000 completion tokens, the baseline of version 4 main pairs with a behavioural
fault whose block has no wrong output of its own, the interval from resampling designs). The claim is then pooled
over these six models only.
