"""Bigger designs from VerilogEval modules (plan in cowork_handoff/BIGGER_DESIGNS_PLAN.md).

python compose.py results/spec_check_<ts>/grok-4.7.jsonl
Joins 6 to 12 VerilogEval modules into each of 20 designs and writes one design-side and one testbench-side case per
design to cases_composed/. Each case folder also holds ref.sv, the reference the testbench instantiates. It is
simulated but never shown to the judge. The two faults of a design are picked so their logs have a similar shape.

Version 3: python compose.py <spec check> --rewrites modules_v3 --designs-only --out designs_v3
uses the second implementations in modules_v3/ for the design (the hidden reference stays canonical), keeps only
modules that have one, and stops after writing the 20 clean designs.
"""
import argparse, csv, json, math, os, random, re, shutil, subprocess, sys, collections
from inject import sites, apply
from build_cases import wsl_path, one_line_diff

DATA = "vendor/verilog-eval/dataset_spec-to-rtl"
WORK, OUT = "work/composed", "cases_composed"
SIZES = [6, 7, 8, 9, 10, 11, 12] * 3
N_DESIGNS, CYCLES, SEED = 20, 3000, 20261003
CAP_BLOCK, CAP_WIRE, CAP_HOOK = 40, 30, 60  # candidate faults simulated per design
WRONG_SIGNAL = False  # version 4 route A2: also list wrong-signal faults (inject.py, op SIG)
CLOCKS = ("clk", "clock")
RESETS = {"reset": "reset", "areset": "reset", "resetn": "~reset", "aresetn": "~reset"}
MISM = re.compile(r"Mismatches: (\d+) in (\d+) samples")
HIT = re.compile(r"Output '(\w+)' has (\d+) mismatches\. First mismatch occurred at time (\d+)\.")


def ports(ref):
    head = ref[ref.index("module RefModule"):]
    head = re.sub(r"//[^\n]*", "", head[head.index("(") + 1:head.index(");")])
    res, d, w = [], None, 1
    for item in head.split(","):
        if not item.strip():
            continue
        if item.split()[0] in ("input", "output"):
            d = item.split()[0]
            m = re.search(r"\[\s*(\d+)\s*:\s*(\d+)\s*\]", item)
            w = abs(int(m.group(1)) - int(m.group(2))) + 1 if m else 1
        res.append((d, re.findall(r"[A-Za-z_]\w*", item)[-1], w))
    return res


REWRITES = None  # folder of second implementations used for the design (version 3), None for canonical code


def load(p):
    ref = open(f"{DATA}/{p}_ref.sv").read()
    ps = ports(ref)
    names = [n for _, n, _ in ps]
    alt = f"{REWRITES}/{p}.sv" if REWRITES else None
    alt = open(alt).read() if alt and os.path.exists(alt) else None
    if alt:  # unique/priority case behaves like case in simulation but prints runtime warnings into the log
        alt = re.sub(r"\b(?:unique0?|priority)\s+(case[zx]?)\b", r"\1", alt)
    return dict(p=p, ref=ref, alt=alt, spec=open(f"{DATA}/{p}_prompt.txt").read(),
                clock=next((n for n in names if n in CLOCKS), None), reset=next((n for n in names if n in RESETS), None),
                ins=[(n, w) for d, n, w in ps if d == "input" and n not in CLOCKS and n not in RESETS],
                outs=[(n, w) for d, n, w in ps if d == "output"])


def vec(w):
    return f"[{w - 1}:0] " if w > 1 else ""


def wire(mods, rng, dead):
    """Blocks in order. Each data input is driven by an earlier block's output (70%) or a new top-level input."""
    blocks, ins, avail, used, src = [], [], [], set(), {}
    for k, m in enumerate(mods):
        b, conn, ups = f"block{k + 1}", {}, 0
        if m["clock"]:
            conn[m["clock"]] = "clk"
        if m["reset"]:
            conn[m["reset"]] = RESETS[m["reset"]]
        for i, (pn, w) in enumerate(m["ins"]):
            if avail and (rng.random() < 0.7 or (i == len(m["ins"]) - 1 and not ups)):
                fresh = [a for a in avail if a[0] not in used]
                s, ws = rng.choice(fresh or avail)
                used.add(s)
                ups += 1
                if ws > w:
                    conn[pn] = f"{s}[{w - 1}:0]" if w > 1 else f"{s}[0]"
                elif ws == w:
                    conn[pn] = s
                else:
                    ins.append((f"{b}_{pn}_hi", w - ws))
                    conn[pn] = f"{{{b}_{pn}_hi, {s}}}"
            else:
                ins.append((f"{b}_{pn}", w))
                conn[pn] = f"{b}_{pn}"
        for pn, w in m["outs"]:
            live = (m["p"], pn) not in dead
            conn[pn] = f"{b}_{pn}" if live else ""
            if live:
                avail.append((f"{b}_{pn}", w))
                src[f"{b}_{pn}"] = (b, pn)
        blocks.append(dict(name=b, p=m["p"], conn=conn))
    return dict(blocks=blocks, ins=ins, outs=[a for a in avail if a[0] not in used],
                wires=[a for a in avail if a[0] in used], src=src)


def block_text(m, name, canonical=False):
    """The module renamed. The design uses the second implementation when there is one, the reference never does."""
    code = m["ref"] if canonical or not m.get("alt") else m["alt"]
    return re.sub(r"\bmodule\s+RefModule\b", f"module {name}", code, count=1)


def top_text(d, name, prefix="", fault=None):
    """fault=(block index, port, expression) changes one connection in the top module."""
    L = [f"module {name} (", "  input clk,", "  input reset,"]
    L += [f"  input {vec(w)}{n}," for n, w in d["ins"]] + [f"  output {vec(w)}{n}," for n, w in d["outs"]]
    L[-1] = L[-1][:-1]
    L += [");", ""] + [f"  wire {vec(w)}{n};" for n, w in d["wires"]] + [""]
    for k, b in enumerate(d["blocks"]):
        conn = dict(b["conn"])
        if fault and fault[0] == k:
            conn[fault[1]] = fault[2]
        items = [f"    .{p}({e})" for p, e in conn.items()]
        L += [f"  {prefix}{b['name']} u{k + 1} ("] + [x + "," for x in items[:-1]] + [items[-1], "  );", ""]
    return "\n".join(L + ["endmodule", ""])


def design_text(d, mods, block_fault=None, wire_fault=None):
    """block_fault=(block index, mutated module text)."""
    parts = [block_fault[1] if block_fault and block_fault[0] == k else block_text(m, b["name"])
             for k, (b, m) in enumerate(zip(d["blocks"], mods))]
    return "\n".join(parts) + "\n" + top_text(d, "TopModule", fault=wire_fault)


def ref_text(d, mods):
    return "\n".join(block_text(m, "ref_" + b["name"], canonical=True) for b, m in zip(d["blocks"], mods)) + "\n" + \
        top_text(d, "RefModule", prefix="ref_")


def rand(w):
    return "$random" if w <= 32 else "{" + ", ".join(["$random"] * math.ceil(w / 32)) + "}"


def tb_text(d, hook=None, probe=False):
    """hook=('ref' or 'dut', port, expression) changes one connection of one instance."""
    ins, outs = d["ins"], d["outs"]
    L = ["`timescale 1 ps / 1 ps", "", "module tb();", "", "  reg clk = 0;", "  initial forever #5 clk = ~clk;", "",
         "  logic reset;"] + [f"  logic {vec(w)}{n};" for n, w in ins]
    L += [f"  wire {vec(w)}{n}_ref, {n}_dut;" for n, w in outs]
    L += ["", "  int errors = 0, errortime = 0, clocks = 0;"] + [f"  int errors_{n} = 0, errortime_{n} = 0;" for n, _ in outs]
    for inst, head, sfx in (("ref", "RefModule good1 (", "_ref"), ("dut", "TopModule top_module1 (", "_dut")):
        conn = {"clk": "clk", "reset": "reset"} | {n: n for n, _ in ins} | {n: n + sfx for n, _ in outs}
        if hook and hook[0] == inst:
            conn[hook[1]] = hook[2]
        items = [f"    .{p}({e})" for p, e in conn.items()]
        L += ["", "  " + head] + [x + "," for x in items[:-1]] + [items[-1], "  );"]
    L += ["", "  initial begin", "    reset = 1;"] + [f"    {n} = 0;" for n, _ in ins]
    L += ["    repeat (3) @(negedge clk);", "    #1 reset = 0;", f"    repeat ({CYCLES}) begin", "      @(negedge clk);", "      #1;"]
    L += [f"      {n} = {rand(w)};" for n, w in ins]
    L += ["      reset = ($random & 255) == 0;", "    end", "    @(negedge clk);", "    $finish;", "  end"]
    R, U = ", ".join(n + "_ref" for n, _ in outs), ", ".join(n + "_dut" for n, _ in outs)
    L += ["", f"  wire tb_match = ({{{R}}} === ({{{R}}} ^ {{{U}}} ^ {{{R}}}));", "",
          "  always @(posedge clk, negedge clk) begin", "    clocks++;", "    if (!tb_match) begin",
          "      if (errors == 0) errortime = $time;", "      errors++;", "    end"]
    for n, _ in outs:
        L += [f"    if ({n}_ref !== ({n}_ref ^ {n}_dut ^ {n}_ref)) begin", f"      if (errors_{n} == 0) errortime_{n} = $time;",
              f"      errors_{n}++;", "    end"]
    L += ["  end", "", "  final begin"]
    for n, _ in outs:
        L += [f"    if (errors_{n}) $display(\"Hint: Output '%s' has %0d mismatches. First mismatch occurred at time %0d.\", \"{n}\", errors_{n}, errortime_{n});",
              f"    else $display(\"Hint: Output '%s' has no mismatches.\", \"{n}\");"]
    L += ['    $display("Hint: Total mismatched samples is %1d out of %1d samples\\n", errors, clocks);',
          '    $display("Simulation finished at %0d ps", $time);', '    $display("Mismatches: %1d in %1d samples", errors, clocks);',
          "  end", "", "  initial begin", "    #1000000", '    $display("TIMEOUT");', "    $finish();", "  end"]
    if probe:  # clean runs only: report signals that never change after the first reset
        sigs = [(n + "_dut", w) for n, w in outs] + [("top_module1." + n, w) for n, w in d["wires"]]
        for i, (s, w) in enumerate(sigs):
            L += [f"  logic {vec(w)}p_first{i};", f"  bit p_seen{i} = 0, p_moved{i} = 0;",
                  f"  always @(negedge clk) if ($time > 40) begin",
                  f"    if (!p_seen{i}) begin p_first{i} = {s}; p_seen{i} = 1; end",
                  f"    else if ({s} !== p_first{i}) p_moved{i} = 1;", "  end",
                  f"  final if (!p_moved{i}) $display(\"STUCK {s}\");"]
    return "\n".join(L + ["", "endmodule", ""])


def describe(e, d):
    m = re.fullmatch(r"\{(\w+), (.+)\}", e)
    if m:
        return f"the top-level input {m.group(1)} as the upper bits and {describe(m.group(2), d)} as the lower bits"
    sig, sl = re.fullmatch(r"(\w+)(\[[^\]]+\])?", e).groups()
    base = f"output {d['src'][sig][1]} of {d['src'][sig][0]}" if sig in d["src"] else f"the top-level input {sig}"
    return base if not sl else (f"bits {sl} of {base}" if ":" in sl else f"bit {sl[1:-1]} of {base}")


def spec_text(d, mods):
    n = len(mods)
    L = ["I would like you to implement a module named TopModule with the following",
         "interface. All input and output ports are one bit unless otherwise", "specified.", "",
         " - input  clk", " - input  reset"]
    L += [f" - input  {s}" + (f" ({w} bits)" if w > 1 else "") for s, w in d["ins"]]
    L += [f" - output {s}" + (f" ({w} bits)" if w > 1 else "") for s, w in d["outs"]]
    L += ["", f"TopModule is built from {n} submodules, block1 to block{n}, each used once. Each submodule is",
          "specified further below. They are connected as follows.", ""]
    clocked = [b["name"] for b, m in zip(d["blocks"], mods) if m["clock"]]
    reset = [b["name"] for b, m in zip(d["blocks"], mods) if m["reset"]]
    if clocked:
        L.append(f" - clk drives the clock input of {', '.join(clocked)}.")
    if reset:
        L.append(f" - reset drives the reset input of {', '.join(reset)}, inverted for a submodule whose reset input is active low.")
    outs = dict(d["outs"])
    for b, m in zip(d["blocks"], mods):
        for pn, _ in m["ins"]:
            L.append(f" - Input {pn} of {b['name']} is driven by {describe(b['conn'][pn], d)}.")
        for pn, _ in m["outs"]:
            e = b["conn"][pn]
            if not e:
                L.append(f" - Output {pn} of {b['name']} is not used.")
            elif e in outs:
                L.append(f" - Output {pn} of {b['name']} drives the top-level output {e}.")
    for b, m in zip(d["blocks"], mods):
        s = re.sub(r"I would like you to implement a module named TopModule with the following\s+interface\.",
                   f"Submodule {b['name']} has the following interface.", m["spec"].strip(), count=1)
        L += ["", f"Submodule {b['name']}", "", re.sub(r"\bTopModule\b", b["name"], s)]
    return "\n".join(L) + "\n"


def write(path, top, tb, ref, spec=None):
    os.makedirs(path, exist_ok=True)
    files = [("TopModule.sv", top), ("tb.sv", tb), ("ref.sv", ref)] + ([("spec.txt", spec)] if spec else [])
    for name, text in files:
        open(f"{path}/{name}", "w", newline="\n").write(text)


SIM_TIMEOUT, SIM_JOBS = 30, 16  # seconds per simulation and simulations at once (compose_huge.py raises the first)


def simulate(dirs):
    """Like build_cases.simulate, plus ref.sv, the hidden reference."""
    if not dirs:
        return
    open(f"{WORK}/list.txt", "w", newline="\n").write("\n".join(wsl_path(x) for x in dirs) + "\n")
    script = r"""cd "$1" && rm -f status sim.log
if iverilog -Wall -Winfloop -Wno-timescale -g2012 -s tb -o sim.vvp TopModule.sv tb.sv ref.sv > compile.log 2>&1; then
  timeout 30 vvp sim.vvp > sim.log 2>&1; rc=$?; [ $rc -eq 124 ] && echo timeout > status || echo ran > status
else echo compile_error > status; fi
rm -f sim.vvp wave.vcd"""
    script = script.replace("timeout 30 ", f"timeout {SIM_TIMEOUT} ")
    open(f"{WORK}/sim1.sh", "w", newline="\n").write(script)
    subprocess.run(["wsl", "-e", "bash", "-c",
                    f"cd '{wsl_path(WORK)}' && xargs -d '\\n' -P {SIM_JOBS} -n 1 bash sim1.sh < list.txt"], check=True)


def result(path):
    status = open(f"{path}/status").read().strip() if os.path.exists(f"{path}/status") else "missing"
    log = open(f"{path}/sim.log", errors="replace").read() if os.path.exists(f"{path}/sim.log") else ""
    m = MISM.search(log)
    return status, log, (int(m.group(1)), int(m.group(2))) if m else None


def shape(log, n_out):
    """Share of outputs that mismatch, share of samples that mismatch, how early the first mismatch comes
    (fraction of the run) and how often a mismatching output is wrong."""
    hits = [(int(c), int(t)) for _, c, t in HIT.findall(log)]
    mism, samples = map(int, MISM.search(log).groups())
    end = int(re.search(r"Simulation finished at (\d+) ps", log).group(1))
    return dict(out_share=round(len(hits) / n_out, 4), sample_share=round(mism / samples, 4),
                first=round(min(t for _, t in hits) / end, 4), hit_rate=round(sum(c for c, _ in hits) / len(hits) / samples, 4))


def scaled(f):
    lg = lambda x: max(math.log10(max(x, 1e-4)), -4) / 4 + 1  # 0.0001 -> 0, 1 -> 1
    return (f["out_share"], lg(f["sample_share"]), f["first"], lg(f["hit_rate"]))


FEATURES = ("out_share", "sample_share", "first", "hit_rate")


def separation(rows, sides=None):
    """Best accuracy any one log-shape number reaches when it alone is used to guess the side (0.5 is a coin flip)."""
    sides = sides or [r["side"] for r in rows]
    n, nd, best = len(sides), sides.count("design"), {}
    for f in FEATURES:
        vals = sorted(zip((r[f] for r in rows), sides))
        b, d_below = 0.5, 0
        for i in range(1, n):
            d_below += vals[i - 1][1] == "design"
            if vals[i - 1][0] < vals[i][0]:
                acc = (d_below + (n - nd) - (i - d_below)) / n  # design below the cut, testbench above it
                b = max(b, acc, 1 - acc)
        best[f] = round(b, 3)
    return best


def shape_check(rows, chance=True):
    """Sara's check: per-side summaries, the separation reached and, for small sets, what random labels reach."""
    out = {}
    for side in ("design", "tb"):
        S = [r for r in rows if r["side"] == side]
        out[side] = {f: dict(median=sorted(r[f] for r in S)[len(S) // 2], low=min(r[f] for r in S), high=max(r[f] for r in S))
                     for f in FEATURES}
    out["separation"] = separation(rows)
    if chance:
        rng, best = random.Random(SEED), []
        for _ in range(1000):
            sides = [r["side"] for r in rows]
            rng.shuffle(sides)
            best.append(max(separation(rows, sides).values()))
        out["chance_95th_percentile"] = sorted(best)[949]
    return out


def changed_line(a, b):
    a, b = a.split("\n"), b.split("\n")
    i = next((i for i in range(len(a)) if i >= len(b) or a[i] != b[i]), 0)
    return i + 1, a[i], b[i] if len(b) == len(a) else ""


def candidates(d, mods, rng):
    """Design side: BLOCK (inject.py inside one block) or WIRE (one connection in the design's top module).
    Testbench side: HOOK (one connection of one instance in the testbench)."""
    block, wirec, hook = [], [], []
    for k, (b, m) in enumerate(zip(d["blocks"], mods)):
        for s in sites(block_text(m, b["name"]), bool(m["clock"]), WRONG_SIGNAL):
            block.append(dict(kind="BLOCK", block=k, site=s, op=s["op"]))
        earlier = [(n, w) for n, w in d["ins"]] + [(n, w) for n, w in d["outs"] + d["wires"]
                                                    if int(d["src"][n][0][5:]) <= k]
        for pn, e in b["conn"].items():
            if pn in CLOCKS:
                wirec.append(dict(kind="WIRE", block=k, port=pn, expr="~clk", op="CLK"))
            elif pn in RESETS:
                wirec.append(dict(kind="WIRE", block=k, port=pn, expr="1'b0" if e == "reset" else "1'b1", op="RST"))
            elif pn in dict(m["ins"]):
                wirec.append(dict(kind="WIRE", block=k, port=pn, expr=f"~{e}", op="INV"))
                w = dict(m["ins"])[pn]
                wirec += [dict(kind="WIRE", block=k, port=pn, expr=n, op="SWAP") for n, wn in earlier if wn == w and n != e]
    for inst in ("dut", "ref"):
        hook += [dict(kind="HOOK", inst=inst, port="clk", expr="~clk", op="CLK"),
                 dict(kind="HOOK", inst=inst, port="reset", expr="1'b0", op="RST")]
        for n, w in d["ins"]:
            hook.append(dict(kind="HOOK", inst=inst, port=n, expr=f"~{n}", op="INV"))
            hook += [dict(kind="HOOK", inst=inst, port=n, expr=a, op="SWAP") for a, wa in d["ins"] if wa == w and a != n]
    for c in (block, wirec, hook):
        rng.shuffle(c)
    return block[:CAP_BLOCK], wirec[:CAP_WIRE], hook[:CAP_HOOK]


def fault_files(c, d, mods):
    """(TopModule.sv, tb.sv) for one candidate fault."""
    if c["kind"] == "BLOCK":
        b, m = d["blocks"][c["block"]], mods[c["block"]]
        return design_text(d, mods, block_fault=(c["block"], apply(block_text(m, b["name"]), c["site"])[0])), tb_text(d)
    if c["kind"] == "WIRE":
        return design_text(d, mods, wire_fault=(c["block"], c["port"], c["expr"])), tb_text(d)
    return design_text(d, mods), tb_text(d, hook=(c["inst"], c["port"], c["expr"]))


def make_pool(spec_check):
    """Step 1: the usable modules, each tested alone, and their outputs that never change (dead)."""
    checks = [json.loads(l) for l in open(spec_check, encoding="utf-8")]
    # only "consistent" modules are used. The listed input assumptions are too noisy to filter on, and the modules
    # with real input limits (one-hot, never both 1) were all marked undecided
    flagged = {r["problem"]: r for r in checks if not r.get("parsed") or r["parsed"].get("verdict") != "consistent"}
    controls = {"Prob132_always_if2", "Prob149_ece241_2013_q4"}  # known problems, only there to test the spec check
    # the one consistent module whose spec limits its inputs (state assumed one-hot). Composed inputs break that,
    # which would leave its outputs undecided by the spec (Cowork R1.1)
    assumes = {"Prob150_review2015_fsmonehot"}
    names = [p for p in open("work/pool_local.txt").read().split() if p not in flagged and p not in controls | assumes
             and (not REWRITES or os.path.exists(f"{REWRITES}/{p}.sv"))]
    stats = collections.Counter(pool_local=len(open("work/pool_local.txt").read().split()), spec_check_flagged=len(flagged))
    shutil.rmtree(WORK, ignore_errors=True)
    os.makedirs(WORK)

    # 1. each module alone with random inputs: outputs that never change are not used
    mods = {p: load(p) for p in names}
    for p, m in mods.items():
        d = wire([m], random.Random(SEED), set())
        write(f"{WORK}/alone/{p}", design_text(d, [m]), tb_text(d, probe=True), ref_text(d, [m]))
    simulate([f"{WORK}/alone/{p}" for p in mods])
    dead, pool = set(), []
    for p, m in mods.items():
        st, log, mm = result(f"{WORK}/alone/{p}")
        if st != "ran" or not mm or mm[0] != 0 or "TIMEOUT" in log:
            stats["alone_fails"] += 1
            continue
        stuck = {s[len("block1_"):-len("_dut")] for s in re.findall(r"STUCK (\S+)", log)}
        dead |= {(p, s) for s in stuck}
        if len(stuck) < len(m["outs"]):
            pool.append(m)
        else:
            stats["alone_all_outputs_stuck"] += 1
    stats["pool"] = len(pool)
    return pool, dead, stats


def main():
    global REWRITES, OUT, SEED, N_DESIGNS, WORK
    ap = argparse.ArgumentParser()
    ap.add_argument("spec_check")
    ap.add_argument("--rewrites", default=None, help="folder of second implementations for the design (version 3)")
    ap.add_argument("--designs-only", action="store_true", help="stop after writing the 20 clean designs")
    ap.add_argument("--out", default=OUT)
    ap.add_argument("--seed", type=int, default=SEED, help="another seed builds a separate set, e.g. the hunter-only set")
    ap.add_argument("--n-designs", type=int, default=N_DESIGNS)
    ap.add_argument("--repeat", type=int, default=1, help="let a module appear up to this many times in one design (huge designs)")
    ap.add_argument("--sizes", default=None, help="module counts to cycle through, e.g. 24,32,40,48 (bigger designs)")
    a = ap.parse_args()
    if a.sizes:
        SIZES[:] = [int(x) for x in a.sizes.split(",")]
    REWRITES, OUT, SEED, N_DESIGNS = a.rewrites, a.out, a.seed, a.n_designs
    WORK = "work/" + os.path.basename(OUT) + "_build"
    pool, dead, stats = make_pool(a.spec_check)
    pool = pool * a.repeat
    print("pool", len(pool), dict(stats))

    # 2. designs: try seeds until the clean design passes, every output and used wire changes, no TIMEOUT
    designs, use = [], collections.Counter()
    for i in range(N_DESIGNS):
        name, picked = f"D{i + 1:02d}", None
        for start in range(0, 400, 16):
            tries = []
            for j in range(start, start + 16):
                rng = random.Random(SEED + 1000 * i + j)
                slack = 1 + 2 * (start // 64)  # least-used first (Cowork R1.4), loosened only after 64 failed tries
                ms = sorted(pool, key=lambda m: use[m["p"]] + slack * rng.random())[:SIZES[i % len(SIZES)]]
                rng.shuffle(ms)
                d = wire(ms, rng, dead)
                path = f"{WORK}/{name}/try{j}"
                write(path, design_text(d, ms), tb_text(d, probe=True), ref_text(d, ms))
                tries.append((j, d, ms, path))
            simulate([t[3] for t in tries])
            for j, d, ms, path in tries:
                st, log, mm = result(path)
                ok = st == "ran" and mm and mm[0] == 0 and "TIMEOUT" not in log and "STUCK" not in log and len(d["outs"]) >= 2
                stats["design_tried"] += 1
                if ok and picked is None:
                    picked = (j, d, ms)
            if picked:
                break
        j, d, ms = picked
        designs.append((name, d, ms, j))
        use.update(m["p"] for m in ms)
        print(name, "size", len(ms), "seed try", j, "outputs", len(d["outs"]), "inputs", len(d["ins"]), flush=True)

    shutil.rmtree(OUT, ignore_errors=True)
    os.makedirs(OUT)
    if a.designs_only:  # version 3: the clean designs only, compose_expected.py builds the cases
        info = []
        for name, d, ms, j in designs:
            write(f"{OUT}/designs/{name}", design_text(d, ms), tb_text(d), ref_text(d, ms), spec_text(d, ms))
            info.append(dict(design=name, modules=[b["p"] for b in d["blocks"]], blocks=d["blocks"], inputs=d["ins"],
                             outputs=d["outs"], wires=d["wires"], seed_try=j))
        json.dump(info, open(f"{OUT}/designs.json", "w"), indent=1)
        with open(f"{OUT}/filter_stats.csv", "w", newline="") as f:
            csv.writer(f).writerows([["item", "count"]] + sorted(stats.items()))
        print("designs", len(designs), dict(stats))
        return

    # 3. candidate faults on both sides, then one matched pair per design
    rows, shapes, info = [], [], []
    for i, (name, d, ms, j) in enumerate(designs):
        rng = random.Random(SEED + 7 * i)
        block, wirec, hook = candidates(d, ms, rng)
        clean_top, clean_tb, ref = design_text(d, ms), tb_text(d), ref_text(d, ms)
        cands = block + wirec + hook
        for n, c in enumerate(cands):
            c["dir"] = f"{WORK}/{name}/cand{n}"
            c["top"], c["tb"] = fault_files(c, d, ms)
            write(c["dir"], c["top"], c["tb"], ref)
        simulate([c["dir"] for c in cands])
        valid = {"design": [], "tb": []}
        for c in cands:
            side = "tb" if c["kind"] == "HOOK" else "design"
            st, log, mm = result(c["dir"])
            clean, new = (clean_tb, c["tb"]) if side == "tb" else (clean_top, c["top"])
            why = (st if st != "ran" else "timeout_line" if "TIMEOUT" in log else "no_mismatch" if not mm or mm[0] == 0
                   else "more_than_one_line" if not one_line_diff(clean, new) else "ok")
            stats[f"{c['kind']}_{why}"] += 1
            if why == "ok":
                c["shape"], c["log"] = shape(log, len(d["outs"])), log
                c["row"] = dict(design=name, side=side, kind=c["kind"], op=c["op"], chosen=False, **c["shape"])
                valid[side].append(c)
                shapes.append(c["row"])
        want = "BLOCK" if i % 2 == 0 else "WIRE"  # half the designs get a logic fault, half a wiring fault
        dsel = [c for c in valid["design"] if c["kind"] == want] or valid["design"]
        dist, dc, tc = min(((math.dist(scaled(a["shape"]), scaled(b["shape"])), n, m) for n, a in enumerate(dsel)
                            for m, b in enumerate(valid["tb"])), default=(None, None, None))
        if dist is None:
            stats["design_without_pair"] += 1
            continue
        dc, tc = dsel[dc], valid["tb"][tc]
        dc["row"]["chosen"] = tc["row"]["chosen"] = True
        spec = spec_text(d, ms)
        write(f"{OUT}/designs/{name}", clean_top, clean_tb, ref, spec)
        info.append(dict(design=name, modules=[b["p"] for b in d["blocks"]], blocks=d["blocks"], inputs=d["ins"],
                         outputs=d["outs"], wires=d["wires"], seed_try=j))
        for side, c in (("design", dc), ("tb", tc)):
            cid = f"{name}_{side}"
            clean, new = (clean_tb, c["tb"]) if side == "tb" else (clean_top, c["top"])
            ln, old, mut = changed_line(clean, new)
            write(f"{OUT}/{cid}", c["top"], c["tb"], ref, spec)
            open(f"{OUT}/{cid}/sim.log", "w", newline="\n").write(c["log"])
            meta = dict(design=name, side=side, kind=c["kind"], operator=c["op"],
                        block=d["blocks"][c["block"]]["name"] if "block" in c else "",
                        problem=d["blocks"][c["block"]]["p"] if "block" in c else "", instance=c.get("inst", ""),
                        line_number=ln, original_line=old.strip(), mutated_line=mut.strip(), n_modules=len(ms),
                        design_lines=clean_top.count("\n"), outputs=len(d["outs"]), pair_distance=round(dist, 4),
                        mismatches=int(MISM.search(c["log"]).group(1)), samples=int(MISM.search(c["log"]).group(2)), **c["shape"])
            json.dump(meta, open(f"{OUT}/{cid}/meta.json", "w"), indent=2)
            rows.append(dict(case_id=cid, **meta))
        print(name, "pair", dc["kind"], dc["op"], "vs", tc["kind"], tc["op"], "distance", round(dist, 3),
              "valid", len(valid["design"]), len(valid["tb"]), flush=True)

    # 4. the chosen cases must give the same log on a second run
    again = []
    for r in rows:
        path = f"{WORK}/again/{r['case_id']}"
        write(path, open(f"{OUT}/{r['case_id']}/TopModule.sv").read(), open(f"{OUT}/{r['case_id']}/tb.sv").read(),
              open(f"{OUT}/{r['case_id']}/ref.sv").read())
        again.append((r, path))
    simulate([p for _, p in again])
    stats["rerun_differs"] = sum(result(p)[1] != open(f"{OUT}/{r['case_id']}/sim.log").read() for r, p in again)

    check = dict(chosen_pairs=shape_check(rows), all_valid_candidates=shape_check(shapes, chance=False))
    json.dump(check, open(f"{OUT}/shape_check.json", "w"), indent=1)
    print("shape check", json.dumps({k: (v["separation"], v.get("chance_95th_percentile")) for k, v in check.items()}))
    json.dump(info, open(f"{OUT}/designs.json", "w"), indent=1)
    for fn, data in (("index.csv", rows), ("shapes.csv", shapes)):
        with open(f"{OUT}/{fn}", "w", newline="") as f:
            w = csv.DictWriter(f, fieldnames=list(data[0]))
            w.writeheader()
            w.writerows(data)
    with open(f"{OUT}/filter_stats.csv", "w", newline="") as f:
        csv.writer(f).writerows([["item", "count"]] + sorted(stats.items()))
    print("cases", len(rows), dict(stats))


if __name__ == "__main__":
    main()
