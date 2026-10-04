"""One huge clean design, repaired in place of retried (Sara, 4 October 2026; Cowork R33, R34.1, R35.1).

python compose_huge.py results/spec_check_<ts>/grok-4.7.jsonl --copies 8 --out work/huge_440 [--seed 6606]
Every usable module appears --copies times, each copy as its own renamed block, wired as compose.wire does.
What differs from compose.py, which cannot get past about 220 modules (double check of 4 October 2026):
 - The hidden reference uses the same second implementations as the design, so the clean design and its reference
   are the same code and cannot disagree. Against the canonical reference, unknown start-up values (x) make most
   tries disagree at every size. The disagreement with the canonical reference is still counted and recorded.
 - A stuck signal is repaired, not retried. Each block with a stuck output and no stuck input gets a fresh top-level
   input for each of its chained inputs, and the design is simulated again, until no signal is stuck. The rule that
   every output and every wire between blocks changes during the clean run still holds for the design that is kept.
 - A simulation that runs out of time stops the build. It is never counted as a failed try.
The design is written in the layout of compose.py --designs-only, so compose_expected.py can add the fault.
"""
import argparse, collections, csv, json, os, random, re, time
import compose as C


def same_ref(d, ms):
    """The reference with the design's own implementations (compose.ref_text uses the canonical ones)."""
    return "\n".join(C.block_text(m, "ref_" + b["name"]) for b, m in zip(d["blocks"], ms)) + "\n" + \
        C.top_text(d, "RefModule", prefix="ref_")


def upstream(expr, d):
    """Block outputs that a connection expression reads."""
    return [s for s in re.findall(r"block\d+_\w+", expr or "") if s in d["src"]]


def roots(d, ms, stuck):
    """Blocks with a stuck output and no stuck input."""
    outs = collections.defaultdict(list)
    for s, (b, _) in d["src"].items():
        outs[b].append(s)
    return [b["name"] for b, m in zip(d["blocks"], ms)
            if any(s in stuck for s in outs[b["name"]])
            and not any(s in stuck for pn, _ in m["ins"] for s in upstream(b["conn"][pn], d))]


def rewire(d, ms, names):
    """Each chained data input of the named blocks becomes a new top-level input. Signals no longer read become outputs."""
    ins = list(d["ins"])
    for b, m in zip(d["blocks"], ms):
        if b["name"] in names:
            for pn, w in m["ins"]:
                if upstream(b["conn"][pn], d):
                    ins = [x for x in ins if x[0] != f"{b['name']}_{pn}_hi"]
                    ins.append((f"{b['name']}_{pn}", w))
                    b["conn"][pn] = f"{b['name']}_{pn}"
    width = dict(d["outs"] + d["wires"])
    used = {s for b, m in zip(d["blocks"], ms) for pn, _ in m["ins"] for s in upstream(b["conn"][pn], d)}
    d["ins"] = ins
    d["outs"] = [(n, width[n]) for n in d["src"] if n not in used]
    d["wires"] = [(n, width[n]) for n in d["src"] if n in used]


def longest_chain(d, ms):
    depth = {}
    for b, m in zip(d["blocks"], ms):
        ups = [d["src"][s][0] for pn, _ in m["ins"] for s in upstream(b["conn"][pn], d)]
        depth[b["name"]] = 1 + max((depth[u] for u in ups), default=0)
    return max(depth.values())


def run(path, d, ms, ref, probe):
    C.write(path, C.design_text(d, ms), C.tb_text(d, probe=probe), ref)
    t0 = time.time()
    C.simulate([path])
    st, log, mm = C.result(path)
    if st != "ran":  # Cowork R35.1: a timeout or a compile error stops the build
        raise SystemExit(f"{path}: simulation status '{st}'. The build stops here.")
    return log, mm, round(time.time() - t0)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("spec_check")
    ap.add_argument("--copies", type=int, default=8, help="how many times each usable module appears")
    ap.add_argument("--out", default="work/huge")
    ap.add_argument("--seed", type=int, default=6606)
    ap.add_argument("--sim-timeout", type=int, default=3600, help="seconds one simulation may take before the build stops")
    ap.add_argument("--rounds", type=int, default=10, help="most repair rounds")
    a = ap.parse_args()
    C.REWRITES, C.SEED, C.SIM_TIMEOUT = "modules_v3", a.seed, a.sim_timeout
    C.WORK = "work/" + os.path.basename(a.out) + "_build"
    pool, dead, stats = C.make_pool(a.spec_check)
    rng = random.Random(a.seed)
    ms = pool * a.copies
    rng.shuffle(ms)
    d = C.wire(ms, rng, dead)
    print(f"{len(ms)} modules ({len(pool)} distinct, {a.copies} copies each), first wiring: inputs {len(d['ins'])}, "
          f"outputs {len(d['outs'])}, wires between blocks {len(d['wires'])}", flush=True)
    rewired, history = [], []
    for r in range(a.rounds + 1):
        log, mm, secs = run(f"{C.WORK}/D01/round{r}", d, ms, same_ref(d, ms), True)
        assert mm and mm[0] == 0 and "TIMEOUT" not in log, (r, mm)  # the reference is the design's own code
        stuck = {re.sub(r"^top_module1\.|_dut$", "", s) for s in re.findall(r"STUCK (\S+)", log)}
        history.append(dict(round=r, stuck=len(stuck), outputs=len(d["outs"]), inputs=len(d["ins"]), seconds=secs))
        print(f"round {r}: stuck signals {len(stuck)} of {len(d['outs']) + len(d['wires'])} probed, outputs {len(d['outs'])}, "
              f"simulation {secs} s", flush=True)
        if not stuck and len(d["outs"]) >= 2:
            break
        if stuck:
            fix = roots(d, ms, stuck)
        else:  # fewer than 2 outputs: free the inputs of one block that reads other blocks
            fix = [rng.choice([b["name"] for b, m in zip(d["blocks"], ms)
                               if any(upstream(b["conn"][pn], d) for pn, _ in m["ins"])])]
        rewire(d, ms, set(fix))
        rewired += fix
        print(f"   blocks given fresh top-level inputs: {len(fix)}", flush=True)
    else:
        raise SystemExit(f"still not accepted after {a.rounds} repair rounds. The build stops here.")

    # how far the design is from the canonical reference at its outputs (recorded, not required)
    log, mm, secs = run(f"{C.WORK}/D01/canonical", d, ms, C.ref_text(d, ms), False)
    differing = [m for m in C.HIT.findall(log) if int(m[1])]
    top = C.design_text(d, ms)
    os.makedirs(a.out, exist_ok=True)
    C.write(f"{a.out}/designs/D01", top, C.tb_text(d), same_ref(d, ms), C.spec_text(d, ms))
    info = dict(design="D01", modules=[b["p"] for b in d["blocks"]], blocks=d["blocks"], inputs=d["ins"], outputs=d["outs"],
                wires=d["wires"], seed_try=0, seed=a.seed, copies=a.copies, reference="same second implementations as the design",
                repair_rounds=history, rewired_blocks=rewired, longest_chain=longest_chain(d, ms),
                canonical_reference=dict(mismatched_samples=mm[0], samples=mm[1], outputs_that_differ=len(differing)))
    json.dump([info], open(f"{a.out}/designs.json", "w"), indent=1)
    stats.update(modules=len(ms), repair_rounds=len(history) - 1, rewired_blocks=len(rewired), design_lines=top.count("\n"))
    with open(f"{a.out}/filter_stats.csv", "w", newline="") as f:
        csv.writer(f).writerows([["item", "count"]] + sorted(stats.items()))
    print(f"ACCEPTED: {len(ms)} modules, {top.count(chr(10))} lines, inputs {len(d['ins'])}, outputs {len(d['outs'])}, "
          f"longest chain {info['longest_chain']} blocks, repair rounds {len(history) - 1}, blocks rewired {len(rewired)}. "
          f"Against the canonical reference: {mm[0]} of {mm[1]} samples differ, on {len(differing)} outputs.")


if __name__ == "__main__":
    main()
