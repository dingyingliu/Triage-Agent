"""Score shortcut rules on a set of cases (prereg_composed.md, check before the judge run).

python score_rules.py <rules folder> <cases folder> [<cases folder> ...] [--exclude-faults-of <real cases folder>] [--no-spec]
Each rule is a Python file defining rule(case_dir) -> "design" or "tb". A rule gets a folder holding only the four
files the judge sees (spec.txt, sim.log, TopModule.sv, tb.sv). The true side and the fault operator come from each
case's meta.json. Prints, per rule and cases folder, the share right overall, on changed constants (CON) and on the
other operators, and the share reweighted to the real set's mix (12 CON against 8 others in version 3, Cowork R8.2, or
the mix of the real set given with --exclude-faults-of). With --no-spec, each submodule's spec paragraph is left empty
in the copy the rules see, which measures what a rule gets from the code alone (Cowork R12.1).
"""
import glob, importlib.util, json, os, random, re, shutil, sys

VISIBLE = ("spec.txt", "sim.log", "TopModule.sv", "tb.sv")
REAL_CON_SHARE = 12 / 20


def fault_of(case_dir):
    """(problem, original line, changed line). Both cases of a pair carry the same fault."""
    m = json.load(open(f"{case_dir}/meta.json"))
    return m["problem"], m["original_line"], m["mutated_line"]


def faults(cases):
    return {fault_of(d) for d in glob.glob(f"{cases}/D*_design")}


def without_spec(text):
    """The spec with every submodule paragraph left empty. The top module's ports and connections stay."""
    return re.sub(r"^(Submodule block\d+\n).*?(?=^Submodule block\d+\n|\Z)", r"\1\n", text, flags=re.S | re.M)


def mirror(cases, skip=frozenset(), no_spec=False):
    """A copy with only the judge-visible files, so a rule cannot read the hidden ones. Folders get anonymous names in
    a shuffled order, so neither a folder's name nor its neighbours give the side away (version 3 code review)."""
    out = f"work/mirror_{os.path.basename(os.path.normpath(cases))}" + ("_nospec" if no_spec else "")
    shutil.rmtree(out, ignore_errors=True)
    dirs = [d for d in sorted(glob.glob(f"{cases}/D*_*")) if fault_of(d) not in skip]  # pairs sharing a real-set fault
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
        labels[cid] = (meta["side"], "CON" if meta["operator"] == "CON" else "other")
    return out, labels


def main():
    args = sys.argv[1:]
    no_spec = "--no-spec" in args
    args = [x for x in args if x != "--no-spec"]
    skip = set()
    if "--exclude-faults-of" in args:
        global REAL_CON_SHARE
        k = args.index("--exclude-faults-of")
        skip = faults(args[k + 1])
        ops = [json.load(open(f))["operator"] for f in glob.glob(f"{args[k + 1]}/D*_design/meta.json")]
        REAL_CON_SHARE = ops.count("CON") / len(ops)  # reweight to that real set's mix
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
            hit = {"CON": [0, 0], "other": [0, 0]}
            by_side = {"design": [0, 0], "tb": [0, 0]}
            errors = 0
            for cid, (side, group) in labels.items():
                try:
                    ok = rule(f"{out}/{cid}") == side
                except Exception:
                    ok, errors = False, errors + 1
                hit[group][0] += ok
                hit[group][1] += 1
                by_side[side][0] += ok
                by_side[side][1] += 1
            right, n = hit["CON"][0] + hit["other"][0], len(labels)
            share = lambda g: hit[g][0] / hit[g][1] if hit[g][1] else float("nan")
            reweighted = REAL_CON_SHARE * share("CON") + (1 - REAL_CON_SHARE) * share("other")
            results[f"{name} on {cases}" + (" without spec" if no_spec else "")] = dict(right=right, n=n, share=round(right / n, 3), con=hit["CON"], other=hit["other"],
                                                 reweighted=round(reweighted, 3), design_side=by_side["design"], tb_side=by_side["tb"],
                                                 errors=errors)
            print(f"{name:10s} {os.path.basename(cases):18s} {right}/{n} ({100 * right / n:.0f}%)  CON {hit['CON'][0]}/{hit['CON'][1]}"
                  f"  other {hit['other'][0]}/{hit['other'][1]}  reweighted {100 * reweighted:.0f}%  design side {by_side['design'][0]}/{by_side['design'][1]}"
                  f"  tb side {by_side['tb'][0]}/{by_side['tb'][1]}" + (f"  {errors} errors" if errors else ""))
    json.dump(results, open(f"{rules_dir}/scores" + ("_nospec" if no_spec else "") + ".json", "w"), indent=1)


if __name__ == "__main__":
    main()
