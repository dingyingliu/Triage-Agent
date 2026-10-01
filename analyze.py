"""Analysis and report (handoff section 8).
python analyze.py results/full_<ts> [results/full_<ts> ...] [results/retry_<ts> ...]
Retry records replace the full-run record for the same slot and case (API errors only).
Every answer is re-parsed from its saved raw text with run_judge.parse.
"""
import csv, glob, json, math, statistics, sys, collections
from run_judge import parse

runs = [a for a in sys.argv[1:] if "retry_" not in a]
retries = [a for a in sys.argv[1:] if "retry_" in a]
run = ", ".join(runs)
idx = {r["case_id"]: r for r in csv.DictReader(open("cases/index.csv"))}
cfg = {m["slot"]: m for m in json.load(open("config.json"))["models"]}


def wilson(k, n, z=1.96):
    if n == 0:
        return (float("nan"),) * 3
    p = k / n
    d = 1 + z * z / n
    c = (p + z * z / (2 * n)) / d
    h = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / d
    return p, c - h, c + h


def acc(recs):
    k = sum(r["correct"] for r in recs)
    return k, len(recs)


def pct(k, n):
    p, lo, hi = wilson(k, n)
    return f"{100*p:.0f}% [{100*lo:.0f}, {100*hi:.0f}]"


summary, breakdown, errors = [], [], {}
retry = {}
for d in retries:
    for f in glob.glob(f"{d}/*.jsonl"):
        for l in open(f, encoding="utf-8"):
            r = json.loads(l)
            retry[(r["slot"], r["case_id"])] = r
recovered = collections.Counter()
for f in sorted(f for d in runs for f in glob.glob(f"{d}/*.jsonl")):
    R = [json.loads(l) for l in open(f, encoding="utf-8")]
    R = [retry.get((r["slot"], r["case_id"]), r) for r in R]
    slot = R[0]["slot"]
    for r in R:
        if r.get("content") is not None and r.get("invalid_reason") != "api_error":
            old = r["prediction"]
            r["prediction"], r["invalid_reason"] = parse(r["content"])
            if r["prediction"] is None and r.get("finish_reason") == "length":
                r["invalid_reason"] = "truncated"
            elif r["prediction"] is None and not r["content"].strip():
                r["invalid_reason"] = "empty or refusal"
            recovered[slot] += old is None and r["prediction"] is not None
        c = idx[r["case_id"]]
        r.update(side=c["side"], cls=c["class"], op=c["operator"], flag=c["log_presumes_design"] == "True")
        r["correct"] = r["prediction"] is not None and r["prediction"] == (r["side"] == "tb")
    assert len({r["case_id"] for r in R}) == len(R) == 80, (slot, len(R))
    D = [r for r in R if r["side"] == "design"]
    T = [r for r in R if r["side"] == "tb"]
    valid = [r for r in R if r["prediction"] is not None]
    kd, kt, ko = acc(D)[0], acc(T)[0], acc(R)[0]
    tb_share = sum(r["prediction"] for r in valid) / len(valid) if valid else float("nan")
    pd, pt = kd / 40, kt / 40
    if pd < 0.75 or pt < 0.75 or not (0.35 <= tb_share <= 0.65):
        reading = "Gap"
    elif pd >= 0.9 and pt >= 0.9:
        reading = "Easy"
    else:
        reading = "Unclear"
    pairs = collections.Counter()
    by_prob = collections.defaultdict(dict)
    for r in R:
        by_prob[idx[r["case_id"]]["problem"]][r["side"]] = r
    for p, s in by_prob.items():
        d, t = s["design"]["prediction"], s["tb"]["prediction"]
        key = ("has_invalid" if d is None or t is None else
               "both_right" if (d, t) == (False, True) else
               "both_design" if (d, t) == (False, False) else
               "both_tb" if (d, t) == (True, True) else "both_wrong")
        pairs[key] += 1
    inv = collections.Counter(r["invalid_reason"] for r in R if r["prediction"] is None)
    lat = [r["latency_s"] for r in R if r.get("latency_s") is not None]
    summary.append(dict(
        slot=slot, model=cfg[slot]["id"], tier=cfg[slot]["tier"],
        reasoning_setting=json.dumps(next((r["settings"]["reasoning"] for r in R if r.get("settings")), None)),
        acc_overall=ko / 80, acc_overall_ci=pct(ko, 80), acc_design=pd, acc_design_ci=pct(kd, 40),
        acc_tb=pt, acc_tb_ci=pct(kt, 40), balanced_acc=(pd + pt) / 2,
        tb_share_valid=round(tb_share, 3), n_valid=len(valid), invalid=json.dumps(dict(inv)),
        pair_both_right=pairs["both_right"], pair_both_design=pairs["both_design"],
        pair_both_tb=pairs["both_tb"], pair_both_wrong=pairs["both_wrong"], pair_has_invalid=pairs["has_invalid"],
        retried=sum((slot, r["case_id"]) in retry for r in R), parser_recovered=recovered[slot],
        cost_usd=round(sum(r.get("cost_usd") or 0 for r in R), 4),
        prompt_tokens=sum(r.get("prompt_tokens") or 0 for r in R),
        completion_tokens=sum(r.get("completion_tokens") or 0 for r in R),
        reasoning_tokens=sum(r.get("reasoning_tokens") or 0 for r in R),
        median_latency_s=statistics.median(lat) if lat else None, reading=reading))
    for dim, key in (("operator", "op"), ("class", "cls"), ("log_presumes_design", "flag")):
        for v in sorted({r[key] for r in R}, key=str):
            for side in ("design", "tb", "all"):
                S = [r for r in R if r[key] == v and (side == "all" or r["side"] == side)]
                k, n = acc(S)
                breakdown.append(dict(slot=slot, dimension=dim, value=v, side=side, correct=k, n=n,
                                      acc=round(k / n, 3) if n else None))
    errors[slot] = [r for r in R if not r["correct"]]

with open("results/summary.csv", "w", newline="") as fh:
    w = csv.DictWriter(fh, fieldnames=list(summary[0]))
    w.writeheader()
    w.writerows(summary)
with open("results/breakdown.csv", "w", newline="") as fh:
    w = csv.DictWriter(fh, fieldnames=list(breakdown[0]))
    w.writeheader()
    w.writerows(breakdown)

# REPORT.md
tier_order = {"frontier": 0, "mid": 1, "cheap": 2}
S = sorted(summary, key=lambda s: (tier_order[s["tier"]], -s["acc_overall"]))
L = ["# RTL triage pilot: report", "",
     "## 1. What was run", "",
     f"- Cases: 80 from VerilogEval v2 spec-to-rtl (commit c498220), 40 problems, the largest 20 per class; one design-side and one testbench-side single injected fault each.",
     "- Judge: MAGE's sim judge prompt verbatim (MAGE commit 90c9636); system + two user messages.",
     f"- Retries (API errors only): {sum(s['retried'] for s in S)} calls that ended in a provider error were re-sent (`{', '.join(retries)}`). Answers are parsed with strict JSON, then the first valid JSON object in the text; the fixed fallback recovered {sum(s["parser_recovered"] for s in S)} answer(s) that the run-time parser had marked unparseable.",
     f"- Models: {len(S)} via OpenRouter, one call per case, thinking off or minimal, max 2,000 output tokens, temperature 0 where supported. Claude models dropped (blocked by Anthropic's filter). Run folder `{run}`, date 2026-10-02.",
     "- Pre-registration: `prereg.md`, commit ebeb3af. Deviations from the handoff: `DEVIATIONS.md`.", "",
     "## 2. Main results", "",
     "Accuracy with 95% Wilson intervals. Invalid answers count as wrong. Balanced accuracy equals overall accuracy here because both sides have 40 cases.", "",
     "| Model | Tier | Thinking | Overall | Design side | Testbench side | Names tb (valid) | Invalid | Pairs right / both design / both tb / both wrong | Cost | Median latency |",
     "|---|---|---|---|---|---|---|---|---|---|---|"]
for s in S:
    inv = sum(json.loads(s["invalid"]).values())
    L.append(f"| {s['slot']} | {s['tier']} | {s['reasoning_setting'].replace('\"', '')} | {s['acc_overall_ci']} | {s['acc_design_ci']} | {s['acc_tb_ci']} | "
             f"{100*s['tb_share_valid']:.0f}% | {inv} | {s['pair_both_right']} / {s['pair_both_design']} / {s['pair_both_tb']} / {s['pair_both_wrong']} | "
             f"${s['cost_usd']:.2f} | {s['median_latency_s']:.1f} s |")
L += ["", "Breakdowns by operator, class and `log_presumes_design` are in `results/breakdown.csv`.", "",
      "## 3. Pre-registered reading", "",
      "Applied mechanically from `prereg.md`: Gap if either side is below 75% or the testbench share of valid answers is outside 35-65%; else Easy if both sides are at least 90%; else Unclear.", ""]
for s in S:
    L.append(f"- **{s['slot']}**: {s['reading']} (design {100*s['acc_design']:.0f}%, testbench {100*s['acc_tb']:.0f}%, names tb {100*s['tb_share_valid']:.0f}%)")
L += ["", "## 4. Error examples", "", "Up to three per model: case, true side, the one-line fault, and the start of the model's reasoning.", ""]
for s in S:
    E = errors[s["slot"]]
    if not E:
        L.append(f"- **{s['slot']}**: no errors.")
        continue
    L.append(f"- **{s['slot']}** ({len(E)} error{'s' if len(E) > 1 else ''})")
    for r in E[:3]:
        m = json.load(open(f"cases/{r['case_id']}/meta.json"))
        diff = f"`{m['original_line'].strip()}` → `{m['mutated_line'].strip() or '(deleted)'}`"
        if r["prediction"] is None:
            why = f"invalid: {r['invalid_reason']}"
        else:
            try:
                txt = json.loads(r["content"], strict=False)["reasoning"]
            except Exception:
                txt = r["content"]
            txt = " ".join(str(txt).split())
            why = f"said {'testbench' if r['prediction'] else 'design'}: \"{txt[:160]}{'...' if len(txt) > 160 else ''}\""
        L.append(f"  - {r['case_id']} (truly {r['side']}, {m['operator']}): {diff}; {why}")
L += ["", "## 5. Limitations", "",
      "- VerilogEval testbenches check against a golden reference model, and the design and the reference differ by exactly one line, so the fault can be found by comparing the two modules.",
      "- Only single injected faults.",
      "- One sample per case.",
      "- 40 cases per side.",
      "- Thinking was off or minimal; the minimal setting differs between providers.",
      "- The 40 problems are the largest, not a random sample."]
open("REPORT.md", "w", encoding="utf-8").write("\n".join(L) + "\n")
print("\n".join(L[:40]))
