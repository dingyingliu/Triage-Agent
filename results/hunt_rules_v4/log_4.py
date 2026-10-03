"""log_4: the log alone. The side whose shown values are larger is taken to be the faulty one.

Idea: at the shown mismatches, compare Got and Expected of every output that differs as numbers. Got larger more
often than smaller: design. Expected larger more often: tb. A draw: tb. inject.py adds one to constants and many
faults set a bit that the correct circuit leaves clear, so faulty behaviour leans high. Reads only sim.log.
Needs no spec and no code.
"""
import os, re


def rule(case_dir):
    log = open(os.path.join(case_dir, "sim.log"), errors="replace").read()
    s = 0
    for m in re.finditer(r"^Mismatch at time \d+\. Inputs .*?\. Got (.*?)\. Expected (.*?)\.\s*$", log, re.M):
        kv = lambda t: dict(p.strip().split("=") for p in t.split(",") if "=" in p)
        g, e = kv(m.group(1)), kv(m.group(2))
        for n in g:
            a, b = g[n].lower(), e.get(n, g[n]).lower()
            if a != b and not re.search(r"[xz]", a + b):
                s += (int(a, 16) > int(b, 16)) - (int(a, 16) < int(b, 16))
    return "design" if s > 0 else "tb"
