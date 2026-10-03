DRAFT pre-registration for version 4 of the bigger-design cases. Not fixed yet. Three choices are Sara's and are
marked "Sara's choice". No hunt and no judge call happens before she has made them and this file is fixed.
Drafted 2 October 2026, 23.30 UTC, by Claude Code, from Cowork Reviews 9 to 11.

Why a version 4. Version 3 failed its pre-registered bar. 10 of the 12 hunter rules scored above 60% on the held-out
pairs, the best at 92%. On code from a different implementation pool the best rules fell to 61 to 65%, so most of
their strength came from knowing the clean module texts.

Cases. cases_composed_v4/ (written when this file is fixed), 20 designs of 6 to 12 VerilogEval modules, one
design-side case and one testbench-side case each, built as in version 3 plus the steps below. The judge sees
spec.txt, sim.log, TopModule.sv and tb.sv, never the reference or the expected values.

What version 4 adds, and the shortcut each step closes.
- Changed constants keep the style of the constant they replace (base, digit count, underscores, letter case), and
  the lint also rejects a case left with only its default, case arms all assigning the same value, a comparison
  repeated in a ?: chain, a gap in a run of values among sibling lines, a signal and its inverse in one AND term,
  & and | mixed in one group without parentheses, and a concatenation or compared part-select of the wrong width.
  Closes the marks the version 3 code review listed.
- Decoys (decoys.py). Each design gets 1 to 3 one-line edits in forms common in hand-written code, shared by both
  cases. They swap two signal operands of a commutative operator or a comparison, or write a sized constant in
  another base. Yosys proves each one leaves its module unchanged. Closes "a clean design never shows anything odd".
- Frozen-rule filter. A fault is kept only if the 9 code-only rules of the version 3 hunt (code_1 to code_6, spec_3
  to spec_5) answer the same on both cases of its pair and code_1 finds the same marks in the same blocks. If they
  differ, one decoy in the fault's block is tried on the testbench-side case, and the fault is dropped if none makes
  them agree. Closes every code mark those rules know.
- One fault per module (Cowork R11.2). The real set is the first 20 designs, in build order, with a usable fault in a
  module no earlier design used. 52 designs were needed. In each held-out set no module holds more than a tenth of
  the faults. Closes one module deciding a side's score.

The population this gives (Cowork R11.1). Faults that nine surface detectors cannot see, mostly changed entries in
state tables and lookup tables and other changed constants. In the real set 15 of the 20 faults change a constant,
3 an index, 1 is a negation and 1 a logic operator, each in a different module. The results speak to that kind of
fault, not to typical bugs.

Literal and behavioural tags, fixed before any hunt or judge call (results/tags_v4/). Literal means the
spec states outright the value or rule the changed line encodes (a table row, a listed code, a stated index,
boundary, reset value or gate). Behavioural means the spec gives a function, a formula or prose rules, and finding
the change needs working out what they imply for that line. Claude Code tagged 12 faults literal and 8 behavioural.
A second tagger, an agent that had not seen the spec rule results, tagged the same 20 faults from the same definitions
(Cowork R12.2). They agree on 17 (Cohen's kappa 0.67), and a fault the two disagree on is left out of both halves of
the split, which leaves 12 literal and 5 behavioural pairs. All 3 disagreements were faults where the spec names a
gate or rule. Any further tagging uses this sharper wording for both taggers (Cowork R13.1). A fault is literal when
the spec writes the correct value of the changed token itself (a number, a listed code, a table entry, an index, a
boundary, or the name of the gate when the changed token is that gate's operator). When the changed token is a value
that a named gate, rule or formula produces, the fault is behavioural.

Check before the judge run (Cowork R10.1, R10.4).
- New hunters, not those of version 3, write rules on the 20 version 4 pairs and hand them in as code. They may read
  the build code. They are asked to try the reversed rule "a mark in the block the log points to means testbench"
  (Cowork R10.3).
- Each rule is scored once on two held-out sets built the same way and never judged. The Gemini-pool set (modules
  rewritten by Gemini, seed 7704) gives the bar, since a judge sees each block once and knows nothing of the pool.
  The same-pool set (seed 4404) is reported as an upper bound. Pairs that share a fault with the real set are left
  out (score_rules.py --exclude-faults-of). That leaves 108 Gemini-pool pairs from 109, and 54 same-pool pairs from
  73. On the Gemini-pool set a rule above 60% means more than 129 of 216 cases right. A rule that guesses at random
  reaches that about 2 times in 1,000.
- Bar. A rule fails the check if it scores above 60% on the Gemini-pool set, plain or reweighted to the real set's
  share of changed constants. Which rules count is Sara's choice below.
- The Gemini-pool set holds more negation and index faults than the real set (22 and 16 against 1 and 3), so a rule
  may score higher there than it could on the real set, which makes the bar cautious. Each rule's Gemini-set score is
  also reported per operator, so a failure driven by fault kinds the real set hardly has shows as such (Cowork R13.2).

Sara's choice 1, the route (Cowork R9.4 and R10.2).
- A. One build that keeps every fault. Each fault is tagged literal (it changes a value the spec states outright, so
  reading the spec against the changed line shows it) or behavioural. Every rule is scored a second time with each
  submodule's spec paragraph left empty, and the bar applies to that score, so a rule cannot carry code marks past
  the bar under a spec label (Cowork R12.1). Scores with the spec are reported as baselines, with spec_2 (spec only)
  as the literal baseline, and the judge results are reported for literal and behavioural faults separately. Cowork
  leans to A.
- A2. As A, but the 20 real designs are chosen so that each half has about 10 pairs (Cowork R13.1). Designs are
  taken in build order, and a design is skipped when its fault's half is full or the two taggers disagree on it.
  Every extra fault is tagged by both taggers with the sharper wording before any hunt or judge call. Nothing the
  judges do can change the selection. Costs no API money, only the second tagger's usage and a rebuild.
- B. Keep only behavioural faults. The bar applies to every rule.
- C. Move to less literal specs (a new build).

Sara's choice 2, the stopping rule if version 4 fails the bar (Cowork R10.6).
- Judge version 4 anyway and report the best rule's score as the ceiling a surface reader reaches, or
- move to less literal specs.

Sara's choice 3, the number of pairs and the budget (Cowork R11.4). The key had $10.88 left at about 23.19 UTC. For
the 15 models without GPT-6 Astra, 20 pairs cost about $6.09 to $7.15, 30 pairs $9.13 to $10.73 and 40 pairs $12.18
to $14.30. GPT-6 Astra adds $4.93 to $5.29 at 20 pairs (work/cost_estimate_v4.txt). So 20 pairs fit with a margin,
and more pairs or GPT-6 Astra need a higher key limit.

Judge, prediction and reading. As in prereg_composed.md. MAGE's judge prompt verbatim, one call per case per model,
reasoning settings from the main run, answer limit 6,000 tokens, the 16 named models with GPT-6 Astra last and only
if the budget covers it. Easy, Gap and Unclear as defined there. Invalid answers count as wrong.

Reported splits, not used for the reading. Each side by changed constants against other operators, by operator, by
design size, by module (Cowork R11.2), and, under route A, by literal against behavioural.

Caveats stated in advance. The build uses the version 3 rules, so their 50% on these cases is by construction and
says nothing. Only the new hunt measures what is left. With 20 pairs, one answer moves a side by 5 points. Under
route A the halves are 12 literal and 5 behavioural pairs with 3 left out, so one answer moves the literal half by
about 8 points and the behavioural half by 20, and the behavioural half is too small to read on its own. Under route
A2 each half has about 10 pairs, where one answer moves a half by about 10 points. The tags come from two taggers,
Claude Code and a separate agent, both made by the maker of the module rewriter. They agreed on 17 of 20 (kappa
0.67). Grok 4.7 screened the modules for spec problems and is also judged. Each module's spec is a verbatim
VerilogEval prompt that models may know. This paragraph is brought in line with the route Sara picks before the
file is fixed (Cowork R14.1).
