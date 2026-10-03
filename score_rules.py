"""Score shortcut rules on a set of cases (prereg_composed.md and prereg_composed_v4.md, check before the judge run).

python score_rules.py <rules folder> <cases folder> [<cases folder> ...] [--exclude-faults-of <real cases folder>] [--no-spec]
Each rule is a Python file defining rule(case_dir) -> "design" or "tb". A rule gets a folder holding only the four
files the judge sees (spec.txt, sim.log, TopModule.sv, tb.sv). The true side and the fault operator come from each
case's meta.json. Prints, per rule and cases folder, the share right overall, per side and per operator, and the share
reweighted to the real set's mix of operators. Without --exclude-faults-of that mix is version 3's (12 changed
constants against 8 others, Cowork R8.2). With it, pairs that share a fault with the real set are left out and the
mix is that real set's share of every operator (Cowork R15.5). A pair whose two logs are not exact mirror images is
always left out. With --no-spec, each submodule's spec paragraph is
left empty in the copy the rules see, which measures what a rule gets from the code alone (Cowork R12.1).
"""
import collections, glob, importlib.util, json, os, random, re, shutil, sys

VISIBLE = ("spec.txt", "sim.log", "TopModule.sv", "tb.sv")
REAL_SHARE = None  # operator -> share of the real set's faults, or None for version 3's mix


def fault_of(case_dir):
    """(problem, original line, changed line). Both cases of a pair carry the same fault."""
    m = json.load(open(f"{case_dir}/meta.json"))
    return m["problem"], m["original_line"], m["mutated_line"]


def faults(cases):
    return {fault_of(d) for d in glob.glob(f"{cases}/D*_design")}


def logs_mirror(cases, design):
    """True if the pair's two logs are exact mirror images: Got and Expected swapped on every mismatch line and
    everything else identical. Otherwise something in the log, such as an unknown value, could tell the sides apart."""
    lines = []
    for l in open(f"{cases}/{design}_design/sim.log").read().split("\n"):
        if l.startswith("Mismatch at time"):
            head, rest = l.split(" Got ", 1)
            got, exp = rest.split(". Expected ", 1)
            l = f"{head} Got {exp.rstrip('.')}. Expected {got}."
        lines.append(l)
    return "\n".join(lines) == open(f"{cases}/{design}_tb/sim.log").read()


def without_spec(text):
    """The spec with every submodule paragraph left empty. The top module's ports and connections stay."""
    return re.sub(r"^(Submodule block\d+\n).*?(?=^Submodule block\d+\n|\Z)", r"\1\n", text, flags=re.S | re.M)


def mirror(cases, skip=frozenset(), no_spec=False):
    """A copy with only the judge-visible files, so a rule cannot read the hidden ones. Folders get anonymous names in
    a shuffled order, so neither a folder's name nor its neighbours give the side away (version 3 code review)."""
    out = f"work/mirror_{os.path.basename(os.path.normpath(cases))}" + ("_nospec" if no_spec else "")
    shutil.rmtree(out, ignore_errors=True)
    dirs = [d for d in sorted(glob.glob(f"{cases}/D*_*")) if fault_of(d) not in skip  # pairs sharing a real-set fault
            and logs_mirror(cases, os.path.basename(d).split("_")[0])]  # and pairs whose logs are not mirror images
    random.Random(7).shuffle(dirs)
    labels = {}
    for k, d in enumerate(dirs):
        cid = f"c{k + 1:04d}"
        os.makedirs(f"{out}/{cid}")
        for f in VISIBLE:
            shutil.copy(f"{d}/{f}", f"{out}/{cid}/{f}")
        if no_spec:
            text = open(f"{d}/spec.txt", encoding="utf-8").read()
            open(f"{out}/{cid}/spec.txt", "w", encoding="utf-8").write(without_spec(text))
        meta = json.load(open(f"{d}/meta.json"))
        labels[cid] = (meta["side"], meta["operator"])
    return out, labels


def reweighted(hit):
    """Share right, reweighted to the real set's mix of operators. Operators the scored set lacks are left out."""
    if REAL_SHARE is None:
        other = [sum(v[k] for op, v in hit.items() if op != "CON") for k in (0, 1)]
        groups = [(12 / 20, hit.get("CON", [0, 0])), (8 / 20, other)]
    else:
        groups = [(w, hit[op]) for op, w in REAL_SHARE.items() if op in hit]
    groups = [(w, h) for w, h in groups if h[1]]
    return sum(w * h[0] / h[1] for w, h in groups) / sum(w for w, _ in groups) if groups else float("nan")


def main():
    global REAL_SHARE
    args = sys.argv[1:]
    no_spec = "--no-spec" in args
    args = [x for x in args if x != "--no-spec"]
    skip = set()
    if "--exclude-faults-of" in args:
        k = args.index("--exclude-faults-of")
        skip = faults(args[k + 1])
        ops = collections.Counter(json.load(open(f))["operator"] for f in glob.glob(f"{args[k + 1]}/D*_design/meta.json"))
        REAL_SHARE = {op: n / sum(ops.values()) for op, n in ops.items()}
        args = args[:k] + args[k + 2:]
    rules_dir, sets = args[0], args[1:]
    rules = {}
    for f in sorted(glob.glob(f"{rules_dir}/*.py")):
        spec = importlib.util.spec_from_file_location(os.path.basename(f)[:-3], f)
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        rules[os.path.basename(f)[:-3]] = mod.rule
    results = {}
    for cases in sets:
        out, labels = mirror(cases, skip, no_spec)
        for name, rule in rules.items():
            hit = collections.defaultdict(lambda: [0, 0])  # operator -> [right, cases]
            by_side = {"design": [0, 0], "tb": [0, 0]}
            errors = 0
            for cid, (side, op) in labels.items():
                try:
                    ok = rule(f"{out}/{cid}") == side
                except Exception:
                    ok, errors = False, errors + 1
                hit[op][0] += ok
                hit[op][1] += 1
                by_side[side][0] += ok
                by_side[side][1] += 1
            right, n = sum(h[0] for h in hit.values()), len(labels)
            rw = reweighted(hit)
            results[f"{name} on {cases}" + (" without spec" if no_spec else "")] = dict(
                right=right, n=n, share=round(right / n, 3), reweighted=round(rw, 3), by_operator=dict(sorted(hit.items())),
                design_side=by_side["design"], tb_side=by_side["tb"], errors=errors)
            mix = "reweighted" if REAL_SHARE else "reweighted to version 3's mix"  # only a held-out set needs the real set's mix
            print(f"{name:10s} {os.path.basename(cases):18s} {right}/{n} ({100 * right / n:.0f}%)  {mix} {100 * rw:.0f}%"
                  f"  design side {by_side['design'][0]}/{by_side['design'][1]}  tb side {by_side['tb'][0]}/{by_side['tb'][1]}  "
                  + " ".join(f"{op} {h[0]}/{h[1]}" for op, h in sorted(hit.items())) + (f"  {errors} errors" if errors else ""))
    json.dump(results, open(f"{rules_dir}/scores" + ("_nospec" if no_spec else "") + ".json", "w"), indent=1)


if __name__ == "__main__":
    main()
