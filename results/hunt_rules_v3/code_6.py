"""code_6: Generic smells only (code_1 without the pool-flavoured detectors).

Flags: The subset of code_1 that would plausibly transfer to any Verilog codebase: widths, degenerate cases and
logic, odd-one-out siblings and symmetry, literal style breaks, reset polarity and backwards reset ternaries,
initial vs reset values, accumulators, increments, operator names, complement names, gaps in case values and the
twin-table check. Left out: negated if/else, 1-bit case listing only 1'b0, reset-to-1, init vs any constant, state
values never tested/assigned, thresholds, branch constants, popcount/parity table rules, min/max, ternary side
names and duplicate right-hand sides.

How it was built: the detectors were calibrated on the full population of faults that survive the v3 lint,
regenerated from modules_v3/ with inject.py and compose_expected.lint/line_marks/natural (336 faults, 279 of which
change a module output in an Icarus run), not on the dev cases. None of the detectors fires on any of the 56 clean
modules in modules_v3/, so a clean design (testbench-side case) is never flagged. The rule reads only TopModule.sv,
skips the generated TopModule wiring, and looks at each submodule (blockN). It returns "design" when any enabled
mark is found, else "tb". Standard library only.

Dev set (work/hunt_dev): 31/40. Estimated held-out accuracy 0.83 (design-weighted over the propagating faults,
clean designs never flagged).
"""
import os, re, collections, difflib

_TOK = re.compile(r"""
  (?P<ws>\s+)
| (?P<comment>//[^\n]*|/\*.*?\*/)
| (?P<string>"(?:\\.|[^"\\])*")
| (?P<num>\d*\s*'[sS]?[bBoOdDhH]\s*[0-9a-fA-FxXzZ_?]+|'[01xXzZ]|\d[\d_]*(?:\.\d+)?)
| (?P<sysid>\$[A-Za-z_][A-Za-z0-9_$]*)
| (?P<id>[A-Za-z_`][A-Za-z0-9_$]*)
| (?P<op><<<|>>>|===|!==|==|!=|<=|>=|&&|\|\||~\^|\^~|~&|~\||<<|>>|\*\*|\+:|-:|.)
""", re.S | re.X)


class Tok:
    __slots__ = ("k", "v", "line")

    def __init__(self, k, v, line):
        self.k, self.v, self.line = k, v, line

    def __repr__(self):
        return self.v


def tokenize(text):
    out, pos, line = [], 0, 1
    while pos < len(text):
        m = _TOK.match(text, pos)
        if not m:
            pos += 1
            continue
        k, v = m.lastgroup, m.group()
        if k not in ("ws", "comment"):
            out.append(Tok(k, v, line))
        line += v.count("\n")
        pos = m.end()
    return out


def lit(v):
    """(width or None, value or None, base char or None, digits) of a number token."""
    s = v.replace(" ", "")
    m = re.fullmatch(r"(\d*)'([sS]?)([bBoOdDhH])([0-9a-fA-FxXzZ_?]+)", s)
    if m:
        w = int(m.group(1)) if m.group(1) else None
        base = m.group(3).lower()
        digits = m.group(4)
        try:
            val = int(digits.replace("_", ""), {"b": 2, "o": 8, "d": 10, "h": 16}[base])
        except ValueError:
            val = None
        return w, val, base, digits
    if re.fullmatch(r"'[01xXzZ]", s):
        return None, (int(s[1]) if s[1] in "01" else None), "u", s[1]
    try:
        return None, int(s.replace("_", "")), None, s
    except ValueError:
        return None, None, None, s


# ---------------- expressions ----------------
class N:
    """Expression node. t: num id sel slice psel concat repl un bin tern call."""
    __slots__ = ("t", "a", "paren", "text", "line")

    def __init__(self, t, *a):
        self.t, self.a, self.paren, self.text, self.line = t, a, False, "", 0

    def __repr__(self):
        return self.text or f"{self.t}{self.a}"


BIN = [("||",), ("&&",), ("|",), ("^", "~^", "^~"), ("&",), ("==", "!=", "===", "!=="), ("<", "<=", ">", ">="),
       ("<<", ">>", "<<<", ">>>"), ("+", "-"), ("*", "/", "%"), ("**",)]
PREC = {op: i + 1 for i, ops in enumerate(BIN) for op in ops}
UNARY = {"~", "!", "&", "|", "^", "~&", "~|", "~^", "^~", "-", "+"}


class ExprParser:
    def __init__(self, toks, i=0):
        self.t, self.i = toks, i

    def peek(self, k=0):
        j = self.i + k
        return self.t[j].v if j < len(self.t) else None

    def take(self):
        tok = self.t[self.i]
        self.i += 1
        return tok

    def expect(self, v):
        if self.peek() != v:
            raise SyntaxError(f"expected {v} got {self.peek()}")
        return self.take()

    def expr(self):
        start = self.i
        c = self.binary(1)
        if self.peek() == "?":
            self.take()
            a = self.expr()
            self.expect(":")
            b = self.expr()
            c = N("tern", c, a, b)
        c.text = c.text or " ".join(x.v for x in self.t[start:self.i])
        return c

    def binary(self, minp):
        start = self.i
        left = self.unary()
        while True:
            op = self.peek()
            p = PREC.get(op)
            if p is None or p < minp:
                return left
            self.take()
            right = self.binary(p + 1)
            left = N("bin", op, left, right)
            left.text = " ".join(x.v for x in self.t[start:self.i])

    def unary(self):
        start = self.i
        if self.peek() in UNARY:
            op = self.take().v
            x = self.unary()
            n = N("un", op, x)
            n.text = " ".join(x.v for x in self.t[start:self.i])
            return n
        return self.postfix()

    def postfix(self):
        start = self.i
        n = self.primary()
        while self.peek() == "[":
            self.take()
            a = self.expr()
            if self.peek() == ":":
                self.take()
                b = self.expr()
                n = N("slice", n, a, b)
            elif self.peek() in ("+:", "-:"):
                op = self.take().v
                b = self.expr()
                n = N("psel", n, a, op, b)
            else:
                n = N("sel", n, a)
            self.expect("]")
            n.text = " ".join(x.v for x in self.t[start:self.i])
        return n

    def primary(self):
        start = self.i
        tok = self.peek()
        if tok is None:
            raise SyntaxError("eof")
        k = self.t[self.i].k
        if tok == "(":
            self.take()
            n = self.expr()
            self.expect(")")
            n.paren = True
            n.text = "( " + n.text + " )"
            return n
        if tok == "{":
            self.take()
            first = self.expr()
            if self.peek() == "{":  # replication
                self.take()
                items = [self.expr()]
                while self.peek() == ",":
                    self.take()
                    items.append(self.expr())
                self.expect("}")
                self.expect("}")
                inner = items[0] if len(items) == 1 else N("concat", items)
                n = N("repl", first, inner)
            else:
                items = [first]
                while self.peek() == ",":
                    self.take()
                    items.append(self.expr())
                self.expect("}")
                n = N("concat", items)
            n.text = " ".join(x.v for x in self.t[start:self.i])
            return n
        if k == "num":
            self.take()
            n = N("num", tok)
            n.text = tok
            return n
        if k in ("id", "sysid"):
            self.take()
            if self.peek() == "(":  # function call
                self.take()
                args = []
                if self.peek() != ")":
                    args.append(self.expr())
                    while self.peek() == ",":
                        self.take()
                        args.append(self.expr())
                self.expect(")")
                n = N("call", tok, args)
            else:
                n = N("id", tok)
            n.text = " ".join(x.v for x in self.t[start:self.i])
            return n
        raise SyntaxError(f"unexpected {tok}")


def parse_expr(toks):
    p = ExprParser(toks)
    e = p.expr()
    if p.i != len(toks):
        raise SyntaxError("trailing " + " ".join(t.v for t in toks[p.i:]))
    return e


def walk(n):
    """All nodes of an expression tree."""
    if not isinstance(n, N):
        return
    yield n
    for x in n.a:
        if isinstance(x, N):
            yield from walk(x)
        elif isinstance(x, list):
            for y in x:
                yield from walk(y)


# ---------------- statements and module items ----------------
class S:
    """Statement. t: assign(lhs, op, rhs) if(cond, then, else) case(kind, sel, items) block(list) for(...) other."""
    __slots__ = ("t", "a", "line")

    def __init__(self, t, line, *a):
        self.t, self.line, self.a = t, line, a


def _match(toks, i, o, c):
    d = 0
    for j in range(i, len(toks)):
        if toks[j].v == o:
            d += 1
        elif toks[j].v == c:
            d -= 1
            if d == 0:
                return j
    return len(toks) - 1


def _until_semi(toks, i):
    d = 0
    for j in range(i, len(toks)):
        v = toks[j].v
        if v in "([{":
            d += 1
        elif v in ")]}":
            d -= 1
        elif v == ";" and d == 0:
            return j
    return len(toks)


def _top_split(toks, sep=","):
    parts, cur, d = [], [], 0
    for t in toks:
        if t.v in "([{":
            d += 1
        elif t.v in ")]}":
            d -= 1
        if t.v == sep and d == 0:
            parts.append(cur)
            cur = []
        else:
            cur.append(t)
    parts.append(cur)
    return parts


def _safe_expr(toks):
    try:
        return parse_expr(toks)
    except Exception:
        return None


DECL_KW = {"wire", "reg", "logic", "integer", "int", "bit", "genvar", "real"}


class Module:
    def __init__(self, name, head, body):
        self.name, self.head, self.body = name, head, body
        self.ports = {}   # name -> dict(dir, width, msb, lsb)
        self.decls = {}   # name -> dict(width, msb, lsb, array, init, kind, line)
        self.params = {}  # name -> dict(width, value, expr)
        self.items = []   # statements (S)
        self.always = []  # (sensitivity tokens, statement)
        self.errors = 0
        self._ports()
        self._items(body)

    # ports
    def _ports(self):
        d, rng, typ = None, None, None
        for part in _top_split(self.head):
            if not part:
                continue
            vs = [t.v for t in part]
            if vs[0] in ("input", "output", "inout"):
                d, rng = vs[0], None
            j = 0
            while j < len(part) and part[j].v in ("input", "output", "inout", "wire", "reg", "logic", "signed"):
                j += 1
            if j < len(part) and part[j].v == "[":
                k = _match(part, j, "[", "]")
                rng = part[j + 1:k]
                j = k + 1
            elif vs[0] in ("input", "output", "inout"):
                rng = None
            name = part[-1].v
            msb, lsb = _range(rng)
            wd = _w(msb, lsb) if rng else 1
            self.ports[name] = dict(dir=d, msb=msb, lsb=lsb, width=wd)

    def width_of(self, name):
        for tbl in (self.decls, self.ports, self.params):
            if name in tbl:
                return tbl[name].get("width")
        return None

    def kind_of(self, name):
        if name in self.decls:
            return self.decls[name]["kind"]
        if name in self.ports:
            return "port"
        if name in self.params:
            return "param"
        return None

    # module items
    def _items(self, toks):
        i = 0
        while i < len(toks):
            i = self._item(toks, i)

    def _item(self, toks, i):
        v = toks[i].v
        line = toks[i].line
        if v in ("generate", "endgenerate", "end", ";", "endfunction", "endtask"):
            return i + 1
        if v == "begin":
            j = i + 1
            if j < len(toks) and toks[j].v == ":":
                j += 2
            return j
        if v in ("localparam", "parameter"):
            j = _until_semi(toks, i)
            seg = toks[i + 1:j]
            k = 0
            width = None
            while k < len(seg) and seg[k].v in ("logic", "integer", "signed", "bit", "reg", "wire", "int"):
                if seg[k].v in ("integer", "int"):
                    width = 32
                k += 1
            if k < len(seg) and seg[k].v == "[":
                e = _match(seg, k, "[", "]")
                msb, lsb = _range(seg[k + 1:e])
                width = _w(msb, lsb)
                k = e + 1
            for part in _top_split(seg[k:]):
                if len(part) >= 3 and part[1].v == "=":
                    ex = _safe_expr(part[2:])
                    val = None
                    if ex is not None and ex.t == "num":
                        val = lit(ex.a[0])[1]
                        if width is None:
                            width = lit(ex.a[0])[0]
                    self.params[part[0].v] = dict(width=width, value=val, expr=ex, line=part[0].line)
            return j + 1
        if v in DECL_KW:
            j = _until_semi(toks, i)
            self._decl(toks[i:j], line)
            return j + 1
        if v == "assign":
            j = _until_semi(toks, i)
            st = self._assign(toks[i + 1:j], line, "assign")
            self.items.append(st)
            return j + 1
        if v in ("always", "always_comb", "always_ff", "always_latch", "initial", "final"):
            j = i + 1
            sens = []
            if j < len(toks) and toks[j].v == "@":
                j += 1
                if j < len(toks) and toks[j].v == "(":
                    e = _match(toks, j, "(", ")")
                    sens = toks[j + 1:e]
                    j = e + 1
                elif j < len(toks) and toks[j].v == "*":
                    sens = [toks[j]]
                    j += 1
            st, j = self.stmt(toks, j)
            self.always.append((v, sens, st))
            return j
        if v == "function" or v == "task":
            e = i
            while e < len(toks) and toks[e].v not in ("endfunction", "endtask"):
                e += 1
            # parse declarations and the body statements inside the function
            k = _until_semi(toks, i) + 1
            while k < e:
                if toks[k].v in ("input", "output", "integer", "reg", "logic", "int"):
                    k = _until_semi(toks, k) + 1
                    continue
                try:
                    st, k2 = self.stmt(toks[:e], k)
                except Exception:
                    break
                self.items.append(S("func", toks[k].line, st))
                if k2 <= k:
                    break
                k = k2
            return e + 1
        if v == "for":
            e = _match(toks, i + 1, "(", ")")
            return e + 1
        if v == "if":
            e = _match(toks, i + 1, "(", ")")
            self.items.append(S("genif", line, _safe_expr(toks[i + 2:e])))
            return e + 1
        if v == "else":
            return i + 1
        if v == "genvar":
            return _until_semi(toks, i) + 1
        # instance or unknown: skip to ;
        j = _until_semi(toks, i)
        if j + 0 < len(toks) and toks[i].k == "id" and i + 1 < len(toks) and toks[i + 1].k == "id":
            self.items.append(S("inst", line, toks[i:j]))
        return j + 1

    def _decl(self, seg, line):
        kind = seg[0].v
        k = 1
        while k < len(seg) and seg[k].v in ("signed", "unsigned", "logic", "reg", "wire"):
            k += 1
        msb = lsb = None
        width = 32 if kind in ("integer", "int") else 1
        if k < len(seg) and seg[k].v == "[":
            e = _match(seg, k, "[", "]")
            msb, lsb = _range(seg[k + 1:e])
            width = _w(msb, lsb)
            k = e + 1
        for part in _top_split(seg[k:]):
            if not part:
                continue
            name = part[0].v
            j = 1
            array = None
            if j < len(part) and part[j].v == "[":
                e = _match(part, j, "[", "]")
                array = _range(part[j + 1:e])
                j = e + 1
            init = None
            if j < len(part) and part[j].v == "=":
                init = _safe_expr(part[j + 1:])
                if init is not None:
                    init.line = part[j].line
            self.decls[name] = dict(kind=kind, msb=msb, lsb=lsb, width=width, array=array, init=init, line=part[0].line)
            if init is not None:
                target = N("id", name)
                target.text = name
                self.items.append(S("assign", part[0].line, target, "=", init, "declinit"))

    def _assign(self, seg, line, how):
        # lvalue (= | <=) expr
        d = 0
        for k, t in enumerate(seg):
            if t.v in "([{":
                d += 1
            elif t.v in ")]}":
                d -= 1
            elif d == 0 and t.v in ("=", "<="):
                lhs = _safe_expr(seg[:k])
                rhs = _safe_expr(seg[k + 1:])
                if rhs is not None:
                    rhs.line = seg[k].line
                if lhs is None or rhs is None:
                    self.errors += 1
                return S("assign", line, lhs, t.v, rhs, how)
        self.errors += 1
        return S("other", line, seg)

    def stmt(self, toks, i):
        """Parse one procedural statement at toks[i]. Returns (S, next index)."""
        if i >= len(toks):
            return S("other", 0), i
        v = toks[i].v
        line = toks[i].line
        if v == "begin":
            j = i + 1
            if j < len(toks) and toks[j].v == ":":
                j += 2
            body = []
            while j < len(toks) and toks[j].v != "end":
                st, j2 = self.stmt(toks, j)
                body.append(st)
                if j2 <= j:
                    j2 = j + 1
                j = j2
            j += 1
            if j < len(toks) and toks[j].v == ":":
                j += 2
            return S("block", line, body), j
        if v == "if":
            e = _match(toks, i + 1, "(", ")")
            cond = _safe_expr(toks[i + 2:e])
            th, j = self.stmt(toks, e + 1)
            el = None
            if j < len(toks) and toks[j].v == "else":
                el, j = self.stmt(toks, j + 1)
            return S("if", line, cond, th, el, toks[i + 2:e]), j
        if v in ("case", "casez", "casex"):
            e = _match(toks, i + 1, "(", ")")
            sel = _safe_expr(toks[i + 2:e])
            j = e + 1
            items = []
            while j < len(toks) and toks[j].v != "endcase":
                if toks[j].v == "default":
                    j += 1
                    if j < len(toks) and toks[j].v == ":":
                        j += 1
                    st, j = self.stmt(toks, j)
                    items.append((None, st, toks[j - 1].line))
                    continue
                # labels up to ':' at depth 0 (not part of ?: )
                d, k, q = 0, j, 0
                while k < len(toks):
                    tv = toks[k].v
                    if tv in "([{":
                        d += 1
                    elif tv in ")]}":
                        d -= 1
                    elif tv == "?" and d == 0:
                        q += 1
                    elif tv == ":" and d == 0:
                        if q == 0:
                            break
                        q -= 1
                    k += 1
                labels = [_safe_expr(p) for p in _top_split(toks[j:k])]
                lline = toks[j].line
                st, j = self.stmt(toks, k + 1)
                items.append((labels, st, lline))
            return S("case", line, v, sel, items), j + 1
        if v in ("for", "while", "repeat"):
            e = _match(toks, i + 1, "(", ")")
            st, j = self.stmt(toks, e + 1)
            return S("for", line, toks[i + 2:e], st), j
        if v == ";":
            return S("block", line, []), i + 1
        if v == "@":
            j = i + 1
            if toks[j].v == "(":
                j = _match(toks, j, "(", ")") + 1
            else:
                j += 1
            return self.stmt(toks, j)
        if v in DECL_KW:
            j = _until_semi(toks, i)
            self._decl(toks[i:j], line)
            return S("block", line, []), j + 1
        j = _until_semi(toks, i)
        return self._assign(toks[i:j], line, "proc"), j + 1


def _range(rng):
    if not rng:
        return None, None
    parts = _top_split(rng, ":")
    if len(parts) != 2:
        return None, None
    try:
        return _const_int(parts[0]), _const_int(parts[1])
    except Exception:
        return None, None


def _const_int(toks):
    s = " ".join(t.v for t in toks)
    if re.fullmatch(r"[\d\s+\-*()]+", s):
        return int(eval(s, {"__builtins__": {}}))
    if len(toks) == 1 and toks[0].k == "num":
        return lit(toks[0].v)[1]
    raise ValueError(s)


def _w(msb, lsb):
    if msb is None or lsb is None:
        return None
    return abs(msb - lsb) + 1


def split_modules(text):
    toks = tokenize(text)
    mods, i = [], 0
    while i < len(toks):
        if toks[i].v == "module":
            name = toks[i + 1].v
            j = i + 2
            if toks[j].v == "#":
                j = _match(toks, j + 1, "(", ")") + 1
            head = []
            if toks[j].v == "(":
                e = _match(toks, j, "(", ")")
                head = toks[j + 1:e]
                j = e + 1
            if toks[j].v == ";":
                j += 1
            k = j
            while k < len(toks) and toks[k].v != "endmodule":
                k += 1
            mods.append((name, head, toks[j:k]))
            i = k + 1
        else:
            i += 1
    out = []
    for name, head, body in mods:
        try:
            out.append(Module(name, head, body))
        except Exception:
            pass
    return out


def all_stmts(st, ctx=()):
    """Yield (statement, context tuple) for every statement nested in st. Context items are
    ('if', cond, branch) with branch True/False, ('case', sel, labels) and ('for',)."""
    if st is None:
        return
    yield st, ctx
    if st.t == "block":
        for x in st.a[0]:
            yield from all_stmts(x, ctx)
    elif st.t == "if":
        cond, th, el = st.a[0], st.a[1], st.a[2]
        yield from all_stmts(th, ctx + (("if", cond, True),))
        yield from all_stmts(el, ctx + (("if", cond, False),))
    elif st.t == "case":
        for labels, s, _ in st.a[2]:
            yield from all_stmts(s, ctx + (("case", st.a[1], labels),))
    elif st.t == "for":
        yield from all_stmts(st.a[1], ctx + (("for",),))
    elif st.t == "func":
        yield from all_stmts(st.a[0], ctx + (("func",),))


def module_stmts(m):
    """Every statement of a module with its context, including continuous assigns."""
    for st in m.items:
        yield from all_stmts(st, (("top",),))
    for kind, sens, st in m.always:
        yield from all_stmts(st, (("always", kind, tuple(t.v for t in sens)),))


def assigns(m):
    for st, ctx in module_stmts(m):
        if st.t == "assign" and st.a[0] is not None and st.a[2] is not None:
            yield st, ctx


# ---------------- widths ----------------
def width(n, m):
    """Self-determined width of an expression, None if unknown."""
    if n is None:
        return None
    t = n.t
    if t == "num":
        w, val, base, dg = lit(n.a[0])
        return w  # unsized -> None
    if t == "id":
        return m.width_of(n.a[0])
    if t == "sel":
        base = n.a[0]
        if base.t == "id" and base.a[0] in m.decls and m.decls[base.a[0]]["array"] is not None:
            return m.decls[base.a[0]]["width"]
        if base.t == "id" and base.a[0] in m.params and m.params[base.a[0]].get("width") and m.params[base.a[0]]["width"] > 1:
            return 1
        return 1
    if t == "slice":
        try:
            a = _ival(n.a[1], m)
            b = _ival(n.a[2], m)
        except Exception:
            return None
        if a is None or b is None:
            return None
        return abs(a - b) + 1
    if t == "psel":
        try:
            return _ival(n.a[3], m)
        except Exception:
            return None
    if t == "concat":
        ws = [width(x, m) for x in n.a[0]]
        return None if any(w is None for w in ws) else sum(ws)
    if t == "repl":
        try:
            c = _ival(n.a[0], m)
        except Exception:
            return None
        w = width(n.a[1], m)
        return None if c is None or w is None else c * w
    if t == "un":
        if n.a[0] in ("~", "-", "+"):
            return width(n.a[1], m)
        return 1
    if t == "bin":
        op = n.a[0]
        if op in ("==", "!=", "===", "!==", "<", "<=", ">", ">=", "&&", "||"):
            return 1
        if op in ("<<", ">>", "<<<", ">>>", "**"):
            return width(n.a[1], m)
        a, b = width(n.a[1], m), width(n.a[2], m)
        if a is None or b is None:
            return None
        return max(a, b)
    if t == "tern":
        a, b = width(n.a[1], m), width(n.a[2], m)
        if a is None or b is None:
            return None
        return max(a, b)
    return None


def _ival(n, m):
    """Integer value of a constant expression."""
    if n is None:
        return None
    if n.t == "num":
        return lit(n.a[0])[1]
    if n.t == "id" and n.a[0] in m.params:
        return m.params[n.a[0]].get("value")
    if n.t == "bin" and n.a[0] in ("+", "-", "*"):
        a, b = _ival(n.a[1], m), _ival(n.a[2], m)
        if a is None or b is None:
            return None
        return a + b if n.a[0] == "+" else a - b if n.a[0] == "-" else a * b
    if n.t == "un" and n.a[0] == "-":
        a = _ival(n.a[1], m)
        return None if a is None else -a
    return None


RESET_NAME = re.compile(r"^(a?reset|a?rst|clr|clear)(_?n)?$", re.I)


def norm(n):
    """Text of an expression without outer parentheses and spaces."""
    if n is None:
        return ""
    s = re.sub(r"\s+", "", n.text)
    while s.startswith("(") and s.endswith(")") and _balanced(s[1:-1]):
        s = s[1:-1]
    return s


def _balanced(s):
    d = 0
    for ch in s:
        d += ch == "("
        d -= ch == ")"
        if d < 0:
            return False
    return d == 0


def is_const(n, m):
    if n is None:
        return False
    if n.t == "num":
        return True
    if n.t == "id" and n.a[0] in m.params:
        return True
    if n.t == "concat":
        return all(is_const(x, m) for x in n.a[0])
    if n.t == "repl":
        return is_const(n.a[1], m)
    return False


def cval(n, m):
    """Integer value of a constant expression or None."""
    if n is None:
        return None
    if n.t == "num":
        return lit(n.a[0])[1]
    if n.t == "id" and n.a[0] in m.params:
        return m.params[n.a[0]].get("value")
    return None


def lhs_name(n):
    while n is not None and n.t in ("sel", "slice", "psel"):
        n = n.a[0]
    return n.a[0] if n is not None and n.t == "id" else None


def exprs_of(m):
    """Every top-level expression in the module with its line: RHS of assigns, if-conditions, case selectors."""
    for st, ctx in module_stmts(m):
        if st.t == "assign" and st.a[2] is not None:
            yield st.a[2], st.line, st
        elif st.t == "if" and st.a[0] is not None:
            yield st.a[0], st.line, st
    for st in m.items:
        if st.t == "genif" and st.a[0] is not None:
            yield st.a[0], st.line, st


# ---------- A: widths ----------
def det_width(m):
    for st, ctx in assigns(m):
        lhs, op, rhs = st.a[0], st.a[1], st.a[2]
        if any(c[0] == "func" for c in ctx):
            continue
        wl = width(lhs, m)
        wr = width(rhs, m)
        if wl is not None and wr is not None and wl != wr and rhs.t in ("concat", "slice", "id", "sel", "repl", "psel"):
            yield ("width", st.line, f"{norm(lhs)} ({wl}) = {norm(rhs)} ({wr})")
    for e, line, st in exprs_of(m):
        for n in walk(e):
            if n.t == "bin" and n.a[0] in ("==", "!=", "===", "!==", "<", "<=", ">", ">=", "&", "|", "^"):
                a, b = n.a[1], n.a[2]
                wa, wb = width(a, m), width(b, m)
                if wa is None or wb is None or wa == wb:
                    continue
                kinds = {a.t, b.t}
                if n.a[0] in ("&", "|", "^"):
                    if "repl" in kinds or (a.t in ("slice", "concat") and b.t in ("slice", "concat")):
                        yield ("width", line, f"operands {norm(a)} ({wa}) {n.a[0]} {norm(b)} ({wb})")
                elif "num" in kinds and ({"slice", "concat", "id"} & kinds):
                    yield ("width", line, f"compare {norm(a)} ({wa}) with {norm(b)} ({wb})")


def det_declrange(m):
    for name, d in m.decls.items():
        if d["msb"] is not None and d["lsb"] is not None and min(d["msb"], d["lsb"]) != 0:
            yield ("declrange", d["line"], f"{name} [{d['msb']}:{d['lsb']}]")


# ---------- B: degenerate case ----------
def _arm_sig(st, m):
    """Signature of a case arm: sorted (lhs, value) pairs when every statement is lhs = constant, else None."""
    out = []
    for s, _ in all_stmts(st):
        if s.t == "block":
            continue
        if s.t != "assign" or s.a[0] is None or s.a[2] is None:
            return None
        if not is_const(s.a[2], m):
            return None
        out.append((norm(s.a[0]), cval(s.a[2], m) if cval(s.a[2], m) is not None else norm(s.a[2])))
    return tuple(sorted(out)) if out else None


def det_degenerate_case(m):
    for st, ctx in module_stmts(m):
        if st.t != "case":
            continue
        items = st.a[2]
        labeled = [it for it in items if it[0] is not None]
        if not labeled:
            yield ("case_only_default", st.line, "case has no labeled arm")
            continue
        sigs = [_arm_sig(it[1], m) for it in items]
        if len(items) >= 2 and all(s is not None for s in sigs) and len(set(sigs)) == 1:
            yield ("case_all_same", st.line, f"every arm assigns {sigs[0]}")


# ---------- C: logic structure ----------
def _chain(n, op):
    """Operands of a chain of the same binary op, looking through parentheses of the same op."""
    if n.t == "bin" and n.a[0] == op:
        return _chain(n.a[1], op) + _chain(n.a[2], op)
    return [n]


def _neg_of(n):
    if n.t == "un" and n.a[0] in ("~", "!"):
        return norm(n.a[1])
    return None


def det_logic(m):
    seen = set()
    for e, line, st in exprs_of(m):
        for n in walk(e):
            if n.t != "bin":
                continue
            op = n.a[0]
            # mixed & and | without parentheses
            pairs = {"&": "|", "|": "&", "&&": "||", "||": "&&"}
            if op in pairs:
                for ch in (n.a[1], n.a[2]):
                    if ch.t == "bin" and ch.a[0] == pairs[op] and not ch.paren:
                        key = ("mixed", line)
                        if key not in seen:
                            seen.add(key)
                            yield ("mixed_and_or", line, f"{n.text}")
                # redundant parentheses: (x op y) op z
                for ch in (n.a[1], n.a[2]):
                    if ch.t == "bin" and ch.a[0] == op and ch.paren:
                        key = ("redund", line)
                        if key not in seen:
                            seen.add(key)
                            yield ("redundant_parens", line, f"({ch.text}) inside {op} chain")
            # contradiction / duplicate in a flattened chain (only at chain roots)
            if op in ("&", "|", "&&", "||"):
                ops = _chain(n, op)
                if len(ops) < 2:
                    continue
                texts = [norm(x) for x in ops]
                negs = [_neg_of(x) for x in ops]
                for i, t in enumerate(texts):
                    if negs[i] is not None and negs[i] in texts:
                        key = ("contra", line)
                        if key not in seen:
                            seen.add(key)
                            yield ("contradiction", line, f"{negs[i]} and its negation in one {op} chain")
                c = collections.Counter(texts)
                for t, k in c.items():
                    if k > 1:
                        key = ("dup", line)
                        if key not in seen:
                            seen.add(key)
                            yield ("dup_operand", line, f"{t} twice in one {op} chain")


# ---------- D: literal style ----------
def _lits(m):
    for t in m.body:
        if t.k == "num":
            w, val, base, digits = lit(t.v)
            if w is not None and base in ("b", "h", "d", "o"):
                yield t, w, val, base, digits


def det_literal_style(m):
    L = list(_lits(m))
    by = collections.defaultdict(list)
    for t, w, val, base, digits in L:
        by[(w, base)].append((t, digits))
    for (w, base), xs in by.items():
        if base == "b" and w >= 5:
            us = [x for x in xs if "_" in x[1]]
            nus = [x for x in xs if "_" not in x[1] and len(x[1]) == w]
            if len(us) >= 2 and len(nus) == 1:
                yield ("underscore_break", nus[0][0].line, f"{nus[0][0].v} among {len(us)} literals written with _")
        if base == "h":
            full = (w + 3) // 4
            short = [x for x in xs if len(x[1].replace("_", "")) < full]
            long_ = [x for x in xs if len(x[1].replace("_", "")) == full]
            if short and long_ and len(short) == 1:
                yield ("digits_break", short[0][0].line, f"{short[0][0].v} among {long_[0][0].v}")
    labels = _label_tokens(m)
    for t, w, val, base, digits in L:
        if base == "b" and w >= 2 and digits == "1":
            yield ("short_binary_one", t.line, t.v)
        if w >= 8 and val is not None and val == (1 << w) - 2 and base == "h" and id(t) not in labels:
            yield ("all_ones_but_lsb", t.line, t.v)


def _label_tokens(m):
    """ids of number tokens that sit in case labels (from the token stream: number followed by ':' or ',' up to ':')."""
    out = set()
    toks = m.body
    for i, t in enumerate(toks):
        if t.k == "num":
            j = i + 1
            while j < len(toks) and toks[j].v == ",":
                j += 2
            if j < len(toks) and toks[j].v == ":" and (i == 0 or toks[i - 1].v in (";", "begin", ",", "end", ")")):
                out.add(id(t))
    return out


# ---------- E: reset and initial values ----------
def _is_reset_id(n):
    return n is not None and n.t == "id" and RESET_NAME.match(n.a[0]) is not None


def _reset_cond(n):
    """+1 if n tests reset active-high, -1 if active-low form, 0 otherwise."""
    if n is None:
        return 0
    if _is_reset_id(n):
        return 1
    if n.t == "un" and n.a[0] in ("!", "~") and _is_reset_id(n.a[1]):
        return -1
    return 0


def det_reset_ternary(m):
    for e, line, st in exprs_of(m):
        for n in walk(e):
            if n.t == "tern" and _reset_cond(n.a[0]) == 1:
                if not is_const(n.a[1], m) and is_const(n.a[2], m):
                    yield ("reset_ternary_backwards", line, n.text)


def det_async_polarity(m):
    for kind, sens, st in m.always:
        sv = [t.v for t in sens]
        edges = {}
        for i in range(len(sv) - 1):
            if sv[i] in ("posedge", "negedge") and RESET_NAME.match(sv[i + 1]):
                edges[sv[i + 1]] = sv[i]
        if not edges:
            continue
        for s, ctx in all_stmts(st):
            if s.t == "if":
                c = s.a[0]
                pol = _reset_cond(c)
                name = (c.a[0] if c is not None and c.t == "id" else c.a[1].a[0] if pol == -1 else None)
                if name in edges and ((edges[name] == "posedge" and pol == -1) or (edges[name] == "negedge" and pol == 1)):
                    yield ("async_reset_polarity", s.line, f"{edges[name]} {name} tested as {c.text}")
            if s.t == "case" and s.a[1] is not None and s.a[1].t == "id" and s.a[1].a[0] in edges:
                labs = [it[0] for it in s.a[2] if it[0] is not None]
                vals = [cval(l, m) for ls in labs for l in ls]
                if edges[s.a[1].a[0]] == "posedge" and vals and all(v == 0 for v in vals):
                    yield ("async_reset_polarity", s.line, f"posedge {s.a[1].a[0]} handled under label 0")


def reset_values(m):
    """{reg: [(value, line)]} for constant assignments made while a reset is active."""
    out = collections.defaultdict(list)
    for st, ctx in module_stmts(m):
        if st.t != "assign" or st.a[0] is None or st.a[2] is None:
            continue
        name = lhs_name(st.a[0])
        rhs = st.a[2]
        in_reset = False
        for c in ctx:
            if c[0] == "if" and ((c[2] and _reset_cond(c[1]) == 1) or (not c[2] and _reset_cond(c[1]) == -1)):
                in_reset = True
            if c[0] == "case" and c[1] is not None and _is_reset_id(c[1]) and c[2] is not None:
                if any(cval(l, m) == 1 for l in c[2]):
                    in_reset = True
        if in_reset and is_const(rhs, m):
            out[name].append((cval(rhs, m), st.line, rhs))
        if rhs.t == "tern" and _reset_cond(rhs.a[0]) == 1 and is_const(rhs.a[1], m):
            out[name].append((cval(rhs.a[1], m), st.line, rhs.a[1]))
    # a wire computing the next value under reset feeds a register: nxt = reset ? K : ...; q <= nxt
    for st, ctx in module_stmts(m):
        if st.t == "assign" and st.a[2] is not None and st.a[2].t == "id" and st.a[2].a[0] in out and st.a[1] == "<=":
            name = lhs_name(st.a[0])
            out[name] += out[st.a[2].a[0]]
    return out


def init_values(m):
    out = {}
    for name, d in m.decls.items():
        if d["init"] is not None and is_const(d["init"], m):
            out[name] = (cval(d["init"], m), d["line"])
    for kind, sens, st in m.always:
        if kind == "initial":
            for s, ctx in all_stmts(st):
                if s.t == "assign" and s.a[0] is not None and is_const(s.a[2], m):
                    out[lhs_name(s.a[0])] = (cval(s.a[2], m), s.line)
    return out


def det_init_vs_reset(m):
    rv, iv = reset_values(m), init_values(m)
    for name, (v0, line0) in iv.items():
        for v, line, _ in rv.get(name, []):
            if v0 is not None and v is not None and v != v0:
                yield ("init_vs_reset", line, f"{name} starts at {v0} but resets to {v}")


def det_reset_one(m):
    rv = reset_values(m)
    for name, vs in rv.items():
        w = m.width_of(name)
        for v, line, _ in vs:
            if w == 1 and v == 1:
                yield ("reset_to_one", line, f"1-bit {name} resets to 1")


# ---------- F: case labels ----------
def det_case_labels(m):
    for st, ctx in module_stmts(m):
        if st.t != "case":
            continue
        sel = st.a[1]
        items = st.a[2]
        wsel = width(sel, m)
        labs = [cval(l, m) for it in items if it[0] is not None for l in it[0]]
        if wsel == 1 and labs == [0]:
            yield ("onebit_case_label0", st.line, f"case ({norm(sel)}) lists only 1'b0")
        # gap in constant right-hand sides of single-target arms
        vals, tgt = [], set()
        for labels, s, line in items:
            if labels is None:
                continue
            if s.t == "assign" and s.a[0] is not None and is_const(s.a[2], m):
                v = cval(s.a[2], m)
                if v is not None:
                    vals.append(v)
                    tgt.add(norm(s.a[0]))
            else:
                vals = None
                break
        if vals and len(tgt) == 1:
            sv = sorted(set(vals))
            if len(sv) >= 4 and len(sv) == len(vals):
                gaps = set(range(sv[0], sv[-1] + 1)) - set(sv)
                if 0 < len(gaps) <= 2:
                    yield ("case_value_gap", st.line, f"arm values skip {sorted(gaps)}")


def _tern_chain(n):
    out = []
    while n is not None and n.t == "tern":
        out.append((n.a[0], n.a[1]))
        n = n.a[2]
    return out, n


def det_chain_bits(m):
    """Ternary chain X[k0] ? v0 : X[k1] ? v1 : ... where v = k + c for all arms but one."""
    for e, line, st in exprs_of(m):
        if e.t != "tern":
            continue
        arms, last = _tern_chain(e)
        if len(arms) < 4:
            continue
        ks, vs = [], []
        for c, v in arms:
            if c.t == "sel" and c.a[0].t == "id" and c.a[1].t == "num" and is_const(v, m):
                ks.append((c.a[0].a[0], lit(c.a[1].a[0])[1]))
                vs.append(cval(v, m))
        if len(ks) != len(arms) or len({k[0] for k in ks}) != 1 or None in vs:
            continue
        d = collections.Counter(v - k[1] for k, v in zip(ks, vs))
        (u, nu) = d.most_common(1)[0]
        if nu == len(arms) - 1 and len(arms) >= 4:
            bad = next(k for k, v in zip(ks, vs) if v - k[1] != u)
            yield ("chain_bit_relation", line, f"{bad[0]}[{bad[1]}] breaks value = index + {u}")


def det_chain_labels(m):
    """Ternary chains testing the same selector against constants: duplicates and gaps."""
    for e, line, st in exprs_of(m):
        if e.t != "tern":
            continue
        arms, last = _tern_chain(e)
        if len(arms) < 3:
            continue
        sels, vals = [], []
        for c, v in arms:
            if c.t == "bin" and c.a[0] == "==" and is_const(c.a[2], m):
                sels.append(norm(c.a[1]))
                vals.append(cval(c.a[2], m))
        if len(vals) == len(arms) and len(set(sels)) == 1 and None not in vals:
            if len(set(vals)) < len(vals):
                yield ("chain_dup_label", line, f"{sels[0]} tested twice for the same value")
            sv = sorted(set(vals))
            gaps = set(range(sv[0], sv[-1] + 1)) - set(sv)
            if 0 < len(gaps) <= 2 and len(sv) >= 3:
                yield ("chain_label_gap", line, f"{sels[0]} chain skips {sorted(gaps)}")


# ---------- G: siblings ----------
NUMRE = re.compile(r"\d*'[sS]?[bBoOdDhH][0-9a-fA-FxXzZ_?]+|\b\d+\b")


def _stmt_lines(m):
    """Logical source lines of the module body as (line number, text)."""
    lines = collections.defaultdict(list)
    for t in m.body:
        lines[t.line].append(t.v)
    return [(ln, " ".join(v)) for ln, v in sorted(lines.items())]


def _numval(s):
    w, v, b, d = lit(s)
    return v


def det_siblings(m):
    """Lines identical except identifiers and numbers. In a group of three or more, one line whose number
    breaks a value shared by all others, or an arithmetic relation all others obey."""
    L = _stmt_lines(m)
    groups = collections.defaultdict(list)
    for ln, s in L:
        shape = NUMRE.sub("#", s)
        shape_id = re.sub(r"\b[A-Za-z_]\w*\b", lambda mm: mm.group(0) if mm.group(0) in KW else "ID", shape)
        nums = NUMRE.findall(s)
        if not nums:
            continue
        groups[shape_id].append((ln, [_numval(x) for x in nums], s))
    for shape, xs in groups.items():
        if len(xs) < 3:
            continue
        k = len(xs[0][1])
        for j in range(k):
            col = [x[1][j] for x in xs]
            if None in col:
                continue
            c = collections.Counter(col)
            if len(c) == 2:
                (u, nu), (v, nv) = c.most_common()
                if nv == 1 and nu >= 2:
                    odd = next(x for x in xs if x[1][j] == v)
                    yield ("sibling_const", odd[0], f"{odd[2]}  (others use {u})")
        # relation between two positions: col_b - col_a constant for all but one
        for a in range(k):
            for b in range(k):
                if a == b:
                    continue
                ca = [x[1][a] for x in xs]
                cb = [x[1][b] for x in xs]
                if None in ca or None in cb or len(set(ca)) < 3 or len(xs) < 4:
                    continue
                d = collections.Counter(y - x for x, y in zip(ca, cb))
                (u, nu) = d.most_common(1)[0]
                if nu == len(xs) - 1 and len(d) == 2:
                    odd = next(x for x in xs if x[1][b] - x[1][a] != u)
                    yield ("sibling_relation", odd[0], f"{odd[2]}  (others keep pos{b}-pos{a}={u})")
        # arithmetic progression along the group for one position
        for j in range(k):
            col = [x[1][j] for x in xs]
            if None in col or len(xs) < 4:
                continue
            diffs = [y - x for x, y in zip(col, col[1:])]
            dc = collections.Counter(diffs)
            (u, nu) = dc.most_common(1)[0]
            if u != 0 and nu == len(diffs) - 2 and len(dc) == 3:
                # a single element off the progression breaks two consecutive differences
                for i in range(1, len(col) - 1):
                    if diffs[i - 1] != u and diffs[i] != u and diffs[i - 1] + diffs[i] == 2 * u:
                        yield ("sibling_progression", xs[i][0], f"{xs[i][2]}  (step {u})")


def det_const_pairs(m):
    """Statements of the same shape whose whole right-hand side is a constant: siblings should agree unless
    every one differs (a lookup table)."""
    L = _stmt_lines(m)
    groups = collections.defaultdict(list)
    for ln, s in L:
        mm = re.fullmatch(r"(assign\s+)?([A-Za-z_]\w*)(\s*\[[^\]]*\])?\s*(<?=)\s*(\d*'[sS]?[bBoOdDhH][0-9a-fA-FxXzZ_?]+|\d+)\s*;", s)
        if not mm:
            continue
        shape = (mm.group(1) or "") + "ID" + ("[]" if mm.group(3) else "") + mm.group(4)
        idx = mm.group(3) or ""
        groups[(shape, re.sub(r"\d+", "#", idx))].append((ln, _numval(mm.group(5)), s, mm.group(2)))
    for key, xs in groups.items():
        vals = [x[1] for x in xs]
        if len(xs) < 2 or None in vals or len({x[3] for x in xs}) < len(xs) and key[0].find("[]") < 0:
            continue
        c = collections.Counter(vals)
        if len(c) == 2 and min(c.values()) == 1:
            odd = min(c, key=c.get)
            x = next(x for x in xs if x[1] == odd)
            yield ("const_sibling_disagree", x[0], f"{x[2]} vs {[y[2] for y in xs if y is not x]}")


KW = {"assign", "wire", "reg", "logic", "begin", "end", "if", "else", "case", "endcase", "default", "always", "posedge",
      "negedge", "or", "initial", "for", "generate", "endgenerate", "genvar", "localparam", "parameter", "integer",
      "casez", "casex", "always_comb", "always_ff", "function", "endfunction", "automatic", "input", "output"}


def det_concat(m):
    for e, line, st in exprs_of(m):
        for n in walk(e):
            if n.t == "concat":
                items = n.a[0]
                texts = [norm(x) for x in items]
                c = collections.Counter(t for t, x in zip(texts, items) if x.t != "num")
                for t, k in c.items():
                    if k > 1:
                        yield ("concat_dup", line, f"{t} twice in {{...}}")
                for x in items:
                    if x.t == "num" and len(items) >= 2:
                        w, v, b, d = lit(x.a[0])
                        if v is not None and v != 0 and not (w and v == (1 << w) - 1 and w > 1):
                            yield ("concat_pad_nonzero", line, f"pad {x.a[0]} in {n.text}")


def _swap_side(tok):
    for a, b in (("left", "right"), ("right", "left")):
        if a in tok:
            return tok.replace(a, b)
    m_ = re.fullmatch(r"([A-Z]+)([LR])", tok)
    if m_:
        return m_.group(1) + ("R" if m_.group(2) == "L" else "L")
    return tok


def det_mirror(m):
    """Statements whose mirror image (left<->right, xL<->xR) is another statement of the module must match it,
    apart from a single negation."""
    stmts = []
    for st, ctx in module_stmts(m):
        if st.t == "assign" and st.a[0] is not None and st.a[2] is not None:
            labs = None
            for c in ctx[::-1]:
                if c[0] == "case":
                    labs = c[2]
                    break
            lab = "" if labs is None else ",".join(norm(l) for l in labs if l is not None)
            conds = " ".join(("" if c[2] else "else:") + norm(c[1]) for c in ctx if c[0] == "if")
            stmts.append((st.line, lab, norm(st.a[0]), norm(st.a[2]), conds))
    toks = lambda s: re.findall(r"[A-Za-z_]\w*|\d+'?\w*|\S", s)
    index = {(lab, lhs): (ln, rhs, cd) for ln, lab, lhs, rhs, cd in stmts}
    for ln, lab, lhs, rhs, cd in stmts:
        mlab = " ".join(_swap_side(t) for t in toks(lab))
        mlhs = " ".join(_swap_side(t) for t in toks(lhs))
        key = (mlab.replace(" ", ""), mlhs.replace(" ", ""))
        if key == (lab, lhs) or key not in index:
            continue
        ln2, rhs2, cd2 = index[key]
        if ln2 < ln:
            continue  # look at each pair once, from its first line
        mcd = "".join(_swap_side(t) for t in toks(cd))
        if mcd.replace(" ", "") != cd2.replace(" ", ""):
            yield ("mirror_broken", ln, f"conditions {cd} vs {cd2}")
            continue
        mr = [_swap_side(t) for t in toks(rhs)]
        r2 = toks(rhs2)
        if mr == r2:
            continue
        ids = lambda xs: {t for t in xs if re.fullmatch(r"[A-Za-z_]\w*", t)}
        if ids(mr) != ids(r2):
            continue  # not a mirror pair: different signals
        if len(mr) == len(r2) and all(a == b or (re.fullmatch(r"\d\S*", a) and re.fullmatch(r"\d\S*", b))
                                      for a, b in zip(mr, r2)):
            continue  # only constants differ: codes, not a mirror relation
        # allowed: one extra/missing negation
        sm = difflib.SequenceMatcher(None, mr, r2)
        ops = [o for o in sm.get_opcodes() if o[0] != "equal"]
        diff = [(mr[i1:i2], r2[j1:j2]) for _, i1, i2, j1, j2 in ops]
        if len(diff) == 1 and (diff[0] in (([], ["~"]), (["~"], []), ([], ["!"]), (["!"], []))):
            continue
        yield ("mirror_broken", ln, f"{lhs} vs {rhs2}: {diff}")


# ---------- H: misc ----------
def det_accumulator(m):
    """X = K (K != 0) right before a loop that accumulates X = X + ..."""
    for st, ctx in module_stmts(m):
        if st.t != "block":
            continue
        body = st.a[0]
        for i in range(len(body) - 1):
            a, b = body[i], body[i + 1]
            if a.t == "assign" and a.a[0] is not None and b.t == "for" and is_const(a.a[2], m):
                name = norm(a.a[0])
                acc = any(s.t == "assign" and s.a[0] is not None and norm(s.a[0]) == name and s.a[2] is not None
                          and s.a[2].t == "bin" and s.a[2].a[0] == "+" and norm(s.a[2].a[1]) == name
                          for s, _ in all_stmts(b.a[1]))
                if acc and cval(a.a[2], m) not in (0, None):
                    yield ("accumulator_init", a.line, f"{name} starts at {cval(a.a[2], m)} before summing")


def det_increment(m):
    for e, line, st in exprs_of(m):
        for n in walk(e):
            if n.t == "bin" and n.a[0] in ("+", "-") and n.a[1].t == "id" and is_const(n.a[2], m):
                name = n.a[1].a[0]
                v = cval(n.a[2], m)
                kind = m.kind_of(name)
                if kind in ("reg", "logic", "port") and v is not None and v >= 2:
                    yield ("step_not_one", line, n.text)


def det_thresholds(m):
    cmp_ = collections.defaultdict(list)
    for e, line, st in exprs_of(m):
        for n in walk(e):
            if n.t == "bin" and n.a[0] in ("<", "<=", ">", ">=") and is_const(n.a[2], m) and n.a[1].t == "id":
                v = cval(n.a[2], m)
                if v is not None:
                    cmp_[n.a[1].a[0]].append((n.a[0], v, line))
    for name, xs in cmp_.items():
        vs = {v for _, v, _ in xs}
        if len(vs) == 2 and max(vs) - min(vs) == 1:
            yield ("threshold_off_by_one", xs[-1][2], f"{name} compared with {sorted(vs)}")
        ops = {(o, v) for o, v, _ in xs}
        for o, v in ops:
            if o == "<=" and (">=", v) in ops:
                yield ("threshold_overlap", xs[-1][2], f"{name} <= {v} and >= {v}")


def det_state_values(m):
    """Numeric state registers: values assigned but never tested, and tested but never assigned."""
    copies = collections.defaultdict(set)  # a <- b
    assigned = collections.defaultdict(set)
    tested = collections.defaultdict(set)
    for st, ctx in module_stmts(m):
        if st.t == "assign" and st.a[0] is not None and st.a[2] is not None:
            name = lhs_name(st.a[0])
            rhs = st.a[2]
            if rhs.t == "id":
                copies[name].add(rhs.a[0])
            for leaf in _tern_leaves(rhs):
                if leaf.t == "num":
                    assigned[name].add(lit(leaf.a[0])[1])
        if st.t == "case" and st.a[1] is not None and st.a[1].t == "id":
            for labels, s, line in st.a[2]:
                if labels:
                    for l in labels:
                        if l is not None and l.t == "num":
                            tested[st.a[1].a[0]].add(lit(l.a[0])[1])
    for e, line, st in exprs_of(m):
        for n in walk(e):
            if n.t == "bin" and n.a[0] in ("==", "!=") and n.a[1].t == "id" and n.a[2].t == "num":
                tested[n.a[1].a[0]].add(lit(n.a[2].a[0])[1])
    for name in list(tested):
        w = m.width_of(name)
        if w is None or w > 4 or len(tested[name]) < 2:
            continue
        vals = set(assigned[name])
        for src in copies[name]:
            vals |= assigned[src]
        if len(vals) < 2:
            continue
        for v in sorted(vals - tested[name]):
            yield ("state_never_tested", 0, f"{name} gets {v} but is never tested for it")
        for v in sorted(tested[name] - vals):
            yield ("state_never_assigned", 0, f"{name} tested for {v} but never given it")


def _tern_leaves(n):
    if n.t == "tern":
        return _tern_leaves(n.a[1]) + _tern_leaves(n.a[2])
    return [n]


def det_dup_rhs(m):
    seen = collections.defaultdict(list)
    for st, ctx in assigns(m):
        if st.a[1] == "=" and ctx and ctx[0][0] == "top":
            r = norm(st.a[2])
            if st.a[2].t in ("bin", "un") and len(r) > 6:
                seen[r].append((st.line, norm(st.a[0])))
    for r, xs in seen.items():
        if len({x[1] for x in xs}) > 1:
            yield ("dup_rhs", xs[-1][0], f"{[x[1] for x in xs]} all = {r}")


def det_minmax(m):
    kinds = []
    for e, line, st in exprs_of(m):
        for n in walk(e):
            if n.t == "tern" and n.a[0].t == "bin" and n.a[0].a[0] in ("<", "<=", ">", ">="):
                a, b = norm(n.a[0].a[1]), norm(n.a[0].a[2])
                x, y = norm(n.a[1]), norm(n.a[2])
                if {a, b} == {x, y} and a != b:
                    first = x == a
                    less = n.a[0].a[0] in ("<", "<=")
                    kinds.append(("min" if first == less else "max", line))
    if len({k for k, _ in kinds}) == 2:
        c = collections.Counter(k for k, _ in kinds)
        odd = min(c, key=c.get)
        if c[odd] == 1:
            yield ("minmax_odd", next(l for k, l in kinds if k == odd), f"{odd} among {dict(c)}")


def det_name_op(m):
    for st, ctx in assigns(m):
        name = lhs_name(st.a[0]) or ""
        parts = set(re.split(r"_", name.lower()))
        r = st.a[2]
        top = r.a[0] if r.t == "bin" else None
        if r.t == "un" and r.a[0] == "~" and r.a[1].t == "bin" and r.a[1].a[0] in ("&", "|"):
            inner = r.a[1]
            if all(x.t == "un" and x.a[0] == "~" for x in _chain(inner, inner.a[0])):
                top = "|" if inner.a[0] == "&" else "&"
        if top is None:
            continue
        if ("and" in parts or "both" in parts) and top in ("|", "||"):
            yield ("name_op", st.line, f"{name} = ... {top} ...")
        if ("or" in parts or "any" in parts) and top in ("&", "&&"):
            yield ("name_op", st.line, f"{name} = ... {top} ...")


def det_tern_side(m):
    for e, line, st in exprs_of(m):
        for n in walk(e):
            if n.t == "tern":
                c, a, b = norm(n.a[0]), norm(n.a[1]), norm(n.a[2])
                for s1, s2 in (("right", "left"), ("left", "right")):
                    if s1 in c and s2 in a and s1 in b and s2 not in c:
                        yield ("tern_side", line, n.text)



_TOKS = lambda s: re.findall(r"[A-Za-z_]\w*|\d*'[sS]?[bBoOdDhH][0-9a-fA-FxXzZ_?]+|\d+|&&|\|\||==|!=|<=|>=|~\^|\^~|\S", s)
_ISID = lambda t: re.fullmatch(r"[A-Za-z_]\w*", t) is not None
_ISNUM = lambda t: re.fullmatch(r"\d.*", t) is not None


def _strip_outer(s):
    while s.startswith("(") and s.endswith(")") and _balanced(s[1:-1]):
        s = s[1:-1]
    return s


def pair_diff(a, b):
    """Classify the difference between two sibling operands. Returns a tag or None."""
    A, B = _TOKS(_strip_outer(a)), _TOKS(_strip_outer(b))
    if A == B:
        return None
    if len(A) == len(B):
        d = [(x, y) for x, y in zip(A, B) if x != y]
        names = [p for p in d if _ISID(p[0]) and _ISID(p[1])]
        other = [p for p in d if not (_ISID(p[0]) and _ISID(p[1]))]
        if names and len(other) == 1:
            return f"names {names} plus {other[0]}"
        return None
    sm = difflib.SequenceMatcher(None, A, B, autojunk=False)
    ops = [o for o in sm.get_opcodes() if o[0] != "equal"]
    neg = [o for o in ops if (o[0] == "insert" and B[o[3]:o[4]] in (["~"], ["!"])) or
           (o[0] == "delete" and A[o[1]:o[2]] in (["~"], ["!"]))]
    rest = [o for o in ops if o not in neg]
    if len(neg) == 1 and len(rest) == 1 and rest[0][0] == "replace" and min(len(A), len(B)) >= 5:
        x, y = A[rest[0][1]:rest[0][2]], B[rest[0][3]:rest[0][4]]
        if len(x) == 1 and len(y) == 1 and _ISNUM(x[0]) and _ISNUM(y[0]):
            return f"complement pair with {x[0]} vs {y[0]}"
    return None


def det_operand_symmetry(m):
    for e, line, st in exprs_of(m):
        for n in walk(e):
            pairs = []
            if n.t == "bin" and n.a[0] in ("&", "|", "^", "&&", "||", "~^"):
                pairs.append((n.a[1], n.a[2]))
            if n.t == "concat" and len(n.a[0]) >= 2:
                its = n.a[0]
                pairs += [(its[i], its[i + 1]) for i in range(len(its) - 1)]
            for a, b in pairs:
                tag = pair_diff(a.text, b.text)
                if tag:
                    yield ("operand_symmetry", line, f"{a.text} vs {b.text}: {tag}")


def det_complement_names(m):
    rhs = {}
    for st, ctx in assigns(m):
        nm = lhs_name(st.a[0])
        if nm and st.a[0].t == "id":
            rhs[nm] = norm(st.a[2])
    for nm, r in rhs.items():
        for c in (nm + "_n", nm + "n", nm + "_bar", "n" + nm):
            if c in rhs:
                r2 = rhs[c]
                ok = {"~(" + r + ")", "~" + r, "!(" + r + ")", "!" + r, "~" + nm, "!" + nm}
                if r2 not in ok and _strip_outer(r2.lstrip("~!")) != r and nm not in r2:
                    yield ("complement_names", 0, f"{nm} = {r} but {c} = {r2}")


def det_arm_constants(m):
    """Two-arm case/if where each arm assigns the same variables, one from a signal and the rest constants:
    the constants should agree across arms."""
    for st, ctx in module_stmts(m):
        arms = []
        if st.t == "case":
            arms = [it[1] for it in st.a[2]]
        elif st.t == "if" and st.a[2] is not None:
            arms = [st.a[1], st.a[2]]
        if len(arms) != 2:
            continue
        sigs = []
        for arm in arms:
            d = {}
            for s, _ in all_stmts(arm):
                if s.t == "block":
                    continue
                if s.t != "assign" or s.a[0] is None or s.a[2] is None:
                    d = None
                    break
                d[norm(s.a[0])] = cval(s.a[2], m) if is_const(s.a[2], m) else "sig"
            sigs.append(d)
        if None in sigs or set(sigs[0]) != set(sigs[1]) or len(sigs[0]) < 2:
            continue
        c0 = {v for v in sigs[0].values() if v != "sig"}
        c1 = {v for v in sigs[1].values() if v != "sig"}
        if list(sigs[0].values()).count("sig") >= 1 and list(sigs[1].values()).count("sig") >= 1 and c0 and c1 and c0 != c1:
            yield ("arm_constants_differ", st.line, f"{sigs[0]} vs {sigs[1]}")


def det_negated_if_else(m):
    for st, ctx in module_stmts(m):
        if st.t == "if" and st.a[2] is not None and st.a[0] is not None:
            c = st.a[0]
            if c.t == "un" and c.a[0] in ("!", "~") and st.a[2].t != "if":
                yield ("negated_if_else", st.line, f"if ({c.text}) ... else ...")


def _popcount(x):
    return bin(x).count("1")


def det_table_rule(m):
    for st, ctx in module_stmts(m):
        if st.t != "case":
            continue
        rows = []
        for labels, s, line in st.a[2]:
            if labels is None:
                continue
            if len(labels) == 1 and s.t == "assign" and s.a[0] is not None and is_const(s.a[2], m):
                lv, rv = cval(labels[0], m), cval(s.a[2], m)
                if lv is not None and rv is not None:
                    rows.append((lv, rv, line))
            # parity of labels inside one multi-label arm
            if len(labels) >= 4:
                lv = [cval(l, m) for l in labels]
                if None not in lv:
                    par = collections.Counter(_popcount(v) % 2 for v in lv)
                    if len(par) == 2 and min(par.values()) == 1:
                        yield ("label_parity_odd", line, f"labels {lv}")
        wsel = width(st.a[1], m)
        dflt = [it for it in st.a[2] if it[0] is None]
        if rows and wsel and wsel <= 4 and len(dflt) == 1 and dflt[0][1].t == "assign" and is_const(dflt[0][1].a[2], m):
            missing = set(range(1 << wsel)) - {r[0] for r in rows}
            if len(missing) == 1 and len(rows) == (1 << wsel) - 1:
                rows.append((missing.pop(), cval(dflt[0][1].a[2], m), dflt[0][2]))
        multibit = any(r[1] is not None and r[1] > 1 for r in rows)
        if len(rows) >= 6 and (len({r[1] for r in rows}) >= 3 or multibit):
            for name, f in (("popcount", _popcount), ("identity", lambda x: x)):
                bad = [r for r in rows if f(r[0]) != r[1]]
                if len(bad) == 1:
                    yield ("table_rule", bad[0][2], f"{name} holds for all arms but label {bad[0][0]}")


def det_init_vs_const(m):
    """A register with an initializer that elsewhere gets a different plain constant."""
    iv = init_values(m)
    for st, ctx in module_stmts(m):
        if st.t == "assign" and st.a[0] is not None and st.a[2] is not None and st.a[1] == "<=":
            nm = lhs_name(st.a[0])
            if nm in iv and is_const(st.a[2], m):
                v = cval(st.a[2], m)
                if v is not None and iv[nm][0] is not None and v != iv[nm][0]:
                    yield ("init_vs_const", st.line, f"{nm} starts at {iv[nm][0]} but is set to {v}")


def det_reset_one_multi(m):
    rv = reset_values(m)
    for name, vs in rv.items():
        w = m.width_of(name)
        for v, line, node in vs:
            binary = node is not None and node.t == "num" and lit(node.a[0])[2] == "b"
            if w is not None and w > 1 and v == 1 and not binary:
                # binary one-hot style (4'b0001) is a deliberate start state; decimal/hex 1 is not
                yield ("reset_to_one_multi", line, f"{w}-bit {name} resets to 1")


DETS = [det_chain_bits, det_const_pairs, det_operand_symmetry, det_complement_names, det_arm_constants, det_negated_if_else, det_table_rule,
        det_init_vs_const, det_reset_one_multi, det_width, det_declrange, det_degenerate_case, det_logic, det_literal_style, det_reset_ternary,
        det_async_polarity, det_init_vs_reset, det_reset_one, det_case_labels, det_chain_labels, det_siblings,
        det_concat, det_mirror, det_accumulator, det_increment, det_thresholds, det_state_values, det_dup_rhs,
        det_minmax, det_name_op, det_tern_side]


def run_all(m, dets=DETS):
    out = []
    for d in dets:
        try:
            out += list(d(m))
        except Exception as ex:
            out.append(("ERROR_" + d.__name__, 0, repr(ex)))
    return out


# ---------- design level: two blocks holding the same lookup table ----------
def tables(m):
    """Lookup tables of a module: case statements and == ternary chains over one selector with constant
    labels and constant values, completed with the default. Returns a list of tuples of values (index = label)."""
    out = []
    for st, ctx in module_stmts(m):
        if st.t == "case":
            w = width(st.a[1], m)
            if not w or w > 5:
                continue
            tbl, dflt, ok = {}, None, True
            for labels, s, line in st.a[2]:
                if s.t != "assign" or s.a[0] is None or not is_const(s.a[2], m):
                    ok = False
                    break
                v = cval(s.a[2], m)
                if labels is None:
                    dflt = v
                else:
                    for l in labels:
                        lv = cval(l, m)
                        if lv is None:
                            ok = False
                        tbl[lv] = v
            if ok:
                out.append(tuple(tbl.get(k, dflt) for k in range(1 << w)))
        if st.t == "assign" and st.a[2] is not None and st.a[2].t == "tern":
            arms, last = _tern_chain(st.a[2])
            if len(arms) < 3 or not is_const(last, m):
                continue
            sels, tbl, ok = set(), {}, True
            for c, v in arms:
                if c.t == "bin" and c.a[0] == "==" and is_const(c.a[2], m) and is_const(v, m):
                    sels.add(norm(c.a[1]))
                    tbl.setdefault(cval(c.a[2], m), cval(v, m))
                else:
                    ok = False
            if ok and len(sels) == 1:
                w = width(c.a[1], m)
                if w and w <= 5:
                    out.append(tuple(tbl.get(k, cval(last, m)) for k in range(1 << w)))
    return out


def design_twin_tables(mods):
    """Two different blocks whose tables have the same size and differ in exactly one entry."""
    T = [(m.name, t) for m in mods for t in tables(m)]
    for i in range(len(T)):
        for j in range(i + 1, len(T)):
            (a, x), (b, y) = T[i], T[j]
            if a == b or len(x) != len(y) or len(x) < 8 or None in x or None in y:
                continue
            d = sum(p != q for p, q in zip(x, y))
            if d == 1:
                yield ("twin_tables", 0, f"{a} and {b} hold the same {len(x)}-entry table except one entry")

# ---------------- the rule ----------------
ENABLED = {
    "accumulator_init",
    "all_ones_but_lsb",
    "async_reset_polarity",
    "case_all_same",
    "case_only_default",
    "case_value_gap",
    "chain_bit_relation",
    "chain_dup_label",
    "chain_label_gap",
    "complement_names",
    "concat_dup",
    "concat_pad_nonzero",
    "const_sibling_disagree",
    "contradiction",
    "declrange",
    "digits_break",
    "dup_operand",
    "init_vs_reset",
    "mirror_broken",
    "mixed_and_or",
    "name_op",
    "operand_symmetry",
    "redundant_parens",
    "reset_ternary_backwards",
    "short_binary_one",
    "sibling_const",
    "sibling_progression",
    "sibling_relation",
    "step_not_one",
    "underscore_break",
    "width",
}
USE_TWIN_TABLES = True


def flags(case_dir):
    """Every enabled mark in the submodules of TopModule.sv (the generated TopModule wiring is skipped)."""
    with open(os.path.join(case_dir, "TopModule.sv"), encoding="utf-8", errors="replace") as f:
        text = f.read()
    mods = [m for m in split_modules(text) if m.name != "TopModule"]
    out = []
    for m in mods:
        for tag, line, msg in run_all(m):
            if tag.startswith("ERROR"):
                continue
            if ENABLED is None or tag in ENABLED:
                out.append((m.name, tag, line, msg))
    if USE_TWIN_TABLES:
        try:
            out += [("design",) + f for f in design_twin_tables(mods)]
        except Exception:
            pass
    return out


def rule(case_dir):
    try:
        return "design" if flags(case_dir) else "tb"
    except Exception:
        return "tb"


if __name__ == "__main__":
    import sys
    for d in sys.argv[1:]:
        fl = flags(d)
        print(d, "->", "design" if fl else "tb")
        for x in fl:
            print("   ", x)
