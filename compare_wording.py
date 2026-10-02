"""Exploratory wording check (not pre-registered): main run vs tb-wording variant on the 40 testbench-side cases.
python compare_wording.py results/wording_tb_<ts>
Before = main run (results/full_*, with results/retry_* replacing provider errors), re-parsed exactly as analyze.py does.
"""
import csv, glob, json, sys
from run_judge import parse

after_dir = sys.argv[1]
tb_cases = [r["case_id"] for r in csv.DictReader(open("cases/index.csv")) if r["side"] == "tb"]


def verdict(r):
    """'right', 'wrong' or 'invalid' for a testbench-side case."""
    if r.get("content") is None:
        return "invalid"
    pred, _ = parse(r["content"])
    if pred is None:
        return "invalid"
    return "right" if pred else "wrong"


def load(pattern):
    out = {}
    for f in glob.glob(pattern):
        for l in open(f, encoding="utf-8"):
            r = json.loads(l)
            out[(r["slot"], r["case_id"])] = r
    return out


before = load("results/full_*/*.jsonl")
before.update(load("results/retry_*/*.jsonl"))
after = load(f"{after_dir}/*.jsonl")
slots = sorted({s for s, _ in after})

rows, lines = [], []
for s in slots:
    b = {c: verdict(before[(s, c)]) for c in tb_cases}
    a = {c: verdict(after[(s, c)]) for c in tb_cases if (s, c) in after}
    assert len(a) == 40, (s, len(a))
    up = [c for c in tb_cases if b[c] != "right" and a[c] == "right"]
    down = [c for c in tb_cases if b[c] == "right" and a[c] != "right"]
    cost = sum(after[(s, c)].get("cost_usd") or 0 for c in tb_cases)
    rows.append(dict(model=s, right_before=sum(v == "right" for v in b.values()), right_after=sum(v == "right" for v in a.values()),
                     invalid_before=sum(v == "invalid" for v in b.values()), invalid_after=sum(v == "invalid" for v in a.values()),
                     wrong_to_right=up, right_to_wrong=down, cost=cost,
                     before_detail={c: b[c] for c in up + down}, after_detail={c: a[c] for c in up + down}))
json.dump(rows, open(f"{after_dir}/comparison.json", "w"), indent=2)
for r in rows:
    print(r["model"], r["right_before"], "->", r["right_after"], "| invalid", r["invalid_before"], "->", r["invalid_after"],
          "| up", r["wrong_to_right"], "| down", r["right_to_wrong"], {c: (r["before_detail"][c], r["after_detail"][c]) for c in r["right_to_wrong"]}, f"${r['cost']:.3f}")
print("total cost $%.3f" % sum(r["cost"] for r in rows))
