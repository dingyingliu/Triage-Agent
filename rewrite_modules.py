"""Second implementations of the candidate modules for bigger designs, version 3.
python rewrite_modules.py --slot gemini-3.8-flash --budget 2
For every module the spec check marked consistent (Prob150 excluded), a model rewrites the VerilogEval reference so
it behaves identically but reads differently. A rewrite is accepted only if it passes VerilogEval's own testbench with
0 mismatches and is not a near copy (text similarity below 0.9 after removing comments and spacing). A failed rewrite
gets one retry with the failure shown. Raw answers go to results/rewrites_<timestamp>/, accepted code to modules_v3/.
"""
import argparse, datetime, difflib, json, os, re, threading, time
from concurrent.futures import ThreadPoolExecutor
from openai import APIStatusError, APITimeoutError, APIConnectionError
from run_judge import client, CFG
import build_cases as B

DATA = "vendor/verilog-eval/dataset_spec-to-rtl"
OUT, WORK = "modules_v3", "work/rewrite"
EXCLUDE = {"Prob150_review2015_fsmonehot", "Prob132_always_if2", "Prob149_ece241_2013_q4"}
PROMPT = """Below are a specification and a reference implementation (module RefModule) of a small digital circuit.

Write a new implementation that behaves exactly like the reference: the same value on every output at every clock
edge for every input sequence, the same reset behaviour and the same power-up behaviour. Make it read differently:
use your own internal signal names and your own coding style (for example a case statement instead of if/else,
continuous assignments instead of an always block, or a different but equivalent internal state encoding where the
encoding is not visible on an output), and write no comments. Keep the module name RefModule and exactly the same
ports, with the same names, directions, widths and order. Do not use x or z values. Reply with only the SystemVerilog code.

<specification>
{spec}
</specification>
<reference>
{ref}
</reference>
"""
lock, spent = threading.Lock(), [0.0]
MAX_TOKENS, PROVIDER = 6000, {}  # --out (several writers for the huge design) raises the limit and pins the provider


def norm(code):
    code = re.sub(r"//[^\n]*|/\*.*?\*/", "", code, flags=re.S)
    return " ".join(code.split())


def similarity(a, b):
    return difflib.SequenceMatcher(None, norm(a), norm(b)).ratio()


def ask(model, effort, msgs):
    args = dict(model=model["id"], messages=msgs, max_tokens=MAX_TOKENS,
                extra_body={"reasoning": effort if isinstance(effort, dict) else {"effort": effort}, "usage": {"include": True}} | PROVIDER)
    if model["temperature_supported"]:
        args["temperature"] = 0
    err = None
    for attempt in range(4):
        try:
            r = client.chat.completions.create(**args)
            if r.choices and r.choices[0].finish_reason != "error" and r.usage:
                cost = (r.usage.model_extra or {}).get("cost") or 0.0
                with lock:
                    spent[0] += cost
                return r.choices[0].message.content or "", cost, r.choices[0].finish_reason
            err = "provider error"
        except APIStatusError as e:
            err = f"{e.status_code}: {str(e)[:200]}"
            if e.status_code != 429 and e.status_code < 500:
                break
        except (APITimeoutError, APIConnectionError) as e:
            err = repr(e)[:200]
        time.sleep(2 ** attempt * 5)
    return None, 0.0, err


def code_of(text):
    """The code from an answer, without comments (the prompt asks for none)."""
    m = re.search(r"```(?:systemverilog|verilog|sv)?\s*\n(.*?)```", text or "", re.S)
    code = re.sub(r"//[^\n]*|/\*.*?\*/", "", (m.group(1) if m else text or ""), flags=re.S)
    return "\n".join(l.rstrip() for l in code.strip().split("\n")) + "\n"


def check(problems, codes, tag):
    """VerilogEval's own testbench on each rewrite, as build_cases does for clean cases."""
    dirs = []
    for p in problems:
        top = re.sub(r"\bmodule\s+RefModule\b", "module TopModule", codes[p], count=1)
        ref = open(f"{DATA}/{p}_ref.sv").read()
        d = f"{WORK}/{p}/{tag}"
        B.write(d, top, open(f"{DATA}/{p}_test.sv").read() + "\n" + ref)
        dirs.append(d)
    B.simulate(dirs)
    res = {}
    for p, d in zip(problems, dirs):
        st, log, mm = B.result(d)
        comp = open(f"{d}/compile.log", errors="replace").read()
        ok = st == "ran" and mm is not None and mm[0] == 0 and "TIMEOUT" not in log
        res[p] = (ok, (comp + log)[-1500:])
    return res


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--slot", default="gemini-3.8-flash")
    ap.add_argument("--effort", default="low")
    ap.add_argument("--budget", type=float, default=2.0)
    ap.add_argument("--out", default=None, help="another folder for the accepted code, e.g. modules_huge/<slot> (Sara, 4 October 2026)")
    a = ap.parse_args()
    global OUT, WORK, MAX_TOKENS, PROVIDER
    if a.out:  # one writer of several for the huge design: its lowest reasoning setting and its pinned provider, as in run_even.py
        import run_even
        OUT, WORK, MAX_TOKENS = a.out, f"work/rewrite_{a.slot}", 16000
        B.WORK = WORK  # its own list of simulations, so several writers can run at once
        a.effort = run_even.MODELS[a.slot][1] if a.effort == "lowest" else a.effort
        if run_even.MODELS[a.slot][2]:
            PROVIDER = {"provider": {"order": [run_even.MODELS[a.slot][2]], "allow_fallbacks": False}}
    model = next(m for m in CFG["models"] if m["slot"] == a.slot)
    recs = [json.loads(l) for l in open("results/spec_check_20261003_010221/grok-4.7.jsonl", encoding="utf-8")]
    probs = sorted(r["problem"] for r in recs if (r.get("parsed") or {}).get("verdict") == "consistent" and r["problem"] not in EXCLUDE)
    out = f"results/rewrites_{datetime.datetime.now(datetime.timezone.utc):%Y%m%d_%H%M%S}Z"
    os.makedirs(out)
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(WORK, exist_ok=True)
    log = open(f"{out}/{a.slot}.jsonl", "a", encoding="utf-8")
    msgs = {p: [{"role": "user", "content": PROMPT.format(spec=open(f"{DATA}/{p}_prompt.txt").read(), ref=open(f"{DATA}/{p}_ref.sv").read())}] for p in probs}
    codes, accepted, todo = {}, {}, list(probs)
    for round_ in (1, 2):
        if spent[0] >= a.budget:
            break
        with ThreadPoolExecutor(8) as ex:
            answers = dict(zip(todo, ex.map(lambda p: ask(model, a.effort, msgs[p]), todo)))
        for p, (text, cost, finish) in answers.items():
            codes[p] = code_of(text)
            log.write(json.dumps(dict(problem=p, round=round_, model=model["id"], effort=a.effort, cost_usd=cost,
                                      finish=finish, content=text)) + "\n")
        log.flush()
        got = [p for p in todo if answers[p][0] and codes[p].isascii()]
        res = check(got, codes, f"round{round_}")
        res.update({p: (False, "The code contains non-ASCII characters.") for p in todo if answers[p][0] and not codes[p].isascii()})
        retry = []
        for p in todo:
            ok, tail = res.get(p, (False, "no answer"))
            sim = similarity(codes[p], open(f"{DATA}/{p}_ref.sv").read()) if answers[p][0] else None
            if ok and sim is not None and sim < 0.9:
                accepted[p] = (codes[p], round(sim, 3), round_)
            else:
                why = "near copy of the reference" if ok else "failed the reference testbench"
                retry.append(p)
                msgs[p] = msgs[p] + [{"role": "assistant", "content": answers[p][0] or ""},
                                     {"role": "user", "content": f"That version {why}. Details:\n{tail if not ok else ''}\n"
                                      "Write a corrected version that meets every requirement above. Reply with only the code."}]
        todo = retry
        print(f"round {round_}: accepted {len(accepted)} of {len(probs)}, retry {len(todo)}, spent ${spent[0]:.4f}", flush=True)
    for p, (code, sim, round_) in accepted.items():
        open(f"{OUT}/{p}.sv", "w", newline="\n").write(code)
    summary = dict(model=model["id"], effort=a.effort, candidates=len(probs), accepted=len(accepted), rejected=sorted(todo),
                   similarity={p: v[1] for p, v in sorted(accepted.items())}, round={p: v[2] for p, v in sorted(accepted.items())},
                   cost_usd=round(spent[0], 4))
    json.dump(summary, open(f"{out}/summary.json", "w"), indent=1)
    print(json.dumps({k: v for k, v in summary.items() if k not in ("similarity", "round")}))


if __name__ == "__main__":
    main()
