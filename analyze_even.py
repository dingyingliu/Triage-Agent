"""Tables for the even-handed prompt run (prereg_composed_v4.md, addition of 3 October 2026).

python analyze_even.py results/even_main_<ts> [slot,slot,...]
Writes results/even_summary.csv and results/even_pairs.csv, prints the tables as markdown.
The MAGE columns come from results/composed_20261003_151055Z with results/retry_20261003_153444Z filled in.
"""
import csv, glob, json, math, os, sys

CASES, CEILING = "cases_composed_v4", 0.568
MAGE, MAGE_RETRY = "results/composed_20261003_151055Z", "results/retry_20261003_153444Z"
SMOKE = ("D02", "D03", "D04", "D05", "D06")  # the pairs the prompt was shaped on
idx = {r["case_id"]: r for r in csv.DictReader(open(f"{CASES}/index.csv"))}
designs = sorted({r["design"] for r in idx.values()})


def interval(k, n, z=1.96):
    p, d = k / n, 1 + z * z / n
    c, h = (p + z * z / (2 * n)) / d, z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / d
    return c - h, c + h


def reading(d, t, share):  # as analyze_composed.py
    if d < 0.75 or t < 0.75 or not (0.35 <= share <= 0.65):
        return "Gap"
    return "Easy" if d >= 0.9 and t >= 0.9 else "Unclear"


def load(folder, slot):
    """case_id -> the last record without an API error."""
    out = {}
    if os.path.exists(f"{folder}/{slot}.jsonl"):
        for l in open(f"{folder}/{slot}.jsonl", encoding="utf-8"):
            r = json.loads(l)
            if not r.get("api_error"):
                out[r["case_id"]] = r
    return out


def mage(slot):
    """case_id -> 'design', 'tb' or None, from MAGE's prompt."""
    recs = load(MAGE, slot) | {k: v for k, v in load(MAGE_RETRY, slot).items()}
    return {c: (None if r.get("prediction") is None else "tb" if r["prediction"] else "design") for c, r in recs.items()}


def pairs(ans, ds):
    """right, design twice, testbench twice, both wrong (swapped), has an unusable answer."""
    k = dict(right=0, design2=0, tb2=0, swapped=0, unusable=0)
    for d in ds:
        a, b = ans.get(f"{d}_design"), ans.get(f"{d}_tb")
        k["unusable" if a is None or b is None else "right" if (a, b) == ("design", "tb") else "design2" if a == b == "design"
          else "tb2" if a == b == "tb" else "swapped"] += 1
    return k


folder = sys.argv[1]
slots = sys.argv[2].split(",") if len(sys.argv) > 2 else sorted(os.path.basename(f)[:-6] for f in glob.glob(f"{folder}/*.jsonl"))
main_ds = [d for d in designs if d not in SMOKE]
rows, pair_rows = [], []
for s in slots:
    R = load(folder, s)
    ans = {c: r["answer"] for c, r in R.items()}
    side = lambda ds, sd: sum(ans.get(f"{d}_{sd}") == sd for d in ds)
    p, ps, pa = pairs(ans, main_ds), pairs(ans, list(SMOKE)), pairs(ans, designs)
    valid = [a for c, a in ans.items() if a and c.split("_")[0] in main_ds]
    n = len(main_ds)
    beh = [c for c in idx if idx[c]["half"] == "behavioural"]
    kb = sum(ans.get(c) == idx[c]["side"] for c in beh)
    m = mage(s)
    pm = pairs(m, main_ds) if m else None
    first = {d: R[f"{d}_design"]["tb_first"] for d in designs if f"{d}_design" in R}
    rows.append(dict(
        slot=s, answers=len(R), pairs_right_main=p["right"], pairs_main=n, design_twice=p["design2"], tb_twice=p["tb2"], swapped=p["swapped"],
        pairs_with_unusable=p["unusable"], design_side_right=side(main_ds, "design"), tb_side_right=side(main_ds, "tb"),
        reading=reading(side(main_ds, "design") / n, side(main_ds, "tb") / n, sum(a == "tb" for a in valid) / max(1, len(valid))),
        pairs_right_shaped=ps["right"], pairs_right_all40=pa["right"],
        behavioural_right=kb, behavioural_n=len(beh), behavioural_low=round(interval(kb, len(beh))[0], 3),
        surface="more than surface reading" if interval(kb, len(beh))[0] > CEILING else "no better than surface reading",
        pairs_right_behavioural=pairs(ans, [d for d in main_ds if idx[f"{d}_tb"]["half"] == "behavioural"])["right"],
        pairs_right_literal=pairs(ans, [d for d in main_ds if idx[f"{d}_tb"]["half"] == "literal"])["right"],
        pairs_right_design_first=pairs(ans, [d for d in main_ds if first.get(d) is False])["right"],
        pairs_right_tb_first=pairs(ans, [d for d in main_ds if first.get(d) is True])["right"],
        cut_off=sum(r["invalid_reason"] == "cut off at the token limit" for r in R.values()),
        other_unusable=sum(r["answer"] is None and r["invalid_reason"] != "cut off at the token limit" for r in R.values()),
        loose_rule=sum(r.get("scored_by") == "loose" for r in R.values()),
        median_thinking_tokens=sorted(r.get("reasoning_tokens") or 0 for r in R.values())[len(R) // 2] if R else None,
        cost_usd=round(sum(r.get("cost_usd") or 0 for r in R.values()), 2),
        providers=";".join(sorted({str(r.get("provider")) for r in R.values()})),
        mage_pairs_right_main=pm["right"] if pm else "", mage_design_twice=pm["design2"] if pm else "",
        mage_design_side=sum(m.get(f"{d}_design") == "design" for d in main_ds) if m else "",
        mage_tb_side=sum(m.get(f"{d}_tb") == "tb" for d in main_ds) if m else ""))
    for d in designs:
        pair_rows.append(dict(slot=s, design=d, half=idx[f"{d}_tb"]["half"], shaped=d in SMOKE, tb_first=first.get(d),
                              design_case=ans.get(f"{d}_design"), tb_case=ans.get(f"{d}_tb"),
                              mage_design_case=m.get(f"{d}_design") if m else "", mage_tb_case=m.get(f"{d}_tb") if m else ""))
for name, data in (("even_summary", rows), ("even_pairs", pair_rows)):
    with open(f"results/{name}.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=list(data[0]))
        w.writeheader()
        w.writerows(data)
rows.sort(key=lambda r: -r["pairs_right_main"])
print("| Model | Pairs right of 35 | Design twice | Testbench twice | Swapped | Unusable | Design side | Testbench side | Reading | MAGE pairs right | MAGE design, testbench side |")
print("|---|---|---|---|---|---|---|---|---|---|---|")
for r in rows:
    print(f"| {r['slot']} | {r['pairs_right_main']} | {r['design_twice']} | {r['tb_twice']} | {r['swapped']} | {r['pairs_with_unusable']} | {r['design_side_right']} | "
          f"{r['tb_side_right']} | {r['reading']} | {r['mage_pairs_right_main']} | {r['mage_design_side']}, {r['mage_tb_side']} |")
print()
print("| Model | Answers | Behavioural half right of 40 | Surface test | Pairs right behavioural, literal | Design first, testbench first | Shaped pairs right of 5 | Cut off | Other unusable | Loose rule | Median thinking tokens | Cost |")
print("|---|---|---|---|---|---|---|---|---|---|---|---|")
for r in rows:
    print(f"| {r['slot']} | {r['answers']} | {r['behavioural_right']} | {r['surface']} | {r['pairs_right_behavioural']}, {r['pairs_right_literal']} | "
          f"{r['pairs_right_design_first']}, {r['pairs_right_tb_first']} | {r['pairs_right_shaped']} | {r['cut_off']} | {r['other_unusable']} | {r['loose_rule']} | "
          f"{r['median_thinking_tokens']} | {r['cost_usd']} |")
print("total cost", round(sum(r["cost_usd"] for r in rows), 2))
