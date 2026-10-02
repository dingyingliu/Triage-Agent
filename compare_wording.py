"""Exploratory wording check (not pre-registered): main run vs tb-wording variant.
python compare_wording.py results/wording_tb_<ts> [results/wording_tb_<ts> ...]
Each folder holds the variant's answers for one side (all *_tb or all *_design cases).
Before = main run (results/full_*, with results/retry_* replacing provider errors), re-parsed exactly as analyze.py does.
Writes comparison.json into the last folder given. With both sides given, also compares the two sides together.
"""
import csv, glob, json, sys
from run_judge import parse

side_of = {r["case_id"]: r["side"] for r in csv.DictReader(open("cases/index.csv"))}


def pred(r):
    """True (names the testbench), False (names the design) or None (invalid)."""
    return None if r.get("content") is None else parse(r["content"])[0]


def verdict(r):
    """'right', 'wrong' or 'invalid'."""
    p = pred(r)
    if p is None:
        return "invalid"
    return "right" if p == (side_of[r["case_id"]] == "tb") else "wrong"


def reading(d, t, share):
    """prereg.md rules as analyze.py applies them (d, t: accuracy per side; share: testbench share of valid answers)."""
    if d < 0.75 or t < 0.75 or not (0.35 <= share <= 0.65):
        return "Gap"
    return "Easy" if d >= 0.9 and t >= 0.9 else "Unclear"


def load(pattern):
    out = {}
    for f in glob.glob(pattern):
        for l in open(f, encoding="utf-8"):
            r = json.loads(l)
            out[(r["slot"], r["case_id"])] = r
    return out


before = load("results/full_*/*.jsonl")
before.update(load("results/retry_*/*.jsonl"))

rows = []
for d in sys.argv[1:]:
    after = load(f"{d}/*.jsonl")
    sides = {side_of[c] for _, c in after}
    assert len(sides) == 1, (d, sides)
    side = sides.pop()
    cases = [c for c, s in side_of.items() if s == side]
    for s in sorted({s for s, _ in after}):
        b = {c: verdict(before[(s, c)]) for c in cases}
        a = {c: verdict(after[(s, c)]) for c in cases if (s, c) in after}
        assert len(a) == 40, (s, len(a))
        up = [c for c in cases if b[c] != "right" and a[c] == "right"]
        down = [c for c in cases if b[c] == "right" and a[c] != "right"]
        rows.append(dict(model=s, side=side, right_before=sum(v == "right" for v in b.values()), right_after=sum(v == "right" for v in a.values()),
                         invalid_before=sum(v == "invalid" for v in b.values()), invalid_after=sum(v == "invalid" for v in a.values()),
                         tb_named_before=sum(pred(before[(s, c)]) is True for c in cases), tb_named_after=sum(pred(after[(s, c)]) is True for c in cases),
                         wrong_to_right=up, right_to_wrong=down, cost=sum(after[(s, c)].get("cost_usd") or 0 for c in cases),
                         before_detail={c: b[c] for c in up + down}, after_detail={c: a[c] for c in up + down}))
for r in rows:
    print(r["side"], r["model"], r["right_before"], "->", r["right_after"], "| invalid", r["invalid_before"], "->", r["invalid_after"],
          "| up", r["wrong_to_right"], "| down", r["right_to_wrong"], {c: (r["before_detail"][c], r["after_detail"][c]) for c in r["right_to_wrong"]}, f"${r['cost']:.3f}")
print("total cost $%.3f" % sum(r["cost"] for r in rows))

by_model = {}
for r in rows:
    by_model.setdefault(r["model"], {})[r["side"]] = r
for m, x in sorted(by_model.items()):
    if len(x) < 2:
        continue
    both = dict(model=m, side="both")
    for when in ("before", "after"):
        right = {s: x[s][f"right_{when}"] for s in ("design", "tb")}
        valid = 80 - x["design"][f"invalid_{when}"] - x["tb"][f"invalid_{when}"]
        share = (x["design"][f"tb_named_{when}"] + x["tb"][f"tb_named_{when}"]) / valid
        both.update({f"right_{when}": right["design"] + right["tb"], f"invalid_{when}": 80 - valid,
                     f"tb_share_{when}": round(share, 3), f"reading_{when}": reading(right["design"] / 40, right["tb"] / 40, share)})
    rows.append(both)
    print("both", m, both["right_before"], "->", both["right_after"], "of 80 | names tb", both["tb_share_before"], "->", both["tb_share_after"],
          "|", both["reading_before"], "->", both["reading_after"])
json.dump(rows, open(f"{sys.argv[-1]}/comparison.json", "w"), indent=2)
