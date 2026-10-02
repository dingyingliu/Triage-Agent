"""Spec check before building bigger designs: one strong model reads each candidate module's spec next to its
VerilogEval reference and flags contradictions, undecided behaviour and assumptions about the inputs.
python spec_check.py work/pool_local.txt --slot grok-4.7 --effort low --budget 3
Writes results/spec_check_<timestamp>/<slot>.jsonl. Nothing is overwritten.
"""
import argparse, datetime, json, os, threading, time
from concurrent.futures import ThreadPoolExecutor, as_completed
from openai import APIStatusError, APITimeoutError, APIConnectionError
from run_judge import client, CFG, first_json_object

DATA = "vendor/verilog-eval/dataset_spec-to-rtl"
PROMPT = """You are checking a benchmark problem before it is reused. Below are its specification and the benchmark's
reference solution (module RefModule). The reference is meant to be the one correct answer to the specification.

Check three things.
1. Does the reference contradict the specification anywhere? Does the specification leave undecided a behaviour
   that the reference fixes one way? Quote the exact words of the specification and the exact reference line.
2. Does the specification make any assumption about the inputs, for example that a state input is one-hot, that two
   inputs are never 1 together, or that an input only changes at certain times? List each one in its own words.
3. Note anything else that makes the reference unreliable as an answer key.

Reply with only a JSON object:
{{"verdict": "consistent" or "contradiction" or "undecided", "evidence": "...", "input_assumptions": ["..."], "notes": "..."}}

<specification>
{spec}
</specification>
<reference>
{ref}
</reference>
"""
lock = threading.Lock()
spent = 0.0
stop = threading.Event()


def check(p, model, effort, budget):
    global spent
    if stop.is_set():
        return None
    msg = PROMPT.format(spec=open(f"{DATA}/{p}_prompt.txt").read(), ref=open(f"{DATA}/{p}_ref.sv").read())
    args = dict(model=model["id"], messages=[{"role": "user", "content": msg}], max_tokens=4000,
                extra_body={"reasoning": {"effort": effort}, "usage": {"include": True}})
    if model["temperature_supported"]:
        args["temperature"] = 0
    r, err = None, None
    for attempt in range(4):  # 1 try + 3 retries on API errors only
        try:
            r = client.chat.completions.create(**args)
            if r.choices and r.choices[0].finish_reason == "error":
                r, err = None, "finish_reason error"
            else:
                break
        except APIStatusError as e:
            err = f"{e.status_code}: {str(e)[:200]}"
            if e.status_code != 429 and e.status_code < 500:
                break  # not retryable, recorded as an API error
        except (APITimeoutError, APIConnectionError) as e:
            err = repr(e)[:200]
        time.sleep(2 ** attempt * 5)
    rec = dict(problem=p, model=model["id"], effort=effort, timestamp=datetime.datetime.now(datetime.timezone.utc).isoformat())
    if r is None or r.usage is None or not r.choices:
        return rec | dict(api_error=err or "no usage/choices", parsed=None)
    content = r.choices[0].message.content or ""
    try:
        parsed = json.loads(content, strict=False)
    except json.JSONDecodeError:
        try:
            parsed = first_json_object(content)
        except ValueError:
            parsed = None
    cost = (r.usage.model_extra or {}).get("cost") or 0.0
    details = getattr(r.usage, "completion_tokens_details", None)
    with lock:
        spent += cost
        if spent >= budget:
            stop.set()
    return rec | dict(prompt_tokens=r.usage.prompt_tokens, completion_tokens=r.usage.completion_tokens,
                      reasoning_tokens=getattr(details, "reasoning_tokens", None) if details else None,
                      cost_usd=cost, finish_reason=r.choices[0].finish_reason, content=content, parsed=parsed)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("problems", help="file with one problem name per line")
    ap.add_argument("--slot", default="grok-4.7")
    ap.add_argument("--effort", default="low")
    ap.add_argument("--budget", type=float, default=3.0)
    a = ap.parse_args()
    model = next(m for m in CFG["models"] if m["slot"] == a.slot)
    probs = open(a.problems).read().split()
    out = f"results/spec_check_{datetime.datetime.now(datetime.timezone.utc):%Y%m%d_%H%M%S}Z"
    os.makedirs(out)
    with open(f"{out}/{a.slot}.jsonl", "a", encoding="utf-8") as f, ThreadPoolExecutor(4) as ex:
        for fut in as_completed([ex.submit(check, p, model, a.effort, a.budget) for p in probs]):
            rec = fut.result()
            if rec:
                f.write(json.dumps(rec) + "\n")
                f.flush()
    print(f"{out}: {len(probs)} problems, spent ${spent:.4f}" + (" STOPPED AT BUDGET" if stop.is_set() else ""))


if __name__ == "__main__":
    main()
