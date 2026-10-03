"""Chooses the 40 pairs of version 4 route A2 (prereg_composed_v4.md, Selection, Cowork R15.2).

python select_a2.py <candidates folder> <tags 1 .csv> <tags 2 .jsonl> <out folder> [--drop D07 D31 ...]
Going through the designs in build order, a design whose fault both taggers call behavioural joins the behavioural
half until it has 20 pairs. Then, again in build order, a design whose fault both call literal joins the literal half
until the set has 40 pairs. If literal faults run short, further behavioural faults fill the set. No module holds
more than two faults. A fault the taggers disagree on is left out, and so is a pair whose two logs are not exact
mirror images.
--drop names designs whose label a checker did not confirm. The script stops if it reaches a design without tags
from both taggers before the set is full, so the choice never depends on which faults happen to be tagged.
"""
import collections, csv, json, os, shutil, sys
from score_rules import logs_mirror

HALF, TOTAL, PER_MODULE = 20, 40, 2


def main():
    args = sys.argv[1:]
    drop = set(args[args.index("--drop") + 1:]) if "--drop" in args else set()
    cands, f1, f2, out = args[:4]
    t1 = {r["design"]: r["tag"] for r in csv.DictReader(open(f1, encoding="utf-8"))}
    t2 = {j["id"]: j["tag"] for j in map(json.loads, open(f2, encoding="utf-8"))}
    rows = {r["design"]: r for r in csv.DictReader(open(f"{cands}/index.csv")) if r["side"] == "design"}
    order = sorted(rows, key=lambda d: int(d[1:]))
    chosen, per_module, log = {}, collections.Counter(), {}
    for k, half in enumerate(("behavioural", "literal", "behavioural")):  # the third pass fills up if literal faults run short
        for d in order:
            if sum(h == "behavioural" for h in chosen.values()) >= HALF and k == 0 or len(chosen) >= TOTAL:
                break
            if d in chosen:
                continue
            if d not in t1 or d not in t2:
                sys.exit(f"{d} has no tags from both taggers yet, tag further before selecting")
            why = ("label not confirmed" if d in drop else "logs are not mirror images" if not logs_mirror(cands, d)
                   else "taggers disagree" if t1[d] != t2[d] else "other half" if t1[d] != half
                   else "module already holds two" if per_module[rows[d]["problem"]] >= PER_MODULE else None)
            if why is None:
                chosen[d] = half
                per_module[rows[d]["problem"]] += 1
            elif why != "other half":
                log[d] = why
    shutil.rmtree(out, ignore_errors=True)
    os.makedirs(f"{out}/designs")
    index = []
    for d in sorted(chosen, key=lambda d: int(d[1:])):
        for side in ("design", "tb"):
            shutil.copytree(f"{cands}/{d}_{side}", f"{out}/{d}_{side}")
            meta = json.load(open(f"{out}/{d}_{side}/meta.json"))
            meta["half"] = chosen[d]
            json.dump(meta, open(f"{out}/{d}_{side}/meta.json", "w"), indent=2)
            index.append(dict(case_id=f"{d}_{side}", **meta))
        shutil.copytree(f"{cands}/designs/{d}", f"{out}/designs/{d}")
    with open(f"{out}/index.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(index[0]))
        w.writeheader()
        w.writerows(index)
    with open(f"{out}/selection.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["design", "problem", "operator", "tagger_1", "tagger_2", "decision"])
        for d in order:
            if d in t1 and d in t2:
                w.writerow([d, rows[d]["problem"], rows[d]["operator"], t1[d], t2[d], chosen.get(d) or log.get(d) or "not needed"])
    halves = collections.Counter(chosen.values())
    ops = collections.Counter((chosen[d], rows[d]["operator"]) for d in chosen)
    print(f"chosen {len(chosen)} pairs: {dict(halves)}; modules {len(per_module)}; by half and operator {dict(sorted(ops.items()))}")
    print("left out:", dict(collections.Counter(log.values())))


if __name__ == "__main__":
    main()
