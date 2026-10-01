"""Deterministic single-fault injection for Verilog modules (handoff 5.4).

sites(text, seq) lists every mutation site in the module body.
apply(text, site) returns (mutated_text, line_number, original_line, mutated_line).
Never touches the module header, parameter/localparam/declaration ranges, comments or strings.
"""
import re

TOKEN_RE = re.compile(r"""
  (?P<ws>\s+)
| (?P<comment>//[^\n]*|/\*.*?\*/)
| (?P<string>"(?:\\.|[^"\\])*")
| (?P<num>\d*\s*'[sS]?[bBoOdDhH]\s*[0-9a-fA-FxXzZ_?]+|'[01xXzZ]|\d[\d_]*(?:\.\d+)?)
| (?P<id>[A-Za-z_$`][A-Za-z0-9_$]*)
| (?P<op><<<|>>>|===|!==|==|!=|<=|>=|&&|\|\||~\^|\^~|~&|~\||<<|>>|\*\*|\+:|-:|.)
""", re.S | re.X)

DECL = {"input", "output", "inout", "wire", "reg", "logic", "integer", "genvar", "int", "bit", "real"}
SKIP_STMT = {"parameter", "localparam", "typedef", "function", "task"}
LOG = {"&": "|", "|": "&", "&&": "||", "||": "&&", "^": "~^", "~^": "^", "^~": "^"}
ARI = {"+": "-", "-": "+"}
REL = {"<": "<=", "<=": "<", ">": ">=", ">=": ">", "==": "!=", "!=": "=="}
RESET_RE = re.compile(r"reset|rst|clr|clear", re.I)


def tokenize(text):
    toks, pos = [], 0
    while pos < len(text):
        m = TOKEN_RE.match(text, pos)
        toks.append([m.lastgroup, m.group(), pos])
        pos = m.end()
    return toks


def _bump_const(s):
    """Change one literal constant: sized literal value +/-1 (binary: flip lowest bit), decimal +1."""
    m = re.fullmatch(r"(\d*)\s*'([sS]?)([bBoOdDhH])\s*([0-9a-fA-F_]+)", s)
    if m:
        width, sgn, base, digits = m.groups()
        b = {"b": 2, "o": 8, "d": 10, "h": 16}[base.lower()]
        v = int(digits.replace("_", ""), b)
        if b == 2:
            nd = digits.replace("_", "")
            nd = nd[:-1] + ("0" if nd[-1] == "1" else "1")
            return f"{width}'{sgn}{base}{nd}"
        maxv = (1 << int(width)) - 1 if width else None
        nv = v - 1 if (maxv is not None and v >= maxv) else v + 1
        fmt = {10: "d", 8: "o", 16: "x"}[b]
        return f"{width}'{sgn}{base}{format(nv, fmt)}"
    if re.fullmatch(r"\d[\d_]*", s):
        return str(int(s.replace("_", "")) + 1)
    return None  # x/z, unsized '0, reals: leave alone


def _match(toks, i, open_, close):
    """Index of the token closing the bracket opened at toks[i]."""
    depth = 0
    for j in range(i, len(toks)):
        if toks[j][1] == open_:
            depth += 1
        elif toks[j][1] == close:
            depth -= 1
            if depth == 0:
                return j
    return None


def sites(text, seq=True):
    toks = tokenize(text)
    sig = [i for i, t in enumerate(toks) if t[0] not in ("ws", "comment")]
    out = []
    # body starts after the first ';' at paren depth 0 following 'module'
    k, depth = 0, 0
    while toks[sig[k]][1] != "module":
        k += 1
    while True:
        v = toks[sig[k]][1]
        depth += v == "("
        depth -= v == ")"
        k += 1
        if v == ";" and depth == 0:
            break
    body = sig[k:]

    # per-token context
    excluded, in_brackets, reset_region = set(), set(), set()
    pos_of = {ti: n for n, ti in enumerate(body)}
    n = 0
    stmt_start, stmt_kind, seen_assign = True, None, False
    while n < len(body):
        ti = body[n]
        v = toks[ti][1]
        if stmt_start:
            stmt_kind = "skip" if v in SKIP_STMT else ("decl" if v in DECL else None)
            seen_assign = False
            stmt_start = False
        if stmt_kind == "skip":
            excluded.add(ti)
        if stmt_kind == "decl" and not seen_assign:
            excluded.add(ti)
        if v in ("for", "while", "repeat") and n + 1 < len(body) and toks[body[n + 1]][1] == "(":
            j = _match(toks, body[n + 1], "(", ")")
            excluded.update(t for t in body[n:] if t <= j)
        if v == "#":
            excluded.add(body[n + 1]) if n + 1 < len(body) else None
        if v == "[":
            j = _match(toks, ti, "[", "]")
            in_brackets.update(t for t in body[n:] if ti < t < j)
        if v == "if" and n + 1 < len(body) and toks[body[n + 1]][1] == "(":
            j = _match(toks, body[n + 1], "(", ")")
            cond = "".join(toks[t][1] for t in range(body[n + 1], j + 1))
            if RESET_RE.search(cond):
                m = pos_of[j] + 1
                if m < len(body) and toks[body[m]][1] == "begin":
                    d, e = 0, m
                    while e < len(body):
                        w = toks[body[e]][1]
                        d += w == "begin"
                        d -= w == "end"
                        if d == 0:
                            break
                        e += 1
                else:
                    e = m
                    while e < len(body) and toks[body[e]][1] != ";":
                        e += 1
                reset_region.update(body[m:e + 1])
        if v in ("=", "<="):
            seen_assign = True
        if v in (";", "begin", "end", "endcase", "endmodule"):
            stmt_start = True
        n += 1

    # walk again to decide which '<=' are comparisons
    paren, assigned = 0, False
    for n, ti in enumerate(body):
        kind, v, _ = toks[ti]
        prev = toks[body[n - 1]][1] if n else ";"
        if prev in (";", "begin", "end", "else") or (prev == ":" and paren == 0):
            assigned = False
        if v == "(":
            paren += 1
        elif v == ")":
            paren -= 1
        if ti in excluded:
            if v in ("=", "<="):
                assigned = True
            continue
        if kind == "op":
            if v in LOG:
                out.append(dict(tok=ti, op="LOG", new=LOG[v]))
            elif v in ARI:
                out.append(dict(tok=ti, op="ARI", new=ARI[v]))
            elif v in REL:
                is_cmp = v != "<=" or paren > 0 or assigned
                if is_cmp:
                    out.append(dict(tok=ti, op="REL", new=REL[v]))
            elif v == "?":
                out.append(dict(tok=ti, op="NEG", new="?:"))
            if v in ("=", "<=") and not (v == "<=" and (paren > 0 or assigned)):
                assigned = True
        elif kind == "num":
            new = _bump_const(v)
            if new is None:
                continue
            if ti in in_brackets:
                if re.fullmatch(r"\d+", v):
                    nv = str(int(v) - 1) if int(v) > 0 else "1"
                    out.append(dict(tok=ti, op="IDX", new=nv))
            elif ti in reset_region and assigned:
                out.append(dict(tok=ti, op="RST" if seq else "CON", new=new))
            else:
                out.append(dict(tok=ti, op="CON", new=new))
        elif kind == "id" and v == "if" and n + 1 < len(body) and toks[body[n + 1]][1] == "(":
            out.append(dict(tok=ti, op="NEG", new="if!"))
        elif kind == "id" and v in ("case", "casez", "casex"):
            out.extend(_case_items(text, toks, body, n))
    for k, s in enumerate(out):
        s["id"] = k
    return out


def _case_items(text, toks, body, n):
    """Single-line, non-default case items inside the case statement starting at body[n]."""
    d, e = 0, n
    while e < len(body):
        w = toks[body[e]][1]
        d += w in ("case", "casez", "casex")
        d -= w == "endcase"
        if d == 0:
            break
        e += 1
    start_line = text.count("\n", 0, toks[body[n]][2])
    end_line = text.count("\n", 0, toks[body[e]][2])
    lines = text.split("\n")
    res = []
    for ln in range(start_line + 1, end_line):
        s = lines[ln].split("//")[0].strip()
        if not s or s.startswith("default") or ":" not in s or not s.endswith(";"):
            continue
        if s.count("begin") != s.count("end") or s.startswith(("case", "if", "else")):
            continue
        res.append(dict(tok=None, op="CAS", line=ln))
    return res


def apply(text, site):
    """Return (mutated_text, line_number (1-based), original_line, mutated_line)."""
    lines = text.split("\n")
    if site["op"] == "CAS":
        ln = site["line"]
        mutated = "\n".join(lines[:ln] + lines[ln + 1:])
        return mutated, ln + 1, lines[ln], ""
    toks = tokenize(text)
    ti = site["tok"]
    if site["new"] == "if!":
        p = next(j for j in range(ti + 1, len(toks)) if toks[j][1] == "(")
        q = _match(toks, p, "(", ")")
        toks[p][1] = "(!("
        toks[q][1] = "))"
    elif site["new"] == "?:":
        # swap the two branches of the ternary at toks[ti]
        sig = lambda j: toks[j][0] not in ("ws", "comment")
        d, j = 0, ti + 1
        while True:  # end of true-branch: matching ':' at depth 0
            v = toks[j][1]
            if v in "([{" and sig(j):
                d += 1
            elif v in ")]}" and sig(j):
                d -= 1
            elif v == "?" and d == 0:
                d += 100
            elif v == ":" and d >= 100:
                d -= 100
            elif v == ":" and d == 0:
                break
            j += 1
        colon, d, k = j, 0, j + 1
        while k < len(toks):  # end of false-branch
            v = toks[k][1]
            if v in "([{" and sig(k):
                d += 1
            elif v in ")]}" and sig(k):
                if d == 0:
                    break
                d -= 1
            elif v in (";", ",") and d == 0:
                break
            k += 1
        a = "".join(t[1] for t in toks[ti + 1:colon]).strip()
        b = "".join(t[1] for t in toks[colon + 1:k]).strip()
        wrap = lambda s: f"({s})" if "?" in s else s
        for j in range(ti + 1, k):
            toks[j][1] = ""
        toks[ti][1] = f"? {wrap(b)} : {wrap(a)}"
        toks[ti + 1:k] = [t for t in toks[ti + 1:k] if t[1]]
    else:
        toks[ti][1] = site["new"]
    mutated = "".join(t[1] for t in toks)
    ml = mutated.split("\n")
    diff = [i for i in range(min(len(lines), len(ml))) if lines[i] != ml[i]]
    ln = diff[0] if diff else 0
    return mutated, ln + 1, lines[ln], ml[ln] if ln < len(ml) else ""
