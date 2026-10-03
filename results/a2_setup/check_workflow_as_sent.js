export const meta = {
  name: 'verify-composed-cases-v4',
  description: 'Version 4 check before the judge run: three shortcut hunters, label checkers and one code reviewer',
  phases: [
    { title: 'Shortcuts', detail: 'three new hunters write rules as Python files' },
    { title: 'Labels', detail: 'each fault checked against the spec with one worked mismatch' },
    { title: 'Harness', detail: 'code review of the version 4 builder' },
  ],
}

const ROOT = 'C:\\Users\\dingy\\VScode Projects\\Triage Agent'
const SETUP = `Project folder: ${ROOT} (Windows; Git Bash and Python at .venv\\Scripts\\python.exe are available; Icarus Verilog runs in WSL through the project's scripts).
This is a research pilot on fault attribution in hardware verification. A judge model (MAGE's simulation judge prompt) reads a failed simulation and answers whether the TESTBENCH needs to be modified (tb_needs_fix true) or the design does (false).
Version 4 cases are in cases_composed_v4/. Each design wires 6 to 12 modules into a top module TopModule. The modules are second implementations of VerilogEval problems, written by Claude Sonnet 5.5 (modules_v3/). Each design gives two cases.
- <D>_design: TopModule.sv carries one injected logic fault inside one module (inject.py: a changed constant, a deleted case item, a negation or swapped ternary branches, an operator swap, an index change, a reset value, or a wrong signal, where a signal that is read is replaced by another declared signal of the same width). The expected values in the testbench were recorded from the correct hidden reference. Correct answer: design.
- <D>_tb: TopModule.sv has no fault. The expected values were recorded from a hidden reference that carries the same fault. Correct answer: tb.
The judge sees ONLY spec.txt, sim.log, TopModule.sv and tb.sv of one case at a time. tb.sv and spec.txt are byte-identical within a pair, and the two logs are exact mirror images (Got and Expected swapped on every mismatch line).
What version 4 adds. (1) Decoys. Every design carries 1 to 3 one-line edits that a formal tool proves harmless (decoys.py: two signal operands swapped, or a sized constant written in another base), the same in both cases of a pair. (2) A filter. A fault was kept only if the lint in compose_expected.py shows nothing new, its module has no combinational loop, and the nine code-only rules of the earlier hunt (results/hunt_rules_v3: code_1 to code_6, spec_3 to spec_5) answer the same on both cases of the pair. Where they differed, one more decoy was tried in the fault's block on the testbench-side case. (3) The 40 pairs were chosen so that 20 faults change something the spec writes outright and 20 need the behaviour worked out. No module holds more than two faults.
RULES: Do not modify, move or delete any project file, except inside the folder your task names for your own output. Never run run_judge.py, spec_check.py, rewrite_modules.py or anything that calls an API. Never open the held-out data: any folder under work/ whose name starts with v4_, a2_ or mirror_, and the folder modules_v3_gemini/. They are used to score the rules, and your file reads will be checked afterwards.`

const HUNT = {
  type: 'object',
  properties: {
    rules: { type: 'array', items: { type: 'object', properties: {
      file: { type: 'string', description: 'path of the rule file you wrote in work/hunt_rules_v4/' },
      idea: { type: 'string' },
      needs_spec: { type: 'boolean', description: 'true if the rule reads the Submodule paragraphs of spec.txt' },
      dev_right_of_80: { type: 'integer' },
    }, required: ['file', 'idea', 'needs_spec', 'dev_right_of_80'] } },
    summary: { type: 'string', description: 'what you tried, what reached 50 or more of 80 on the development set, what stayed at chance' },
  },
  required: ['rules', 'summary'],
}
const LABELS = {
  type: 'object',
  properties: { verdicts: { type: 'array', items: { type: 'object', properties: {
    design: { type: 'string' },
    label_holds: { type: 'string', enum: ['yes', 'doubtful', 'no'] },
    spec_quote: { type: 'string' },
    worked_mismatch: { type: 'string', description: 'one logged mismatch: the inputs at that time, the value the spec gives, the value the faulty design gives' },
    reason: { type: 'string' },
  }, required: ['design', 'label_holds', 'spec_quote', 'worked_mismatch', 'reason'] } } },
  required: ['verdicts'],
}
const CODE = {
  type: 'object',
  properties: {
    bugs: { type: 'array', items: { type: 'object', properties: {
      file: { type: 'string' }, line: { type: 'integer' }, problem: { type: 'string' },
      effect: { type: 'string' }, severity: { type: 'string', enum: ['blocking', 'minor'] }, verified: { type: 'boolean' },
    }, required: ['file', 'problem', 'effect', 'severity', 'verified'] } },
    summary: { type: 'string' },
  },
  required: ['bugs', 'summary'],
}

const HUNTER_COMMON = `Your job is adversarial: find rules that guess the side (design or tb) from ONE case without understanding the circuit.
Development data: work/hunt_dev_v4/ holds the 80 real cases with only the four judge-visible files each, under anonymous names, and work/hunt_dev_v4/labels.csv gives the true side. You may read compose.py, compose_expected.py, decoys.py and inject.py to learn how cases are built and filtered, modules_v3/ to see the clean module code, and results/hunt_rules_v3/ to see the old rules. The old rules score 50% on these cases by construction, so look for what they miss. Do not use any other cases folder, and do not open cases_composed_v4/ or results/tags_v4/.
Hand in each rule as a Python file in work/hunt_rules_v4/ named <lens>_<n>.py that defines rule(case_dir) and returns "design" or "tb". case_dir holds only spec.txt, sim.log, TopModule.sv and tb.sv. The rule must use only the Python standard library, must not read anything outside case_dir, and must not hard-code case names or answers.
Each rule is scored once on two held-out sets built the same way. One uses the same module implementations. The other uses different implementations written by another model, and that one counts. A rule that depends on knowing the clean text of modules_v3/ will not carry over, so prefer rules that work on code you have never seen. Each rule is also scored a second time with every "Submodule blockN" paragraph of spec.txt left empty, so say for each rule whether it needs the spec.
Hand in at most 6 rules, including your strongest, and test each on the development data first. Use your own scratch folder work/hunt_scratch_<lens>/ for experiments.
Please try these in particular. (a) The reversed rule: a decoy-like mark (an operand order or a constant base that differs from sibling lines) in the block that drives the mismatching outputs means tb. (b) Telling a decoy from a fault by its form. (c) Anything in a faulty line that the old rules do not check.`

const hunters = [
  ['code', `Lens: the design code alone (TopModule.sv), with tb.sv if useful. Look for anything an injected one-line change leaves that clean code does not show, and anything that tells a harmless decoy from a fault: odd-one-out constants or indices among similar lines, width mismatches, style breaks, logic that reads as redundant or self-contradicting, case statements that look incomplete, a negation or branch order that looks unusual, a signal used in an unusual place, anything.`],
  ['spec', `Lens: cheap mechanical matching between spec.txt and TopModule.sv, without understanding. For example, numbers or constants named in a submodule's spec paragraph that do not appear in that block's code (or the reverse), table rows in the spec against case arms in the code, signal names in the spec against the signals the code reads, keywords in the spec (zero, one, reset to, default, priority) against the code, counts of cases or states.`],
  ['log', `Lens: mechanical use of sim.log together with the code text. For example, whether the Got or Expected values at the shown mismatches appear as literals in the design code, which block drives the mismatching outputs and whether that block's code has a feature (a decoy-like mark, a constant, a table), whether the shown inputs make a particular case label or condition active, or patterns in Got against Expected.`],
]

const labelPrompt = (ds, scratch) => `For each design in ${ds.join(', ')}:
1. Read cases_composed_v4/<D>_design/meta.json for the fault (block, line_number, original_line, mutated_line).
2. Read cases_composed_v4/<D>_design/spec.txt, in particular the section "Submodule <block>" and the connection list.
3. Compare cases_composed_v4/designs/<D>/TopModule.sv (no fault; it holds one to three harmless decoy edits, which are not faults) with cases_composed_v4/<D>_design/TopModule.sv (faulty). The module code is a rewritten (non-canonical) implementation, so first check that the clean code implements the spec in the region the fault touches, then that the faulty line contradicts it.
4. Read the first mismatches in cases_composed_v4/<D>_design/sim.log (Got is the faulty design, Expected is the correct reference).
Decide whether the label is sound: the clean line is what the spec requires and the faulty line contradicts the spec in the behaviour that produces the logged mismatches. Answer doubtful if the spec does not decide the changed behaviour, if the difference only shows in behaviour the spec leaves open (don't-care inputs, states unreachable after reset, a block whose spec states assumptions about its inputs that the composed wiring breaks, including blocks downstream on the mismatch path), or if the faulty line is also a valid reading of the spec. Answer no if the faulty line matches the spec better than the clean one. Quote the exact spec words you rely on.
For each design also write down one logged mismatch worked through the spec by hand: the inputs of the faulty block at that time, the value the spec gives for the mismatching output, and the value the faulty design gives. The log shows top-level inputs and outputs only, so for a block fed by other blocks or with internal state you may run a small local simulation to see the block's own inputs and state. Use only your own scratch folder ${scratch} for that (copy files there, never change the case folders), and do not open any other label_scratch folder. Work through every design; do not skip.`

const codePrompt = `Review the version 4 builder for bugs that could (a) make a label wrong, (b) make the two cases of a pair differ in anything but where the fault sits, (c) leak the side into what the judge sees, (d) break determinism, or (e) make the held-out scoring unfair. Files: compose_expected.py (the --v4 and --wrong-signal path: lint with reads_of and the sibling checks in line_marks, natural, the twin check, the no-shared-fault rule, decoy_variants, match and the frozen-rule filter, the loop check, the per-module limit), decoys.py (variants, prove, has_loop), inject.py (signals and the SIG sites in sites), select_a2.py (the choice of the 40 pairs from the tags in results/tags_v4/) and score_rules.py (the copy each rule sees must hold only the four visible files, pairs sharing a fault with the real set and pairs without mirror logs are left out, the spec-removed copy, the reweighting by operator). Check in particular that a decoy is kept only when Yosys reports equivalence and that a tool error counts as not proven, that a fault is dropped when Yosys reports a logic loop or cannot read the module, that the lint compares the faulty design with its own clean design, that a design-side case's expected values come from the canonical reference and a testbench-side case's from the faulty rewritten code, and that select_a2.py does what prereg_composed_v4.md says under "Selection". You may run local Python checks and small simulations in your own scratch folder work/review_scratch/. Report only concrete bugs; set verified true only when demonstrated.`

const hunterJobs = hunters.map(([key, lens]) => () => agent(`${SETUP}\n\nTASK, shortcut hunter (${key} lens). ${HUNTER_COMMON}\n${lens}`, { label: `hunt:${key}`, phase: 'Shortcuts', schema: HUNT }))
const labelJobs = []
args.behavioural.forEach((ds, i) => {
  for (const copy of ['a', 'b']) {
    const key = `labels:B${i + 1}${copy}`
    labelJobs.push({ key, run: () => agent(`${SETUP}\n\nTASK, label check (group B${i + 1}, checker ${copy}): ${labelPrompt(ds, `work/label_scratch/B${i + 1}${copy}/`)}`, { label: key, phase: 'Labels', schema: LABELS }) })
  }
})
args.literal.forEach((ds, i) => {
  const key = `labels:L${i + 1}`
  labelJobs.push({ key, run: () => agent(`${SETUP}\n\nTASK, label check (group L${i + 1}): ${labelPrompt(ds, `work/label_scratch/L${i + 1}/`)}`, { label: key, phase: 'Labels', schema: LABELS }) })
})
const codeJob = () => agent(`${SETUP}\n\nTASK: ${codePrompt}`, { label: 'harness:code', phase: 'Harness', schema: CODE })

const results = await parallel([...hunterJobs, ...labelJobs.map((j) => j.run), codeJob])
const named = {}
results.forEach((r, i) => {
  const key = i < 3 ? `hunt:${hunters[i][0]}` : i < 3 + labelJobs.length ? labelJobs[i - 3].key : 'harness:code'
  named[key] = r
})
const verdicts = labelJobs.flatMap((j) => (named[j.key] ? named[j.key].verdicts.map((v) => ({ checker: j.key, ...v })) : []))
log(`label verdicts: ${verdicts.length}, not yes: ${verdicts.filter((v) => v.label_holds !== 'yes').length}`)
return named