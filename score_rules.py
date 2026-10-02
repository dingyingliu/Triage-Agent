"""Score shortcut rules on a set of cases (prereg_composed.md, check before the judge run).

python score_rules.py <rules folder> <cases folder> [<cases folder> ...]
Each rule is a Python file defining rule(case_dir) -> "design" or "tb". A rule gets a folder holding only the four
files the judge sees (spec.txt, sim.log, TopModule.sv, tb.sv). The true side comes from each case's meta.json.
Prints, per rule and cases folder, how many cases the rule gets right.
"""
import glob, importlib.util, json, os, shutil, sys

VISIBLE = ("spec.txt", "sim.log", "TopModule.sv", "tb.sv")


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
        labels[cid] = json.load(open(f"{d}/meta.json"))["side"]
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
            right = errors = 0
            for cid, side in labels.items():
                try:
                    right += rule(f"{out}/{cid}") == side
                except Exception:
                    errors += 1
            results[f"{name} on {cases}"] = dict(right=right, n=len(labels), share=round(right / len(labels), 3), errors=errors)
            print(f"{name:40s} {cases:28s} {right}/{len(labels)} ({100 * right / len(labels):.0f}%)" + (f", {errors} errors" if errors else ""))
    json.dump(results, open(f"{rules_dir}/scores.json", "w"), indent=1)


if __name__ == "__main__":
    main()
