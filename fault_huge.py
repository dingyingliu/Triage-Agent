"""The fault and the pair on the huge design (Sara, 4 October 2026; Cowork R32.1, R33.1, R33.2, R33.4).

python fault_huge.py decoys            every copy of a module gets its own proven harmless edits (R33.1)
python fault_huge.py screen N          simulate the next N candidate faults on the design side, blocks far from an output first
python fault_huge.py twins ID [ID ..]  the full twin check for the named candidates, as compose_expected.py does it
python fault_huge.py xcheck ID         unknown-value check with random start values for registers that start unknown (R33.2)
python fault_huge.py emit ID           write the pair to cases_huge_440/
The design comes from designs_huge_440 (compose_huge.py). Work files are in work/huge_440_pair.
"""
import collections, csv, json, os, random, re, sys
import compose as C, compose_expected as E, decoys as DC
from inject import sites, apply
from build_cases import one_line_diff

TAG = os.environ.get("HUGE", "440")  # which huge design: 440 (identical copies with harmless edits) or b (copies written differently)
SRC, W, OUT, SEED, COPIES = f"designs_huge_{TAG}", f"work/huge_{TAG}_pair", f"cases_huge_{TAG}", 6606, 8
C.REWRITES, C.WORK, C.SIM_TIMEOUT = "modules_v3", W, 3600
E.V3 = E.V4 = True
BANDS = (30, 15, 8, 4, 1)  # blocks between a candidate's block and the nearest block that drives a top-level output
CLOSE = 0.8  # way (b): a fault only goes into a block whose text is less like every one of its copies than this


def load():
    x = json.load(open(f"{SRC}/designs.json"))[0]
    if "variants" not in x:
        d, ms = E.design_of(x)
        return x, d, ms
    import compose_huge as H  # way (b): every block has its own implementation, named by its writer
    C.REWRITES = None
    base = {p: C.load(p) for p in set(x["modules"])}
    ms = [dict(base[b["p"]], alt=H.variant_code(x["variants"], b["impl"], b["p"])) for b in x["blocks"]]
    d = dict(blocks=x["blocks"], ins=[tuple(v) for v in x["inputs"]], outs=[tuple(v) for v in x["outputs"]], wires=[tuple(v) for v in x["wires"]])
    d["src"] = {f"{b['name']}_{pn}": (b["name"], pn) for b, m in zip(d["blocks"], ms) for pn, _ in m["outs"] if b["conn"][pn]}
    return x, d, ms


def cmd_plain():
    """Way (b). No harmless edits. The block texts as built, and for each block how like its closest copy it is."""
    import compose_huge as H
    x, d, ms = load()
    os.makedirs(W, exist_ok=True)
    blocks = [C.block_text(m, b["name"]) for b, m in zip(d["blocks"], ms)]
    assert top_of(d, blocks) == open(f"{SRC}/designs/D01/TopModule.sv").read()
    json.dump(blocks, open(f"{W}/blocks.json", "w"))
    fam = collections.defaultdict(list)
    for k, m in enumerate(ms):
        fam[m["p"]].append(k)
    masked = {k: H.blind(m["alt"], H.ports_of(m)) for k, m in enumerate(ms)}
    close = {str(k): max([H.likeness(masked[k], masked[j]) for j in fam[ms[k]["p"]] if j != k], default=0.0) for k in range(len(ms))}
    state(dict(mode="variants", close=close, edits=0, copies_with_edits=0, screened={}, twins={}))
    v = sorted(close.values())
    print(f"blocks {len(blocks)}. Likeness of a block to its closest copy, with names masked and the harmless edit kinds undone: "
          f"median {v[len(v) // 2]:.2f}, highest {v[-1]:.2f}. Blocks below {CLOSE}: {sum(c < CLOSE for c in v)}. "
          f"Blocks with an identical copy: {sum(c == 1.0 for c in v)}.")


def state(new=None):
    p = f"{W}/state.json"
    if new is not None:
        json.dump(new, open(p, "w"), indent=1)
    return json.load(open(p)) if os.path.exists(p) else {}


def run(paths, may_not_compile=False):
    """may_not_compile: a candidate fault whose design does not compile is just a failed candidate."""
    C.simulate(paths)
    out = [C.result(p) for p in paths]
    bad = [p for p, r in zip(paths, out) if r[0] != "ran" and not (may_not_compile and r[0] == "compile_error")]
    if bad:  # Cowork R35.1: a simulation that does not finish stops the work
        raise SystemExit(f"simulation did not finish: {bad[:3]}. Stopped.")
    return out


def top_of(d, blocks):
    return "\n".join(blocks) + "\n" + C.top_text(d, "TopModule")


def struct(d, ms):
    """For each block the blocks that read it, and its distance to the nearest block that drives a top-level output."""
    feeds = collections.defaultdict(set)
    for b, m in zip(d["blocks"], ms):
        for pn, _ in m["ins"]:
            for s in re.findall(r"block\d+_\w+", b["conn"][pn] or ""):
                if s in d["src"]:
                    feeds[d["src"][s][0]].add(b["name"])
    outb = {d["src"][n][0] for n, _ in d["outs"]}
    dist = {}
    for b in reversed(d["blocks"]):
        dist[b["name"]] = 0 if b["name"] in outb else 1 + min((dist[c] for c in feeds[b["name"]]), default=10 ** 6)
    return feeds, dist


def distance(feeds, start, bad):
    """Blocks from the faulty block to the nearest block that drives a wrong top-level output."""
    seen, frontier, k = {start}, [start], 0
    while frontier and not set(frontier) & bad:
        frontier = sorted({y for x in frontier for y in feeds[x] if y not in seen})
        seen |= set(frontier)
        k += 1
    return k if frontier else None


def cmd_decoys():
    x, d, ms = load()
    os.makedirs(W, exist_ok=True)
    rng = random.Random(SEED)
    plain = {m["p"]: C.block_text(m, "DECOY") for m in ms}
    named = lambda t, b: t.replace("module DECOY", f"module {b['name']}", 1)
    assert top_of(d, [named(plain[m["p"]], b) for b, m in zip(d["blocks"], ms)]) == open(f"{SRC}/designs/D01/TopModule.sv").read()
    var = [(p, v) for p in sorted(plain) for v in DC.variants(plain[p])]
    ok = DC.prove([(plain[p], v[0]) for p, v in var], f"{W}/prove1")
    lines_of = collections.defaultdict(lambda: collections.defaultdict(list))  # module -> line number -> proven (new line, form)
    for k, (p, (text, form, ln)) in enumerate(var):
        if k in ok:
            lines_of[p][ln].append((text.split("\n")[ln - 1], form))
    copies = collections.defaultdict(list)
    for k, m in enumerate(ms):
        copies[m["p"]].append(k)
    plan = {}
    for p in sorted(copies):  # per line with a proven edit: 1 to 7 of the 8 copies get it, so some edits sit in one copy only
        ks, site = copies[p], sorted(lines_of[p].items())
        room = 1
        for _, alts in site:
            room *= 1 + len(alts)
        for _ in range(500):
            trial = {k: {} for k in ks}
            for ln, alts in site:
                for k in rng.sample(ks, rng.randint(1, len(ks) - 1)):
                    trial[k][ln] = rng.choice(alts)
            if room < len(ks) or len({json.dumps(sorted(t.items())) for t in trial.values()}) == len(ks):
                break
        plan.update(trial)

    def text_of(k):
        lines = plain[ms[k]["p"]].split("\n")
        for ln, (new, _) in plan[k].items():
            lines[ln - 1] = new
        return "\n".join(lines)

    texts = {k: text_of(k) for k in range(len(ms))}
    uniq = sorted({(ms[k]["p"], t) for k, t in texts.items() if plan[k]})
    ok2 = DC.prove([(plain[p], t) for p, t in uniq], f"{W}/prove2")
    proven, dropped = {uniq[i] for i in ok2}, 0
    for k in texts:  # a set of edits that Yosys does not prove together: that copy stays as it was
        if plan[k] and (ms[k]["p"], texts[k]) not in proven:
            plan[k], texts[k], dropped = {}, plain[ms[k]["p"]], dropped + 1
    blocks = [named(texts[k], b) for k, b in enumerate(d["blocks"])]
    top = top_of(d, blocks)
    C.write(f"{W}/clean_check", top, C.tb_text(d), open(f"{SRC}/designs/D01/ref.sv").read())  # against the design without edits
    (_, log, mm), = run([f"{W}/clean_check"])
    assert mm[0] == 0 and "TIMEOUT" not in log, mm
    json.dump(blocks, open(f"{W}/blocks.json", "w"))
    distinct = {p: len({texts[k] for k in ks}) for p, ks in copies.items()}
    st = dict(sites={p: len(lines_of[p]) for p in copies}, distinct_copies=distinct,
              decoys={str(k): [[ln, form] for ln, (_, form) in sorted(plan[k].items())] for k in plan},
              variants=len(var), variants_proven=len(ok), copies_with_edits=sum(bool(v) for v in plan.values()),
              copy_texts_checked=len(uniq), copy_texts_not_proven=len(uniq) - len(ok2), copies_left_plain=dropped,
              edits=sum(len(v) for v in plan.values()), screened={}, twins={})
    state(st)
    full = sum(1 for p in copies if distinct[p] == len(copies[p]))
    print(f"one-line edits found {len(var)}, proven harmless {len(ok)}. Copies with edits {st['copies_with_edits']} of {len(ms)}, "
          f"edits in all {st['edits']}. Modules whose {COPIES} copies all differ: {full} of {len(copies)}. "
          f"Copy texts checked again as a whole {len(uniq)}, not proven {len(uniq) - len(ok2)}. "
          f"The edited design against the design without edits: {mm[0]} mismatches in {mm[1]} samples.")


def faulty_block(blocks, c):
    lines = blocks[c["block"]].split("\n")
    return "\n".join(lines[:c["line"]] + ([c["new"]] if c["new"] is not None else []) + lines[c["line"] + 1:])


def all_candidates(d, ms, blocks, st):
    """Logic faults as compose.py lists them, only in blocks that drive no top-level output and whose module has 8
    different copies, never on an edited line, and only if the lint of compose_expected.py sees nothing new."""
    _, dist = struct(d, ms)
    out = []
    for k, (b, m) in enumerate(zip(d["blocks"], ms)):
        far = dist[b["name"]]
        if far < 1 or far >= 10 ** 6:
            continue
        if st.get("mode") == "variants":
            if st["close"][str(k)] >= CLOSE:
                continue
        elif st["sites"][m["p"]] < 3 or st["distinct_copies"][m["p"]] < COPIES:
            continue
        plain, dec = C.block_text(m, b["name"]), blocks[k]
        pl, dl, base, seen = plain.split("\n"), dec.split("\n"), E.lint(dec), set()
        for j, s in enumerate(sites(plain, bool(m["clock"]), True)):
            mut = E.natural(plain, apply(plain, s)[0])
            if not one_line_diff(plain, mut):
                continue
            ml = mut.split("\n")
            i = next(i for i in range(len(pl)) if i >= len(ml) or pl[i] != ml[i])
            if dl[i] != pl[i]:  # an edited line
                continue
            c = dict(id=f"b{k + 1}s{j}", block=k, op=s["op"], line=i, new=ml[i] if len(ml) == len(pl) else None, far=far, problem=m["p"])
            faulty = faulty_block(blocks, c)
            if faulty in seen or (E.lint(faulty) - base) or E.line_marks(dec, faulty):
                continue
            seen.add(faulty)
            out.append(c)
    rng = random.Random(SEED + 1)
    rng.shuffle(out)
    bands = [[c for c in out if lo <= c["far"] < hi] for lo, hi in zip(BANDS, (10 ** 6,) + BANDS)]
    order = []
    while any(bands):  # take turns over the distance bands, so every batch holds near and far candidates
        order += [b.pop() for b in bands if b]
    return order


def clean_run(d, top):
    """The clean expected values and the testbench the judge sees."""
    ins, outs = d["ins"], d["outs"]
    if not os.path.exists(f"{W}/rec_clean/expected.mem"):
        E.put(f"{W}/rec_clean", {"TopModule.sv": top, "tb.sv": E.recorder(ins, outs), "ref.sv": E.to_ref(top)})
        run([f"{W}/rec_clean"])
    mem = open(f"{W}/rec_clean/expected.mem").read()
    assert mem.count("\n") == 2 * C.CYCLES + 8, mem.count("\n")  # the full run was recorded (Cowork R35.1)
    return mem, E.judge_tb(ins, outs, mem.count("\n"))


def per_output(mem, outs):
    """Each sample's word cut into one hex string per output (version 3 pads every output to whole hex digits)."""
    cuts, pos = [], 0
    for _, w in outs:
        cuts.append((pos, pos + (w + 3) // 4))
        pos = cuts[-1][1]
    rows = [l for l in mem.split("\n") if l]
    assert all(len(l) == pos for l in rows), (pos, len(rows[0]))
    return [[l[a:b].lower() for a, b in cuts] for l in rows]


def canonical(d, ms):
    """Cowork R36.1. The canonical reference's outputs for this design, recorded once."""
    if not os.path.exists(f"{W}/rec_canon/expected.mem"):
        E.put(f"{W}/rec_canon", {"TopModule.sv": "module TopModule; endmodule\n", "tb.sv": E.recorder(d["ins"], d["outs"]),
                                 "ref.sv": C.ref_text(d, ms)})
        run([f"{W}/rec_canon"])
    return per_output(open(f"{W}/rec_canon/expected.mem").read(), d["outs"])


def cmd_list():
    """The screened candidates that show at an output, farthest first, and which outputs agree with the canonical code."""
    x, d, ms = load()
    st, blocks = state(), json.load(open(f"{W}/blocks.json"))
    mem, _ = clean_run(d, top_of(d, blocks))
    cm, km = per_output(mem, d["outs"]), canonical(d, ms)
    agree = {n: sum(not re.search("[xz]", k[o]) and k[o] == c[o] for c, k in zip(cm, km)) for o, (n, _) in enumerate(d["outs"])}
    print("samples where the canonical value is known and equal to the clean design's, per output, of", len(cm))
    for n, v in agree.items():
        print(f"   {n}: {v}")
    rows = sorted((v for v in st["screened"].values() if v["mismatches"]), key=lambda v: (-(v["distance"] or 0), v["id"]))
    for v in rows:
        log = open(f"{W}/screen/{v['id']}/sim.log").read()
        wrong = [nm for nm, cnt, _ in C.HIT.findall(log)]
        sound = all(agree[nm] == len(cm) for nm in wrong)
        print(f"{v['id']:10} distance {v['distance']} near-output {v['far']:3} {v['op']} {v['problem']:28} mismatches {v['mismatches']:5} "
              f"wrong outputs {len(wrong)} all-agreeing-outputs {sound} unknown-in-log {v['unknown_in_log']} | "
              f"{blocks[v['block']].split(chr(10))[v['line']].strip()[:60]!r} -> {(v['new'] or '(line deleted)').strip()[:60]!r}")


def cmd_items(ids):
    """What a tagger sees for each named candidate, in the layout of tag_items.py."""
    x, d, ms = load()
    st, blocks = state(), json.load(open(f"{W}/blocks.json"))
    spec = open(f"{SRC}/designs/D01/spec.txt", encoding="utf-8").read()
    out = []
    for n, cid in enumerate(ids, 1):
        c = st["screened"][cid]
        name = d["blocks"][c["block"]]["name"]
        sec = re.search(rf"^Submodule {name}\n(.*?)(?=^Submodule block\d+\n|\Z)", spec, re.S | re.M).group(1).strip()
        clean, code = blocks[c["block"]].split("\n"), faulty_block(blocks, c).split("\n")
        ln = c["line"]
        shown = "\n".join((">> " if i == ln and c["new"] is not None else "   ") + code[i] for i in range(max(0, ln - 8), min(len(code), ln + 9)))
        out.append(f"### Fault F{n:02d}\n\nSpec section of the module that holds the fault:\n```\n{sec}\n```\n\n"
                   f"Code around the changed line (faulty version, changed line marked >>):\n```\n{shown}\n```\n\n"
                   f"Original line: `{clean[ln].strip()}`\n\nChanged line: `{(c['new'] or '').strip() or '(line deleted)'}`\n")
    open(f"{W}/tag_items.md", "w", encoding="utf-8", newline="\n").write("\n".join(out))
    json.dump({f"F{n:02d}": cid for n, cid in enumerate(ids, 1)}, open(f"{W}/tag_ids.json", "w"), indent=1)
    print("written", f"{W}/tag_items.md", len(ids), "faults")


def cmd_screen(n):
    x, d, ms = load()
    st, blocks = state(), json.load(open(f"{W}/blocks.json"))
    top = top_of(d, blocks)
    mem, tb = clean_run(d, top)
    feeds, _ = struct(d, ms)
    cands = all_candidates(d, ms, blocks, st)
    todo = [c for c in cands if c["id"] not in st["screened"]][:n]
    print(f"candidates {len(cands)}, screened before {len(st['screened'])}, this run {len(todo)}", flush=True)
    stub = "module RefModule; endmodule\n"  # the judge's testbench does not use the reference
    for i in range(0, len(todo), 16):
        batch = todo[i:i + 16]
        for c in batch:
            ftop = top_of(d, blocks[:c["block"]] + [faulty_block(blocks, c)] + blocks[c["block"] + 1:])
            E.put(f"{W}/screen/{c['id']}", {"TopModule.sv": ftop, "tb.sv": tb, "ref.sv": stub, "expected.mem": mem})
        for c, (status, log, mm) in zip(batch, run([f"{W}/screen/{c['id']}" for c in batch], may_not_compile=True)):
            if status == "compile_error":
                st["screened"][c["id"]] = dict(c, mismatches=0, wrong_outputs=0, first=None, distance=None, unknown_in_log=False, does_not_compile=True)
                continue
            hits = [(nm, int(cnt), int(t)) for nm, cnt, t in C.HIT.findall(log)]
            bad = {d["src"][nm][0] for nm, _, _ in hits}
            shown = [l for l in log.split("\n") if l.startswith("Mismatch at time")]
            st["screened"][c["id"]] = dict(c, mismatches=mm[0], wrong_outputs=len(hits), first=min((t for _, _, t in hits), default=None),
                                           distance=distance(feeds, d["blocks"][c["block"]]["name"], bad) if hits else None,
                                           unknown_in_log=any(re.search(r"=[0-9a-fA-F]*[xXzZ]", l) for l in shown))
            os.remove(f"{W}/screen/{c['id']}/TopModule.sv")  # 260 KB each, rebuilt when needed
        state(st)
        done = [v for v in st["screened"].values() if v["mismatches"]]
        print(f"  screened {len(st['screened'])}, with mismatches {len(done)}, farthest so far "
              f"{max((v['distance'] for v in done), default=0)}", flush=True)


def cmd_twins(ids):
    x, d, ms = load()
    st, blocks = state(), json.load(open(f"{W}/blocks.json"))
    top = top_of(d, blocks)
    mem, tb = clean_run(d, top)
    ref, n_out = E.to_ref(top), len(d["outs"])
    for cid in ids:
        c = st["screened"][cid]
        fb = faulty_block(blocks, c)
        ftop = top_of(d, blocks[:c["block"]] + [fb] + blocks[c["block"] + 1:])
        p = f"{W}/twin/{cid}"
        E.put(p + "/rec", {"TopModule.sv": top, "tb.sv": E.recorder(d["ins"], d["outs"]), "ref.sv": E.to_ref(ftop)})
        run([p + "/rec"])
        fmem = open(p + "/rec/expected.mem").read()
        runs = []
        for rep in ("", "_again"):  # every case runs twice to check that the log repeats exactly
            E.put(p + "/design" + rep, {"TopModule.sv": ftop, "tb.sv": tb, "ref.sv": ref, "expected.mem": mem})
            E.put(p + "/tb" + rep, {"TopModule.sv": top, "tb.sv": tb, "ref.sv": E.to_ref(ftop), "expected.mem": fmem})
            runs += [p + "/design" + rep, p + "/tb" + rep]
        (_, ld, md), (_, lt, mt), (_, ld2, _), (_, lt2, _) = run(runs)
        flip = []
        for l in ld.split("\n"):
            if l.startswith("Mismatch at time"):
                head, rest = l.split(" Got ", 1)
                got, exp = rest.split(". Expected ", 1)
                l = f"{head} Got {exp.rstrip('.')}. Expected {got}."
            flip.append(l)
        res = dict(same_counts=md == mt and md[0] > 0, mismatches=md[0], same_shape=C.shape(ld, n_out) == C.shape(lt, n_out),
                   mirror_logs="\n".join(flip) == lt, logs_repeat=ld == ld2 and lt == lt2,
                   no_timeout_or_warning="TIMEOUT" not in ld + lt and "WARNING" not in (ld + lt).upper(),
                   same_unknown_digits_in_expected=sum(fmem.count(ch) for ch in "xXzZ") == sum(mem.count(ch) for ch in "xXzZ"),
                   unknown_digits_in_expected=sum(fmem.count(ch) for ch in "xXzZ"),
                   no_unknown_in_log=not any(re.search(r"=[0-9a-fA-F]*[xXzZ]", l) for l in (ld + lt).split("\n") if l.startswith("Mismatch")),
                   no_loop=not DC.has_loop(fb, p + "/loop"))
        cm, fm, km = per_output(mem, d["outs"]), per_output(fmem, d["outs"]), canonical(d, ms)  # Cowork R36.1
        changed = [(t, o) for t in range(len(cm)) for o in range(n_out) if fm[t][o] != cm[t][o]]
        unsound = [(t, o) for t, o in changed if re.search("[xz]", km[t][o]) or km[t][o] != cm[t][o]]
        res.update(changed_output_samples=len(changed), changed_where_canonical_differs=len(unsound), canonical_agrees_where_changed=not unsound)
        numbers = ("mismatches", "unknown_digits_in_expected", "changed_output_samples", "changed_where_canonical_differs")
        res["passes"] = all(v is True for k, v in res.items() if k not in numbers)
        st["twins"][cid] = res
        state(st)
        print(cid, res, flush=True)


def registers(text):
    """State registers of a block: names with a non-blocking assignment (<=) at the start of a statement, without loop
    counters. Names assigned with = are left out. Forcing a loop counter hangs the simulation, and a combinational
    variable would keep a stale random value until its inputs change. The simulation then says which start unknown."""
    names = set()
    for m in re.finditer(r"(?:^|;|\)|\bbegin\b|\belse\b|:)\s*(\{[^}]*\}|[A-Za-z_]\w*)\s*(?:\[[^\]]*\]\s*)?<=", text, re.M):
        names |= set(re.findall(r"[A-Za-z_]\w*", re.sub(r"\[[^\]]*\]", "", m.group(1))))
    loops = set(re.findall(r"\bfor\s*\(\s*(?:int\s+|integer\s+|genvar\s+)?([A-Za-z_]\w*)\s*=", text))
    return sorted(names - loops - {"begin", "else", "if", "end", "assign", "always", "wire", "reg", "logic", "integer", "input", "output", "default"})


def with_block(tb, lines):
    assert tb.rstrip().endswith("endmodule")
    return tb.rstrip()[:-len("endmodule")] + "\n".join(lines) + "\n\nendmodule\n"


def cmd_xcheck(cid, seeds=5):
    """R33.2. Registers that are unknown just after time 0 get a random known value, the same in the design and the
    reference, and the pair is simulated again. The printed mismatches must be the same as in the real logs."""
    x, d, ms = load()
    st, blocks = state(), json.load(open(f"{W}/blocks.json"))
    top = top_of(d, blocks)
    mem, tb = clean_run(d, top)
    c = st["screened"][cid]
    ftop = top_of(d, blocks[:c["block"]] + [faulty_block(blocks, c)] + blocks[c["block"] + 1:])
    p = f"{W}/xcheck/{cid}"
    regs = [(k + 1, r) for k, t in enumerate(blocks) for r in registers(t)]
    for _ in range(6):  # names the simulator will not take this way (arrays, for example) are left out and listed
        probe = ["  initial begin", "    #1;"] + [f'    if ((^top_module1.u{k}.{r}) === 1\'bx) $display("XREG {k} {r}");' for k, r in regs] + ["  end"]
        E.put(p + "/find", {"TopModule.sv": top, "tb.sv": with_block(tb, probe), "ref.sv": "module RefModule; endmodule\n", "expected.mem": mem})
        C.simulate([p + "/find"])
        if C.result(p + "/find")[0] == "ran":
            break
        bad = set(re.findall(r"top_module1\.u(\d+)\.(\w+)", open(p + "/find/compile.log").read()))
        assert bad, open(p + "/find/compile.log").read()[:2000]
        regs = [(k, r) for k, r in regs if (str(k), r) not in bad]
    else:
        raise SystemExit("the probe for unknown registers does not compile")
    unknown = [(int(k), r) for k, r in re.findall(r"XREG (\d+) (\w+)", C.result(p + "/find")[1])]
    real = {s: [l for l in open(f"{W}/twin/{cid}/{s}/sim.log").read().split("\n") if l.startswith("Mismatch at time")] for s in ("design", "tb")}
    out, runs = dict(registers=len(regs), unknown_at_start=len(unknown), seeds=[]), []

    def deposit(inst, seed):
        L = ["  initial begin", "    #1;"]
        L += [f"    force {inst}.u{k}.{r} = 1024'h{random.Random(f'{seed}-{k}-{r}').getrandbits(1024):0256x};" for k, r in unknown]
        return L + ["    #1;"] + [f"    release {inst}.u{k}.{r};" for k, r in unknown] + ["  end"]

    for s in range(1, seeds + 1):
        rec = with_block(E.recorder(d["ins"], d["outs"]), deposit("good1", s))
        E.put(f"{p}/s{s}/rec_clean", {"TopModule.sv": top, "tb.sv": rec, "ref.sv": E.to_ref(top)})
        E.put(f"{p}/s{s}/rec_faulty", {"TopModule.sv": top, "tb.sv": rec, "ref.sv": E.to_ref(ftop)})
        runs += [f"{p}/s{s}/rec_clean", f"{p}/s{s}/rec_faulty"]
    run(runs)
    runs = []
    for s in range(1, seeds + 1):
        jt = with_block(tb, deposit("top_module1", s))
        E.put(f"{p}/s{s}/design", {"TopModule.sv": ftop, "tb.sv": jt, "ref.sv": "module RefModule; endmodule\n",
                                    "expected.mem": open(f"{p}/s{s}/rec_clean/expected.mem").read()})
        E.put(f"{p}/s{s}/tb", {"TopModule.sv": top, "tb.sv": jt, "ref.sv": "module RefModule; endmodule\n",
                                "expected.mem": open(f"{p}/s{s}/rec_faulty/expected.mem").read()})
        runs += [f"{p}/s{s}/design", f"{p}/s{s}/tb"]
    res = run(runs)
    for s in range(1, seeds + 1):
        row = dict(seed=s)
        for side, (_, log, mm) in zip(("design", "tb"), res[2 * (s - 1):2 * s]):
            shown = [l for l in log.split("\n") if l.startswith("Mismatch at time")]
            row[side] = dict(mismatches=mm[0], printed_same=shown == real[side])
        out["seeds"].append(row)
    out["passes"] = all(r[s]["printed_same"] for r in out["seeds"] for s in ("design", "tb"))
    st.setdefault("xcheck", {})[cid] = out
    state(st)
    print(cid, json.dumps(out), flush=True)


def cmd_emit(cid):
    x, d, ms = load()
    st, blocks = state(), json.load(open(f"{W}/blocks.json"))
    top = top_of(d, blocks)
    c, tw = st["screened"][cid], st["twins"][cid]
    assert tw["passes"], tw
    spec = open(f"{SRC}/designs/D01/spec.txt").read()
    ftop = top_of(d, blocks[:c["block"]] + [faulty_block(blocks, c)] + blocks[c["block"] + 1:])
    ln, old, new = C.changed_line(top, ftop)
    rows = []
    for side in ("design", "tb"):
        p = f"{W}/twin/{cid}/{side}"
        files = {n: open(f"{p}/{n}").read() for n in ("TopModule.sv", "tb.sv", "expected.mem", "ref.sv", "sim.log")}
        mm = C.MISM.search(files["sim.log"]).groups()
        meta = dict(design="D01", side=side, fault_in="design" if side == "design" else "expected values (reference)", kind="BLOCK",
                    operator=c["op"], block=d["blocks"][c["block"]]["name"], problem=c["problem"], line_number=ln,
                    original_line=old.strip(), mutated_line=new.strip(), candidate=cid, n_modules=len(ms), design_lines=top.count("\n"),
                    outputs=len(d["outs"]), inputs=len(d["ins"]), expected_x_digits=sum(files["expected.mem"].count(ch) for ch in "xX"),
                    mismatches=int(mm[0]), samples=int(mm[1]), **C.shape(files["sim.log"], len(d["outs"])),
                    decoys="none, every copy of a module is a different implementation" if st.get("mode") == "variants"
                    else f"{st['edits']} harmless edits in {st['copies_with_edits']} of {len(ms)} blocks", extra_decoy="",
                    half="", distance=c["distance"], wrong_outputs=c["wrong_outputs"])
        E.put(f"{OUT}/D01_{side}", dict(files, **{"spec.txt": spec}))
        json.dump(meta, open(f"{OUT}/D01_{side}/meta.json", "w"), indent=2)
        rows.append(dict(case_id=f"D01_{side}", **meta))
    E.put(f"{OUT}/designs/D01", {"TopModule.sv": top, "ref.sv": E.to_ref(top), "spec.txt": spec})
    with open(f"{OUT}/index.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0]))
        w.writeheader()
        w.writerows(rows)
    print("written", OUT, rows[0]["block"], rows[0]["operator"], "line", ln, "|", old.strip(), "->", new.strip())


if __name__ == "__main__":
    cmd, args = sys.argv[1], sys.argv[2:]
    if cmd == "decoys":
        cmd_decoys()
    elif cmd == "plain":
        cmd_plain()
    elif cmd == "screen":
        cmd_screen(int(args[0]))
    elif cmd == "twins":
        cmd_twins(args)
    elif cmd == "xcheck":
        cmd_xcheck(args[0])
    elif cmd == "emit":
        cmd_emit(args[0])
    elif cmd == "list":
        cmd_list()
    elif cmd == "items":
        cmd_items(args)
