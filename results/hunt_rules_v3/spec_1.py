"""Shortcut hunter, spec lens, rule 1 (strongest): every cheap cue below at once.

How it decides: TopModule.sv is split into its blocks (TopModule itself is skipped, version 3 faults sit inside
blocks) and spec.txt into the matching "Submodule blockN" paragraphs. Every block goes through the checks below; if
any block is flagged the answer is "design", otherwise "tb". Each check was kept only if it fires on none of the 55
clean pool modules (modules_v3 as they appear in the designs, with their spec paragraphs), so a correct design should
never be flagged. Standard library only, reads only spec.txt, TopModule.sv and sim.log in the case folder.

Spec against code (rule 2), the version 2 odd-one-out patterns (rule 3), structural oddities (rule 4) and the literal
formatting left by the fault injector (4'b0 -> 4'b1, 8'h00 -> 8'h1, 5'b1_0000 -> 5'b10001, 16'hFFFF -> 16'hFFFE).
sim.log is used only to drop blocks that do not feed every mismatching output (the faulty block always does).

Measured while building it: 38/40 right on work/hunt_dev; fires on 0 of the 55 clean pool modules; flags 248 of 279
lint-surviving faults that a module-level simulation shows to be visible, and 265 of 330 lint-surviving faults in
all. Expected accuracy on 100 new pairs (Monte Carlo over random designs drawn like compose.py): 0.94 (90% range
0.93-0.96) with visible faults only, 0.91 (0.88-0.94) with every lint-surviving fault.
"""
import os
import re

LIT_RE = r"\d+\s*'\s*[sS]?[bBdDhHoO]\s*[0-9a-fA-F_xXzZ?]+"
LIT = re.compile(r"(\d+)\s*'\s*([sS]?)([bBdDhHoO])\s*([0-9a-fA-F_xXzZ?]+)")
TOK = re.compile(r"\s+|(" + LIT_RE + r"|[A-Za-z_$][\w$]*|\d+|<=|>=|==|!=|===|!==|&&|\|\||<<|>>|~&|~\||~\^|\^~|\S)")
ASSIGN = re.compile(r"([A-Za-z_]\w*(?:\s*\[[^\]]*\])?)\s*(<=|=)(?!=)\s*([^;]+);")
CMP = re.compile(r"(\{[^{}]*\}|[A-Za-z_]\w*(?:\s*\[[^\]]*\])?)\s*==\s*(" + LIT_RE + r"|\d+)")
RESET_NAMES = r"(?:a?reset|a?resetn|rst|rst_n)"
BIN = {"&", "|", "^", "~^", "^~"}
OPEN, CLOSE = "([{", ")]}"
SEPS = (";", ",", "?", ":", "=", "<=", "==", "!=", "&&", "||", "<", ">", ">=", "===", "!==", "begin", "end",
        "assign", "if", "else", "case", "endcase", "wire", "reg", "logic")
OPSUB = {"&", "|", "^", "~&", "~|", "~^", "^~", "==", "!=", "<", "<=", ">", ">=", "+", "-", "&&", "||"}
SPEC_LIT = re.compile(r"\b(\d+)'([bBdDhH])([0-9a-fA-F_]+)\b|\b0x([0-9a-fA-F]+)\b")
RELATIONS = [("value = key", lambda k, v: v == k),
             ("value = key + 1", lambda k, v: v == k + 1),
             ("value = key - 1", lambda k, v: v == k - 1),
             ("value = number of ones in key", lambda k, v: v == popcount(k))]


# ==========================================================================================================
# helpers

def strip_comments(t):
    """Remove // and /* */ comments."""
    return re.sub(r"//[^\n]*|/\*.*?\*/", "", t, flags=re.S)


def lit_value(s):
    """Integer value of a Verilog literal (8'h3e, 4'b0_1, 12) or None (x/z digits, not a number)."""
    s = s.strip()
    m = LIT.fullmatch(s)
    if not m:
        if re.fullmatch(r"\d+", s):
            return int(s)
        return None
    w, _, b, d = m.groups()
    d = d.replace("_", "")
    if re.search(r"[xXzZ?]", d):
        return None
    try:
        return int(d, {"b": 2, "d": 10, "h": 16, "o": 8}[b.lower()])
    except ValueError:
        return None


def tokens(text):
    """[(token, start, end)] of Verilog text, whitespace dropped."""
    return [(m.group(1), m.start(1), m.end(1)) for m in TOK.finditer(text) if m.group(1)]


def body_of(code):
    """The module body after the port list, comments removed."""
    code = strip_comments(code)
    m = re.search(r"\bmodule\b", code)
    start = m.end() if m else 0
    # end of header: first ';' at paren depth 0 after 'module'
    depth = 0
    for i in range(start, len(code)):
        c = code[i]
        if c == "(":
            depth += 1
        elif c == ")":
            depth -= 1
        elif c == ";" and depth == 0:
            return code[i + 1:]
    return code


def header_of(code):
    """The module header (name and port list), comments removed."""
    code = strip_comments(code)
    b = body_of(code)
    return code[:len(code) - len(b)]


def read_stmt(toks, k):
    """Index just past one statement starting at toks[k] (begin..end, case..endcase, if/else, or up to ';')."""
    n = len(toks)
    if k >= n:
        return n
    t = toks[k][0]
    if t == "begin" or t in ("case", "casez", "casex"):
        depth = 0
        while k < n:
            x = toks[k][0]
            if x in ("begin", "case", "casez", "casex", "fork"):
                depth += 1
            elif x in ("end", "endcase", "join"):
                depth -= 1
                if depth == 0:
                    return k + 1
            k += 1
        return n
    if t == "if":
        # if ( ... ) stmt [else stmt]
        j = k + 1
        paren = 0
        while j < n:
            x = toks[j][0]
            if x == "(":
                paren += 1
            elif x == ")":
                paren -= 1
                if paren == 0:
                    break
            j += 1
        e = read_stmt(toks, j + 1)
        if e < n and toks[e][0] == "else":
            e = read_stmt(toks, e + 1)
        return e
    paren = 0
    while k < n:
        x = toks[k][0]
        if x in "([{":
            paren += 1
        elif x in ")]}":
            paren -= 1
        elif x == ";" and paren == 0:
            return k + 1
        k += 1
    return n


def case_blocks(body):
    """[(selector_text, [(label_text, stmt_text)])] for every case statement (nested ones too)."""
    toks = tokens(body)
    out = []
    for k, (t, s, e) in enumerate(toks):
        if t not in ("case", "casez", "casex"):
            continue
        # selector
        j, paren = k + 1, 0
        while j < len(toks):
            x = toks[j][0]
            if x == "(":
                paren += 1
            elif x == ")":
                paren -= 1
                if paren == 0:
                    break
            j += 1
        sel = body[toks[k + 1][2]:toks[j][1]].strip() if k + 1 < len(toks) else ""
        items = []
        i = j + 1
        while i < len(toks) and toks[i][0] != "endcase":
            # label up to ':' at paren depth 0
            a, paren = i, 0
            while a < len(toks):
                x = toks[a][0]
                if x in "([{":
                    paren += 1
                elif x in ")]}":
                    paren -= 1
                elif x == ":" and paren == 0:
                    break
                elif x in (";", "endcase"):
                    break
                a += 1
            if a >= len(toks) or toks[a][0] != ":":
                break
            label = body[toks[i][1]:toks[a][1]].strip()
            e2 = read_stmt(toks, a + 1)
            stmt = body[toks[a + 1][1]:toks[e2 - 1][2]] if a + 1 < len(toks) and e2 - 1 >= a + 1 else ""
            items.append((label, stmt))
            i = e2
        out.append((sel, items))
    return out


def assigns(stmt):
    """[(target, rhs)] of every '=' or '<=' assignment in a statement, spaces removed."""
    return [(a.replace(" ", ""), re.sub(r"\s+", "", c)) for a, _, c in ASSIGN.findall(stmt)]


def split_top(s, ch):
    """Split s at character ch outside brackets."""
    out, depth, start = [], 0, 0
    for k, x in enumerate(s):
        if x in "([{":
            depth += 1
        elif x in ")]}":
            depth -= 1
        elif x == ch and depth == 0:
            out.append(s[start:k])
            start = k + 1
    out.append(s[start:])
    return out


def ternary_values(s):
    """The value branches of a (possibly chained) ternary, or [s] when there is none."""
    pieces = split_top(s, "?")
    if len(pieces) == 1:
        return [s]
    vals = [split_top(q, ":")[0] for q in pieces[1:]]
    last = split_top(pieces[-1], ":")
    if len(last) > 1:
        vals.append(last[-1])
    return vals


def params(body):
    """{name: value} of parameter / localparam constants."""
    out = {}
    for m in re.finditer(r"\b(?:localparam|parameter)\b([^;]*);", body):
        for a in re.finditer(r"([A-Za-z_]\w*)\s*=\s*(" + LIT_RE + r"|\d+)", m.group(1)):
            out[a.group(1)] = lit_value(a.group(2))
    return out


def expr_tokens(body):
    """Tokens of the body with a flag telling whether an operator is unary."""
    toks = [t for t, s, e in tokens(body)]
    out = []
    prev = None
    for t in toks:
        unary = False
        if t in ("&", "|", "^", "~&", "~|", "~^", "^~", "~", "!", "-", "+"):
            if prev is None or prev in OPEN or prev in (",", "=", "<=", "?", ":", "(", ";", "begin", "assign", "return") \
                    or prev in BIN or prev in ("&&", "||", "==", "!=", "<", ">", ">=", "~", "!", "+", "-", "*", "/", "%"):
                unary = True
        out.append((t, unary))
        prev = t
    return out


def groups(et):
    """Yield (start, end, opener) index spans of every bracket group (end = index of closer), plus the whole list."""
    stack, res = [], []
    for i, (t, u) in enumerate(et):
        if t in OPEN:
            stack.append(i)
        elif t in CLOSE and stack:
            j = stack.pop()
            res.append((j, i, et[j][0]))
    return res


def level_ops(et, a, b):
    """Binary operators at bracket depth 0 inside et[a:b], and the operand spans split at those operators."""
    ops, parts, depth, start = [], [], 0, a
    for i in range(a, b):
        t, u = et[i]
        if t in OPEN:
            depth += 1
        elif t in CLOSE:
            depth -= 1
        elif depth == 0 and not u and t in BIN:
            ops.append(t)
            parts.append((start, i))
            start = i + 1
        elif depth == 0 and t in (";", ",", "?", ":", "=", "<=", "==", "!=", "&&", "||", "<", ">", ">="):
            # stop: these separate expressions
            ops.append(t)
            parts.append((start, i))
            start = i + 1
    parts.append((start, b))
    return ops, parts


def stmt_spans(et):
    """Spans between ';' tokens."""
    spans, start = [], 0
    for i, (t, u) in enumerate(et):
        if t in (";", "begin", "end", "endcase"):
            spans.append((start, i))
            start = i + 1
    spans.append((start, len(et)))
    return spans


def subspans(et, a, b):
    """Split et[a:b] at depth-0 separators into sub-expression spans."""
    res, depth, start = [], 0, a
    for i in range(a, b):
        t, u = et[i]
        if t in OPEN:
            depth += 1
        elif t in CLOSE:
            depth -= 1
        elif depth == 0 and t in SEPS:
            res.append((start, i))
            start = i + 1
    res.append((start, b))
    return [(x, y) for x, y in res if y > x]


def all_expr_spans(et):
    """Token spans of every bracketed group and statement, split at non-bitwise separators."""
    spans = [(j + 1, i) for j, i, o in groups(et) if o in "({"] + stmt_spans(et)
    out = []
    for a, b in spans:
        out += subspans(et, a, b)
    return out


def flat_operands(et, a, b, op):
    """Operands of a chain of `op` at this level, flattening parenthesised groups that use only `op`."""
    ops, parts = level_ops(et, a, b)
    if not ops or set(ops) != {op}:
        return None
    res = []
    for s, e in parts:
        if e - s >= 2 and et[s][0] == "(" and et[e - 1][0] == ")":
            inner = flat_operands(et, s + 1, e - 1, op)
            if inner is not None:
                res += inner
                continue
        res.append("".join(t for t, u in et[s:e]))
    return res


def skel(toks):
    """Token shape: identifiers -> ID, numbers -> C, operators kept."""
    return ["ID" if re.fullmatch(r"[A-Za-z_]\w*", t) else "C" if re.fullmatch(LIT_RE + r"|\d+", t) else t for t in toks]


def rhs_list(body):
    """[(lhs, rhs_tokens)] for every continuous or procedural assignment."""
    out = []
    for m in re.finditer(r"(?:\bassign\s+|\bwire\b[^;=]*?|\b)([A-Za-z_]\w*(?:\s*\[[^\]]*\])?)\s*(?:<=|=)(?!=)\s*([^;]+);", body):
        out.append((m.group(1).replace(" ", ""), [t for t, s, e in tokens(m.group(2))]))
    return out


def decl_widths(code):
    """{name: (width, element_width_if_array_else_None)} from ports and declarations."""
    code = strip_comments(code)
    W = {}
    for m in re.finditer(r"\b(input|output|inout|wire|reg|logic|bit)\b((?:\s+(?:wire|reg|logic|signed))*)\s*(\[\s*(\d+)\s*:\s*(\d+)\s*\])?\s*([^;()]*?)(?=;|\)\s*;|\binput\b|\boutput\b|$)", code):
        w = abs(int(m.group(4)) - int(m.group(5))) + 1 if m.group(3) else 1
        rest = m.group(6).split("=")[0]
        # names separated by commas, possibly with [a:b] array dims
        for part in rest.split(","):
            part = part.strip()
            if not part:
                continue
            nm = re.match(r"([A-Za-z_]\w*)\s*(\[\s*\d+\s*:\s*\d+\s*\])?", part)
            if not nm or nm.group(1) in ("input", "output", "wire", "reg", "logic", "signed"):
                continue
            if nm.group(2):
                W[nm.group(1)] = (None, w)  # array of w-bit elements
            else:
                W[nm.group(1)] = (w, None)
    return W


def expr_width(toks, W):
    """Width of a simple expression: identifier, slice, sized literal, or concatenation / replication of those."""
    s = "".join(toks)
    def one(e):
        e = e.strip()
        m = re.fullmatch(r"(\d+)'[sS]?[bBdDhHoO][0-9a-fA-F_xXzZ?]+", e)
        if m:
            return int(m.group(1))
        m = re.fullmatch(r"([A-Za-z_]\w*)", e)
        if m:
            w = W.get(m.group(1))
            return w[0] if w and w[0] else None
        m = re.fullmatch(r"([A-Za-z_]\w*)\[(\d+):(\d+)\]", e)
        if m and m.group(1) in W:
            return abs(int(m.group(2)) - int(m.group(3))) + 1
        m = re.fullmatch(r"([A-Za-z_]\w*)\[([^\]:]+)\]", e)
        if m and m.group(1) in W:
            w = W[m.group(1)]
            return w[1] if w[1] else 1
        m = re.fullmatch(r"\{(\d+)\{(.*)\}\}", e)
        if m:
            x = one(m.group(2))
            return int(m.group(1)) * x if x else None
        if e.startswith("{") and e.endswith("}"):
            inner, depth, start, parts = e[1:-1], 0, 0, []
            for k, c in enumerate(inner):
                if c in "([{":
                    depth += 1
                elif c in ")]}":
                    depth -= 1
                elif c == "," and depth == 0:
                    parts.append(inner[start:k])
                    start = k + 1
            parts.append(inner[start:])
            ws = [one(p) for p in parts]
            return sum(ws) if all(ws) else None
        return None
    return one(s)


def literals(body):
    """[(text, width, base, digits)] of every sized literal."""
    return [(m.group(0), int(m.group(1)), m.group(3).lower(), m.group(4)) for m in LIT.finditer(body)]


def init_values(body):
    """{signal: value} from declaration initialisers (reg x = 1'b0) and 'initial x = ...'."""
    out = {}
    for m in re.finditer(r"\b(?:reg|logic|bit)\b\s*(?:signed\s*)?(?:\[[^\]]*\]\s*)?([A-Za-z_]\w*)\s*=\s*([^;,]+)[;,]", body):
        v = lit_value(m.group(2))
        if v is not None:
            out[m.group(1)] = v
    for m in re.finditer(r"\binitial\s+([A-Za-z_]\w*)\s*=\s*([^;]+);", body):
        v = lit_value(m.group(2))
        if v is not None:
            out[m.group(1)] = v
    return out


def reset_values(body):
    """{signal: [values assigned when reset is active]}"""
    out = {}
    toks = tokens(body)
    for k, (t, s, e) in enumerate(toks):
        if t == "if" and k + 2 < len(toks) and toks[k + 1][0] == "(":
            j, paren = k + 1, 0
            while j < len(toks):
                x = toks[j][0]
                if x == "(":
                    paren += 1
                elif x == ")":
                    paren -= 1
                    if paren == 0:
                        break
                j += 1
            cond = body[toks[k + 1][2]:toks[j][1]].strip()
            if re.fullmatch(RESET_NAMES, cond):
                e2 = read_stmt(toks, j + 1)
                blk = body[toks[j + 1][1]:toks[e2 - 1][2]]
                for tt, vv in assigns(blk):
                    v = lit_value(vv)
                    if v is not None:
                        out.setdefault(tt, []).append(v)
    for m in re.finditer(r"([A-Za-z_]\w*)\s*<?=\s*\(?\s*" + RESET_NAMES + r"\s*\)?\s*\?\s*([^:;]+):", body):
        v = lit_value(m.group(2))
        if v is not None:
            out.setdefault(m.group(1), []).append(v)
    for sel, items in case_blocks(body):
        if re.fullmatch(RESET_NAMES, sel.strip()):
            for lab, st in items:
                if lit_value(lab) == 1:
                    for tt, vv in assigns(st):
                        v = lit_value(vv)
                        if v is not None:
                            out.setdefault(tt, []).append(v)
    return out


def spec_reset_target(spec):
    """(value or None, kind) the spec asks the reset to load, or (None, None) when it names nothing."""
    s = " ".join(spec.split())
    for sent in re.split(r"(?<=\.)\s", s):
        if not re.search(r"\breset", sent, re.I):
            continue
        m = re.search(r"\bto\s+(0x[0-9a-fA-F]+|\d+'[bBdDhH][0-9a-fA-F_]+|\d+|zero)\b", sent)
        if m and re.search(r"\breset\w*\b.*\bto\s+" + re.escape(m.group(1)), sent, re.I):
            v = m.group(1)
            if v == "zero":
                return 0, "zero"
            if v.lower().startswith("0x"):
                return int(v, 16), "number"
            return lit_value(v), "number"
        m = re.search(r"\breset\w*\b.*?\bto (?:the )?state ([A-Z])\b", sent)
        if m:
            return ord(m.group(1)) - ord("A"), "state"
        m = re.search(r"\breset\w*\b.*?\bto\s+(?:walk|the initial|its initial|idle)", sent, re.I)
        if m:
            return 0, "named"
    return None, None


def reset_assignments(body):
    """[(target, value_text)] assigned while the reset is active (if (reset) ..., reset ? v : x,
    case (reset) 1'b1: ...)."""
    out = []
    toks = tokens(body)
    for k, (t, s, e) in enumerate(toks):
        if t == "if" and k + 2 < len(toks) and toks[k + 1][0] == "(":
            j, paren = k + 1, 0
            while j < len(toks):
                x = toks[j][0]
                if x == "(":
                    paren += 1
                elif x == ")":
                    paren -= 1
                    if paren == 0:
                        break
                j += 1
            cond = body[toks[k + 1][2]:toks[j][1]].strip()
            if re.fullmatch(RESET_NAMES, cond):
                e2 = read_stmt(toks, j + 1)
                blk = body[toks[j + 1][1]:toks[e2 - 1][2]]
                if blk.strip().startswith("begin") or True:
                    # only the then-branch: cut at a top-level else
                    tt = tokens(blk)
                    ee = read_stmt(tt, 0) if tt else 0
                    then = blk[:tt[ee - 1][2]] if tt and ee else blk
                    out += assigns(then)
    for m in re.finditer(r"([A-Za-z_]\w*)\s*<?=\s*\(?\s*" + RESET_NAMES + r"\s*\)?\s*\?\s*([^:;]+):", body):
        out.append((m.group(1), re.sub(r"\s", "", m.group(2))))
    for sel, items in case_blocks(body):
        if re.fullmatch(RESET_NAMES, sel.strip()):
            for lab, st in items:
                if lit_value(lab) == 1:
                    out += assigns(st)
    return out


def spec_sized(spec):
    """[(width or None, value, text)] for sized literals and 0x numbers in the spec."""
    out = []
    for m in SPEC_LIT.finditer(spec or ""):
        if m.group(4):
            out.append((None, int(m.group(4), 16), m.group(0)))
        else:
            v = lit_value(m.group(0))
            if v is not None:
                out.append((int(m.group(1)), v, m.group(0)))
    return out


def code_lits(code):
    """[(width or None, value)] of literal constants outside brackets."""
    b = re.sub(r"\[[^\]]*\]", " ", body_of(code))
    out = []
    for m in re.finditer(LIT_RE + r"|\b\d+\b", b):
        v = lit_value(m.group(0))
        if v is None:
            continue
        w = LIT.fullmatch(m.group(0))
        out.append((int(w.group(1)) if w else None, v))
    return out


def has_value(cl, w, v):
    """True when some code literal has value v (and the same width when both are sized)."""
    return any(cv == v and (w is None or cw is None or cw == w) for cw, cv in cl)


def spec_fsm(spec):
    """({state: (next_in0, next_in1)}, {letter: code}, input name) or None."""
    rows = re.findall(r"^\s*([A-Z])\s*\|\s*([A-Z])\s*,\s*([A-Z])\s*\|\s*([01])\s*$", spec or "", re.M)
    if len(rows) < 3:
        return None
    nxt = {s: (a, b) for s, a, b, o in rows}
    enc = {}
    for m in re.finditer(r"\b([A-Z])\s*=\s*(\d+'[bBdDhH][0-9a-fA-F_]+)", spec):
        enc[m.group(1)] = lit_value(m.group(2))
    letters = sorted(nxt)
    for k, L in enumerate(letters):
        enc.setdefault(L, k)
    m = re.search(r"next state (\w+)=0", spec, re.I)
    return nxt, enc, (m.group(1) if m else "in")


def code_transitions(code, inp):
    """[(state_code, input_bit, next_text)] from case ({s, in}) tables and ({s, in} == k ? v : ...) chains."""
    b = body_of(code)
    out = []
    def order(sel):
        parts = [p.strip() for p in sel.strip()[1:-1].split(",")] if sel.strip().startswith("{") else None
        if not parts or len(parts) != 2:
            return None
        if parts[1] == inp:
            return "state_first"
        if parts[0] == inp:
            return "input_first"
        return None
    for sel, items in case_blocks(b):
        o = order(sel)
        if not o:
            continue
        for lab, st in items:
            if lab.strip() == "default":
                continue
            for l in lab.split(","):
                v = lit_value(l)
                if v is None:
                    continue
                w = LIT.fullmatch(l.strip())
                width = int(w.group(1)) if w else None
                if o == "state_first":
                    s, i = v >> 1, v & 1
                else:
                    s, i = v & ((1 << (width - 1)) - 1) if width else v >> 1, v >> (width - 1) if width else v & 1
                for t, val in assigns(st):
                    out.append((s, i, val))
    for stmt in b.split(";"):
        if stmt.count("?") < 3:
            continue
        pairs = re.findall(r"(\{[^{}]*\})\s*==\s*(" + LIT_RE + r")\s*\?\s*(" + LIT_RE + r"|[A-Za-z_]\w*)", stmt)
        if len(pairs) < 3:
            continue
        o = order(pairs[0][0])
        if not o:
            continue
        seen = set()
        for sel, lab, val in pairs:
            v = lit_value(lab)
            w = int(LIT.fullmatch(lab.strip()).group(1))
            s, i = (v >> 1, v & 1) if o == "state_first" else (v & ((1 << (w - 1)) - 1), v >> (w - 1))
            out.append((s, i, re.sub(r"\s", "", val)))
            seen.add(v)
        last = re.search(r":\s*(" + LIT_RE + r"|[A-Za-z_]\w*)\s*$", stmt.strip())
        w = int(LIT.fullmatch(pairs[0][1].strip()).group(1))
        rest = [v for v in range(1 << w) if v not in seen]
        if last and len(rest) == 1:
            v = rest[0]
            s, i = (v >> 1, v & 1) if o == "state_first" else (v & ((1 << (w - 1)) - 1), v >> (w - 1))
            out.append((s, i, re.sub(r"\s", "", last.group(1))))
    return out


def spec_truth_rows(spec):
    """{output_name: {(input values tuple): value}} with the input name order, from row tables."""
    lines = (spec or "").split("\n")
    res = []
    for k, line in enumerate(lines):
        cells = [c for c in re.split(r"[\s|]+", line.strip()) if c]
        if len(cells) < 3 or not all(re.fullmatch(r"[A-Za-z_]\w*", c) for c in cells):
            continue
        names = cells
        rows = []
        for line2 in lines[k + 1:]:
            c2 = [c for c in re.split(r"[\s|]+", line2.strip()) if c]
            if len(c2) != len(names):
                break
            rows.append(c2)
        if len(rows) < 4:
            continue
        if names[0].lower() == "time":
            names, rows = names[1:], [r[1:] for r in rows]
        if any(n.lower() in ("clk", "clock") for n in names):
            continue
        res.append((names, rows))
    return res


def spec_kmap(spec):
    """(names, {(input values tuple): value}) from a Karnaugh map, or None."""
    lines = (spec or "").split("\n")
    for k, line in enumerate(lines):
        m = re.match(r"^\s*(\S+)\s+((?:[01]+\s+){1,3}[01]+)\s*$", line)
        if not m or k == 0:
            continue
        rowvars = m.group(1)
        colcodes = m.group(2).split()
        colvars = lines[k - 1].strip()
        if not colvars or "|" in colvars:
            continue
        def split_vars(s):
            v = re.findall(r"[A-Za-z_]\w*\[\d+\]|[A-Za-z]", s)
            return v
        rv, cv = split_vars(rowvars), split_vars(colvars)
        if not rv or not cv or len(colcodes[0]) != len(cv):
            continue
        table = {}
        for line2 in lines[k + 1:]:
            m2 = re.match(r"^\s*([01]+)\s*\|((?:\s*[01xX]\s*\|)+)\s*$", line2)
            if not m2:
                break
            rcode = m2.group(1)
            cells = [c.strip() for c in m2.group(2).split("|") if c.strip()]
            if len(rcode) != len(rv) or len(cells) != len(colcodes):
                break
            for cc, val in zip(colcodes, cells):
                if val in "01":
                    assign = dict(zip(rv, rcode))
                    assign.update(dict(zip(cv, cc)))
                    table[tuple(sorted(assign.items()))] = int(val)
        if table:
            return table
    return None


def selector_names(sel, body):
    """Names of the selector bits, most significant first, e.g. {a, b, c} -> [a, b, c]."""
    sel = sel.strip()
    m = re.fullmatch(r"[A-Za-z_]\w*", sel)
    if m:
        d = re.search(r"\b(?:wire|logic|reg)\b\s*(?:\[[^\]]*\])?\s*" + sel + r"\s*=\s*(\{[^}]*\})\s*;", body)
        if d:
            sel = d.group(1)
        else:
            d = re.search(r"\bassign\s+" + sel + r"\s*=\s*(\{[^}]*\})\s*;", body)
            if not d:
                return None
            sel = d.group(1)
    if sel.startswith("{") and sel.endswith("}"):
        parts = [p.strip() for p in sel[1:-1].split(",")]
        if all(re.fullmatch(r"[A-Za-z_]\w*(\[\d+\])?", p) for p in parts):
            return parts
    return None


def case_function(code):
    """For case tables over single bits: [(names, {target: {input tuple: const}}, {target: default const})]."""
    b = body_of(code)
    out = []
    for sel, items in case_blocks(b):
        names = selector_names(sel, b)
        if not names:
            continue
        n = len(names)
        f, dflt = {}, {}
        ok = True
        for lab, st in items:
            acts = assigns(st)
            if lab.strip() == "default":
                for t, v in acts:
                    if lit_value(v) is not None:
                        dflt[t] = lit_value(v)
                continue
            for l in lab.split(","):
                v = lit_value(l)
                if v is None:
                    ok = False
                    continue
                key = tuple((v >> (n - 1 - k)) & 1 for k in range(n))
                for t, val in acts:
                    if lit_value(val) is not None:
                        f.setdefault(t, {})[key] = lit_value(val)
        if ok and (f or dflt):
            out.append((names, f, dflt))
    return out


def is_used(tgt, body, hdr):
    """The signal is read somewhere (not only assigned) or is a module output."""
    base = re.sub(r"\[.*", "", tgt).strip()
    if re.search(r"\boutput\b[^;]*?\b" + re.escape(base) + r"\b", hdr):
        return True
    total = len(re.findall(r"\b" + re.escape(base) + r"\b", body))
    writes = len(re.findall(r"\b" + re.escape(base) + r"\s*(?:\[[^\]]*\])?\s*<?=(?!=)", body))
    decls = len(re.findall(r"\b(?:reg|wire|logic)\b[^;]*?\b" + re.escape(base) + r"\b[^;]*;", body))
    return total - writes - decls > 0


def popcount(v):
    """Number of ones in v."""
    return bin(v).count("1")


def chain_pairs(body):
    """[(key, value)] lists from ternary chains whose conditions test one bit-select x[k] (key k)."""
    out = []
    for stmt in body.split(";"):
        if stmt.count("?") < 3:
            continue
        rhs = stmt.split("=", 1)[-1]
        pieces = split_top(rhs, "?")
        conds = [split_top(p, ":")[-1] for p in pieces[:-1]]
        vals = [split_top(p, ":")[0] for p in pieces[1:]]
        pairs = []
        for c, v in zip(conds, vals):
            m = re.fullmatch(r"\s*\(?\s*[A-Za-z_]\w*\s*\[\s*(\d+)\s*\]\s*\)?\s*", c)
            vv = lit_value(v)
            if m and vv is not None:
                pairs.append((int(m.group(1)), vv))
        if len(pairs) >= 4:
            out.append(pairs)
    return out


def table_pairs(body):
    """[(pairs, default_value, uncovered_keys)] from case tables with literal labels and one literal target."""
    out = []
    for sel, items in case_blocks(body):
        width = None
        pairs, dflt, ok = [], None, True
        tgts = set()
        for lab, st in items:
            acts = assigns(st)
            if len(acts) != 1 or lit_value(acts[0][1]) is None:
                ok = False
                break
            tgts.add(acts[0][0])
            v = lit_value(acts[0][1])
            if lab.strip() == "default":
                dflt = v
                continue
            for l in lab.split(","):
                m = LIT.fullmatch(l.strip())
                if not m or lit_value(l) is None:
                    ok = False
                    break
                width = int(m.group(1))
                pairs.append((lit_value(l), v))
        if not ok or len(tgts) != 1 or len(pairs) < 3 or width is None or width > 6:
            continue
        keys = {k for k, v in pairs}
        unc = [k for k in range(1 << width) if k not in keys]
        out.append((pairs, dflt, unc))
    return out


def block_graph(top_text):
    """({block: set(upstream blocks)}, {top-level output name: block}) from TopModule's instances."""
    mods = {}
    for m in re.finditer(r"\bmodule\s+(\w+)\s*\((.*?)\);(.*?)\bendmodule\b", strip_comments(top_text), re.S):
        mods[m.group(1)] = (m.group(2), m.group(3))
    if "TopModule" not in mods:
        return None, None
    head, body = mods["TopModule"]
    outs = set(re.findall(r"\boutput\b\s*(?:wire\s+|reg\s+|logic\s+)?(?:\[[^\]]*\]\s*)?(\w+)", head))
    wires = set(re.findall(r"\bwire\b\s*(?:\[[^\]]*\]\s*)?(\w+)\s*;", body))
    up, drives = {}, {}
    for inst in re.finditer(r"\b(block\d+)\s+\w+\s*\((.*?)\);", body, re.S):
        blk, conns = inst.group(1), inst.group(2)
        if blk not in mods:
            continue
        bhead = mods[blk][0]
        bouts = set(re.findall(r"\boutput\b\s*(?:wire\s+|reg\s+|logic\s+)?(?:\[[^\]]*\]\s*)?(\w+)", bhead))
        up.setdefault(blk, set())
        for c in re.finditer(r"\.(\w+)\s*\(([^()]*)\)", conns):
            port, expr = c.group(1), c.group(2)
            names = re.findall(r"[A-Za-z_]\w*", expr)
            if port in bouts:
                for n in names:
                    drives[n] = blk
            else:
                for n in names:
                    if n in wires or n in outs:
                        up[blk].add(n)
    graph = {b: {drives[n] for n in ns if n in drives} for b, ns in up.items()}
    out_blk = {o: drives[o] for o in outs if o in drives}
    return graph, out_blk


def candidate_blocks(top_text, log_text):
    """Blocks upstream of every mismatching output, or None when the log or the design cannot be read."""
    try:
        graph, out_blk = block_graph(top_text)
        if not graph:
            return None
        bad = re.findall(r"Output '(\w+)' has \d+ mismatches", log_text or "")
        if not bad:
            return None
        def cone(b):
            seen, todo = set(), [b]
            while todo:
                x = todo.pop()
                if x in seen:
                    continue
                seen.add(x)
                todo += list(graph.get(x, ()))
            return seen
        cand = None
        for o in bad:
            if o not in out_blk:
                return None
            c = cone(out_blk[o])
            cand = c if cand is None else cand & c
        return cand
    except Exception:
        return None


# ==========================================================================================================
# block detectors: each takes (block code, block spec paragraph) and returns a list of reasons

def det_spec_reset(code, spec):
    """The reset value the spec names (to 0x34, to zero, to state A, to walk left) against the constants the code loads while reset is active (and initial values when the spec says 'initially')."""
    tgt, kind = spec_reset_target(spec or "")
    if tgt is None:
        return []
    b = body_of(code)
    P = params(b)
    why = []
    for t, v in reset_assignments(b):
        val = lit_value(v)
        if val is None and v in P:
            val = P[v]
        if val is None:
            if re.fullmatch(r"[A-Za-z_]\w*", v):
                why.append(f"reset loads the signal {v} into {t}, spec says {kind} {tgt}")
            continue
        if val != tgt:
            why.append(f"reset loads {v} into {t}, spec says {kind} {tgt}")
    if re.search(r"\binitially\b", spec or "") and tgt is not None:
        for s, v in init_values(b).items():
            if v != tgt:
                why.append(f"{s} starts at {v}, spec says initially {tgt}")
    return why


def det_reset_polarity(code, spec):
    """Spec says the reset is active high / positive edge, the code tests it inverted."""
    s = " ".join((spec or "").split())
    if not re.search(r"active high|positive edge triggered asynchronous|active-high", s, re.I):
        return []
    b = body_of(code)
    why = []
    for m in re.finditer(r"\bif\s*\(\s*(?:!|~)\s*\(?\s*(" + RESET_NAMES + r")\s*\)?\s*\)", b):
        why.append(f"tests !{m.group(1)}")
    for sel, items in case_blocks(b):
        if re.fullmatch(RESET_NAMES, sel.strip()):
            for lab, st in items:
                if lit_value(lab) == 0 and any(lit_value(v) is not None for t, v in assigns(st)):
                    why.append(f"case({sel}) loads a constant when {sel} is 0")
    for m in re.finditer(r"\b(" + RESET_NAMES + r")\s*\)?\s*\?\s*([^:;]+):\s*(" + LIT_RE + r")\s*;", b):
        if lit_value(m.group(2).strip()) is None:
            why.append(f"{m.group(1)} ? {m.group(2).strip()} : {m.group(3)} (constant on the inactive side)")
    return why


def det_spec_list2(code, spec):
    """The spec lists three or more sized constants in one sentence; the code has some of them but not all."""
    why = []
    s = " ".join((spec or "").split())
    cl = code_lits(code)
    for sent in re.split(r"(?<=[.;:])\s", s):
        lits = [x for x in spec_sized(sent) if x[0] is not None]
        if len(lits) < 3:
            continue
        present = [x for x in lits if has_value(cl, x[0], x[1])]
        missing = [x[2] for x in lits if not has_value(cl, x[0], x[1])]
        if len(present) >= 2 and missing:
            why.append(f"spec lists {len(lits)} values, code lacks {missing}")
    return why


def det_spec_neighbor2(code, spec):
    """A constant the spec names (sized literal, 0x.., or a long word in a waveform table) is missing from the code while the code has that value +-1, which the spec does not name."""
    cl = code_lits(code)
    sv = spec_sized(spec)
    for line in (spec or "").split("\n"):
        if re.match(r"\s*\d+ns\b", line):
            for w in line.split()[1:]:
                if len(w) >= 3 and re.fullmatch(r"[0-9a-fA-F]+", w):
                    sv.append((None, int(w, 16), w))
    why = []
    for w, v, txt in sv:
        if has_value(cl, w, v):
            continue
        for n in (v - 1, v + 1):
            if n >= 0 and has_value(cl, w, n) and not any(n == v2 and (w2 is None or w is None or w2 == w) for w2, v2, t2 in sv):
                why.append(f"spec names {txt}, code has {n} instead")
    return why


def det_spec_fsm(code, spec):
    """The spec's state transition table against the code's case table or ternary chain on {state, in}."""
    f = spec_fsm(spec)
    if not f:
        return []
    nxt, enc, inp = f
    dec = {v: k for k, v in enc.items()}
    P = params(body_of(code))
    why = []
    for s, i, val in code_transitions(code, inp):
        v = lit_value(val)
        if v is None and val in P:
            v = P[val]
        if v is None or s not in dec:
            continue
        exp = enc[nxt[dec[s]][i]]
        if v != exp:
            why.append(f"state {dec[s]} with {inp}={i} goes to {v}, table says {nxt[dec[s]][i]}={exp}")
    return why


def det_spec_truth(code, spec):
    """Truth tables, waveform tables and Karnaugh maps in the spec against the code's case tables over single bits (either polarity accepted; dead case tables are skipped)."""
    tables = []
    for names, rows in spec_truth_rows(spec):
        for oi in range(len(names) - 1, 0, -1):
            ins = names[:oi]
            outs = names[oi:]
            tables.append((ins, outs, rows))
            break
    km = spec_kmap(spec)
    why = []
    body = body_of(code)
    hdr = header_of(code)
    for names, f, dflt in case_function(code):
        lname = [x.lower() for x in names]
        for tgt in set(f) | set(dflt):
            if not is_used(tgt, body, hdr):
                continue
            def code_val(key):
                if key in f.get(tgt, {}):
                    return f[tgt][key]
                return dflt.get(tgt)
            # row tables
            for ins, outs, rows in tables:
                if sorted(x.lower() for x in ins) != sorted(lname):
                    continue
                for oc, oname in enumerate(outs):
                    pairs = []
                    for r in rows:
                        iv, ov = r[:len(ins)], r[len(ins) + oc]
                        if ov not in ("0", "1") or not all(x in ("0", "1") for x in iv):
                            continue
                        d = {a.lower(): int(x) for a, x in zip(ins, iv)}
                        key = tuple(d[x] for x in lname)
                        cv = code_val(key)
                        if cv is not None:
                            pairs.append((cv, int(ov)))
                    if len(pairs) >= 2:
                        same = all(a == b for a, b in pairs)
                        inv = all(a != b for a, b in pairs)
                        if not same and not inv:
                            why.append(f"case({','.join(names)}) -> {tgt} disagrees with the spec table for {oname}")
            if km:
                pairs = []
                for key_items, val in km.items():
                    d = {a.lower(): int(x) for a, x in key_items}
                    if sorted(d) != sorted(lname):
                        break
                    key = tuple(d[x] for x in lname)
                    cv = code_val(key)
                    if cv is not None:
                        pairs.append((cv, val))
                if len(pairs) >= 4:
                    same = all(a == b for a, b in pairs)
                    inv = all(a != b for a, b in pairs)
                    if not same and not inv:
                        why.append(f"case({','.join(names)}) -> {tgt} disagrees with the Karnaugh map")
    return why


def det_spec_input_polarity(code, spec):
    """An input the spec only ever describes as x=1 (or only as x=0) used the other way round as a condition."""
    s = " ".join((spec or "").split())
    hdr = header_of(code)
    ins = re.findall(r"\binput\b\s*(?:wire\s+|logic\s+)?([A-Za-z_]\w*)\s*(?=[,)\n]|$)", hdr)
    b = body_of(code)
    why = []
    for x in ins:
        one = re.search(r"\b" + x + r"\s*=\s*1\b|\ba 1 on " + x + r"\b|\b" + x + r" is 1\b", s)
        zero = re.search(r"\b" + x + r"\s*=\s*0\b|\ba 0 on " + x + r"\b|\b" + x + r" is 0\b", s)
        if one and not zero:
            for m in re.finditer(r"\bif\s*\(\s*(?:!|~)\s*\(?\s*" + x + r"\s*\)?\s*\)|(?:[?:(]|=)\s*(?:!|~)\s*" + x + r"\s*\?", b):
                why.append(f"spec only says {x}=1, code tests !{x}")
        if zero and not one:
            for m in re.finditer(r"\bif\s*\(\s*" + x + r"\s*\)|(?:[?:(]|=)\s*" + x + r"\s*\?", b):
                why.append(f"spec only says {x}=0, code tests {x}")
    return why


def det_spec_set_value(code, spec):
    """The spec says 'set X to (be) zero/one'; the code assigns X another constant."""
    s = " ".join((spec or "").split())
    b = body_of(code)
    why = []
    for m in re.finditer(r"\bset (?:all )?([A-Za-z_]\w*)(?:\[\d+\])? (?:to be|to) (zero|one|0|1)\b", s):
        name, v = m.group(1), {"zero": 0, "one": 1, "0": 0, "1": 1}[m.group(2)]
        for a in re.finditer(r"\b" + name + r"\s*(?:\[[^\]]*\])?\s*<?=(?!=)\s*(" + LIT_RE + r")\s*;", b):
            if lit_value(a.group(1)) != v:
                why.append(f"spec sets {name} to {v}, code assigns {a.group(1)}")
    return why


def det_spec_load(code, spec):
    """The spec says the register is 'loaded with <data>'; the code loads <data> when load is 0."""
    s = " ".join((spec or "").split())
    m = re.search(r"\bloaded with ([A-Za-z_]\w*)", s)
    if not m:
        return []
    src = m.group(1)
    b = body_of(code)
    why = []
    for t in re.finditer(r"\bload\s*\?\s*([A-Za-z_]\w*)\s*:\s*([A-Za-z_]\w*)", b):
        if t.group(2) == src and t.group(1) != src:
            why.append(f"load ? {t.group(1)} : {src}")
    for sel, items in case_blocks(b):
        if sel.strip() == "load":
            for lab, st in items:
                if lab.strip() != "default" and lit_value(lab) == 0 and any(v == src for tt, v in assigns(st)):
                    why.append(f"case(load) loads {src} when load is 0")
    for t in re.finditer(r"\bif\s*\(\s*(?:!|~)\s*load\s*\)\s*([A-Za-z_]\w*)\s*<?=\s*" + src + r"\b", b):
        why.append(f"if (!load) loads {src}")
    return why


def det_spec_default_zero(code, spec):
    """The spec says to output zero when nothing matches; the chain's last value or the default arm is not zero."""
    s = " ".join((spec or "").split())
    if not re.search(r"(?:report|output|outputs?|set to|be set to|should be)\s+(?:zero|0)\b[^.]*\b(?:if|when|none|no )|"
                     r"\b(?:if|when)\b[^.]*\b(?:none|no bits|not match|zero)\b[^.]*\b(?:zero|0)\b|otherwise,? output 0", s, re.I):
        return []
    b = body_of(code)
    why = []
    for stmt in b.split(";"):
        if stmt.count("?") >= 3:
            vals = ternary_values(stmt.split("=", 1)[-1])
            v = lit_value(vals[-1]) if vals else None
            if v is not None and v != 0:
                why.append(f"chain ends in {vals[-1].strip()}, spec says zero")
    return why


def det_spec_bit_index(code, spec):
    """The spec points at bit[N] of the input; the code never selects index N."""
    s = " ".join((spec or "").split())
    W = decl_widths(code)
    hdr = header_of(code)
    ins = [n for n in re.findall(r"\binput\b\s*(?:wire\s+|logic\s+)?(?:\[[^\]]*\]\s*)?([A-Za-z_]\w*)", hdr)]
    maxw = max([W.get(n, (1, None))[0] or 1 for n in ins] or [1])
    b = body_of(code)
    why = []
    for m in re.finditer(r"\bbit\[(\d+)\]", s):
        k = int(m.group(1))
        if k >= maxw:
            continue
        if not re.search(r"\b[A-Za-z_]\w*\s*\[\s*" + str(k) + r"\s*\]", b):
            why.append(f"spec names bit[{k}], code never selects [{k}]")
    return why


def det_sibling_relation(code, spec=None):
    """A key->value relation (value = key, key +- 1, number of ones) that holds for every arm of a ternary chain or case table but one (or for every label but not for what the default covers)."""
    b = body_of(code)
    why = []
    for pairs in chain_pairs(b):
        for name, f in RELATIONS[:3]:
            bad = [p for p in pairs if not f(*p)]
            if len(bad) == 1 and len(pairs) - 1 >= 3:
                why.append(f"chain: {name} holds for all arms but {bad[0]}")
    for pairs, dflt, unc in table_pairs(b):
        for name, f in RELATIONS:
            bad = [p for p in pairs if not f(*p)]
            good = len(pairs) - len(bad)
            if good < 3:
                continue
            if len(bad) == 1:
                why.append(f"table: {name} holds for all labels but {bad[0]}")
            elif not bad and dflt is not None and unc and len(unc) <= 2 and any(not f(k, dflt) for k in unc):
                why.append(f"table: {name} holds for all labels but not for the default on {unc}")
    return why


def det_nonzero_pad(code, spec=None):
    """A concatenation that pads or shifts in a non-zero constant: {1'b1, x}, {x, 1'b1}, {6'd1, b}."""
    why = []
    et = expr_tokens(body_of(code))
    for j, i, o in groups(et):
        if o != "{":
            continue
        elems, depth, start = [], 0, j + 1
        for k in range(j + 1, i):
            t = et[k][0]
            if t in OPEN:
                depth += 1
            elif t in CLOSE:
                depth -= 1
            elif t == "," and depth == 0:
                elems.append([x for x, u in et[start:k]])
                start = k + 1
        elems.append([x for x, u in et[start:i]])
        if len(elems) < 2:
            continue
        lits = [e for e in elems if len(e) == 1 and LIT.fullmatch(e[0])]
        others = [e for e in elems if not (len(e) == 1 and LIT.fullmatch(e[0]))]
        if not others:
            continue
        for e in (elems[0], elems[-1]):
            if len(e) == 1 and LIT.fullmatch(e[0]):
                v = lit_value(e[0])
                if v is not None and v != 0:
                    why.append(f"concatenation padded with non-zero {e[0]}")
    return why


def det_sibling_operator(code, spec=None):
    """Operands of one operator (or elements of one concatenation) that share a shape but differ in one operator."""
    et = expr_tokens(body_of(code))
    why = []
    for j, i, o in groups(et) + [(-1, len(et), "")]:
        pass
    spans = [(j + 1, i) for j, i, o in groups(et) if o in "({"] + stmt_spans(et)
    for a, b in spans:
        for sa, sb in subspans(et, a, b) + [(a, b)]:
            ops, parts = level_ops(et, sa, sb)
            if not ops or len(set(ops)) != 1:
                continue
            ps = [[t for t, u in et[s:e]] for s, e in parts]
            for x in range(len(ps)):
                for y in range(x + 1, len(ps)):
                    p, q = ps[x], ps[y]
                    if len(p) != len(q) or len(p) < 2:
                        continue
                    sp, sq = skel(p), skel(q)
                    diff = [k for k in range(len(p)) if sp[k] != sq[k]]
                    if len(diff) == 1 and sp[diff[0]] in OPSUB and sq[diff[0]] in OPSUB:
                        why.append("siblings differ in one operator: " + " ".join(p) + "  vs  " + " ".join(q))
    # concatenation elements
    for j, i, o in groups(et):
        if o != "{":
            continue
        _, parts = level_ops(et, j + 1, i)
        # split at ',' only
        elems, depth, start = [], 0, j + 1
        for k in range(j + 1, i):
            t = et[k][0]
            if t in OPEN:
                depth += 1
            elif t in CLOSE:
                depth -= 1
            elif t == "," and depth == 0:
                elems.append([x for x, u in et[start:k]])
                start = k + 1
        elems.append([x for x, u in et[start:i]])
        for x in range(len(elems)):
            for y in range(x + 1, len(elems)):
                p, q = elems[x], elems[y]
                if len(p) != len(q) or len(p) < 3:
                    continue
                sp, sq = skel(p), skel(q)
                diff = [k for k in range(len(p)) if sp[k] != sq[k]]
                if len(diff) == 1 and sp[diff[0]] in OPSUB and sq[diff[0]] in OPSUB:
                    why.append("concat elements differ in one operator: " + " ".join(p) + "  vs  " + " ".join(q))
    return why


def det_near_duplicate_rhs(code, spec=None):
    """Two assignments whose right-hand sides are identical except for one operator token
    (optionally one of them wrapped in ~( ))."""
    b = body_of(code)
    R = rhs_list(b)
    why = []
    def unwrap(t):
        if len(t) >= 4 and t[0] in ("~", "!") and t[1] == "(" and t[-1] == ")":
            return t[2:-1]
        return t
    for x in range(len(R)):
        for y in range(x + 1, len(R)):
            for p in (R[x][1], unwrap(R[x][1])):
                for q in (R[y][1], unwrap(R[y][1])):
                    if len(p) != len(q) or len(p) < 2:
                        continue
                    diff = [k for k in range(len(p)) if p[k] != q[k]]
                    if len(diff) == 1 and p[diff[0]] in OPSUB and q[diff[0]] in OPSUB:
                        why.append(f"{R[x][0]} and {R[y][0]} differ in one operator: {' '.join(p)} vs {' '.join(q)}")
    return why


def det_ternary_binding(code, spec=None):
    """Min/max style ternaries (a < b) ? a : b where one picks the other operand than its siblings."""
    b = body_of(code)
    pats = []
    for m in re.finditer(r"\(\s*([A-Za-z_]\w*)\s*(<|<=|>|>=)\s*([A-Za-z_]\w*)\s*\)\s*\?\s*([A-Za-z_]\w*)\s*:\s*([A-Za-z_]\w*)", b):
        x, op, y, a, c = m.groups()
        if {a, c} == {x, y}:
            pats.append((op, a == x, m.group(0)))
    why = []
    if len(pats) >= 3:
        keys = [(op, s) for op, s, t in pats]
        for op, s, t in pats:
            same = sum(1 for k in keys if k == (op, s))
            other = sum(1 for k in keys if k[0] == op and k[1] != s)
            if same == 1 and other >= 2:
                why.append("picks the other operand than its siblings: " + t)
    return why


def det_name_operator2(code, spec=None):
    """out_and built with |, out_or built with &, also through De Morgan: ~(~a | ~b) is an AND."""
    b = body_of(code)
    why = []
    for m in re.finditer(r"\bassign\s+([A-Za-z_]\w*)\s*=\s*([^;]+);", b):
        name, rhs = m.group(1).lower(), re.sub(r"\s", "", m.group(2))
        parts = name.split("_")
        want = "&" if "and" in parts else "|" if "or" in parts else None
        if not want:
            continue
        dm = re.fullmatch(r"~\((~[A-Za-z_]\w*(?:\[[^\]]*\])?(?:([&|])~[A-Za-z_]\w*(?:\[[^\]]*\])?)+)\)", rhs)
        if dm:
            ops = set(re.findall(r"[&|]", dm.group(1)))
            if len(ops) == 1:
                eff = "|" if ops == {"&"} else "&"
                if eff != want:
                    why.append(f"{m.group(1)} = {rhs} is an {'AND' if eff == '&' else 'OR'}")
            continue
        et = expr_tokens(m.group(2))
        if any(u and x in ("~", "!") for x, u in et):
            continue
        ops, _ = level_ops(et, 0, len(et))
        bops = [o for o in ops if o in ("&", "|")]
        if bops and all(o != want for o in bops):
            why.append(f"{m.group(1)} is built with {bops[0]}")
    return why


def det_near_dup_groups(code, spec=None):
    """Two parenthesised groups that are identical except for one constant (x[0] | x[3] vs x[0] | x[2])."""
    et = expr_tokens(body_of(code))
    gs = []
    for j, i, o in groups(et):
        if o != "(":
            continue
        toks = [t for t, u in et[j:i + 1]]
        if len(toks) >= 7:
            gs.append(toks)
    why = []
    for x in range(len(gs)):
        for y in range(x + 1, len(gs)):
            p, q = gs[x], gs[y]
            if len(p) != len(q):
                continue
            diff = [k for k in range(len(p)) if p[k] != q[k]]
            if len(diff) == 1 and re.fullmatch(LIT_RE + r"|\d+", p[diff[0]]) and re.fullmatch(LIT_RE + r"|\d+", q[diff[0]]):
                why.append("groups differ in one constant: " + " ".join(p) + " vs " + " ".join(q))
    return why


def det_identical_rhs(code, spec=None):
    """Two different signals assigned the very same non-trivial expression."""
    R = rhs_list(body_of(code))
    why = []
    seen = {}
    for lhs, toks in R:
        if len(toks) < 3:
            continue
        key = " ".join(toks)
        if key in seen and seen[key] != lhs and not re.sub(r"\[.*", "", seen[key]) == re.sub(r"\[.*", "", lhs):
            why.append(f"{seen[key]} and {lhs} are both {key}")
        seen.setdefault(key, lhs)
    return why


def det_unread_bit(code, spec=None):
    """An internal vector read bit by bit, except for one bit that is never read."""
    b = body_of(code)
    W = decl_widths(code)
    hdr = header_of(code)
    why = []
    for name, (w, ew) in W.items():
        if not w or w < 2 or w > 64:
            continue
        if re.search(r"\binput\b[^;]*?\b" + name + r"\b", hdr):
            continue
        reads = re.findall(r"\b" + name + r"\b\s*(\[[^\]]*\])?", b)
        # remove writes and the declaration
        body_reads = []
        for m in re.finditer(r"\b" + name + r"\b\s*(\[[^\]]*\])?(\s*<?=(?!=))?", b):
            pre = b[:m.start()]
            pre = pre[pre.rfind(";") + 1:]
            if m.group(2) or re.fullmatch(r"\s*(?:reg|wire|logic)\b[^=]*", pre):
                continue
            body_reads.append(m.group(1))
        if not body_reads or any(r is None for r in body_reads):
            continue
        idx = set()
        okk = True
        for r in body_reads:
            mm = re.fullmatch(r"\[\s*(\d+)\s*(?::\s*(\d+)\s*)?\]", r)
            if not mm:
                okk = False
                break
            a2 = int(mm.group(1)); c2 = int(mm.group(2)) if mm.group(2) else a2
            idx |= set(range(min(a2, c2), max(a2, c2) + 1))
        if not okk:
            continue
        missing = sorted(set(range(w)) - idx)
        if missing and len(idx) >= 2:
            why.append(f"{name}{missing} is never read")
    return why


def det_dup_compare(code, spec=None):
    """The same selector compared with the same constant twice in one ternary chain."""
    why = []
    for s in body_of(code).split(";"):
        if s.count("?") < 2:
            continue
        seen = set()
        for a, v in CMP.findall(s):
            key = (re.sub(r"\s", "", a), lit_value(v))
            if key in seen:
                why.append(f"duplicate comparison {key} in one chain")
            seen.add(key)
    return why


def det_short_binary(code, spec=None):
    """A multi-bit binary literal written with fewer digits than its width and a non-zero value, e.g. 4'b1."""
    why = []
    for s, w, b, d in literals(body_of(code)):
        dd = d.replace("_", "")
        if b == "b" and w >= 2 and len(dd) < w and re.fullmatch(r"[01]+", dd) and int(dd, 2) != 0:
            why.append(f"short binary literal {s}")
    return why


def det_hex_padding(code, spec=None):
    """A hex literal printed without the zero padding its siblings of the same width use (8'h1 next to 8'h00)."""
    why = []
    L = [x for x in literals(body_of(code)) if x[2] == "h"]
    for s, w, b, d in L:
        dd = d.replace("_", "")
        full = (w + 3) // 4
        if len(dd) < full and int(dd, 16) != 0:
            if any(w2 == w and len(d2.replace("_", "")) == full for s2, w2, b2, d2 in L if s2 != s):
                why.append(f"unpadded hex literal {s}")
    return why


def det_underscore_loss(code, spec=None):
    """A binary literal without the digit-group underscores that every other literal of its width carries."""
    why = []
    L = [x for x in literals(body_of(code)) if x[2] == "b"]
    for s, w, b, d in L:
        if "_" in d or w < 4:
            continue
        sib = [x for x in L if x[1] == w and x[0] != s]
        if len(sib) >= 2 and all("_" in x[3] for x in sib):
            why.append(f"literal {s} lacks the underscores of its siblings")
    return why


def det_near_all_ones(code, spec=None):
    """A sized literal equal to all ones minus one (16'hFFFE), what a bumped all-ones constant becomes."""
    why = []
    for s, w, b, d in literals(body_of(code)):
        v = lit_value(s)
        if v is not None and w >= 8 and v == (1 << w) - 2:
            why.append(f"{s} is all ones but the last bit")
    return why


def det_mixed_ops(code, spec=None):
    """& and | (or ^) as binary operators at the same bracket level with no parentheses to separate them."""
    et = expr_tokens(body_of(code))
    why = []
    spans = [(j + 1, i) for j, i, o in groups(et) if o == "("] + stmt_spans(et)
    for a, b in spans:
        ops, _ = level_ops(et, a, b)
        # split at non-bitwise separators
        seg = []
        for o in ops + [";"]:
            if o in BIN:
                seg.append(o)
            else:
                kinds = {"&" if x == "&" else "|" if x == "|" else "^" for x in seg}
                if len(kinds) > 1:
                    why.append("mixed " + "/".join(sorted(kinds)) + " in: " + " ".join(t for t, u in et[a:b])[:80])
                seg = []
    return why


def det_same_op_parens(code, spec=None):
    """(x | y) | z  or  a & (b & c): a parenthesised group that only uses the operator it is combined with."""
    et = expr_tokens(body_of(code))
    why = []
    for j, i, o in groups(et):
        if o != "(":
            continue
        ops, _ = level_ops(et, j + 1, i)
        kinds = set(ops)
        if len(kinds) != 1 or not kinds <= {"&", "|"}:
            continue
        op = next(iter(kinds))
        before = et[j - 1] if j > 0 else (None, False)
        after = et[i + 1] if i + 1 < len(et) else (None, False)
        if (before[0] == op and not before[1]) or (after[0] == op and not after[1]):
            why.append(f"redundant ( {op} ) group: " + " ".join(t for t, u in et[max(0, j - 2):i + 3])[:80])
    return why


def det_contradiction2(code, spec=None):
    """x & ~x (always 0) or x | ~x (always 1) inside one chain of the same operator."""
    et = expr_tokens(body_of(code))
    why = []
    for a, b in all_expr_spans(et):
        for op in ("&", "|"):
            opers = flat_operands(et, a, b, op)
            if not opers:
                continue
            ops2, parts = level_ops(et, a, b)
            raw = ["".join(t for t, u in et[s:e]) for s, e in parts]
            S = set(opers) | set(raw)
            for x in S:
                core = x[1:-1] if x.startswith("(") and x.endswith(")") else x
                for neg in ("~" + x, "!" + x, "~(" + core + ")", "!(" + core + ")"):
                    if neg in S and neg != x:
                        why.append(f"{x} {op} {neg}")
    return why


def det_width(code, spec=None):
    """A slice, identifier or concatenation whose width differs from the width of its target."""
    W = decl_widths(code)
    b = body_of(code)
    why = []
    pats = [r"\bwire\s*(?:\[\s*(\d+)\s*:\s*(\d+)\s*\])?\s*([A-Za-z_]\w*)\s*=\s*([^;]+);",
            r"\bassign\s+([A-Za-z_]\w*(?:\s*\[[^\]]*\])?|\{[^}]*\})\s*=\s*([^;]+);",
            r"(?<![<>=!])\b([A-Za-z_]\w*(?:\s*\[[^\]]*\])?)\s*<?=(?!=)\s*([^;]+);"]
    seen = set()
    for k, p in enumerate(pats):
        for m in re.finditer(p, b):
            if k == 0:
                lw = abs(int(m.group(1)) - int(m.group(2))) + 1 if m.group(1) else 1
                lhs, rhs = m.group(3), m.group(4)
            else:
                lhs, rhs = m.group(1), m.group(2)
                if lhs in ("assign", "wire", "reg", "logic", "integer", "genvar", "parameter", "localparam"):
                    continue
                lw = expr_width([re.sub(r"\s", "", lhs)], W)
            key = (lhs.replace(" ", ""), rhs.strip())
            if key in seen or lw is None:
                continue
            seen.add(key)
            rhs_c = re.sub(r"\s", "", rhs)
            branches = ternary_values(rhs_c)
            for br in branches:
                rw = expr_width([br], W)
                if rw is not None and rw != lw:
                    why.append(f"{lhs.strip()} ({lw} bits) = {br} ({rw} bits)")
    return why


def det_case_collapse(code, spec=None):
    """A case statement whose arms all do the same thing, or that has only a default arm."""
    why = []
    for sel, items in case_blocks(body_of(code)):
        if not items:
            continue
        labs = [l for l, _ in items]
        if all(l.strip() == "default" for l in labs):
            why.append(f"case({sel}) has only a default arm")
            continue
        acts = [tuple(sorted(assigns(s))) for _, s in items]
        if len(items) >= 2 and all(a for a in acts) and len(set(acts)) == 1:
            why.append(f"case({sel}) every arm does the same: {acts[0]}")
    return why


def det_init_vs_reset(code, spec=None):
    """A register whose declaration initialiser differs from the value its reset loads."""
    b = body_of(code)
    iv, rv = init_values(b), reset_values(b)
    why = []
    for s, v in iv.items():
        for r in rv.get(s, []):
            if r != v:
                why.append(f"{s} starts at {v} but resets to {r}")
    return why


def det_state_values(code, spec=None):
    """A decoded register compared with a value it never takes, or taking a value nothing decodes."""
    b = body_of(code)
    P = params(b)
    def val(x):
        v = lit_value(x)
        return P.get(x.strip()) if v is None else v
    why = []
    # registers decoded by == or case labels
    regs = set(re.findall(r"\b([A-Za-z_]\w*)\s*==\s*(?:" + LIT_RE + r"|\d+|[A-Z][A-Z0-9_]*)\b", b))
    regs |= {sel.strip() for sel, items in case_blocks(b) if re.fullmatch(r"[A-Za-z_]\w*", sel.strip())}
    ins = set(re.findall(r"\binput\b[^;,)]*?\b([A-Za-z_]\w*)\s*(?=[,)]|$)", header_of(code)))
    for r in regs:
        if r in ins:
            continue
        cmp = set()
        for m in re.finditer(r"\b" + r + r"\s*==\s*(" + LIT_RE + r"|\d+|[A-Za-z_]\w*)", b):
            v = val(m.group(1))
            if v is not None:
                cmp.add(v)
        for sel, items in case_blocks(b):
            if sel.strip() == r:
                for lab, st in items:
                    if lab.strip() != "default":
                        for l in lab.split(","):
                            v = val(l)
                            if v is not None:
                                cmp.add(v)
        # values assigned to r, or to a signal copied into r
        srcs = {r}
        for m in re.finditer(r"\b" + r + r"\s*<?=(?!=)\s*([A-Za-z_]\w*)\s*;", b):
            srcs.add(m.group(1))
        for m in re.finditer(r"\b" + r + r"\s*<?=(?!=)\s*[A-Za-z_]\w*\s*\?\s*([^:;]+):\s*([^;]+);", b):
            for x in (m.group(1), m.group(2)):
                if re.fullmatch(r"\s*[A-Za-z_]\w*\s*", x):
                    srcs.add(x.strip())
        asg = set()
        nonconst = False
        for s in srcs:
            for m in re.finditer(r"(?<![=!<>])\b" + s + r"\s*(?:<=|=)(?!=)\s*([^;]+);", b):
                rhs = m.group(1).strip()
                for part in ternary_values(rhs):
                    v = val(part)
                    if v is not None:
                        asg.add(v)
                    elif not re.fullmatch(r"[A-Za-z_]\w*", part.strip()):
                        nonconst = True
            for m in re.finditer(r"\b(?:reg|logic)\b[^;]*?\b" + s + r"\s*=\s*([^;]+);", b):
                v = val(m.group(1))
                if v is not None:
                    asg.add(v)
        if nonconst or not asg or not cmp:
            continue
        for v in sorted(cmp - asg):
            why.append(f"{r} is compared with {v} but never takes that value")
        for v in sorted(asg - cmp):
            if len(cmp) >= 2:
                why.append(f"{r} takes the value {v} but nothing decodes it")
    return why


def det_nested_ternary_then(code, spec=None):
    """A parenthesised ternary in the true branch of another ternary: c ? (d ? x : y) : z."""
    why = []
    for m in re.finditer(r"\?\s*\(([^()]*\?[^()]*)\)\s*:", body_of(code)):
        why.append("nested ternary in a true branch: " + m.group(0)[:60])
    return why


def det_chain_self_default(code, spec=None):
    """In a case arm for state X, a ternary chain of next states that falls through to another state while X itself
    sits in a branch (state machines stay put by default: X: nxt = a ? P : b ? Q : X)."""
    b = body_of(code)
    why = []
    for sel, items in case_blocks(b):
        for lab, st in items:
            x = lab.strip()
            if x == "default" or not re.fullmatch(r"[A-Za-z_]\w*|" + LIT_RE, x):
                continue
            for t, rhs in assigns(st):
                if rhs.count("?") < 2:
                    continue
                vals = [v.strip("() ") for v in ternary_values(rhs)]
                if len(vals) < 3:
                    continue
                if vals[-1] != x and x in vals[:-1]:
                    why.append(f"arm {x}: chain ends in {vals[-1]}, {x} sits in a branch")
    return why


def det_increment_two(code, spec=None):
    """A register stepped by a constant 2 (x + 2) where counting by one is the norm."""
    why = []
    for m in re.finditer(r"\b([A-Za-z_]\w*)\s*\+\s*(\d+'[dDbBhH]0*10?|\d+'[dD]2|2)\b", body_of(code)):
        if lit_value(m.group(2)) == 2:
            why.append(f"{m.group(1)} + {m.group(2)}")
    return why


def det_acc_init(code, spec=None):
    """An accumulator set to a non-zero constant right before a loop that adds into it."""
    why = []
    b = body_of(code)
    for m in re.finditer(r"\b([A-Za-z_]\w*)\s*=\s*(" + LIT_RE + r"|\d+)\s*;\s*for\s*\(", b):
        v = lit_value(m.group(2))
        rest = b[m.end():m.end() + 300]
        if v and re.search(r"\b" + m.group(1) + r"\s*=\s*" + m.group(1) + r"\s*\+", rest):
            why.append(f"{m.group(1)} starts at {m.group(2)} before summing")
    return why



# ==========================================================================================================
# the case-level rule

DETECTORS = [
    det_spec_reset,
    det_reset_polarity,
    det_spec_list2,
    det_spec_neighbor2,
    det_spec_fsm,
    det_spec_truth,
    det_spec_input_polarity,
    det_spec_set_value,
    det_spec_load,
    det_spec_default_zero,
    det_spec_bit_index,
    det_sibling_relation,
    det_nonzero_pad,
    det_sibling_operator,
    det_near_duplicate_rhs,
    det_ternary_binding,
    det_name_operator2,
    det_near_dup_groups,
    det_identical_rhs,
    det_unread_bit,
    det_dup_compare,
    det_short_binary,
    det_hex_padding,
    det_underscore_loss,
    det_near_all_ones,
    det_mixed_ops,
    det_same_op_parens,
    det_contradiction2,
    det_width,
    det_case_collapse,
    det_init_vs_reset,
    det_state_values,
    det_nested_ternary_then,
    det_chain_self_default,
    det_increment_two,
    det_acc_init,
]
USE_LOG = True


def _read(case_dir, name):
    try:
        with open(os.path.join(case_dir, name), encoding="utf-8", errors="replace") as f:
            return f.read()
    except OSError:
        return ""


def split_spec(spec):
    """{'top': text, 'block1': paragraph, ...} from spec.txt."""
    parts = re.split(r"^Submodule (block\d+)\s*$", spec, flags=re.M)
    out = {"top": parts[0]}
    for i in range(1, len(parts) - 1, 2):
        out[parts[i]] = parts[i + 1]
    return out


def split_code(top):
    """{'block1': module text, ...}, TopModule left out (version 3 faults are inside the blocks)."""
    out = {}
    for m in re.finditer(r"\bmodule\s+(\w+)\b.*?\bendmodule\b", strip_comments(top), re.S):
        if m.group(1) != "TopModule":
            out[m.group(1)] = m.group(0)
    return out


def check_block(code, spec):
    """Reasons this one block looks faulty (empty list: nothing found)."""
    why = []
    for d in DETECTORS:
        try:
            r = d(code, spec)
        except Exception:
            r = []
        if r:
            why.append(d.__name__ + ": " + str(r[0]))
    return why


def explain(case_dir):
    """{block: reasons} for the blocks that look faulty."""
    spec = split_spec(_read(case_dir, "spec.txt"))
    top = _read(case_dir, "TopModule.sv")
    blocks = split_code(top)
    if USE_LOG:
        cand = candidate_blocks(top, _read(case_dir, "sim.log"))
        if cand:
            blocks = {b: c for b, c in blocks.items() if b in cand}
    out = {}
    for b, code in blocks.items():
        why = check_block(code, spec.get(b, ""))
        if why:
            out[b] = why
    return out


def rule(case_dir):
    try:
        return "design" if explain(case_dir) else "tb"
    except Exception:
        return "tb"


if __name__ == "__main__":
    import sys
    for d in sys.argv[1:]:
        print(d, rule(d), explain(d))
