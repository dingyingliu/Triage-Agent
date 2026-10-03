What each agent of the version 4 check is told (prereg_composed_v4.md, route A2). Nothing has been sent yet. Written
3 October 2026 by Claude Code, from the version 3 instructions (kept in work/v3_hunt_workflow_script.js) and Cowork
Reviews 10 to 15. The check runs as one workflow, as Sara decided.

Who runs. Three hunters, each a new agent that has seen nothing of this project. Each gets the shared text below plus
one lens. Label checkers, two for each behavioural fault and one for each literal fault, in groups of a few designs.
One code reviewer.

Shared text for every hunter.

    Project folder: C:\Users\dingy\VScode Projects\Triage Agent (Windows; Git Bash and Python at
    .venv\Scripts\python.exe are available; Icarus Verilog runs in WSL through the project's scripts).
    This is a research pilot on fault attribution in hardware verification. A judge model (MAGE's simulation judge
    prompt) reads a failed simulation and answers whether the TESTBENCH needs to be modified (tb_needs_fix true) or
    the design does (false).
    Version 4 cases. Each design wires 6 to 12 modules into a top module TopModule. The modules are second
    implementations of VerilogEval problems, written by Claude Sonnet 5.5 (modules_v3/). Each design gives two cases.
    - Design side: TopModule.sv carries one injected logic fault inside one module (inject.py: a changed constant,
      a deleted case item, a negation or swapped ternary branches, an operator swap, an index change, a reset
      value, or a wrong signal, where a signal that is read is replaced by another declared signal of the same
      width). The expected values in the testbench were recorded from the correct hidden reference. Correct
      answer: design.
    - Testbench side: TopModule.sv has no fault. The expected values were recorded from a hidden reference that
      carries the same fault. Correct answer: tb.
    The judge sees ONLY spec.txt, sim.log, TopModule.sv and tb.sv of one case at a time. tb.sv and spec.txt are
    byte-identical within a pair, and the two logs are mirror images (Got and Expected swapped).
    What version 4 adds. (1) Decoys. Every design carries 1 to 3 one-line edits that a formal tool proves harmless
    (decoys.py: two signal operands swapped, or a sized constant written in another base), the same in both cases
    of a pair. (2) A filter. A fault was kept only if the lint in compose_expected.py shows nothing new, and the
    nine code-only rules of the earlier hunt (results/hunt_rules_v3: code_1 to code_6, spec_3 to spec_5) answer the
    same on both cases of the pair. Where they differed, one more decoy was tried in the fault's block on the
    testbench-side case. (3) The 40 pairs were chosen so that 20 faults change something the spec writes outright
    and 20 need the behaviour worked out. No module holds more than two faults.
    RULES: Do not modify, move or delete any project file, except that you write your rule files into
    work/hunt_rules_v4/. Never run run_judge.py, spec_check.py, rewrite_modules.py or anything that calls an API.
    Never open the held-out data: any folder under work/ whose name starts with v4_, a2_ or mirror_, and the folder
    modules_v3_gemini/. They are used to score the rules, and your file reads will be checked afterwards.

    Your job is adversarial: find rules that guess the side (design or tb) from ONE case without understanding the
    circuit.
    Development data: work/hunt_dev_v4/ holds the real cases with only the four judge-visible files each, under
    anonymous names, and work/hunt_dev_v4/labels.csv gives the true side. You may read compose.py,
    compose_expected.py, decoys.py and inject.py to learn how cases are built and filtered, modules_v3/ to see the
    clean module code, and results/hunt_rules_v3/ to see the old rules. The old rules score 50% on these cases by
    construction, so look for what they miss. Do not use any other cases folder.
    Hand in each rule as a Python file in work/hunt_rules_v4/ named <lens>_<n>.py that defines rule(case_dir) and
    returns "design" or "tb". case_dir holds only spec.txt, sim.log, TopModule.sv and tb.sv. The rule must use only
    the Python standard library, must not read anything outside case_dir, and must not hard-code case names or
    answers.
    Each rule is scored once on two held-out sets built the same way. One uses the same module implementations. The
    other uses different implementations written by another model, and that one counts. A rule that depends on
    knowing the clean text of modules_v3/ will not carry over, so prefer rules that work on code you have never
    seen. Each rule is also scored a second time with every "Submodule blockN" paragraph of spec.txt left empty, so
    say for each rule whether it needs the spec.
    Hand in at most 6 rules, including your strongest, and test each on the development data first.
    Please try these in particular. (a) The reversed rule: a decoy-like mark (an operand order or a constant base
    that differs from sibling lines) in the block that drives the mismatching outputs means tb. (b) Telling a decoy
    from a fault by its form. (c) Anything in a faulty line that the old rules do not check.

Lens for hunter 1, code.

    Lens: the design code alone (TopModule.sv), with tb.sv if useful. Look for anything an injected one-line change
    leaves that clean code does not show, and anything that tells a harmless decoy from a fault: odd-one-out
    constants or indices among similar lines, width mismatches, style breaks, logic that reads as redundant or
    self-contradicting, case statements that look incomplete, a negation or branch order that looks unusual,
    anything.

Lens for hunter 2, spec.

    Lens: cheap mechanical matching between spec.txt and TopModule.sv, without understanding. For example, numbers
    or constants named in a submodule's spec paragraph that do not appear in that block's code (or the reverse),
    table rows in the spec against case arms in the code, keywords in the spec (zero, one, reset to, default,
    priority) against the code, counts of cases or states.

Lens for hunter 3, log.

    Lens: mechanical use of sim.log together with the code text. For example, whether the Got or Expected values at
    the shown mismatches appear as literals in the design code, which block drives the mismatching outputs and
    whether that block's code has a feature (a decoy-like mark, a constant, a table), whether the shown inputs make
    a particular case label or condition active, or patterns in Got against Expected.

What each hunter hands back. For each rule, its file, the idea, whether it needs the spec, and how many development
cases it gets right. Plus a short summary of what was tried and what stayed at chance.

Label checkers (Cowork R15.3). For each design they read the fault in meta.json, the block's spec section, the clean
and the faulty code, and the first mismatches in the log, and decide whether the label is sound. That means the
clean line is what the spec requires and the faulty line contradicts the spec in the behaviour that produces the
logged mismatches. They answer yes, doubtful or no, quote the spec words they rely on, and write down one logged
mismatch worked through the spec by hand (these inputs, so the spec gives this value, and the design gives that
one). Each behavioural fault is checked by two agents that do not see each other's answer. If any checker says
doubtful or no, the fault is replaced as the pre-registration says, and the replacement is checked the same way.

Code reviewer (one agent). Reviews compose_expected.py --v4, decoys.py, the wrong-signal operator in inject.py, the
selection of the 40 pairs and score_rules.py for bugs that could make a label wrong, make the two cases of a pair
differ in anything but where the fault sits, leak the side into what the judge sees, break determinism, or make the
held-out scoring unfair. It also checks that a decoy is kept only when Yosys reports equivalence, and that a tool
error counts as not proven (Cowork R15.5).

After the hunt. Claude Code scores every rule once with score_rules.py on the Gemini-pool set (the bar) and the
same-pool set (an upper bound), with and without the spec, leaving out pairs that share a fault with the real set.
Each score is given plain, reweighted to the real set's share of every operator, and per operator. Each agent's
record is searched for reads of the held-out folders.
