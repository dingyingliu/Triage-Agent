"""One huge clean design, repaired in place of retried (Sara, 4 October 2026; Cowork R33, R34.1, R35.1, R37).

python compose_huge.py results/spec_check_<ts>/grok-4.7.jsonl --copies 8 --out work/huge_440 [--seed 6606]
Every usable module appears --copies times, each copy as its own renamed block, wired as compose.wire does.
What differs from compose.py, which cannot get past about 220 modules (double check of 4 October 2026):
 - The hidden reference uses the same implementations as the design, so the clean design and its reference are the
   same code and cannot disagree. Against the canonical reference, unknown start-up values (x) make most tries
   disagree at every size. The disagreement with the canonical reference is still counted and recorded.
 - A stuck signal is repaired, not retried. Each block with a stuck output and no stuck input gets a fresh top-level
   input for each of its chained inputs, and the design is simulated again, until no signal is stuck. The rule that
   every output and every wire between blocks changes during the clean run still holds for the design that is kept.
 - A simulation that runs out of time stops the build. It is never counted as a failed try.
The design is written in the layout of compose.py --designs-only, so compose_expected.py can add the fault.

Way (b) of Cowork R37.2, Sara's decision of 4 October 2026:
python compose_huge.py <spec check> --variants modules_huge --known-after 1000 --out work/huge_b
 - --variants. The copies of a module are different implementations, one per writer (modules_huge/<writer>/<module>.sv,
   from rewrite_modules.py --out). Each is tested alone against the canonical code as compose.py tests a module, and a
   copy too close to another copy of its module is left out (likeness of LIMIT or more after the two harmless edit
   kinds are undone and internal names are masked).
 - --known-after PS. No top-level output may be unknown (x) after that time. The block that drives such an output
   gets fresh top-level inputs. If it has none left to replace, the output is left unconnected.
"""
import argparse, collections, csv, difflib, json, os, random, re, time
import compose as C, decoys as DC

LIMIT = 0.9
KEYWORDS = set("""module endmodule input output inout wire reg logic assign always always_ff always_comb always_latch begin
end if else case casez casex endcase default posedge negedge or and not xor nand nor xnor parameter localparam integer
int genvar generate endgenerate for function endfunction initial signed unsigned bit""".split())


def same_ref(d, ms):
    """The reference with the design's own implementations (compose.ref_text uses the canonical ones)."""
    return "\n".join(C.block_text(m, "ref_" + b["name"]) for b, m in zip(d["blocks"], ms)) + "\n" + \
        C.top_text(d, "RefModule", prefix="ref_")


def undo_edits(code):
    """Cowork R37.1. Comments and spacing removed, every sized constant written as its value, and the two operands of
    a swap put in a fixed order, so the two harmless edit kinds cannot make two copies look different."""
    code = re.sub(r"//[^\n]*|/\*.*?\*/", "", code, flags=re.S)

    def const(m):
        return str(int(m.group(3).replace("_", ""), {"b": 2, "d": 10, "h": 16}[m.group(2).lower()]))

    def swap(m):
        a, op, b = m.groups()
        if a > b:
            a, b, op = b, a, DC.MIRROR.get(op, op)
        return f"{a} {op} {b}"

    return " ".join(DC.SWAP.sub(swap, DC.SIZED.sub(const, code)).split())


def blind(code, ports=()):
    """undo_edits, then every name that is not a keyword or a port becomes ID, so other internal names alone do not
    make two copies look different either."""
    return re.sub(r"[A-Za-z_]\w*", lambda m: m.group(0) if m.group(0) in KEYWORDS or m.group(0) in ports else "ID", undo_edits(code))


def likeness(a, b):
    return difflib.SequenceMatcher(None, a, b, autojunk=False).ratio()


def ports_of(m):
    return {n for n, _ in m["ins"] + m["outs"]} | {m["clock"], m["reset"], "RefModule"}


def variant_code(folder, impl, p):
    return re.sub(r"\b(?:unique0?|priority)\s+(case[zx]?)\b", r"\1", open(f"{folder}/{impl}/{p}.sv").read())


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


def known_probe(tb, d, after):
    """The probing testbench plus one line per top-level output that reports an unknown value after the given time."""
    L = []
    for i, (n, _) in enumerate(d["outs"]):
        L += [f"  bit k_bad{i} = 0;", f"  always @(negedge clk) if ($time > {after} && (^{n}_dut) === 1'bx) k_bad{i} = 1;",
              f'  final if (k_bad{i}) $display("UNKNOWN {n}");']
    body = tb.rstrip()
    assert body.endswith("endmodule")
    return body[:-len("endmodule")] + "\n".join(L) + "\n\nendmodule\n"


def run(path, top, tb, ref):
    C.write(path, top, tb, ref)
    t0 = time.time()
    C.simulate([path])
    st, log, mm = C.result(path)
    if st != "ran":  # Cowork R35.1: a timeout or a compile error stops the build
        raise SystemExit(f"{path}: simulation status '{st}'. The build stops here.")
    return log, mm, round(time.time() - t0)


def pick_variants(folder, writers, pool, dead, copies, rng, stats):
    """One module record per kept copy. A copy must pass alone against the canonical code with the same dead outputs,
    and must not be too close to a copy already kept."""
    found = [(m, slot) for m in pool for slot in writers if os.path.exists(f"{folder}/{slot}/{m['p']}.sv")]
    recs = [dict(m, alt=variant_code(folder, slot, m["p"]), impl=slot) for m, slot in found]
    for v in recs:
        d = C.wire([v], random.Random(C.SEED), set())
        C.write(f"{C.WORK}/alone_variants/{v['impl']}/{v['p']}", C.design_text(d, [v]), C.tb_text(d, probe=True), C.ref_text(d, [v]))
    C.simulate([f"{C.WORK}/alone_variants/{v['impl']}/{v['p']}" for v in recs])
    good = collections.defaultdict(list)
    for v in recs:
        st, log, mm = C.result(f"{C.WORK}/alone_variants/{v['impl']}/{v['p']}")
        stuck = {s[len("block1_"):-len("_dut")] for s in re.findall(r"STUCK (\S+)", log)}
        if st == "ran" and mm and mm[0] == 0 and "TIMEOUT" not in log and stuck == {o for p, o in dead if p == v["p"]}:
            good[v["p"]].append(v)
        else:
            stats[f"alone_fails_{v['impl']}"] += 1
    ms = []
    for m in pool:
        got, keep = good[m["p"]], []
        rng.shuffle(got)
        for v in got:
            if all(likeness(blind(v["alt"], ports_of(m)), blind(k["alt"], ports_of(m))) < LIMIT for k in keep):
                keep.append(v)
            else:
                stats["too_close_to_another_copy"] += 1
        ms += keep[:copies]
    stats["implementations_found"], stats["implementations_kept"] = len(recs), len(ms)
    for v in ms:
        stats[f"kept_{v['impl']}"] += 1
    return ms


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("spec_check")
    ap.add_argument("--copies", type=int, default=8, help="how many times each usable module appears (at most, with --variants)")
    ap.add_argument("--out", default="work/huge")
    ap.add_argument("--seed", type=int, default=6606)
    ap.add_argument("--sim-timeout", type=int, default=3600, help="seconds one simulation may take before the build stops")
    ap.add_argument("--rounds", type=int, default=10, help="most repair rounds")
    ap.add_argument("--variants", default=None, help="folder with one subfolder of implementations per writer")
    ap.add_argument("--writers", default=None, help="with --variants, the subfolders to use, in this order (default: all, sorted)")
    ap.add_argument("--known-after", type=int, default=None, help="no top-level output may be unknown after this time (ps)")
    a = ap.parse_args()
    C.REWRITES, C.SEED, C.SIM_TIMEOUT = "modules_v3", a.seed, a.sim_timeout
    C.WORK = "work/" + os.path.basename(a.out) + "_build"
    pool, dead, stats = C.make_pool(a.spec_check)
    rng = random.Random(a.seed)
    writers = (a.writers.split(",") if a.writers else sorted(os.listdir(a.variants))) if a.variants else []
    ms = pick_variants(a.variants, writers, pool, dead, a.copies, rng, stats) if a.variants else pool * a.copies
    rng.shuffle(ms)
    d = C.wire(ms, rng, dead)
    for b, m in zip(d["blocks"], ms):
        if a.variants:
            b["impl"] = m["impl"]
    print(f"{len(ms)} modules ({len({m['p'] for m in ms})} distinct), first wiring: inputs {len(d['ins'])}, "
          f"outputs {len(d['outs'])}, wires between blocks {len(d['wires'])}", flush=True)
    rewired, dropped, history = [], [], []
    for r in range(a.rounds + 1):
        tb = C.tb_text(d, probe=True)
        log, mm, secs = run(f"{C.WORK}/D01/round{r}", C.design_text(d, ms), known_probe(tb, d, a.known_after) if a.known_after else tb, same_ref(d, ms))
        assert mm and mm[0] == 0 and "TIMEOUT" not in log, (r, mm)  # the reference is the design's own code
        stuck = {re.sub(r"^top_module1\.|_dut$", "", s) for s in re.findall(r"STUCK (\S+)", log)}
        unknown = sorted(set(re.findall(r"UNKNOWN (\S+)", log)))
        history.append(dict(round=r, stuck=len(stuck), unknown_outputs=len(unknown), outputs=len(d["outs"]), inputs=len(d["ins"]), seconds=secs))
        print(f"round {r}: stuck signals {len(stuck)} of {len(d['outs']) + len(d['wires'])} probed, outputs {len(d['outs'])}, "
              f"outputs unknown after {a.known_after} ps {len(unknown)}, simulation {secs} s", flush=True)
        if not stuck and not unknown and len(d["outs"]) >= 2:
            break
        fix = roots(d, ms, stuck)
        chained = [b["name"] for b, m in zip(d["blocks"], ms) if any(upstream(b["conn"][pn], d) for pn, _ in m["ins"])]
        for n in unknown:
            block, port = d["src"][n]
            if block in set(chained):
                fix.append(block)
            else:  # the block has only top-level inputs and its output is still unknown: leave the output unconnected
                del d["src"][n]
                next(b for b in d["blocks"] if b["name"] == block)["conn"][port] = ""
                d["outs"] = [o for o in d["outs"] if o[0] != n]
                dropped.append(n)
        if not fix and not unknown:  # fewer than 2 outputs: free the inputs of one block that reads other blocks
            fix = [rng.choice(chained)]
        rewire(d, ms, set(fix))
        rewired += fix
        print(f"   blocks given fresh top-level inputs: {len(set(fix))}, outputs left unconnected so far: {len(dropped)}", flush=True)
    else:
        raise SystemExit(f"still not accepted after {a.rounds} repair rounds. The build stops here.")

    # how far the design is from the canonical reference at its outputs (recorded, not required)
    top = C.design_text(d, ms)
    log, mm, secs = run(f"{C.WORK}/D01/canonical", top, C.tb_text(d), C.ref_text(d, ms))
    differing = [m for m in C.HIT.findall(log) if int(m[1])]
    os.makedirs(a.out, exist_ok=True)
    C.write(f"{a.out}/designs/D01", top, C.tb_text(d), same_ref(d, ms), C.spec_text(d, ms))
    info = dict(design="D01", modules=[b["p"] for b in d["blocks"]], blocks=d["blocks"], inputs=d["ins"], outputs=d["outs"],
                wires=d["wires"], seed_try=0, seed=a.seed, copies=a.copies, reference="same implementations as the design",
                repair_rounds=history, rewired_blocks=rewired, outputs_left_unconnected=dropped, longest_chain=longest_chain(d, ms),
                canonical_reference=dict(mismatched_samples=mm[0], samples=mm[1], outputs_that_differ=len(differing)))
    if a.variants:
        info.update(variants=a.variants, writers=writers, known_after=a.known_after)
    json.dump([info], open(f"{a.out}/designs.json", "w"), indent=1)
    stats.update(modules=len(ms), repair_rounds=len(history) - 1, rewired_blocks=len(rewired), design_lines=top.count("\n"))
    with open(f"{a.out}/filter_stats.csv", "w", newline="") as f:
        csv.writer(f).writerows([["item", "count"]] + sorted(stats.items()))
    print(f"ACCEPTED: {len(ms)} modules, {top.count(chr(10))} lines, inputs {len(d['ins'])}, outputs {len(d['outs'])}, "
          f"longest chain {info['longest_chain']} blocks, repair rounds {len(history) - 1}, blocks rewired {len(rewired)}. "
          f"Against the canonical reference: {mm[0]} of {mm[1]} samples differ, on {len(differing)} outputs.")


if __name__ == "__main__":
    main()
