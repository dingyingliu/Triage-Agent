"""Analysis of the bigger-design run, version 4 route A2 (prereg_composed_v4.md).
python analyze_composed.py --ceiling 0.57 results/composed_<ts> [results/retry_<ts> ...]
--ceiling is the highest score any handed-in rule reached on the Gemini-pool held-out set (Cowork R15.4).
Folders whose name contains "retry" replace the matching records of the others (API errors only).
Writes results/composed_summary.csv, results/composed_breakdown.csv, results/composed_errors.csv and REPORT_COMPOSED.md.
"""
import csv, glob, json, math, statistics, sys, collections
from run_judge import parse

CASES = "cases_composed_v4"
JUDGED = {"gemini-3.1-pro", "gpt-6.1-sol", "gemini-3.8-flash", "gpt-6-luna", "glm-5.3", "deepseek-v4-pro", "mimo-v2.6-pro",
          "qwen3.8-27b", "minimax-m3", "glm-5.3-flash"}  # prereg_composed_v4.md, 3 October 2026
args = sys.argv[1:]
ceiling = float(args[args.index("--ceiling") + 1])
args = [a for k, a in enumerate(args) if a != "--ceiling" and (k == 0 or args[k - 1] != "--ceiling")]
idx = {r["case_id"]: r for r in csv.DictReader(open(f"{CASES}/index.csv"))}
pilot = {r["slot"]: r for r in csv.DictReader(open("results/summary.csv"))}
runs = [a for a in args if "retry" not in a]
retries = [a for a in args if "retry" in a]


def interval(k, n, z=1.96):
    """95% Wilson interval, as fractions."""
    p = k / n
    d = 1 + z * z / n
    c = (p + z * z / (2 * n)) / d
    h = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / d
    return c - h, c + h


def wilson(k, n):
    lo, hi = interval(k, n)
    return f"{100 * k / n:.0f}% [{100 * lo:.0f}, {100 * hi:.0f}]"


def size_bin(n):
    n = int(n)
    return "6-8" if n <= 8 else "9-10" if n <= 10 else "11-12"


def reading(d, t, share):  # prereg_composed.md, as analyze.py applies prereg.md
    if d < 0.75 or t < 0.75 or not (0.35 <= share <= 0.65):
        return "Gap"
    return "Easy" if d >= 0.9 and t >= 0.9 else "Unclear"


retry = {}
for d in retries:
    for f in glob.glob(f"{d}/*.jsonl"):
        for l in open(f, encoding="utf-8"):
            r = json.loads(l)
            retry[(r["slot"], r["case_id"])] = r
summary, breakdown, errors = [], [], []
for f in sorted(f for d in runs for f in glob.glob(f"{d}/*.jsonl")):
    R = [json.loads(l) for l in open(f, encoding="utf-8")]
    R = [retry.get((r["slot"], r["case_id"]), r) for r in R]
    slot = R[0]["slot"]
    assert slot in JUDGED, f"{slot} is not a pre-registered judged model"
    assert len({r["case_id"] for r in R}) == len(R) == len(idx), (slot, len(R))
    limits = {(r.get("settings") or {}).get("max_tokens") for r in R if r.get("settings")}
    assert limits == {6000}, (slot, limits)  # the pre-registered answer limit
    for r in R:
        if r.get("content") is not None and r.get("invalid_reason") != "api_error":
            r["prediction"], r["invalid_reason"] = parse(r["content"])
            if r["prediction"] is None and r.get("finish_reason") == "length":
                r["invalid_reason"] = "truncated"
            elif r["prediction"] is None and not r["content"].strip():
                r["invalid_reason"] = "empty or refusal"
        c = idx[r["case_id"]]
        r.update(side=c["side"], kind=c["kind"], op=c["operator"], half=c["half"], module=f'{c["problem"]} ({c["half"]})', size=size_bin(c["n_modules"]),
                 behavioural="" if c["half"] != "behavioural" else "wrong signal" if c["operator"] == "SIG" else "other kinds")
        r["correct"] = r["prediction"] is not None and r["prediction"] == (r["side"] == "tb")
    D, T = [r for r in R if r["side"] == "design"], [r for r in R if r["side"] == "tb"]
    kd, kt = sum(r["correct"] for r in D), sum(r["correct"] for r in T)
    valid = [r for r in R if r["prediction"] is not None]
    share = sum(r["prediction"] for r in valid) / len(valid) if valid else float("nan")
    pairs = collections.Counter()
    for name in sorted({idx[r["case_id"]]["design"] for r in R}):
        p = {r["side"]: r["prediction"] for r in R if idx[r["case_id"]]["design"] == name}
        pairs["has_invalid" if None in p.values() else "both_right" if (p["design"], p["tb"]) == (False, True)
              else "both_design" if not p["design"] and not p["tb"] else "both_tb" if p["design"] and p["tb"] else "both_wrong"] += 1
    inv = collections.Counter(r["invalid_reason"] for r in R if r["prediction"] is None)
    low = interval(kd + kt, len(R))[0]
    B = [r for r in R if r["half"] == "behavioural"]  # the surface-reading test is read on this half (Cowork R19.1)
    kb = sum(r["correct"] for r in B)
    summary.append(dict(slot=slot, model=R[0]["model"], acc_overall=(kd + kt) / len(R), acc_overall_ci=wilson(kd + kt, len(R)),
                        acc_design=kd / len(D), acc_design_ci=wilson(kd, len(D)), acc_tb=kt / len(T), acc_tb_ci=wilson(kt, len(T)),
                        tb_share_valid=round(share, 3), invalid=json.dumps(dict(inv)), **{f"pair_{k}": pairs[k] for k in
                        ("both_right", "both_design", "both_tb", "both_wrong", "has_invalid")},
                        cost_usd=round(sum(r.get("cost_usd") or 0 for r in R), 4),
                        prompt_tokens=sum(r.get("prompt_tokens") or 0 for r in R), completion_tokens=sum(r.get("completion_tokens") or 0 for r in R),
                        median_latency_s=statistics.median(r.get("latency_s") or 0 for r in R),
                        pilot_overall=pilot[slot]["acc_overall"] if slot in pilot else "", pilot_reading=pilot[slot]["reading"] if slot in pilot else "",
                        reading=reading(kd / len(D), kt / len(T), share),
                        acc_behavioural_ci=wilson(kb, len(B)), overall_above_ceiling="yes" if low > ceiling else "no",
                        surface="more than surface reading" if interval(kb, len(B))[0] > ceiling else "no better than surface reading"))
    for dim in ("half", "behavioural", "op", "module", "size"):
        for v in sorted({r[dim] for r in R} - {""}):
            for side in ("design", "tb"):
                S = [r for r in R if r[dim] == v and r["side"] == side]
                breakdown.append(dict(slot=slot, dimension=dim, value=v, side=side, correct=sum(r["correct"] for r in S), n=len(S)))
    for r in R:
        if not r["correct"]:
            c = idx[r["case_id"]]
            text = r.get("content") or ""
            try:
                text = json.loads(text, strict=False).get("reasoning", text)
            except (ValueError, AttributeError):
                pass
            errors.append(dict(model=slot, case_id=r["case_id"], fault_is_in=c["side"],
                               model_said="invalid" if r["prediction"] is None else ("testbench" if r["prediction"] else "design"),
                               invalid_reason=r["invalid_reason"] or "", half=c["half"], operator=c["operator"], block=c["block"],
                               problem=c["problem"], original_line=c["original_line"], mutated_line=c["mutated_line"],
                               reasoning_start=" ".join(str(text).split())[:300]))
summary.sort(key=lambda s: -s["acc_overall"])
for fn, rows in (("composed_summary.csv", summary), ("composed_breakdown.csv", breakdown), ("composed_errors.csv", errors)):
    with open(f"results/{fn}", "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0]))
        w.writeheader()
        w.writerows(rows)

pct = lambda x: f"{100 * float(x):.0f}%" if x != "" else ""
n_side = len(idx) // 2
L = ["# Bigger designs, version 4 (route A2): report", "", "## What was run", "",
     f"- Cases. `{CASES}/`, {n_side} designs of 6 to 12 VerilogEval modules (spec-to-rtl, commit c498220), one design-side and one "
     "testbench-side case each. The testbench checks the design against expected outputs recorded from a hidden reference. "
     "A testbench-side case carries the same fault as its design-side twin, but in the reference the expected values came from. "
     "Half the faults are literal (the spec writes the right value) and half behavioural (it has to be worked out). "
     "The faults are ones nine surface detectors cannot see, so the mix is designed and does not stand for typical bugs. "
     "Built by `compose.py`, `compose_expected.py --v4 --wrong-signal` and `select_a2.py`.",
     "- Judge. MAGE's judge prompt verbatim (MAGE commit 90c9636), one call per case, each model's reasoning setting from the "
     "main run, answer limit 6,000 tokens. Pre-registration `prereg_composed_v4.md`.",
     f"- Runs. {', '.join(runs + retries)}.", "", "## Main results", "",
     f"Accuracy with 95% Wilson intervals, {n_side} cases per side. Invalid answers count as wrong. The ceiling is {100 * ceiling:.0f}%, "
     "the best score a shortcut rule reached on the held-out set. A judge counts as doing more than surface reading only when the "
     f"whole interval of its accuracy on the {n_side} behavioural cases lies above the ceiling. On the literal half, comparing the "
     "values the spec writes with the code is enough, which is worth up to 75% overall (the old spec-only rule reaches 68% on these "
     "cases), so the overall score against the ceiling is shown only for reference.", "",
     "| Model | Overall | Design side | Testbench side | Names tb (valid) | Invalid | Pairs right / both design / both tb | Reading | Pilot overall, reading | Behavioural half | Against shortcut rules | Overall above the ceiling | Cost |",
     "|---|---|---|---|---|---|---|---|---|---|---|---|---|"]
for s in summary:
    L.append(f"| {s['slot']} | {s['acc_overall_ci']} | {s['acc_design_ci']} | {s['acc_tb_ci']} | {100 * s['tb_share_valid']:.0f}% | "
             f"{sum(json.loads(s['invalid']).values())} | {s['pair_both_right']} / {s['pair_both_design']} / {s['pair_both_tb']} | "
             f"{s['reading']} | {pct(s['pilot_overall'])}, {s['pilot_reading']} | {s['acc_behavioural_ci']} | {s['surface']} | "
             f"{s['overall_above_ceiling']} | ${s['cost_usd']:.2f} |")
ops = sorted({x["value"] for x in breakdown if x["dimension"] == "op"})
L += ["", "## Splits", "", "Correct answers by half (literal against behavioural), by operator "
      f"({', '.join(ops)}) and by design size (6-8, 9-10, 11-12 modules). Not used for the reading. Results by module are in "
      "`results/composed_breakdown.csv`.", "",
      "| Model | Design side, literal / behavioural | Testbench side, literal / behavioural | Behavioural half, wrong signal / other kinds "
      "(design side, testbench side) | Design side by operator | Testbench side by operator | "
      "Design side by size | Testbench side by size |", "|---|---|---|---|---|---|---|---|"]
for s in summary:
    b = {(x["dimension"], x["value"], x["side"]): f"{x['correct']}/{x['n']}" for x in breakdown if x["slot"] == s["slot"]}
    L.append(f"| {s['slot']} | {b.get(('half', 'literal', 'design'))} / {b.get(('half', 'behavioural', 'design'))} | "
             f"{b.get(('half', 'literal', 'tb'))} / {b.get(('half', 'behavioural', 'tb'))} | "
             f"{b.get(('behavioural', 'wrong signal', 'design'))} / {b.get(('behavioural', 'other kinds', 'design'))}, "
             f"{b.get(('behavioural', 'wrong signal', 'tb'))} / {b.get(('behavioural', 'other kinds', 'tb'))} | "
             f"{', '.join(f'{o} ' + b.get(('op', o, 'design'), '') for o in ops)} | "
             f"{', '.join(f'{o} ' + b.get(('op', o, 'tb'), '') for o in ops)} | "
             f"{', '.join(b.get(('size', v, 'design'), '') for v in ('6-8', '9-10', '11-12'))} | "
             f"{', '.join(b.get(('size', v, 'tb'), '') for v in ('6-8', '9-10', '11-12'))} |")
L += ["", f"Every wrong or invalid answer is in `results/composed_errors.csv` ({len(errors)} rows).", "",
      f"Total cost ${sum(s['cost_usd'] for s in summary):.2f}."]
open("REPORT_COMPOSED.md", "w", encoding="utf-8").write("\n".join(L) + "\n")
print("\n".join(L))
