"""Version 4 hunt, code lens, rule 4: the reversed rule (a decoy-like mark in the driving block means tb).

The block that drives a mismatching output is read from the log's hints and the top module's connections. A
decoy-like mark in that block is either a sized constant written in a base that differs from the usual base of the
block's other constants of that width, or a pair of operands that stands in both orders in the block (a & b in one
place, b & a in another). A mark means tb, no mark means design.

Needs the spec: no. Reads only TopModule.sv and sim.log. Standard library only.
Both cases of a pair carry the same decoys and the same mismatching outputs, so this rule answers the same on both
and can only move off one half where the testbench-side case got its extra decoy.
"""
import os, re, collections

SIZED = re.compile(r"(?<![\w'])(\d+)'([bBdDhH])([0-9a-fA-F_]+)\b")
ATOM = r"~?[A-Za-z_]\w*(?:\s*\[[^\]\[]+\])?"
PAIR = re.compile(rf"(?<![\w\]'])({ATOM})\s*(&&|\|\||==|!=|&|\||\^)\s*({ATOM})(?![\w\[])")


def marks(body):
    out = 0
    by_width = collections.defaultdict(list)
    for w, b, _ in SIZED.findall(body):
        if int(w) > 1:
            by_width[w].append(b.lower())
    for w, bases in by_width.items():
        c = collections.Counter(bases)
        if len(bases) >= 3 and len(c) > 1 and min(c.values()) == 1:
            out += 1
    seen = set()
    for a, op, b in PAIR.findall(body):
        a, b = re.sub(r"\s", "", a), re.sub(r"\s", "", b)
        if (b, op, a) in seen and a != b:
            out += 1
        seen.add((a, op, b))
    return out


def rule(case_dir):
    top = open(os.path.join(case_dir, "TopModule.sv"), encoding="utf-8", errors="replace").read()
    log = open(os.path.join(case_dir, "sim.log"), encoding="utf-8", errors="replace").read()
    bad = set(re.findall(r"Hint: Output '(\w+)' has [1-9]\d* mismatches", log))
    mods = {m.group(1): m.group(0) for m in re.finditer(r"^module\s+(\w+)\b.*?^endmodule", top, re.S | re.M)}
    drivers = set()
    for m in re.finditer(r"^\s*(\w+)\s+\w+\s*\((.*?)\n\s*\);", mods.get("TopModule", ""), re.S | re.M):
        if m.group(1) in mods and any(e.strip() in bad for _, e in re.findall(r"\.(\w+)\(([^()]*)\)", m.group(2))):
            drivers.add(m.group(1))
    return "tb" if any(marks(mods[d]) for d in drivers) else "design"
