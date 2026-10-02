"""Score shortcut rules on a set of cases (prereg_composed.md, check before the judge run).

python score_rules.py <rules folder> <cases folder> [<cases folder> ...]
Each rule is a Python file defining rule(case_dir) -> "design" or "tb". A rule gets a folder holding only the four
files the judge sees (spec.txt, sim.log, TopModule.sv, tb.sv). The true side and the fault operator come from each
case's meta.json. Prints, per rule and cases folder, the share right overall, on changed constants (CON) and on the
other operators, and the share reweighted to the real set's mix (12 CON against 8 others, Cowork R8.2).
"""
import glob, importlib.util, json, os, shutil, sys

VISIBLE = ("spec.txt", "sim.log", "TopModule.sv", "tb.sv")
REAL_CON_SHARE = 12 / 20


def mirror(cases):
    """A copy with only the judge-visible files, so a rule cannot read the hidden ones."""
    out = f"work/mirror_{os.path.basename(os.path.normpath(cases))}"
    shutil.rmtree(out, ignore_errors=True)
    labels = {}
    for d in sorted(glob.glob(f"{cases}/D*_*")):
        cid = os.path.basename(d)
        os.makedirs(f"{out}/{cid}")
        for f in VISIBLE:
            shutil.copy(f"{d}/{f}", f"{out}/{cid}/{f}")
        meta = json.load(open(f"{d}/meta.json"))
        labels[cid] = (meta["side"], "CON" if meta["operator"] == "CON" else "other")
    return out, labels


def main():
    rules_dir, sets = sys.argv[1], sys.argv[2:]
    rules = {}
    for f in sorted(glob.glob(f"{rules_dir}/*.py")):
        spec = importlib.util.spec_from_file_location(os.path.basename(f)[:-3], f)
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        rules[os.path.basename(f)[:-3]] = mod.rule
    results = {}
    for cases in sets:
        out, labels = mirror(cases)
        for name, rule in rules.items():
            hit = {"CON": [0, 0], "other": [0, 0]}
            errors = 0
            for cid, (side, group) in labels.items():
                try:
                    ok = rule(f"{out}/{cid}") == side
                except Exception:
                    ok, errors = False, errors + 1
                hit[group][0] += ok
                hit[group][1] += 1
            right, n = hit["CON"][0] + hit["other"][0], len(labels)
            share = lambda g: hit[g][0] / hit[g][1] if hit[g][1] else float("nan")
            reweighted = REAL_CON_SHARE * share("CON") + (1 - REAL_CON_SHARE) * share("other")
            results[f"{name} on {cases}"] = dict(right=right, n=n, share=round(right / n, 3), con=hit["CON"], other=hit["other"],
                                                 reweighted=round(reweighted, 3), errors=errors)
            print(f"{name:34s} {os.path.basename(cases):18s} {right}/{n} ({100 * right / n:.0f}%)  CON {hit['CON'][0]}/{hit['CON'][1]}"
                  f"  other {hit['other'][0]}/{hit['other'][1]}  reweighted {100 * reweighted:.0f}%" + (f"  {errors} errors" if errors else ""))
    json.dump(results, open(f"{rules_dir}/scores.json", "w"), indent=1)


if __name__ == "__main__":
    main()
