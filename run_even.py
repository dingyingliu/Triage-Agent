"""Run the even-handed prompt on the composed version 4 cases (prereg_composed_v4.md, addition of 3 October 2026).

python run_even.py smoke D02 D03                 # designs, both sides, all 15 models
python run_even.py main all --budget 110         # all 40 pairs
python run_even.py main all --resume results/even_main_<ts>   # send only what is missing in that folder
Options: --slots a,b  --variant no_sentence  --reasoning lowest  --max-tokens N  --dry
Each run writes results/even_<kind>_<timestamp>/<slot>.jsonl. Nothing is overwritten.
"""
import argparse, csv, datetime, json, os, re, threading, time
from concurrent.futures import ThreadPoolExecutor
from dotenv import load_dotenv
from openai import OpenAI, APIStatusError, APITimeoutError, APIConnectionError
from judge_prompt import add_lineno

CASES = "cases_composed_v4"
CFG = json.load(open("config.json"))
HIGH, ON = {"effort": "high"}, {"enabled": True}
# slot: (reasoning in the main run, lowest setting as in the MAGE runs, pinned provider tag or None)
MODELS = {
    "gpt-6.1-sol": (HIGH, {"effort": "minimal"}, None),
    "gpt-6-luna": (HIGH, {"enabled": False}, None),
    "gemini-3.1-pro": (HIGH, {"effort": "minimal"}, None),
    "gemini-3.8-flash": (HIGH, {"effort": "minimal"}, None),
    "glm-5.3": (HIGH, {"effort": "minimal"}, "wafer"),
    "glm-5.3-flash": (HIGH, {"effort": "minimal"}, "relace"),
    "qwen3.8-27b": ({"effort": "xhigh"}, {"enabled": False}, "ionstream/fp8"),
    "minimax-m3": (ON, {"enabled": False}, "minimax/fp8"),
    "deepseek-v4-pro": (HIGH, {"enabled": False}, "streamlake/fp8"),
    "mimo-v2.6-pro": (ON, {"enabled": False}, "gmicloud/bf16"),
    "grok-4.7": (HIGH, {"effort": "minimal"}, None),
    "nemotron-3-ultra": (HIGH, {"enabled": False}, "baseten/fp4"),
    "kimi-k3": (HIGH, {"effort": "low"}, "morph/fp8"),
    "claude-sonnet-5.5": (HIGH, {"effort": "low"}, "claude-on-aws"),
    "claude-opus-5.5": (HIGH, {"effort": "low"}, "claude-on-aws"),  # last: the most expensive
}
PROMPT_VERSION = "even_v1"
MAX_OUT = {"gemini-3.8-flash": 65536, "qwen3.8-27b": 65536}  # the most these providers allow in one answer
INTRO = """A hardware design failed its testbench. The testbench compares the design's
outputs against expected values that were recorded from a separate reference
model, which is not shown. The expected values count as part of the testbench.
Exactly one of two things is wrong.
"""
OPT_D = "DESIGN means the design (TopModule.sv) has a bug and the expected values are right."
OPT_T = """TESTBENCH means the reference model had a bug, so the expected values are wrong
and the design is right."""
ASK = """{sentence}Use the spec to decide which
side is wrong. Explain your reasoning, then end your answer with one line that
says only {a} or {b}.
"""
SENTENCE = "Neither possibility is more likely than the other. "
FILES = """<input_spec>
{spec}
</input_spec>
<failed_sim_log>
{log}
</failed_sim_log>
<failed_rtl>
{rtl}
</failed_rtl>
<failed_testbench>
{tb}
</failed_testbench>
"""
LAST = "End your answer with one line that says only {a} or {b}."


def build(case_id, tb_first, variant):
    f = [open(f"{CASES}/{case_id}/{n}", encoding="utf-8").read() for n in ("spec.txt", "sim.log", "TopModule.sv", "tb.sv")]
    opts, (a, b) = ((OPT_T, OPT_D), ("TESTBENCH", "DESIGN")) if tb_first else ((OPT_D, OPT_T), ("DESIGN", "TESTBENCH"))
    return "\n".join([INTRO, opts[0], opts[1], "", ASK.format(sentence="" if variant == "no_sentence" else SENTENCE, a=a, b=b),
                      FILES.format(spec=f[0], log=f[1], rtl=add_lineno(f[2]), tb=add_lineno(f[3])), LAST.format(a=a, b=b)])


def tb_first_by_design():
    """Every second pair, by design number within each half, shows the TESTBENCH option first."""
    rows = [r for r in csv.DictReader(open(f"{CASES}/index.csv")) if r["side"] == "design"]
    out = {}
    for half in sorted({r["half"] for r in rows}):
        for i, d in enumerate(sorted(r["design"] for r in rows if r["half"] == half)):
            out[d] = i % 2 == 1
    return out


def score(content, finish):
    """(answer, how, raw last line). answer is 'design', 'tb' or None."""
    lines = [l.strip() for l in (content or "").split("\n") if l.strip()]
    last = lines[-1] if lines else ""
    if finish == "length":
        return None, "cut off at the token limit", last
    if not last:
        return None, "empty answer", last
    bare = re.sub(r"[^A-Za-z]", "", last)
    if bare in ("DESIGN", "TESTBENCH"):
        return ("design" if bare == "DESIGN" else "tb"), "strict", last
    d, t = bool(re.search(r"\bDESIGN\b", last)), bool(re.search(r"\bTESTBENCH\b", last))
    if d != t:  # the last line names exactly one of the two words
        return ("design" if d else "tb"), "loose", last
    return None, "no final line", last


def main():
    global CASES
    ap = argparse.ArgumentParser()
    ap.add_argument("kind")
    ap.add_argument("designs", nargs="+", help="design ids or 'all'")
    ap.add_argument("--slots", default="")
    ap.add_argument("--variant", default="even", choices=["even", "no_sentence"])
    ap.add_argument("--reasoning", default="main", choices=["main", "lowest"])
    ap.add_argument("--max-tokens", type=int, default=32000)
    ap.add_argument("--cases", default=CASES, help="cases folder, e.g. cases_big")
    ap.add_argument("--budget", type=float, default=5.0)
    ap.add_argument("--resume", default="")
    ap.add_argument("--side", default=None, choices=["design", "tb"], help="only this side of each pair (repeats of one case)")
    ap.add_argument("--dry", action="store_true")
    a = ap.parse_args()
    CASES = a.cases
    first = tb_first_by_design()
    designs = sorted(first) if a.designs == ["all"] else a.designs
    slots = [s for s in MODELS if not a.slots or s in a.slots.split(",")]
    by_slot = {m["slot"]: m for m in CFG["models"]}
    out = a.resume or f"results/even_{a.kind}_{datetime.datetime.now(datetime.timezone.utc):%Y%m%d_%H%M%S}Z"
    done = set()
    if a.resume:
        for s in slots:
            if os.path.exists(f"{out}/{s}.jsonl"):
                done |= {(s, r["case_id"]) for r in map(json.loads, open(f"{out}/{s}.jsonl", encoding="utf-8")) if not r.get("api_error")}
    jobs = [(s, f"{d}_{side}") for d in designs for side in ((a.side,) if a.side else ("design", "tb")) for s in slots if (s, f"{d}_{side}") not in done]
    jobs.sort(key=lambda j: j[0] == "claude-opus-5.5")  # stable: Claude Opus goes last
    print(f"{out}: {len(jobs)} calls, {len(slots)} models, {len(designs)} pairs, prompt {PROMPT_VERSION}/{a.variant}, "
          f"reasoning {a.reasoning}, limit {a.max_tokens}, budget stop ${a.budget}")
    if a.dry:
        return
    load_dotenv(".env")
    client = OpenAI(api_key=os.environ["OPENROUTER_API_KEY"], base_url=CFG["base_url"], timeout=3000)
    os.makedirs(out, exist_ok=True)
    files = {s: open(f"{out}/{s}.jsonl", "a", encoding="utf-8") for s in slots}
    lock, spent, sem = threading.Lock(), [0.0], {s: threading.Semaphore(12) for s in slots}

    def call(slot, case_id):
        high, lowest, tag = MODELS[slot]
        reasoning = high if a.reasoning == "main" else lowest
        d = case_id.split("_")[0]
        body = {"reasoning": reasoning, "usage": {"include": True}}
        if tag:
            body["provider"] = {"order": [tag], "allow_fallbacks": False}
        base = {"model": by_slot[slot]["id"], "messages": [{"role": "user", "content": build(case_id, first[d], a.variant)}], "max_tokens": min(a.max_tokens, MAX_OUT.get(slot, a.max_tokens))}
        if by_slot[slot]["temperature_supported"]:
            base["temperature"] = 0
        rec = dict(case_id=case_id, slot=slot, model=base["model"], prompt_version=PROMPT_VERSION, variant=a.variant, tb_first=first[d], pinned=tag)
        r, err = None, None
        with sem[slot]:
            for attempt in range(8):
                if spent[0] >= a.budget:
                    return None
                t0 = time.time()
                try:
                    r = client.chat.completions.create(**base, extra_body=body)
                    if not r.choices or r.usage is None or r.choices[0].finish_reason == "error":
                        r, err = None, "bad response: " + r.model_dump_json()[:300]
                    else:
                        break
                except APIStatusError as e:
                    err = f"{e.status_code}: {str(e)[:300]}"
                    if e.status_code == 400 and "temperature" in base:  # setting rejected with reasoning on: send without it
                        del base["temperature"]
                        continue
                    if e.status_code == 402:  # credits tied up by in-flight requests: wait and try again
                        time.sleep(120)
                        continue
                    if e.status_code not in (408, 429) and e.status_code < 500:
                        break
                except (APITimeoutError, APIConnectionError) as e:
                    err = repr(e)[:300]
                time.sleep(2 ** attempt * 5)
        now = datetime.datetime.now(datetime.timezone.utc).isoformat()
        if r is None:
            rec.update(timestamp=now, api_error=err, answer=None, invalid_reason="api_error")
            return rec
        u, ch = r.usage, r.choices[0]
        cost = (u.model_extra or {}).get("cost") or 0.0
        details = getattr(u, "completion_tokens_details", None)
        content = ch.message.content or ""
        answer, how, last = score(content, ch.finish_reason)
        rec.update(timestamp=now, settings={k: base[k] for k in ("max_tokens", "temperature") if k in base} | {"reasoning": reasoning},
                   provider=getattr(r, "provider", None) or (r.model_extra or {}).get("provider"),
                   prompt_tokens=u.prompt_tokens, completion_tokens=u.completion_tokens,
                   reasoning_tokens=getattr(details, "reasoning_tokens", None) if details else None,
                   cost_usd=cost, latency_s=round(time.time() - t0, 1), finish_reason=ch.finish_reason, content=content,
                   reasoning_text=(ch.message.model_extra or {}).get("reasoning"), last_line=last, answer=answer,
                   scored_by=how if answer else None, invalid_reason=None if answer else how)
        with lock:
            spent[0] += cost
        return rec

    def safe(job):
        try:
            rec = call(*job)
        except Exception as e:  # never lose a record to an unexpected response shape
            rec = dict(case_id=job[1], slot=job[0], api_error=repr(e)[:500], answer=None, invalid_reason="api_error",
                       timestamp=datetime.datetime.now(datetime.timezone.utc).isoformat())
        if rec:
            with lock:
                files[rec["slot"]].write(json.dumps(rec) + "\n")
                files[rec["slot"]].flush()

    with ThreadPoolExecutor(120) as ex:
        list(ex.map(safe, jobs))
    print(f"{out}: spent ${spent[0]:.2f}" + (" STOPPED AT BUDGET" if spent[0] >= a.budget else ""))


if __name__ == "__main__":
    main()
