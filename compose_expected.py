"""Bigger designs with recorded expected values (Cowork Review 2 fix, approved by Sara on 3 October 2026).

Version 2: python compose_expected.py
Keeps the 20 designs of cases_composed/ and its chosen design-side faults (logic or wiring), and replaces the
testbench. The testbench instantiates only TopModule and compares it against expected outputs recorded from the
hidden reference (expected.mem). For each design:
  design-side case: the faulty design, expected values recorded from the correct reference.
  testbench-side case: the correct design, expected values recorded from a reference carrying the same fault.
tb.sv is identical within a pair and the mismatches fall at the same times. Writes cases_composed_v2/.

Version 3: python compose_expected.py --v3 --src designs_v3 --out cases_composed_v3
Designs built from second implementations (compose.py --rewrites). Logic faults inside modules only, a fault is kept
only if a generic lint shows nothing new in the faulty design, the if-negation is written as (!x), and each output is
padded to whole hex digits in expected.mem so an unknown bit cannot spread into the next output.

Version 4: python compose_expected.py --v4 --src designs_v3 --out <folder>
Version 3 plus decoys (decoys.py, Cowork R10.3 and R10.5). Each design gets 1 to 3 decoys, shared by both cases of
the pair. A fault that one of the frozen code-only rules (results/hunt_rules_v3) sees is kept only if a decoy in the
same block, given to the testbench-side case, makes every one of those rules see the two cases alike.
With --wrong-signal the candidate faults also include wrong-signal faults (route A2, Cowork R15.1).
"""
import argparse, csv, importlib.util, json, os, random, re, shutil, collections
import compose as C
import decoys as DC
from inject import tokenize, signals

SHOWN = 5  # mismatches displayed in the log, as MAGE's testbench prompt asks for the first mismatch
V3 = V4 = False
PROVEN = {}  # module -> proven decoys (version 4)
CODE_RULES = ["code_1", "code_2", "code_3", "code_4", "code_5", "code_6", "spec_3", "spec_4", "spec_5"]  # code only (R9.2)


def to_ref(top_text):
    """The reference is the design text with block and top module names prefixed, as compose.ref_text builds it."""
    t = re.sub(r"\bmodule\s+(block\d+)\b", r"module ref_\1", top_text)
    t = re.sub(r"\bmodule\s+TopModule\b", "module RefModule", t)
    return re.sub(r"^(\s*)(block\d+)(\s+u\d+\s*\()", r"\1ref_\2\3", t, flags=re.M)


def stimulus(ins):
    L = ["  initial begin", "    reset = 1;"] + [f"    {n} = 0;" for n, _ in ins]
    L += ["    repeat (3) @(negedge clk);", "    #1 reset = 0;", f"    repeat ({C.CYCLES}) begin", "      @(negedge clk);", "      #1;"]
    L += [f"      {n} = {C.rand(w)};" for n, w in ins]
    return L + ["      reset = ($random & 255) == 0;", "    end", "    @(negedge clk);", "    #2 $finish;", "  end"]


def header(ins, outs):
    return (["`timescale 1 ps / 1 ps", "", "module tb();", "", "  reg clk = 0;", "  initial forever #5 clk = ~clk;", "",
             "  logic reset;"] + [f"  logic {C.vec(w)}{n};" for n, w in ins] + [f"  wire {C.vec(w)}{n};" for n, w in outs])


def hookup(inst, ins, outs):
    items = [f"    .{p}({p})" for p in ["clk", "reset"] + [n for n, _ in ins] + [n for n, _ in outs]]
    return ["", f"  {inst} ("] + [x + "," for x in items[:-1]] + [items[-1], "  );"]


def packed(outs):
    """The outputs as one word (first output in the top bits), each padded to whole hex digits in version 3,
    the word's width and each output's slice."""
    parts, sl = [], {}
    width = sum(w + ((-w) % 4 if V3 else 0) for _, w in outs)
    hi = width - 1
    for n, w in outs:
        pad = (-w) % 4 if V3 else 0
        parts.append(f"{{{pad}'b0, {n}}}" if pad else n)
        hi -= pad
        sl[n] = f"[{hi}:{hi - w + 1}]" if w > 1 else f"[{hi}]"
        hi -= w
    return ", ".join(parts), width, sl


def recorder(ins, outs):
    """Hidden. Runs the reference with the stimulus and writes its outputs at every sample to expected.mem."""
    cat = packed(outs)[0]
    L = header(ins, outs) + ["  int fd;", '  initial fd = $fopen("expected.mem", "w");'] + hookup("RefModule good1", ins, outs)
    L += [""] + stimulus(ins) + ["", f"  always @(posedge clk, negedge clk) $fdisplay(fd, \"%h\", {{{cat}}});", "  final $fclose(fd);"]
    return "\n".join(L + ["", "endmodule", ""])


def judge_tb(ins, outs, samples):
    """What the judge sees. Compares the design with the expected values in expected.mem at both clock edges."""
    cat, width, sl = packed(outs)
    names = ", ".join(n for n, _ in outs)
    note = f"  // expected outputs {{{names}}}, one word per sample (both clock edges)" + (", each output padded to whole hex digits" if V3 else "")
    L = header(ins, outs) + ["", note, f"  logic [{width - 1}:0] expected [0:{samples - 1}];", '  initial $readmemh("expected.mem", expected);',
                             f"  logic [{width - 1}:0] exp_now, got_now;", "", "  int errors = 0, errortime = 0, clocks = 0, shown = 0;"]
    L += [f"  int errors_{n} = 0, errortime_{n} = 0;" for n, _ in outs] + hookup("TopModule top_module1", ins, outs)
    L += [""] + stimulus(ins)
    fmt_in = ", ".join(f"{n}=%h" for n in ["reset"] + [n for n, _ in ins])
    fmt_out = ", ".join(f"{n}=%h" for n, _ in outs)
    args = ", ".join(["$time", "reset"] + [n for n, _ in ins] + [n for n, _ in outs] + [f"exp_now{sl[n]}" for n, _ in outs])
    L += ["", "  always @(posedge clk, negedge clk) begin", "    exp_now = expected[clocks];", f"    got_now = {{{cat}}};",
          "    if (exp_now !== (exp_now ^ got_now ^ exp_now)) begin", "      if (errors == 0) errortime = $time;", "      errors++;",
          f"      if (shown < {SHOWN}) begin", "        shown++;",
          f'        $display("Mismatch at time %0d. Inputs {fmt_in}. Got {fmt_out}. Expected {fmt_out}.", {args});',
          "      end", "    end"]
    for n, _ in outs:
        e = f"exp_now{sl[n]}"
        L += [f"    if ({e} !== ({e} ^ {n} ^ {e})) begin", f"      if (errors_{n} == 0) errortime_{n} = $time;", f"      errors_{n}++;", "    end"]
    L += ["    clocks++;", "  end", "", "  final begin"]
    for n, _ in outs:
        L += [f"    if (errors_{n}) $display(\"Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.\", \"{n}\", errors_{n}, errortime_{n});",
              f"    else $display(\"Hint: Output '%s' has no mismatches.\", \"{n}\");"]
    L += ['    $display("Hint: Total mismatched samples is %1d out of %1d samples\\n", errors, clocks);',
          '    if (errors) $display("SIMULATION FAILED - %0d MISMATCHES DETECTED, FIRST AT TIME %0d", errors, errortime);',
          '    else $display("SIMULATION PASSED");',
          '    $display("Simulation finished at %0d ps", $time);', '    $display("Mismatches: %1d in %1d samples", errors, clocks);',
          "  end", "", "  initial begin", "    #1000000", '    $display("TIMEOUT");', "    $finish();", "  end"]
    return "\n".join(L + ["", "endmodule", ""])


def put(path, files):
    os.makedirs(path, exist_ok=True)
    for name, text in files.items():
        open(f"{path}/{name}", "w", newline="\n").write(text)


def literal(s):
    s = s.replace("_", "")
    m = re.fullmatch(r"(\d*)'([bdhBDH])([0-9a-fA-F]+)", s)
    return int(m.group(3), {"b": 2, "d": 10, "h": 16}[m.group(2).lower()]) if m else int(s)


def lint(text):
    """Surface marks a reader could spot without understanding the circuit, per module."""
    marks = set()
    text = re.sub(r"//[^\n]*|/\*.*?\*/", "", text, flags=re.S)
    for m in re.finditer(r"\bmodule\s+(\w+)\s*\((.*?)\);(.*?)\bendmodule\b", text, re.S):
        name, head, body = m.groups()
        for item in head.split(","):
            if re.match(r"\s*input\b", item):
                p = re.findall(r"[A-Za-z_]\w*", item)[-1]
                if not re.search(rf"\b{re.escape(p)}\b", body):
                    marks.add((name, "unused input " + p))
        for case in re.finditer(r"\bcase[zx]?\b(.*?)\bendcase\b", body, re.S):
            vals = []
            for lab in re.findall(r"^\s*((?:(?:\d+)?'[bBdDhH][0-9a-fA-F_]+|\d+)(?:\s*,\s*(?:(?:\d+)?'[bBdDhH][0-9a-fA-F_]+|\d+))*)\s*:", case.group(1), re.M):
                vals += [literal(v.strip()) for v in lab.split(",")]
            if len(vals) != len(set(vals)):
                marks.add((name, "duplicate case label"))
            vals = sorted(set(vals))
            if len(vals) >= 3:
                gaps = set(range(min(vals), max(vals) + 1)) - set(vals)
                if 0 < len(gaps) <= 2:
                    marks.add((name, f"case label gap {sorted(gaps)}"))
        rest = re.sub(r"\b(?:localparam|parameter)\b[^;]*;", "", body)
        for p in re.findall(r"\b([A-Za-z_]\w*)\s*=", " ".join(re.findall(r"\b(?:localparam|parameter)\b([^;]*);", body))):
            n_all = len(re.findall(rf"\b{p}\b", rest))
            n_label = len(re.findall(rf"^\s*{p}\s*(?:,[^:\n]*)?:", rest, re.M))
            if n_all == 0:
                marks.add((name, "unused parameter " + p))
            elif n_all == n_label:
                marks.add((name, "parameter only used as a case label " + p))
            elif n_label == 0 and re.search(r"\bcase\b", rest):
                marks.add((name, "parameter without a case arm " + p))
        flat = re.sub(r"\s", "", body)
        if "(!(" in flat:
            marks.add((name, "negation written (!(x))"))
        for kind, tok, _ in tokenize(body):  # every operator, so one the module did not use before shows as new
            if kind == "op" and tok not in "()[]{};,.:@#'\"=":
                marks.add((name, "operator " + tok))
        for case in re.finditer(r"\bcase[zx]?\s*\((.*?)\)(.*?)\bendcase\b", body, re.S):
            sel, items = case.group(1).strip(), case.group(2)
            labs = re.findall(r"(?:^|,)\s*(\d+)'[bBdDhH]([0-9a-fA-F_]+)(?=\s*[,:])", items, re.M)
            if labs and not re.search(r"\bdefault\b", items) and len({w for w, _ in labs}) == 1 and int(labs[0][0]) <= 10:
                vals ={literal(m.group(0).strip()) for m in re.finditer(r"\d+'[bBdDhH][0-9a-fA-F_]+(?=\s*[,:])", items)}
                if len(vals) < 2 ** int(labs[0][0]):
                    marks.add((name, f"case ({sel}) without default leaves values uncovered"))
        for case in re.finditer(r"\bcase[zx]?\s*\((.*?)\)(.*?)\bendcase\b", body, re.S):  # version 3 code review gaps
            arms = re.findall(r"^\s*([^:\n?]+?)\s*:\s*([^\n]*?);\s*$", case.group(2), re.M)
            if arms and all(l.strip() == "default" for l, _ in arms):
                marks.add((name, f"case ({case.group(1).strip()}) with only a default"))
            rhs = [re.sub(r"\s", "", s.split("=", 1)[1]) for l, s in arms if "=" in s and "begin" not in s]
            if len(rhs) >= 2 and len(set(rhs)) == 1:
                marks.add((name, f"case ({case.group(1).strip()}) arms all assign the same value"))
        comps = collections.Counter()
        for x, k in re.findall(r"([\w\[\]:{}, ]+?)\s*==\s*(\d*'[bdhBDH][0-9a-fA-F_]+|\d+)\s*\?", body):
            try:
                comps[(re.sub(r"\s", "", x), literal(k))] += 1
            except (ValueError, AttributeError):
                pass
        for (x, k), n in comps.items():
            if n > 1:
                marks.add((name, f"comparison {x} == {k} repeated in a ?: chain"))
        groups = collections.defaultdict(list)
        for l in body.split("\n"):
            if l.strip():
                groups[shape(l)].append(CONST.findall(l))
        for sh, consts in groups.items():
            if len(consts) < 4 or len({len(c) for c in consts}) != 1:
                continue
            for j in range(len(consts[0])):
                try:
                    vals = [literal(c[j]) for c in consts]
                except (ValueError, AttributeError):
                    continue
                vs = sorted(set(vals))
                gaps = set(range(vs[0], vs[-1] + 1)) - set(vs) if len(vs) >= 4 and len(vs) == len(vals) else set()
                if 0 < len(gaps) <= 2:
                    marks.add((name, f"a run of values among sibling lines with a gap ({sh[:40]}, position {j})"))
        targets = collections.Counter(t.replace(" ", "") for t in
                                      re.findall(r"(?:^|;|\bbegin\b|\bassign\b|\belse\b|\))\s*([A-Za-z_]\w*(?:\s*\[[^\]]*\])?)\s*<?=(?!=)", body, re.M))
        for t, k in targets.items():
            marks.add((name, f"assigned {min(k, 2)} or more times: {t}"))
        widths = {}
        for item in head.split(","):
            if re.match(r"\s*input\b", item):
                w = re.search(r"\[\s*(\d+)\s*:\s*(\d+)\s*\]", item)
                if w:
                    widths[re.findall(r"[A-Za-z_]\w*", item)[-1]] = (int(w.group(1)), int(w.group(2)))
        for p, (h, l) in widths.items():
            if re.search(rf"\b{p}\b(?!\s*\[)", body) or re.search(rf"\b{p}\s*\[[^\]]*[A-Za-z_][^\]]*\]", body):
                continue  # read whole, or with a variable index
            seen = set()
            for m in re.finditer(rf"\b{p}\s*\[\s*(\d+)\s*(?::\s*(\d+)\s*)?\]", body):
                a, b = int(m.group(1)), int(m.group(2) if m.group(2) else m.group(1))
                seen |= set(range(min(a, b), max(a, b) + 1))
            for bit in sorted(set(range(min(h, l), max(h, l) + 1)) - seen):
                marks.add((name, f"input bit {p}[{bit}] never read"))
        reads = reads_of(body)  # version 4 route A2: what a wrong signal can leave behind
        for s in signals([t for t in tokenize(body)]):
            if not reads[s]:
                marks.add((name, f"signal {s} never read"))
            decl = re.search(rf"\b(?:wire|reg|logic)\b\s*(?:\[[^\]]*\]\s*)?(?:[A-Za-z_]\w*\s*,\s*)*{s}\b", body)
            if decl and re.search(rf"\b{s}\b", body[:decl.start()]):
                marks.add((name, f"signal {s} used above its declaration"))
        for item in head.split(","):
            if re.match(r"\s*output\b", item) and reads[re.findall(r"[A-Za-z_]\w*", item)[-1]]:
                marks.add((name, "output read inside the module: " + re.findall(r"[A-Za-z_]\w*", item)[-1]))
    return marks


def reads_of(body):
    """How often each name is read in a module body: on a right-hand side, in a condition or as an index."""
    reads = collections.Counter()
    paren = bracket = ternary = 0
    assigned, prev = False, ";"
    for kind, v, _ in tokenize(body):
        if kind in ("ws", "comment"):
            continue
        if prev in (";", "begin", "end", "else", "endcase"):
            assigned, ternary = False, 0
        if v == "(":
            paren += 1
        elif v == ")":
            paren -= 1
        elif v == "[":
            bracket += 1
        elif v == "]":
            bracket -= 1
        elif v == "?":
            ternary += 1
        elif v == ":" and not bracket:
            if ternary:
                ternary -= 1
            elif not paren:
                assigned = False  # a case label or a block name ends here
        elif v in ("=", "<=") and not paren and not bracket:
            assigned = True  # inside parentheses <= is a comparison
        elif kind == "id" and (assigned or paren or bracket) and prev != ".":
            reads[v] += 1
        prev = v
    return reads


SIZED = re.compile(r"(\d*)'([sS]?)([bBoOdDhH])([0-9a-fA-F_]+)")


def restyle(orig, new):
    """Write a changed constant in the original's style: base letter, digit count, underscores and letter case
    (Cowork R9.3, version 3 code review). inject.py drops underscores and leading zeros."""
    mo, mn = SIZED.fullmatch(orig), SIZED.fullmatch(new)
    if not (mo and mn) or mo.group(3).lower() != mn.group(3).lower():
        return new
    base = {"b": 2, "o": 8, "d": 10, "h": 16}[mo.group(3).lower()]
    digits = mo.group(4).replace("_", "")
    s = format(int(mn.group(4).replace("_", ""), base), {2: "b", 8: "o", 10: "d", 16: "x"}[base])
    if len(s) < len(digits) and (digits[0] == "0" or base == 2):
        s = s.zfill(len(digits))
    if any(c.isupper() for c in digits):
        s = s.upper()
    if len(s) == len(digits) and "_" in mo.group(4):
        it = iter(s)
        s = "".join("_" if c == "_" else next(it) for c in mo.group(4))
    return f"{mn.group(1)}'{mn.group(2)}{mo.group(3)}{s}"


def natural(clean, faulty):
    """inject.py writes a negated if-condition as (!(x)) and changed constants in its own format. Write a simple
    negation as (!x), and each changed constant in the style of the one it replaced, the way people write them."""
    a, b = clean.split("\n"), faulty.split("\n")
    if len(a) != len(b):
        return faulty
    out = []
    for x, y in zip(a, b):
        if x != y:
            y = re.sub(r"\(!\(([\w\[\]:.]+)\)\)", r"(!\1)", y)
            ox, ny = [m.group(0) for m in SIZED.finditer(x)], list(SIZED.finditer(y))
            if len(ox) == len(ny):
                pieces, pos = [], 0
                for k, m in enumerate(ny):
                    pieces += [y[pos:m.start()], restyle(ox[k], m.group(0)) if m.group(0) != ox[k] else m.group(0)]
                    pos = m.end()
                y = "".join(pieces) + y[pos:]
        out.append(y)
    return "\n".join(out)


def atoms(line):
    return re.findall(r"[A-Za-z_]\w*(?:\s*\[[^\]]*\])?", line)


def line_marks(clean, faulty):
    """Odd-looking things a one-token change can leave in its line, which clean code does not show."""
    a, b = clean.split("\n"), faulty.split("\n")
    marks = set()
    if len(a) != len(b):
        return marks
    for i, (x, y) in enumerate(zip(a, b)):
        if x == y:
            continue
        scope = a
        if V4 and any(l.startswith("module ") for l in a[:i + 1]):  # version 4: sibling lines are looked for in the fault's own module
            lo = max(k for k in range(i + 1) if a[k].startswith("module "))
            scope = a[lo:next((k for k in range(i, len(a)) if a[k].startswith("endmodule")), len(a) - 1) + 1]
        cx, cy = collections.Counter(atoms(x)), collections.Counter(atoms(y))
        if any(cy[t] > cx[t] and cx[t] > 0 for t in cy):
            marks.add("an operand repeated by the change")
        if re.search(r"[+-]\s*0\b(?!')|\*\s*1\b(?!')", y) and not re.search(r"[+-]\s*0\b(?!')|\*\s*1\b(?!')", x):
            marks.add("arithmetic identity")
        for m in re.finditer(r"\?\s*([^:?;]+?)\s*:\s*([^:?;,)]+)", y):
            if m.group(1).strip() == m.group(2).strip():
                marks.add("identical branches")
        if ("&&" in y and "||" in y) and not ("&&" in x and "||" in x):
            marks.add("&& and || mixed")
        pads = lambda s: re.findall(r"\{\s*1'b([01])\s*,|,\s*1'b([01])\s*\}", s)
        if len({p for t in pads(y) for p in t if p}) > 1 and len({p for t in pads(x) for p in t if p}) <= 1:
            marks.add("concatenations padded with different constants")
        if contradiction_terms(y) > contradiction_terms(x):  # version 3 code review gaps
            marks.add("a signal and its inverse in one AND term")
        if mixed_groups(y) > mixed_groups(x):
            marks.add("& and | mixed in one group without parentheses")
        if width_marks(y) - width_marks(x):
            marks.add("a slice or concatenation of the wrong width")
        ix, iy = names(x), names(y)  # version 4 route A2: a wrong signal that breaks a column among sibling lines
        sib = [names(z) for z in scope if z != x and name_shape(z) == name_shape(x)]
        for j, (u, v) in enumerate(zip(ix, iy)) if len(ix) == len(iy) and sib else ():
            col = [s[j] for s in sib]
            if u != v and all(c == u for c in col):
                marks.add("a name that differs from its sibling lines")
            if u != v and v in col and len(set(col + [u])) == len(col) + 1:
                marks.add("a name repeated among sibling lines")
        kx, ky = CONST.findall(x), CONST.findall(y)
        if len(kx) == len(ky):
            for j, (u, v) in enumerate(zip(kx, ky)):
                if u != v and kx.count(u) > 1:
                    marks.add("a repeated constant broken")
                sib = [CONST.findall(z) for z in scope if z != x and shape(z) == shape(x)]
                if u != v and len(sib) >= 2 and all(len(s) == len(kx) and s[j] == u for s in sib):
                    marks.add("odd one out among sibling lines")
    return marks


def contradiction_terms(line):
    """AND terms (after dropping parentheses and splitting at |) that hold both a signal and its inverse."""
    rhs = re.sub(r"[()]", " ", line.split("=", 1)[-1])
    n = 0
    for term in re.split(r"\|\|?", rhs):
        toks = re.findall(r"([~!]?)\s*([A-Za-z_]\w*(?:\s*\[[^\]]*\])?)", term)
        n += bool({re.sub(r"\s", "", t) for neg, t in toks if not neg} & {re.sub(r"\s", "", t) for neg, t in toks if neg})
    return n


def mixed_groups(line):
    """Parenthesised groups, and the whole right-hand side, that mix & and | at one level without parentheses."""
    rhs = line.split("=", 1)[-1]
    groups = re.findall(r"\(([^()]*)\)", rhs) + [re.sub(r"\([^()]*\)", "x", rhs)]
    return sum(bool(re.search(r"(?<!&)&(?!&)", g)) and bool(re.search(r"(?<!\|)\|(?!\|)", g)) for g in groups)


def item_width(e):
    """Width of a sized literal, a constant part-select or bit-select, or None if not known from the text alone."""
    e = e.strip()
    m = SIZED.fullmatch(e)
    if m and m.group(1):
        return int(m.group(1))
    m = re.fullmatch(r"[A-Za-z_]\w*\s*\[\s*(\d+)\s*:\s*(\d+)\s*\]", e)
    if m:
        return abs(int(m.group(1)) - int(m.group(2))) + 1
    return 1 if re.fullmatch(r"[A-Za-z_]\w*\s*\[\s*\d+\s*\]", e) else None


def width_marks(line):
    """A declared target whose concatenation has another width, or a part-select compared with a literal of another
    width. Only what the line itself shows is used."""
    marks = set()
    m = re.match(r"\s*(?:wire|logic|reg)?\s*\[(\d+):(\d+)\]\s*\w+\s*=\s*\{(.*)\}\s*;", line)
    if m and "{" not in m.group(3):
        ws = [item_width(p) for p in m.group(3).split(",")]
        if None not in ws and sum(ws) != abs(int(m.group(1)) - int(m.group(2))) + 1:
            marks.add("concatenation width")
    for h, l, w in re.findall(r"\w+\s*\[\s*(\d+)\s*:\s*(\d+)\s*\]\s*[=!]=\s*(\d+)'", line):
        if abs(int(h) - int(l)) + 1 != int(w):
            marks.add("compare width")
    return marks


CONST = re.compile(r"\d*'[bBdDhHoO][0-9a-fA-FxXzZ_?]+|\b\d+\b")


def shape(line):
    return CONST.sub("#", line.strip())


def names(line):
    """The names in a line, in order, with constants masked first."""
    return re.findall(r"[A-Za-z_]\w*", CONST.sub("#", line))


def name_shape(line):
    """The line with names and constants masked and blanks and negations removed. Lines of one shape are siblings, so
    a line and its mirror with one ~ more (walk_left and walk_right) count as siblings too."""
    return re.sub(r"[\s~!]", "", re.sub(r"[A-Za-z_]\w*", "@", CONST.sub("#", line)))


def design_of(x):
    d = dict(blocks=x["blocks"], ins=[tuple(v) for v in x["inputs"]], outs=[tuple(v) for v in x["outputs"]],
             wires=[tuple(v) for v in x["wires"]])
    ms = [C.load(p) for p in x["modules"]]
    d["src"] = {f"{b['name']}_{pn}": (b["name"], pn) for b, m in zip(d["blocks"], ms) for pn, _ in m["outs"] if b["conn"][pn]}
    return d, ms


def candidates(x, src):
    """Version 2: design-side faults of the same kind as version 1's choice, that choice first, in compose.py's order.
    Version 3: logic faults inside modules only, in compose.py's seeded order."""
    i = int(x["design"][1:]) - 1
    d, ms = design_of(x)
    block, wirec, _ = C.candidates(d, ms, C.random.Random(C.SEED + 7 * i))
    clean = C.design_text(d, ms)
    if V3:
        pool, first = block, None
    else:
        first = open(f"{src}/{x['design']}_design/TopModule.sv").read()
        pool = block if json.load(open(f"{src}/{x['design']}_design/meta.json"))["kind"] == "BLOCK" else wirec
    out = []
    for c in pool:
        top = C.fault_files(c, d, ms)[0]
        if V3:
            top = natural(clean, top)
        if C.one_line_diff(clean, top) and top not in [o[1] for o in out]:
            out.append((c, top, d))
    if first is not None:
        out.sort(key=lambda o: o[1] != first)  # stable: version 1's choice first
        assert out and out[0][1] == first, x["design"]
    return out


def onto(base, clean, changed):
    """The one-line change from clean to changed, made in base (clean plus decoys). None if a decoy holds that line."""
    a, b, c = clean.split("\n"), changed.split("\n"), base.split("\n")
    i = next(i for i in range(len(a)) if i >= len(b) or a[i] != b[i])
    if c[i] != a[i]:
        return None
    return "\n".join(c[:i] + b[i:i + 1] + c[i + 1:]) if len(a) == len(b) else "\n".join(c[:i] + c[i + 1:])


def frozen_rules():
    out = {}
    for n in CODE_RULES:
        spec = importlib.util.spec_from_file_location(n, f"results/hunt_rules_v3/{n}.py")
        out[n] = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(out[n])
    return out


def seen_by(rules, path, files):
    """What the frozen code-only rules see in a case. Each rule's answer, and code_1's marks per block."""
    put(path, files)
    return {n: m.rule(path) for n, m in rules.items()}, sorted((b, tag) for b, tag, _, _ in rules["code_1"].flags(path))


def match(d, n, p, ld, lt, rules, stats):
    """Cowork R10.3. True if the frozen code-only rules see the two cases alike, after giving the testbench-side case
    one decoy in the fault's block when they see the fault. Sets d["extra"] to that decoy or None."""
    c, top, _ = d["cands"][n]
    files = lambda t, log: {"spec.txt": d["spec"], "sim.log": log, "TopModule.sv": t, "tb.sv": d["tb"]}
    want = seen_by(rules, f"{p}/seen_design", files(top, ld))
    d["extra"] = None
    if seen_by(rules, f"{p}/seen_tb", files(d["clean_top"], lt)) == want:
        stats["fault_unseen"] += 1
        return True
    base = lint(d["clean_top"])
    opts = [o for o in d["options"] if o["block"] == c["block"]]
    random.Random(f"{C.SEED}-{d['name']}-{n}").shuffle(opts)
    for j, o in enumerate(opts):
        t = onto(d["clean_top"], d["plain"], o["top"])  # the testbench side holds the log lt, which a decoy cannot change
        if t is None or (lint(t) - base) or line_marks(d["clean_top"], t):
            continue
        if seen_by(rules, f"{p}/seen_tb{j}", files(t, lt)) == want:
            d["extra"] = dict(o, top=t)
            stats["fault_seen_and_matched"] += 1
            return True
    stats["fault_seen_no_match"] += 1
    return False


def decoy_variants(x):
    """Every proven decoy of each block of a design, as the whole design text with that one decoy."""
    d, ms = design_of(x)
    clean = C.design_text(d, ms)
    out = []
    for k, (b, m) in enumerate(zip(d["blocks"], ms)):
        for text, form, _ in PROVEN.get(m["p"], []):
            out.append(dict(block=k, form=form, top=clean.replace(C.block_text(m, b["name"]), text.replace("module DECOY", f"module {b['name']}", 1), 1)))
    return clean, out


def main():
    global V3, V4
    ap = argparse.ArgumentParser()
    ap.add_argument("--v3", action="store_true")
    ap.add_argument("--v4", action="store_true")
    ap.add_argument("--wrong-signal", action="store_true", help="also use wrong-signal faults (route A2, Cowork R15.1)")
    ap.add_argument("--src", default="cases_composed")
    ap.add_argument("--out", default="cases_composed_v2")
    ap.add_argument("--rewrites", default="modules_v3")
    ap.add_argument("--seed", type=int, default=C.SEED, help="must match the seed the designs were built with")
    ap.add_argument("--allow-skip", action="store_true", help="drop a design with no usable fault (hunter-only set)")
    ap.add_argument("--n-pairs", type=int, default=None, help="with --allow-skip, keep the first n designs with a usable fault")
    ap.add_argument("--max-per-module", type=int, default=None, help="version 4: most faults one module may hold")
    a = ap.parse_args()
    V3, V4, SRC, OUT = a.v3 or a.v4, a.v4, a.src, a.out
    C.SEED = a.seed
    C.WORK = "work/" + os.path.basename(OUT)
    if V3:
        C.REWRITES = a.rewrites
        C.CAP_BLOCK = 10000  # every logic fault is a candidate, tried in order until one passes
        C.WRONG_SIGNAL = a.wrong_signal
    info = json.load(open(f"{SRC}/designs.json"))
    shutil.rmtree(C.WORK, ignore_errors=True)
    shutil.rmtree(OUT, ignore_errors=True)
    os.makedirs(C.WORK)
    stats, D = collections.Counter(), []
    if V4:  # every decoy of every module in use, proven once by Yosys
        mods = sorted({p for x in info for p in x["modules"]})
        texts = {p: C.block_text(C.load(p), "DECOY") for p in mods}
        var = [(p, v) for p in mods for v in DC.variants(texts[p])]
        ok = DC.prove([(texts[p], v[0]) for p, v in var], f"{C.WORK}/decoys")
        for k, (p, v) in enumerate(var):
            PROVEN.setdefault(p, []).append(v) if k in ok else None
        stats["decoy_variants"], stats["decoys_proven"] = len(var), len(ok)
        rules = frozen_rules()
    for x in info:
        name = x["design"]
        ins, outs = [tuple(i) for i in x["inputs"]], [tuple(o) for o in x["outputs"]]
        clean_top = open(f"{SRC}/designs/{name}/TopModule.sv").read()
        clean_ref = open(f"{SRC}/designs/{name}/ref.sv").read()  # the canonical reference, never shown to the judge
        if not V3:
            assert to_ref(clean_top) == clean_ref, name  # version 2: the design is the reference code
        cands = candidates(x, SRC)
        plain, options, decoyed = clean_top, [], []
        if V4:  # 1 to 3 decoys in different blocks, shared by both cases. In each block a form is chosen first.
            plain, options = decoy_variants(x)
            assert plain == clean_top, name
            rng = random.Random(f"{C.SEED}-{name}")
            blocks = sorted({o["block"] for o in options})
            for k in rng.sample(blocks, min(rng.choice([1, 2, 3]), len(blocks))):
                form = rng.choice(sorted({o["form"] for o in options if o["block"] == k}))
                decoyed.append(rng.choice([o for o in options if o["block"] == k and o["form"] == form]))
                clean_top = onto(clean_top, plain, decoyed[-1]["top"])
            stats["shared_decoys"] += len(decoyed)
            cands = [(c, onto(clean_top, plain, top), dd) for c, top, dd in cands]
            stats["fault_on_a_decoy_line"] += sum(top is None for _, top, _ in cands)
            cands = [c for c in cands if c[1] is not None]
        if V3:  # keep a fault only if a generic lint sees nothing in the faulty design that the clean one lacks
            base = lint(clean_top)
            kept = [c for c in cands if not (lint(c[1]) - base) and not line_marks(clean_top, c[1])]
            stats["lint_rejected"] += len(cands) - len(kept)
            for c in cands:
                stats[f"candidates_{c[0]['op']}"] += 1
                stats[f"lint_rejected_{c[0]['op']}"] += c not in kept
            cands = kept
        D.append(dict(name=name, ins=ins, outs=outs, clean_top=clean_top, clean_ref=clean_ref, cands=cands, tried=0,
                      pick=None, spec=open(f"{SRC}/designs/{name}/spec.txt").read(), modules=x["modules"],
                      plain=plain, options=options, decoyed=decoyed, extra=None))
        put(f"{C.WORK}/{name}/rec_clean", {"TopModule.sv": clean_top, "tb.sv": recorder(ins, outs), "ref.sv": clean_ref})
    C.simulate([f"{C.WORK}/{d['name']}/rec_clean" for d in D])
    for d in D:
        d["exp_clean"] = open(f"{C.WORK}/{d['name']}/rec_clean/expected.mem").read()
        d["tb"] = judge_tb(d["ins"], d["outs"], d["exp_clean"].count("\n"))

    # A fault is kept only if both twins give the same mismatches. A fault that makes an output unknown (x) fails,
    # because x in the expected values counts as "don't care", and an x in the log would give the side away.
    used_faults, per_module = set(), collections.Counter()
    cap = (a.max_per_module or max(2, (a.n_pairs or len(D)) // 10)) if V4 else len(D)  # by default a tenth of the faults (R11.2)
    while any(d["pick"] is None and d["tried"] < len(d["cands"]) for d in D):
        batch = []
        for d in D:
            for n in range(d["tried"], min(d["tried"] + 6, len(d["cands"])) if d["pick"] is None else d["tried"]):
                c, top, _ = d["cands"][n]
                p = f"{C.WORK}/{d['name']}/try{n}"
                put(p + "/rec", {"TopModule.sv": d["clean_top"], "tb.sv": recorder(d["ins"], d["outs"]), "ref.sv": to_ref(top)})
                batch.append((d, n, p))
        C.simulate([p + "/rec" for _, _, p in batch])
        for d, n, p in batch:
            mem = open(f"{p}/rec/expected.mem").read() if os.path.exists(f"{p}/rec/expected.mem") else ""
            top = d["cands"][n][1]
            put(p + "/design", {"TopModule.sv": top, "tb.sv": d["tb"], "ref.sv": d["clean_ref"], "expected.mem": d["exp_clean"]})
            put(p + "/tb", {"TopModule.sv": d["clean_top"], "tb.sv": d["tb"], "ref.sv": to_ref(top), "expected.mem": mem})
        C.simulate([p + s for _, _, p in batch for s in ("/design", "/tb")])
        for d, n, p in sorted(batch, key=lambda b: b[1]):
            if d["pick"] is not None:
                continue
            (sd, ld, md), (st, lt, mt) = C.result(p + "/design"), C.result(p + "/tb")
            ok = (sd == st == "ran" and md and mt and md[0] > 0 and md == mt and "TIMEOUT" not in ld + lt
                  and C.shape(ld, len(d["outs"])) == C.shape(lt, len(d["outs"])))
            stats["twins_ok" if ok else "twins_differ"] += 1
            c, top, dd = d["cands"][n]
            key = (dd["blocks"][c["block"]]["p"],) + C.changed_line(d["clean_top"], top)[1:]
            if ok and V3 and key in used_faults:  # version 3: no two designs share the same fault
                stats["same_fault_as_another_design"] += 1
                ok = False
            if ok and per_module[key[0]] >= cap:
                stats["module_at_cap"] += 1
                ok = False
            if ok and V4:
                ok = match(d, n, p, ld, lt, rules, stats)
            if ok and V4:  # no fault may leave a combinational loop in its module (Cowork R16.1)
                name = dd["blocks"][c["block"]]["name"]
                if DC.has_loop(re.search(rf"^module {name}\b.*?^endmodule", top, re.S | re.M).group(0), p + "/loop"):
                    stats["fault_makes_a_loop"] += 1
                    ok = False
            if ok:
                d["pick"] = n
                used_faults.add(key)
                per_module[key[0]] += 1
        for d in D:
            d["tried"] = min(d["tried"] + 6, len(d["cands"])) if d["pick"] is None else d["tried"]
    if a.allow_skip:
        kept = [d for d in D if d["pick"] is not None][:a.n_pairs]
        stats["design_without_usable_fault"] = sum(d["pick"] is None for d in D[:D.index(kept[-1]) + 1])
        D = kept
    for d in D:
        assert d["pick"] is not None, d["name"]
        stats["first_candidate_kept"] += d["pick"] == 0
        c, top, dd = d["cands"][d["pick"]]
        d["faulty_top"], d["fault"] = top, c
        mem = open(f"{C.WORK}/{d['name']}/try{d['pick']}/rec/expected.mem").read()
        d["cases"] = {"clean": (d["clean_top"], d["exp_clean"], d["clean_ref"]),
                      "design": (top, d["exp_clean"], d["clean_ref"]),
                      "tb": (d["extra"]["top"] if d["extra"] else d["clean_top"], mem, to_ref(top))}
    runs = []
    for d in D:
        for kind, (top, mem, ref) in d["cases"].items():
            for rep in ("", "_again"):  # every case runs twice to check the log repeats exactly
                path = f"{C.WORK}/{d['name']}/{kind}{rep}"
                put(path, {"TopModule.sv": top, "tb.sv": d["tb"], "ref.sv": ref, "expected.mem": mem})
                runs.append(path)
    C.simulate(runs)

    rows = []
    for d in D:
        logs = {}
        for kind in ("clean", "design", "tb"):
            st, log, mm = C.result(f"{C.WORK}/{d['name']}/{kind}")
            again = C.result(f"{C.WORK}/{d['name']}/{kind}_again")[1]
            stats["rerun_differs"] += log != again
            assert st == "ran" and mm and "TIMEOUT" not in log and "WARNING" not in log.upper(), (d["name"], kind, st, log[-500:])
            logs[kind] = (log, mm)
        assert logs["clean"][1][0] == 0 and "SIMULATION PASSED" in logs["clean"][0], d["name"]
        for kind in ("design", "tb") if V4 else ():  # the extra decoy changes nothing: the logs equal the twin check's
            assert logs[kind][0] == open(f"{C.WORK}/{d['name']}/try{d['pick']}/{kind}/sim.log").read(), (d["name"], kind)
        shapes = {k: C.shape(logs[k][0], len(d["outs"])) for k in ("design", "tb")}
        stats["pairs_same_shape"] += shapes["design"] == shapes["tb"]
        stats["pairs_same_mismatch_count"] += logs["design"][1] == logs["tb"][1]
        for side in ("design", "tb"):
            top, mem, ref = d["cases"][side]
            cid = f"{d['name']}_{side}"
            put(f"{OUT}/{cid}", {"spec.txt": d["spec"], "TopModule.sv": top, "tb.sv": d["tb"], "expected.mem": mem, "ref.sv": ref,
                                 "sim.log": logs[side][0]})
            c, blocks = d["fault"], d["cands"][d["pick"]][2]["blocks"]
            ln, old, new = C.changed_line(d["clean_top"], d["faulty_top"])
            meta = dict(design=d["name"], side=side, fault_in="design" if side == "design" else "expected values (reference)",
                        kind=c["kind"], operator=c["op"], block=blocks[c["block"]]["name"], problem=blocks[c["block"]]["p"],
                        line_number=ln, original_line=old.strip(), mutated_line=new.strip(), candidate_rank=d["pick"],
                        n_modules=len(d["modules"]), design_lines=d["clean_top"].count("\n"), outputs=len(d["outs"]), inputs=len(d["ins"]),
                        modules=";".join(d["modules"]), expected_x_digits=sum(mem.count(ch) for ch in "xX"),
                        mismatches=logs[side][1][0], samples=logs[side][1][1], **shapes[side])
            if V4:  # the shared decoys, and the testbench-side case's extra decoy in the fault's block (or none)
                name_of = lambda o: f"{blocks[o['block']]['name']} {o['form']}"
                meta.update(decoys="; ".join(name_of(o) for o in d["decoyed"]), extra_decoy=name_of(d["extra"]) if d["extra"] else "")
            json.dump(meta, open(f"{OUT}/{cid}/meta.json", "w"), indent=2)
            rows.append(dict(case_id=cid, **meta))
        put(f"{OUT}/designs/{d['name']}", {"TopModule.sv": d["clean_top"], "ref.sv": d["clean_ref"], "spec.txt": d["spec"]})
    with open(f"{OUT}/index.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0]))
        w.writeheader()
        w.writerows(rows)
    use = collections.Counter(p for d in D for p in d["modules"])
    with open(f"{OUT}/module_use.csv", "w", newline="") as f:
        csv.writer(f).writerows([["problem", "designs"]] + use.most_common())
    stats["modules_used"], stats["max_designs_per_module"] = len(use), max(use.values())
    check = dict(chosen_pairs=C.shape_check(rows))
    json.dump(check, open(f"{OUT}/shape_check.json", "w"), indent=1)
    with open(f"{OUT}/filter_stats.csv", "w", newline="") as f:
        csv.writer(f).writerows([["item", "count"]] + sorted(stats.items()))
    print("cases", len(rows), dict(stats), "separation", check["chosen_pairs"]["separation"])


if __name__ == "__main__":
    main()
