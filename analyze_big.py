"""Tables for the run on the ten big pairs (prereg_composed_v4.md, additions of 4 October 2026, 01.29 and 12.5x UTC).

python analyze_big.py results/even_big_<ts>
Writes results/even_big_summary.csv and results/even_big_pairs.csv, prints the tables as markdown.
The baseline is the version 4 main pairs with a behavioural fault whose block has no wrong output of its own,
from results/even_main_20261003_191538Z, same models.
"""
import csv, glob, json, os, random, re, statistics, sys

BASE = "results/even_main_20261003_191538Z"
SMOKE = ("D02", "D03", "D04", "D05", "D06")  # the pairs the prompt was shaped on
folder = sys.argv[1]
slots = sorted(os.path.basename(f)[:-6] for f in glob.glob(f"{folder}/*.jsonl"))


def load(folder, slot):
    """case_id -> the last record without an API error."""
    out = {}
    for l in open(f"{folder}/{slot}.jsonl", encoding="utf-8"):
        r = json.loads(l)
        if not r.get("api_error"):
            out[r["case_id"]] = r
    return out


def own_output_wrong(cases, row):
    """True if a top-level output of the faulty block itself has mismatches in the log."""
    log = open(f"{cases}/{row['design']}_design/sim.log", errors="replace").read()
    return any(n.startswith(row["block"] + "_") for n in re.findall(r"Hint: Output '(\w+)' has \d+ mismatches", log))


def outcome(r, side, limit):
    if r is None or r["answer"] is None or (limit and (r.get("completion_tokens") or 0) > limit):
        return "unfinished"
    return "right" if r["answer"] == side else "wrong"


big = {r["design"]: r for r in csv.DictReader(open("cases_big/index.csv")) if r["side"] == "design"}
v4 = {r["design"]: r for r in csv.DictReader(open("cases_composed_v4/index.csv")) if r["side"] == "design"}
base = {d: r for d, r in v4.items() if d not in SMOKE and r["half"] == "behavioural" and not own_output_wrong("cases_composed_v4", r)}
assert not any(own_output_wrong("cases_big", r) for r in big.values())
R = {s: load(folder, s) for s in slots}
RB = {s: load(BASE, s) for s in slots}


def table(recs, designs, limit):
    """slot -> design -> (design-side outcome, testbench-side outcome)."""
    return {s: {d: (outcome(recs[s].get(f"{d}_design"), "design", limit), outcome(recs[s].get(f"{d}_tb"), "tb", limit)) for d in designs} for s in slots}


def pooled(t, designs, what):
    """Per design, the share of the models that are right (testbench side, or the pair)."""
    ok = (lambda o: o[1] == "right") if what == "tb" else (lambda o: o == ("right", "right"))
    return [sum(ok(t[s][d]) for s in slots) / len(slots) for d in designs]


def interval(a, b, draws=10000):
    rng = random.Random(20261004)
    diffs = sorted(statistics.mean(rng.choices(a, k=len(a))) - statistics.mean(rng.choices(b, k=len(b))) for _ in range(draws))
    return diffs[int(0.025 * draws)], diffs[int(0.975 * draws) - 1]


rows = []
tb_base = table(RB, base, None)
for name, limit in (("as run, limit 128,000", None), ("more than 64,000 counts as unfinished", 64000)):
    t = table(R, big, limit)
    print(f"\n### Scoring {name}\n")
    print("| Model | Pairs right of 10 | Design side right, wrong, unfinished | Testbench side right, wrong, unfinished | Baseline pairs right | Baseline testbench side right |")
    print("|---|---|---|---|---|---|")
    for s in slots:
        c = lambda side, o, tt=t, ds=big: sum(tt[s][d][side] == o for d in ds)
        bp = sum(tb_base[s][d] == ("right", "right") for d in base)
        bt = sum(tb_base[s][d][1] == "right" for d in base)
        row = dict(scoring=name, slot=s, pairs_right=sum(t[s][d] == ("right", "right") for d in big), pairs=len(big),
                   design_right=c(0, "right"), design_wrong=c(0, "wrong"), design_unfinished=c(0, "unfinished"),
                   tb_right=c(1, "right"), tb_wrong=c(1, "wrong"), tb_unfinished=c(1, "unfinished"),
                   median_thinking_design=statistics.median(R[s][f"{d}_design"].get("reasoning_tokens") or 0 for d in big),
                   median_thinking_tb=statistics.median(R[s][f"{d}_tb"].get("reasoning_tokens") or 0 for d in big),
                   baseline_pairs=len(base), baseline_pairs_right=bp, baseline_tb_right=bt,
                   cost_usd=round(sum(r.get("cost_usd") or 0 for r in R[s].values()), 2))
        rows.append(row)
        print(f"| {s} | {row['pairs_right']} | {row['design_right']}, {row['design_wrong']}, {row['design_unfinished']} | "
              f"{row['tb_right']}, {row['tb_wrong']}, {row['tb_unfinished']} | {bp} of {len(base)} | {bt} of {len(base)} |")
    for what, label in (("tb", "testbench side right"), ("pair", "pairs right")):
        a, b = pooled(t, big, what), pooled(tb_base, base, what)
        lo, hi = interval(a, b)
        rows.append(dict(scoring=name, slot=f"pooled, {label}", pairs=len(big), baseline_pairs=len(base), big_share=round(statistics.mean(a), 3),
                         baseline_share=round(statistics.mean(b), 3), difference=round(statistics.mean(a) - statistics.mean(b), 3),
                         interval_low=round(lo, 3), interval_high=round(hi, 3)))
        print(f"\nPooled over {len(slots)} models, {label}. Big designs {statistics.mean(a):.3f} ({len(big)} designs), baseline {statistics.mean(b):.3f} "
              f"({len(base)} designs), difference {statistics.mean(a) - statistics.mean(b):+.3f}, 95% interval {lo:+.3f} to {hi:+.3f}.")

t = table(R, big, None)
print("\n### By design\n")
print("| Design | Modules | Lines | Distance | Faulty module | Design side right of 6 | Testbench side right of 6 | Pairs right of 6 |")
print("|---|---|---|---|---|---|---|---|")
pair_rows = []
for d, r in sorted(big.items(), key=lambda x: (int(x[1]["n_modules"]), x[0])):
    print(f"| {d} | {r['n_modules']} | {r['design_lines']} | {r['distance']} | {r['problem']} | {sum(t[s][d][0] == 'right' for s in slots)} | "
          f"{sum(t[s][d][1] == 'right' for s in slots)} | {sum(t[s][d] == ('right', 'right') for s in slots)} |")
    for s in slots:
        pair_rows.append(dict(slot=s, design=d, n_modules=r["n_modules"], design_lines=r["design_lines"], distance=r["distance"], problem=r["problem"],
                              design_case=t[s][d][0], tb_case=t[s][d][1],
                              thinking_design=R[s][f"{d}_design"].get("reasoning_tokens"), thinking_tb=R[s][f"{d}_tb"].get("reasoning_tokens"),
                              completion_design=R[s][f"{d}_design"].get("completion_tokens"), completion_tb=R[s][f"{d}_tb"].get("completion_tokens")))
print("\n### Median thinking tokens by side\n")
print("| Model | Design side | Testbench side |")
print("|---|---|---|")
for row in rows[:len(slots)]:
    print(f"| {row['slot']} | {row['median_thinking_design']:.0f} | {row['median_thinking_tb']:.0f} |")
print("\nbaseline designs:", " ".join(sorted(base)), "| modules", sorted({int(r["n_modules"]) for r in base.values()}))
fields = []
for row in rows:
    fields += [k for k in row if k not in fields]
for name, data, fs in (("even_big_summary", rows, fields), ("even_big_pairs", pair_rows, list(pair_rows[0]))):
    with open(f"results/{name}.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=fs)
        w.writeheader()
        w.writerows(data)
