"""Run MAGE's judge on cases through OpenRouter (handoff 7.3 / 7.4, DEVIATIONS 8).

python run_judge.py smoke  CASE1 CASE2      # all slots in config.json
python run_judge.py full   all  --slots a,b # chosen slots, all 80 cases
Each run writes to a new folder results/<kind>_<timestamp>/<slot>.jsonl. Nothing is overwritten.
"""
import argparse, csv, datetime, glob, json, os, re, threading, time
from concurrent.futures import ThreadPoolExecutor, as_completed
from dotenv import load_dotenv
from openai import OpenAI, APIStatusError, APITimeoutError, APIConnectionError
import judge_prompt

load_dotenv(".env")
CFG = json.load(open("config.json"))
client = OpenAI(api_key=os.environ["OPENROUTER_API_KEY"], base_url=CFG["base_url"], timeout=300)
lock = threading.Lock()
spent = 0.0
stop = threading.Event()
vendor_sem = {}
reasoning_choice = {}  # slot -> the reasoning setting that was accepted
build_messages = judge_prompt.messages
CASES_DIR = "cases"


def first_json_object(content):
    """The first {...} block that parses as a JSON object (prose before it may contain braces)."""
    dec = json.JSONDecoder(strict=False)
    for i, ch in enumerate(content):
        if ch == "{":
            try:
                obj = dec.raw_decode(content[i:])[0]
            except json.JSONDecodeError:
                continue
            if isinstance(obj, dict):
                return obj
    raise ValueError("no JSON object")


def parse(content):
    for attempt in ("strict", "block"):
        try:
            obj = json.loads(content, strict=False) if attempt == "strict" else first_json_object(content)
        except (ValueError, json.JSONDecodeError):
            continue
        v = obj.get("tb_needs_fix") if isinstance(obj, dict) else None
        if isinstance(v, str) and v.lower() in ("true", "false"):  # pydantic bool coercion, as MAGE
            v = v.lower() == "true"
        if isinstance(v, bool) and "reasoning" in obj:
            return v, None
        return None, "missing or non-boolean fields"
    return None, "unparseable JSON"


def call(model, case_id, budget):
    case = f"{CASES_DIR}/{case_id}"
    msgs = build_messages(*(open(f"{case}/{f}", encoding="utf-8").read()
                                   for f in ("spec.txt", "sim.log", "TopModule.sv", "tb.sv")))
    base = {"model": model["id"], "messages": msgs, "max_tokens": CFG["max_tokens"]}
    if model["temperature_supported"]:
        base["temperature"] = CFG["temperature"]
    tries = [reasoning_choice[model["slot"]]] if model["slot"] in reasoning_choice else CFG["reasoning_off_attempts"]
    rec = dict(case_id=case_id, slot=model["slot"], model=model["id"])
    with vendor_sem.setdefault(model["id"].split("/")[0], threading.Semaphore(4)):
        for reasoning in tries:
            if stop.is_set():
                return None
            for attempt in range(4):  # 1 try + 3 retries on API errors only
                t0 = time.time()
                try:
                    r = client.chat.completions.create(**base, extra_body={"reasoning": reasoning, "usage": {"include": True}})
                    if r.choices and r.choices[0].finish_reason == "error":  # provider failed mid-answer: an API error
                        r, err = None, "finish_reason error: " + (r.choices[0].message.content or "")[:200]
                        time.sleep(2 ** attempt * 5)
                        continue
                    break
                except APIStatusError as e:
                    if e.status_code == 400:  # setting rejected: try the next reasoning setting
                        r, err = None, f"400: {str(e)[:300]}"
                        break
                    if e.status_code == 429 or e.status_code >= 500:
                        r, err = None, f"{e.status_code}: {str(e)[:300]}"
                        time.sleep(2 ** attempt * 5)
                        continue
                    raise
                except (APITimeoutError, APIConnectionError) as e:
                    r, err = None, repr(e)[:300]
                    time.sleep(2 ** attempt * 5)
            if r is not None:
                reasoning_choice[model["slot"]] = reasoning
                break
        latency = time.time() - t0
    if r is None:
        rec.update(timestamp=datetime.datetime.now(datetime.timezone.utc).isoformat(), api_error=err, prediction=None, invalid_reason="api_error")
        return rec
    if r.usage is None or not r.choices:
        rec.update(timestamp=datetime.datetime.now(datetime.timezone.utc).isoformat(), api_error="no usage/choices: " + r.model_dump_json()[:500],
                   prediction=None, invalid_reason="api_error")
        return rec
    u = r.usage
    extra = u.model_extra or {}
    cost = extra.get("cost") or 0.0
    details = getattr(u, "completion_tokens_details", None)
    msg = r.choices[0].message
    content = msg.content or ""
    pred, why = parse(content)
    if why and r.choices[0].finish_reason == "length":
        why = "truncated"
    if why and not content.strip():
        why = "empty or refusal"
    rec.update(timestamp=datetime.datetime.now(datetime.timezone.utc).isoformat(),
               settings={k: base[k] for k in ("max_tokens", "temperature") if k in base} | {"reasoning": reasoning},
               provider=getattr(r, "provider", None) or (r.model_extra or {}).get("provider"),
               prompt_tokens=u.prompt_tokens, completion_tokens=u.completion_tokens,
               reasoning_tokens=getattr(details, "reasoning_tokens", None) if details else None,
               cost_usd=cost, latency_s=round(latency, 2), finish_reason=r.choices[0].finish_reason,
               content=content, reasoning_text=(msg.model_extra or {}).get("reasoning"),
               prediction=pred, invalid_reason=why)
    global spent
    with lock:
        spent += cost
        if spent >= budget:
            stop.set()
    return rec


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("kind", choices=["smoke", "full", "retry", "wording_tb", "composed"])
    ap.add_argument("cases", nargs="+", help="case ids, 'all', or for retry a JSON file of [slot, case_id] pairs")
    ap.add_argument("--slots", default="")
    ap.add_argument("--budget", type=float, default=None)
    ap.add_argument("--cases-dir", default="cases")
    ap.add_argument("--max-tokens", type=int, default=None)
    a = ap.parse_args()
    global CASES_DIR, build_messages
    CASES_DIR = a.cases_dir
    if a.kind == "composed" and not a.slots:  # the judged models must be named (prereg_composed.md amendment)
        ap.error("composed mode needs --slots with the pre-registered judged models")
    if a.kind == "composed" and any(s.startswith("claude") for s in a.slots.split(",")):
        ap.error("the Claude models are not judged on the composed cases (Claude Sonnet 5.5 wrote the modules)")
    # a retry on composed cases (any --cases-dir other than the pilot's) follows the composed settings (Cowork R9.6)
    composed = a.kind == "composed" or (a.kind == "retry" and a.cases_dir != "cases")
    if a.kind == "retry" and composed and any(s.startswith("claude") for s, _ in json.load(open(a.cases[0]))):
        ap.error("the Claude models are not judged on the composed cases (Claude Sonnet 5.5 wrote the modules)")
    if a.max_tokens or composed:
        CFG["max_tokens"] = a.max_tokens or 6000  # composed: the answer limit in prereg_composed.md
    models = [m for m in CFG["models"] if not a.slots or m["slot"] in a.slots.split(",")]
    cases = [r["case_id"] for r in csv.DictReader(open(f"{CASES_DIR}/index.csv"))] if a.cases == ["all"] else a.cases
    budget = a.budget or CFG["budget_usd"]["testing" if a.kind == "smoke" else "full_run"]
    if a.kind == "wording_tb" or composed:  # settings pinned to the main run; wording_tb also uses the variant prompt
        if a.kind == "wording_tb":
            build_messages = judge_prompt.messages_tb_wording
        for f in glob.glob("results/full_*/*.jsonl"):
            for l in open(f, encoding="utf-8"):
                r = json.loads(l)
                if r.get("settings"):
                    reasoning_choice[r["slot"]] = r["settings"]["reasoning"]
    if a.kind == "retry":
        by_slot = {m["slot"]: m for m in CFG["models"]}
        jobs = [(by_slot[s], c) for s, c in json.load(open(a.cases[0]))]
        models = list({m["slot"]: m for m, _ in jobs}.values())
    else:
        jobs = [(m, c) for c in cases for m in models]
    out = f"results/{a.kind}_{datetime.datetime.now(datetime.timezone.utc):%Y%m%d_%H%M%S}Z"
    os.makedirs(out)
    files = {m["slot"]: open(f"{out}/{m['slot']}.jsonl", "a", encoding="utf-8") for m in models}
    def safe(m, c):
        try:
            return call(m, c, budget)
        except Exception as e:  # never lose a record to an unexpected response shape
            return dict(case_id=c, slot=m["slot"], model=m["id"], timestamp=datetime.datetime.now(datetime.timezone.utc).isoformat(),
                        api_error=repr(e)[:500], prediction=None, invalid_reason="api_error")

    with ThreadPoolExecutor(16) as ex:
        for fut in as_completed([ex.submit(safe, m, c) for m, c in jobs]):
            rec = fut.result()
            if rec:
                with lock:
                    files[rec["slot"]].write(json.dumps(rec) + "\n")
                    files[rec["slot"]].flush()
    print(f"{out}: {len(jobs)} calls planned, spent ${spent:.4f}" + (" STOPPED AT BUDGET" if stop.is_set() else ""))


if __name__ == "__main__":
    main()
