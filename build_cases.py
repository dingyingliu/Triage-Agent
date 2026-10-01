"""Build the 80 triage cases (handoff section 5, with DEVIATIONS 7: largest 20 problems per class)."""
import csv, json, os, random, re, shutil, subprocess, collections, difflib
from inject import sites, apply

DATA = "vendor/verilog-eval/dataset_spec-to-rtl"
WORK, CASES = "work", "cases"
PER_CLASS, CAP, BATCH = 20, 80 // 3, 12
MISM = re.compile(r"Mismatches: (\d+) in (\d+) samples")


def wsl_path(p):
    p = os.path.abspath(p).replace("\\", "/")
    return "/mnt/" + p[0].lower() + p[2:]


def simulate(dirs):
    """Compile and run each dir in WSL, in parallel. Each dir gets compile.log, sim.log, status."""
    if not dirs:
        return
    open(f"{WORK}/list.txt", "w", newline="\n").write("\n".join(wsl_path(d) for d in dirs) + "\n")
    script = r"""cd "$1" && rm -f status sim.log
if iverilog -Wall -Winfloop -Wno-timescale -g2012 -s tb -o sim.vvp TopModule.sv tb.sv > compile.log 2>&1; then
  timeout 30 vvp sim.vvp > sim.log 2>&1; rc=$?; [ $rc -eq 124 ] && echo timeout > status || echo ran > status
else echo compile_error > status; fi
rm -f sim.vvp wave.vcd"""
    open(f"{WORK}/sim1.sh", "w", newline="\n").write(script)
    subprocess.run(["wsl", "-e", "bash", "-c",
                    f"cd '{wsl_path(WORK)}' && xargs -d '\\n' -P 16 -n 1 bash sim1.sh < list.txt"], check=True)


def result(d):
    status = open(f"{d}/status").read().strip()
    log = open(f"{d}/sim.log", errors="replace").read() if os.path.exists(f"{d}/sim.log") else ""
    m = MISM.search(log)
    return status, log, (int(m.group(1)), int(m.group(2))) if m else None


def write(d, top, tb, spec=None):
    os.makedirs(d, exist_ok=True)
    open(f"{d}/TopModule.sv", "w", newline="\n").write(top)
    open(f"{d}/tb.sv", "w", newline="\n").write(tb)
    if spec is not None:
        open(f"{d}/spec.txt", "w", newline="\n").write(spec)


def one_line_diff(a, b):
    d = [l for l in difflib.ndiff(a.split("\n"), b.split("\n")) if l[:1] in "+-"]
    minus = [l for l in d if l[0] == "-"]
    return len(minus) == 1 and len(d) - len(minus) <= 1


def main():
    shutil.rmtree(WORK, ignore_errors=True)
    probs = sorted(f[:-len("_prompt.txt")] for f in os.listdir(DATA) if f.endswith("_prompt.txt"))
    P = {}
    for p in probs:
        ref = open(f"{DATA}/{p}_ref.sv").read()
        test = open(f"{DATA}/{p}_test.sv").read()
        spec = open(f"{DATA}/{p}_prompt.txt").read()
        top = re.sub(r"\bmodule\s+RefModule\b", "module TopModule", ref, count=1)
        header = ref[:ref.index(");")]
        P[p] = dict(ref=ref, test=test, spec=spec, top=top, tb=test + "\n" + ref,
                    cls="seq" if re.search(r"\b(clk|clock)\b", header) else "comb",
                    size=len(spec) + len(top) + len(test) + 2 * len(ref))
        write(f"{WORK}/{p}/clean", top, P[p]["tb"])
    simulate([f"{WORK}/{p}/clean" for p in probs])

    stats = collections.Counter()
    scan = collections.Counter()
    cand = {"comb": [], "seq": []}
    for p in probs:
        st, _, mm = result(f"{WORK}/{p}/clean")
        if st != "ran" or not mm or mm[0] != 0:
            scan["clean_fails"] += 1
            continue
        P[p]["sites"] = sites(P[p]["ref"], P[p]["cls"] == "seq")
        if len(P[p]["sites"]) < 2:
            scan["under_2_sites"] += 1
            continue
        cand[P[p]["cls"]].append(p)
    for c in cand:  # DEVIATIONS 7: largest problems first instead of a shuffle
        cand[c].sort(key=lambda p: -P[p]["size"])

    opcount = collections.Counter()
    chosen = []
    for c in ("comb", "seq"):
        got = 0
        for p in cand[c]:
            if got == PER_CLASS:
                break
            scan["problems_tried"] += 1
            pr = P[p]
            order = pr["sites"][:]
            random.Random(20261001 + int(p[4:7])).shuffle(order)
            valid = {"design": [], "tb": []}  # (rank, site, info) for valid mutants in order
            pick = None
            for b in range(0, len(order), BATCH):
                batch, dirs = order[b:b + BATCH], []
                for s in batch:
                    mtop = apply(pr["top"], s)[0]
                    mtb = pr["test"] + "\n" + apply(pr["ref"], s)[0]
                    for side, t, tb, clean in (("design", mtop, pr["tb"], pr["top"]), ("tb", pr["top"], mtb, pr["tb"])):
                        if not one_line_diff(clean, t if side == "design" else tb):
                            stats["more_than_one_line"] += 1
                            continue
                        d = f"{WORK}/{p}/{side}_{s['id']}"
                        write(d, t, tb)
                        dirs.append(d)
                simulate(dirs)
                for k, s in enumerate(batch):
                    for side in ("design", "tb"):
                        d = f"{WORK}/{p}/{side}_{s['id']}"
                        if not os.path.exists(f"{d}/status"):
                            continue
                        st, log, mm = result(d)
                        reason = st if st != "ran" else ("ok" if mm and mm[0] > 0 else "no_mismatch")
                        if reason != "ok":
                            stats[reason] += 1
                            continue
                        valid[side].append((b + k, s, d))
                ids = lambda side: {s["id"] for _, s, _ in valid[side] if opcount[s["op"]] + 2 <= CAP}
                both = ids("design") & ids("tb")
                if both:
                    first = min((r, s) for r, s, _ in valid["design"] if s["id"] in both)[1]
                    pick = {side: next(x for x in valid[side] if x[1]["id"] == first["id"]) for side in valid}
                    paired = True
                    break
            if pick is None:  # no shared site: first valid site per side
                pick = {}
                for side in ("design", "tb"):
                    ok = [x for x in valid[side] if opcount[x[1]["op"]] + 1 <= CAP]
                    if ok:
                        pick[side] = ok[0]
                paired = False
                if len(pick) < 2:
                    scan["no_valid_pair"] += 1
                    continue
            for side, (_, s, d) in pick.items():
                opcount[s["op"]] += 1
                chosen.append((p, side, s, d, paired))
            got += 1
        scan[f"used_{c}"] = got

    shutil.rmtree(CASES, ignore_errors=True)
    rows = []
    for p, side, s, d, paired in chosen:
        pr = P[p]
        cid = f"{p.split('_')[0]}_{side}"
        top = open(f"{d}/TopModule.sv").read()
        tb = open(f"{d}/tb.sv").read()
        clean, mut = (pr["top"], top) if side == "design" else (pr["tb"], tb)
        a, b = clean.split("\n"), mut.split("\n")
        ln = next((i for i in range(len(a)) if i >= len(b) or a[i] != b[i]), 0)
        st, log, mm = result(d)
        comp = open(f"{d}/compile.log", errors="replace").read()
        out = f"{CASES}/{cid}"
        write(out, top, tb, pr["spec"])
        open(f"{out}/sim.log", "w", newline="\n").write(log)
        meta = dict(problem=p, side=side, **{"class": pr["cls"]}, operator=s["op"], line_number=ln + 1,
                    original_line=a[ln], mutated_line=b[ln] if s["op"] != "CAS" else "",
                    paired_same_site=paired, mismatches=mm[0], samples=mm[1],
                    compile_warnings=[l for l in comp.splitlines() if "warning" in l.lower()],
                    log_presumes_design="Hint: Your" in log)
        json.dump(meta, open(f"{out}/meta.json", "w"), indent=2)
        rows.append(dict(case_id=cid, **{k: v for k, v in meta.items() if k != "compile_warnings"}))
    with open(f"{CASES}/index.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0]))
        w.writeheader()
        w.writerows(rows)
    with open(f"{CASES}/filter_stats.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["item", "count"])
        for k, v in list(stats.items()) + [("scan_" + k, v) for k, v in scan.items()] + [("problems_total", len(probs))]:
            w.writerow([k, v])
    print("cases:", len(rows), dict(collections.Counter(r["operator"] for r in rows)), dict(scan), dict(stats))


if __name__ == "__main__":
    main()
