"""log_5: the reversed decoy rule, placed with the log.

Idea: find the blocks that every mismatching output depends on (from the Hint lines of sim.log and the connections
of the top module). If one of them carries a decoy-like mark, answer tb, else design. Marks: a sized constant of
two or more bits written in a base that no other such constant of the block uses while the others agree, or a pair
of operands that appears in both orders in the block. Needs no spec.
"""
import os, re
from collections import Counter


def _blocks(top):
    return {m.group(1): m.group(0) for m in re.finditer(r"^module\s+(\w+)\b.*?^endmodule", top, re.S | re.M)}


def _cone(top_mod, bad):
    head = top_mod[:top_mod.index(");")]
    ins = set(re.findall(r"\binput\s+(?:\[[^\]]*\]\s*)?(\w+)", head))
    dep = {}
    for m in re.finditer(r"^\s*(block\d+)\s+\w+\s*\((.*?)^\s*\);", top_mod, re.S | re.M):
        dep[m.group(1)] = {re.match(r"block\d+", w).group(0) for w in re.findall(r"\bblock\d+_\w+", m.group(2)) if w not in ins} - {m.group(1)}

    def anc(n, seen):
        if n not in seen:
            seen.add(n)
            for k in dep.get(n, ()):
                anc(k, seen)
        return seen
    keep = None
    for n in bad:
        b = re.match(r"block\d+", n)
        if b:
            s = anc(b.group(0), set())
            keep = s if keep is None else keep & s
    return keep or set(dep)


def _marked(text):
    body = re.sub(r"//[^\n]*", "", text)
    bases = Counter(b.lower() for w, b in re.findall(r"\b(\d+)'([bBdDhH])[0-9a-fA-F_]+", body) if int(w) > 1)
    if len(bases) >= 2 and min(bases.values()) == 1 and max(bases.values()) >= 2:
        return True
    atom = r"~?[A-Za-z_]\w*(?:\s*\[[^\]\[]+\])?"
    pairs = set()
    for a, op, b in re.findall(r"(?<![\w\]'])(%s)\s*(&&|\|\||==|!=|&|\||\^)\s*(%s)(?![\w\[])" % (atom, atom), body):
        a, b = re.sub(r"\s", "", a), re.sub(r"\s", "", b)
        if (b, op, a) in pairs and a != b:
            return True
        pairs.add((a, op, b))
    return False


def rule(case_dir):
    rd = lambda n: open(os.path.join(case_dir, n), errors="replace").read()
    top, log = rd("TopModule.sv"), rd("sim.log")
    bl = _blocks(top)
    bad = [n for n, c in re.findall(r"Hint: Output '(\w+)' has (\d+) mismatches", log) if int(c)]
    try:
        keep = _cone(bl.get("TopModule", ""), bad)
    except Exception:
        keep = set(bl)
    return "tb" if any(_marked(t) for n, t in bl.items() if n in keep and n != "TopModule") else "design"
