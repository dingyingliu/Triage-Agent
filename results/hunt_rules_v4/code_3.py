"""Version 4 hunt, code lens, rule 3: mutant search, two-way cases settled by the look of the line, then activity

How it works. The testbench stimulus is replayed on TopModule.sv, which gives the log's Got values. Then every
one-line edit the injector can make in the blocks that feed a mismatching output is tried (and the edits that undo
one: a constant one lower, an index one higher, a negation taken off). An edit is kept when its outputs equal the
log's Expected values at the shown mismatches, agree everywhere else up to the fifth one, and give every output's
mismatch count. Such an edit is the other version of the design. If the injector turns the visible text into it but
not back (a deleted case item, a constant one higher, the signal the injector's own choice rule picks), the visible
text is the clean one and the answer is tb. If the injector only turns it back into the visible text, the visible
text is the faulty one and the answer is design. No edit found also means design (a deleted case item cannot be put
back). When the edit works both ways (an operator swap, a flipped bit, swapped branches) the rule falls back on:
the look of the changed line (a signal that also stands in the same or the next lines is taken as right, a constant that repeats its siblings less is taken as right, index 0 over index 1), then activity.

Needs the spec: no. Reads only TopModule.sv, tb.sv and sim.log of the case. Standard library only.
The file holds, in this order: a Verilog parser, a simulator that compiles each block to Python and replays the
testbench's $random stimulus as Icarus Verilog does, a copy of the project's injector (inject.py), the search, the rule.
"""
import re


# ======== parser


class VErr(Exception):
    pass


_TOK = re.compile(r"""
  (?P<ws>\s+)
| (?P<comment>//[^\n]*|/\*.*?\*/)
| (?P<attr>\(\*\s*[A-Za-z_][^*)]*\*\))
| (?P<str>"(?:\\.|[^"\\])*")
| (?P<num>(?:\d[\d_]*)?\s*'[sS]?[bBoOdDhH]\s*[0-9a-fA-FxXzZ_?]+|'[01xXzZ]|\d[\d_]*)
| (?P<id>[A-Za-z_][A-Za-z0-9_$]*|\$[A-Za-z_][A-Za-z0-9_$]*)
| (?P<op><<<=|>>>=|<<<|>>>|===|!==|==\?|!=\?|<<=|>>=|==|!=|<=|>=|&&|\|\||~\^|\^~|~&|~\||<<|>>|\*\*|\+:|-:|\+\+|--|\+=|-=|\*=|/=|%=|&=|\|=|\^=|::|.)
""", re.S | re.X)


def vtokens(text):
    out, pos, n = [], 0, len(text)
    while pos < n:
        m = _TOK.match(text, pos)
        k = m.lastgroup
        if k not in ("ws", "comment", "attr"):
            out.append((k, m.group(), pos))
        pos = m.end()
    out.append(("eof", "", n))
    return out


def parse_number(s):
    """('num', width or None, signed, value, xmask, zmask) or ('fill', ch)."""
    s = re.sub(r"[\s_]", "", s)
    if s[0] == "'" and len(s) == 2:
        return ("fill", s[1].lower())
    m = re.fullmatch(r"(\d*)'([sS]?)([bBoOdDhH])([0-9a-fA-FxXzZ?]+)", s)
    if not m:
        return ("num", None, True, int(s), 0, 0)
    w = int(m.group(1)) if m.group(1) else None
    signed, base, digs = bool(m.group(2)), m.group(3).lower(), m.group(4).lower()
    val = xm = zm = 0
    if base == "d":
        if digs in ("x", "z", "?"):
            ww = w or 32
            xm = (1 << ww) - 1 if digs == "x" else 0
            zm = (1 << ww) - 1 if digs != "x" else 0
        else:
            val = int(digs)
        nb = None
    else:
        bits = {"b": 1, "o": 3, "h": 4}[base]
        for ch in digs:
            val <<= bits
            xm <<= bits
            zm <<= bits
            if ch == "x":
                xm |= (1 << bits) - 1
            elif ch in "z?":
                zm |= (1 << bits) - 1
            else:
                val |= int(ch, 16)
        nb = bits * len(digs)
        ww = w or max(32, nb)
        if nb < ww and digs[0] in "xz?":  # an x or z at the top is extended
            ext = ((1 << ww) - 1) ^ ((1 << nb) - 1)
            if digs[0] == "x":
                xm |= ext
            else:
                zm |= ext
    ww = w or max(32, val.bit_length())
    mask = (1 << ww) - 1
    return ("num", w if w else (None if ww == 32 else ww), signed, val & mask, xm & mask, zm & mask)


TYPE_KW = {"wire", "reg", "logic", "tri", "var", "bit", "integer", "int", "byte", "shortint", "longint", "time", "genvar",
           "wand", "wor", "supply0", "supply1", "tri0", "tri1", "uwire"}
INT_TYPES = {"integer": 32, "int": 32, "byte": 8, "shortint": 16, "longint": 64, "time": 64, "genvar": 32}
BINPREC = {"**": 12, "*": 11, "/": 11, "%": 11, "+": 10, "-": 10, "<<": 9, ">>": 9, "<<<": 9, ">>>": 9,
           "<": 8, "<=": 8, ">": 8, ">=": 8, "==": 7, "!=": 7, "===": 7, "!==": 7, "&": 6, "^": 5, "~^": 5, "^~": 5,
           "|": 4, "&&": 3, "||": 2}
UNOPS = {"+", "-", "!", "~", "&", "~&", "|", "~|", "^", "~^", "^~"}


class Module:
    def __init__(self, name):
        self.name = name
        self.ports = []   # (name, dir)
        self.items = []
        self.start = self.end = 0  # character span in the source


class Parser:
    def __init__(self, text):
        self.text = text
        self.t = vtokens(text)
        self.i = 0
        self.types = {}  # typedef name -> (signed, range or None, int width or None)

    # --- token helpers
    def pk(self, k=0):
        return self.t[min(self.i + k, len(self.t) - 1)][1]

    def kind(self, k=0):
        return self.t[min(self.i + k, len(self.t) - 1)][0]

    def nx(self):
        v = self.t[self.i][1]
        self.i += 1
        return v

    def eat(self, v):
        if self.t[self.i][1] == v:
            self.i += 1
            return True
        return False

    def ex(self, v):
        if self.t[self.i][1] != v:
            raise VErr(f"expected {v!r}, got {self.t[self.i][1]!r} near {self.text[max(0, self.t[self.i][2] - 40):self.t[self.i][2] + 20]!r}")
        self.i += 1

    def ident(self):
        if self.kind() != "id":
            raise VErr(f"identifier expected, got {self.pk()!r}")
        return self.nx()

    # --- expressions
    def expr(self, prec=0):
        left = self.unary()
        while True:
            op = self.pk()
            if self.kind() != "op":
                if op == "inside":
                    raise VErr("inside")
                break
            if op == "?" and prec <= 1:
                self.nx()
                a = self.expr(0)
                self.ex(":")
                b = self.expr(1)
                left = ("tern", left, a, b)
                continue
            p = BINPREC.get(op)
            if p is None or p <= prec:
                break
            self.nx()
            right = self.expr(p if op != "**" else p - 1)
            left = ("bin", op, left, right)
        return left

    def unary(self):
        if self.kind() == "op" and self.pk() in UNOPS:
            op = self.nx()
            return ("un", op, self.unary())
        return self.postfix(self.primary())

    def postfix(self, e):
        while self.pk() == "[":
            self.nx()
            a = self.expr()
            if self.eat(":"):
                b = self.expr()
                e = ("psel", e, a, b)
            elif self.pk() in ("+:", "-:"):
                d = self.nx()[0]
                b = self.expr()
                e = ("ipsel", e, a, b, d)
            else:
                e = ("sel", e, a)
            self.ex("]")
        return e

    def primary(self):
        k, v = self.kind(), self.pk()
        if k == "num":
            self.nx()
            n = parse_number(v)
            if self.pk() == "'" and self.pk(1) == "(":  # size cast  N'(expr)
                self.nx()
                self.nx()
                e = self.expr()
                self.ex(")")
                return ("cast", n, e)
            return n
        if k == "str":
            self.nx()
            return ("str", v)
        if v == "(":
            self.nx()
            e = self.expr()
            self.ex(")")
            return e
        if v == "{":
            self.nx()
            first = self.expr()
            if self.pk() == "{":  # replication
                self.nx()
                items = [self.expr()]
                while self.eat(","):
                    items.append(self.expr())
                self.ex("}")
                self.ex("}")
                return ("rep", first, items)
            items = [first]
            while self.eat(","):
                items.append(self.expr())
            self.ex("}")
            return ("cat", items)
        if k == "id":
            self.nx()
            if self.pk() == "'" and self.pk(1) == "(":  # type cast
                self.nx()
                self.nx()
                e = self.expr()
                self.ex(")")
                return ("cast", ("type", v), e)
            if self.pk() == "(" and (v.startswith("$") or True):
                if v in ("posedge", "negedge"):
                    raise VErr("edge in expression")
                self.nx()
                args = []
                if self.pk() != ")":
                    args.append(self.expr())
                    while self.eat(","):
                        args.append(self.expr())
                self.ex(")")
                return ("call", v, args)
            if self.pk() == "." and self.kind(1) == "id":
                raise VErr("hierarchical name")
            if v.startswith("$"):
                return ("call", v, [])
            return ("id", v)
        raise VErr(f"unexpected token {v!r} in expression")

    # --- declarations
    def rng(self):
        """[msb:lsb] -> (msb expr, lsb expr), or [n] -> size form."""
        self.ex("[")
        a = self.expr()
        if self.eat(":"):
            b = self.expr()
            self.ex("]")
            return (a, b)
        self.ex("]")
        return ("size", a)

    def datatype(self):
        """Optional type prefix. Returns dict(kind, signed, rng, intw) and whether anything was consumed."""
        d = dict(kind=None, signed=False, rng=None, intw=None, enum=None)
        got = False
        while True:
            v = self.pk()
            if v in TYPE_KW:
                self.nx()
                got = True
                if v in INT_TYPES:
                    d["intw"], d["signed"] = INT_TYPES[v], v != "time"
                if d["kind"] is None or v not in ("var",):
                    d["kind"] = v if d["kind"] in (None, "var", "wire", "tri") or v in INT_TYPES else d["kind"]
            elif v in ("signed", "unsigned"):
                self.nx()
                got = True
                d["signed"] = v == "signed"
            elif v == "enum":
                self.nx()
                got = True
                d["kind"] = "logic"
                base = self.datatype()[0] if self.pk() != "{" else dict(kind="int", signed=True, rng=None, intw=32)
                d["signed"], d["rng"], d["intw"] = base["signed"], base["rng"], base["intw"]
                if base["rng"] is None and base["intw"] is None and base["kind"] is not None:
                    d["intw"] = None  # one bit
                self.ex("{")
                names = []
                while True:
                    n = self.ident()
                    val = None
                    if self.eat("="):
                        val = self.expr()
                    names.append((n, val))
                    if not self.eat(","):
                        break
                self.ex("}")
                d["enum"] = names
            elif v in self.types and self.kind(1) == "id":
                self.nx()
                got = True
                t = self.types[v]
                d["kind"], d["signed"], d["rng"], d["intw"] = "logic", t["signed"], t["rng"], t["intw"]
            elif v == "[":
                if d["rng"] is not None:
                    raise VErr("packed multi-dimension")
                d["rng"] = self.rng()
                got = True
                if d["rng"][0] == "size":
                    raise VErr("packed size form")
            else:
                break
        return d, got

    def declarators(self, d, direction=None):
        """name [unpacked] [= init] {, ...}   -> ('decl', type dict, [(name, unpacked dims, init)], direction)"""
        names = []
        while True:
            n = self.ident()
            dims = []
            while self.pk() == "[":
                dims.append(self.rng())
            init = None
            if self.eat("="):
                init = self.expr()
            names.append((n, dims, init))
            if self.pk() == "," and self.kind(1) == "id" and self.pk(1) not in ("input", "output", "inout") \
                    and self.pk(1) not in TYPE_KW and self.pk(1) not in self.types:
                self.nx()
                continue
            break
        return ("decl", d, names, direction)

    # --- statements
    def stmt(self):
        v = self.pk()
        if v == ";":
            self.nx()
            return ("null",)
        if v == "#":  # delay control
            self.nx()
            if self.eat("("):
                self.expr()
                self.ex(")")
            else:
                self.nx()
            return self.stmt()
        if v == "begin":
            self.nx()
            name = None
            if self.eat(":"):
                name = self.ident()
            decls, body = [], []
            while self.pk() != "end":
                if self.kind() == "eof":
                    raise VErr("unterminated begin")
                if self.pk() in TYPE_KW or self.pk() in ("signed", "automatic", "static", "enum") or \
                        (self.pk() in self.types and self.kind(1) == "id"):
                    self.eat("automatic") or self.eat("static")
                    d, _ = self.datatype()
                    decls.append(self.declarators(d))
                    self.ex(";")
                elif self.pk() in ("localparam", "parameter"):
                    decls.append(self.param())
                else:
                    body.append(self.stmt())
            self.nx()
            if self.eat(":"):
                self.ident()
            return ("block", name, decls, body)
        if v in ("unique", "unique0", "priority"):
            self.nx()
            return self.stmt()
        if v == "if":
            self.nx()
            self.ex("(")
            c = self.expr()
            self.ex(")")
            a = self.stmt()
            b = None
            if self.eat("else"):
                b = self.stmt()
            return ("if", c, a, b)
        if v in ("case", "casez", "casex"):
            self.nx()
            self.ex("(")
            sel = self.expr()
            self.ex(")")
            if self.pk() == "inside":
                raise VErr("case inside")
            items = []
            while self.pk() != "endcase":
                if self.kind() == "eof":
                    raise VErr("unterminated case")
                if self.eat("default"):
                    self.eat(":")
                    items.append((None, self.stmt()))
                else:
                    labs = [self.expr()]
                    while self.eat(","):
                        labs.append(self.expr())
                    self.ex(":")
                    items.append((labs, self.stmt()))
            self.nx()
            return ("case", v, sel, items)
        if v == "for":
            self.nx()
            self.ex("(")
            decl = None
            if self.pk() in TYPE_KW or self.pk() in ("signed", "automatic"):
                self.eat("automatic")
                d, _ = self.datatype()
                n = self.ident()
                decl = ("decl", d, [(n, [], None)], None)
                self.ex("=")
                init = ("assign", "=", ("id", n), self.expr())
            else:
                init = self.simple_assign()
            self.ex(";")
            cond = self.expr()
            self.ex(";")
            step = self.simple_assign()
            self.ex(")")
            body = self.stmt()
            return ("for", init, cond, step, body, decl)
        if v == "while":
            self.nx()
            self.ex("(")
            c = self.expr()
            self.ex(")")
            return ("while", c, self.stmt())
        if v == "repeat":
            self.nx()
            self.ex("(")
            c = self.expr()
            self.ex(")")
            return ("repeat", c, self.stmt())
        if v == "return":
            self.nx()
            e = None if self.pk() == ";" else self.expr()
            self.ex(";")
            return ("return", e)
        if v in ("break", "continue"):
            self.nx()
            self.ex(";")
            return (v,)
        if v in ("assert", "assume", "cover", "forever", "wait", "fork", "disable", "force", "release", "@", "->"):
            raise VErr(f"statement {v}")
        if v.startswith("$"):
            self.nx()
            if self.eat("("):
                depth = 1
                while depth:
                    w = self.nx()
                    depth += w == "("
                    depth -= w == ")"
                    if self.kind() == "eof":
                        raise VErr("unterminated system task")
            self.ex(";")
            return ("null",)
        s = self.simple_assign()
        self.ex(";")
        return s

    def lvalue(self):
        if self.pk() == "{":
            self.nx()
            items = [self.lvalue()]
            while self.eat(","):
                items.append(self.lvalue())
            self.ex("}")
            return ("cat", items)
        return self.postfix(("id", self.ident()))

    def simple_assign(self):
        if self.pk() in ("++", "--"):
            op = self.nx()
            lhs = self.lvalue()
            return ("assign", "=", lhs, ("bin", op[0], lhs, ("num", None, True, 1, 0, 0)))
        lhs = self.lvalue()
        op = self.nx()
        if op in ("++", "--"):
            return ("assign", "=", lhs, ("bin", op[0], lhs, ("num", None, True, 1, 0, 0)))
        if op in ("=", "<="):
            if self.pk() == "#":
                self.nx()
                if self.eat("("):
                    self.expr()
                    self.ex(")")
                else:
                    self.nx()
            return ("assign", op, lhs, self.expr())
        if op in ("+=", "-=", "*=", "/=", "%=", "&=", "|=", "^=", "<<=", ">>=", "<<<=", ">>>="):
            return ("assign", "=", lhs, ("bin", op[:-1], lhs, self.expr()))
        raise VErr(f"assignment operator expected, got {op!r}")

    def param(self):
        """parameter / localparam statement -> ('param', [(name, type dict, expr)])"""
        self.nx()
        d, _ = self.datatype()
        out = []
        while True:
            n = self.ident()
            self.ex("=")
            out.append((n, d, self.expr()))
            if self.pk() == "," and self.kind(1) == "id" and self.pk(1) not in ("parameter", "localparam", "input", "output", "inout"):
                self.nx()
                if self.pk() in TYPE_KW or self.pk() in ("signed", "unsigned") or self.pk() == "[":
                    d, _ = self.datatype()
                continue
            break
        if self.pk() == ";":
            self.nx()
        return ("param", out)

    def sens(self):
        """After 'always': returns ('comb'|'edge', [(edge, expr)])."""
        if not self.eat("@"):
            return "comb", []
        if self.eat("*"):
            return "comb", []
        self.ex("(")
        if self.eat("*"):
            self.ex(")")
            return "comb", []
        lst = []
        while True:
            edge = None
            if self.pk() in ("posedge", "negedge"):
                edge = self.nx()[:3]
            e = self.expr()
            lst.append((edge, e))
            if self.pk() == "iff":
                raise VErr("iff")
            if self.eat("or") or self.eat(","):
                continue
            break
        self.ex(")")
        edges = [x for x in lst if x[0]]
        if edges and len(edges) != len(lst):
            raise VErr("mixed edge and level sensitivity")
        return ("edge", edges) if edges else ("comb", [])

    # --- module items
    def items_until(self, stops):
        items = []
        while self.pk() not in stops:
            if self.kind() == "eof":
                raise VErr("unexpected end of file")
            it = self.item()
            if it is not None:
                items.append(it)
        return items

    def gen_block(self):
        """One generate item or a begin..end block of them -> (name, items)."""
        if self.eat("begin"):
            name = None
            if self.eat(":"):
                name = self.ident()
            items = self.items_until(("end",))
            self.nx()
            if self.eat(":"):
                self.ident()
            return name, items
        it = self.item()
        return None, ([it] if it is not None else [])

    def item(self):
        v = self.pk()
        if v == ";":
            self.nx()
            return None
        if v in ("generate", "endgenerate"):
            self.nx()
            return None
        if v in ("input", "output", "inout"):
            self.nx()
            d, _ = self.datatype()
            it = self.declarators(d, v)
            self.ex(";")
            return it
        if v in ("parameter", "localparam"):
            return self.param()
        if v == "typedef":
            self.nx()
            d, _ = self.datatype()
            name = self.ident()
            self.ex(";")
            self.types[name] = d
            return ("typedef", name, d)
        if v in TYPE_KW or v in ("signed", "enum") or (v in self.types and self.kind(1) == "id"):
            d, _ = self.datatype()
            it = self.declarators(d)
            self.ex(";")
            return it
        if v == "assign":
            self.nx()
            if self.pk() == "#":
                self.nx()
                if self.eat("("):
                    self.expr()
                    self.ex(")")
                else:
                    self.nx()
            out = []
            while True:
                lhs = self.lvalue()
                self.ex("=")
                out.append(("cassign", lhs, self.expr()))
                if not self.eat(","):
                    break
            self.ex(";")
            return ("multi", out) if len(out) > 1 else out[0]
        if v in ("always", "always_comb", "always_ff", "always_latch"):
            self.nx()
            kind, lst = self.sens() if v != "always_comb" and v != "always_latch" or self.pk() == "@" else ("comb", [])
            return ("always", kind, lst, self.stmt(), v)
        if v == "initial":
            self.nx()
            return ("initial", self.stmt())
        if v == "final":
            raise VErr("final block")
        if v == "for":  # generate loop
            self.nx()
            self.ex("(")
            self.eat("genvar")
            var = self.ident()
            self.ex("=")
            init = self.expr()
            self.ex(";")
            cond = self.expr()
            self.ex(";")
            step = self.simple_assign()
            self.ex(")")
            name, items = self.gen_block()
            return ("genfor", var, init, cond, step, name, items)
        if v == "if":  # generate if
            self.nx()
            self.ex("(")
            c = self.expr()
            self.ex(")")
            a = self.gen_block()
            b = None
            if self.eat("else"):
                b = self.gen_block()
            return ("genif", c, a, b)
        if v == "begin":
            name, items = self.gen_block()
            return ("genblk", name, items)
        if v == "function":
            self.nx()
            self.eat("automatic") or self.eat("static")
            d, _ = self.datatype()
            name = self.ident()
            args, decls = [], []
            if self.eat("("):
                cur = dict(kind=None, signed=False, rng=None, intw=None, enum=None)
                while self.pk() != ")":
                    if self.pk() in ("input", "output", "inout"):
                        if self.nx() != "input":
                            raise VErr("function output argument")
                        cur, _ = self.datatype()
                    else:
                        d2, got = self.datatype()
                        if got:
                            cur = d2
                    args.append((self.ident(), cur))
                    if not self.eat(","):
                        break
                self.ex(")")
            self.ex(";")
            body = []
            while self.pk() != "endfunction":
                if self.kind() == "eof":
                    raise VErr("unterminated function")
                if self.pk() == "input":
                    self.nx()
                    d2, _ = self.datatype()
                    dd = self.declarators(d2)
                    self.ex(";")
                    args += [(n, d2) for n, _, _ in dd[2]]
                elif self.pk() in TYPE_KW or self.pk() in ("signed",):
                    d2, _ = self.datatype()
                    decls.append(self.declarators(d2))
                    self.ex(";")
                else:
                    body.append(self.stmt())
            self.nx()
            if self.eat(":"):
                self.ident()
            return ("function", name, d, args, decls, ("block", None, [], body))
        if v in ("task", "specify", "defparam", "property", "assert", "covergroup", "import", "export", "modport", "interface",
                 "class", "struct", "union", "alias", "program", "clocking", "sequence", "primitive", "table"):
            raise VErr(f"item {v}")
        if self.kind() == "id" and self.kind(1) == "id" or (self.kind() == "id" and self.pk(1) == "#"):
            mod = self.nx()
            if self.pk() == "#":
                raise VErr("parameter override")
            inst = self.ident()
            if self.pk() == "[":
                raise VErr("instance array")
            self.ex("(")
            conns = []
            pos = 0
            while self.pk() != ")":
                if self.eat("."):
                    p = self.ident()
                    self.ex("(")
                    e = None if self.pk() == ")" else self.expr()
                    self.ex(")")
                    conns.append((p, e))
                else:
                    conns.append((pos, self.expr()))
                    pos += 1
                if not self.eat(","):
                    break
            self.ex(")")
            self.ex(";")
            return ("inst", mod, inst, conns)
        raise VErr(f"unknown module item {v!r} near {self.text[max(0, self.t[self.i][2] - 40):self.t[self.i][2] + 30]!r}")

    def module(self):
        start = self.t[self.i][2]
        self.ex("module")
        self.eat("automatic")
        m = Module(self.ident())
        m.start = start
        if self.pk() == "#":
            self.nx()
            self.ex("(")
            while self.pk() != ")":
                if self.pk() in ("parameter", "localparam"):
                    m.items.append(self.param())
                else:
                    # bare  NAME = value  list
                    self.i -= 0
                    n = self.ident()
                    self.ex("=")
                    m.items.append(("param", [(n, dict(kind=None, signed=False, rng=None, intw=None, enum=None), self.expr())]))
                self.eat(",")
            self.ex(")")
        if self.eat("("):
            cur_dir, cur = None, dict(kind=None, signed=False, rng=None, intw=None, enum=None)
            while self.pk() != ")":
                if self.pk() in ("input", "output", "inout"):
                    cur_dir = self.nx()
                    cur, _ = self.datatype()
                elif cur_dir is not None and (self.pk() in TYPE_KW or self.pk() in ("signed",) or self.pk() == "[" or
                                               (self.pk() in self.types and self.kind(1) == "id")):
                    cur, _ = self.datatype()
                n = self.ident()
                dims = []
                while self.pk() == "[":
                    dims.append(self.rng())
                init = None
                if self.eat("="):
                    init = self.expr()
                m.ports.append((n, cur_dir))
                if cur_dir is not None:
                    m.items.append(("decl", cur, [(n, dims, init)], cur_dir))
                if not self.eat(","):
                    break
            self.ex(")")
        self.ex(";")
        m.items += self.items_until(("endmodule",))
        self.nx()
        if self.eat(":"):
            self.ident()
        m.end = self.t[self.i - 1][2] + len("endmodule")
        m.types = dict(self.types)
        return m


def parse(text):
    p = Parser(text)
    mods = {}
    while p.kind() != "eof":
        if p.pk() == "module":
            m = p.module()
            mods[m.name] = m
        elif p.pk() == "typedef":
            p.item()
        elif p.pk() in ("`", ):
            raise VErr("directive")
        else:
            raise VErr(f"unexpected top-level token {p.pk()!r}")
    return mods


# ======== simulator


def mask(w):
    return (1 << w) - 1


class Sig:
    __slots__ = ("name", "slot", "width", "signed", "left", "right", "n", "alo", "kind", "store", "local")

    def pos(self, i):
        return i - self.right if self.left >= self.right else self.right - i


class Const:
    __slots__ = ("value", "width", "signed")

    def __init__(self, value, width, signed):
        self.value, self.width, self.signed = value & mask(width), width, signed


class Func:
    __slots__ = ("name", "ast", "pyname", "width", "signed", "args", "reads", "done", "scope")


class Scope:
    def __init__(self, parent=None):
        self.d, self.parent = {}, parent

    def get(self, name):
        s = self
        while s is not None:
            if name in s.d:
                return s.d[name]
            s = s.parent
        raise VErr(f"unknown name {name}")


HELPERS = r'''
class XS(Exception):
    pass
def _xs():
    raise XS()
def _psel(v, lo, w, L):
    if lo >= 0 and lo + w <= L:
        return (v >> lo) & ((1 << w) - 1)
    raise XS()
def _div(a, b, w, sg):
    m = (1 << w) - 1
    if b == 0:
        raise XS()
    if sg:
        h = 1 << (w - 1)
        a, b = (a ^ h) - h, (b ^ h) - h
        q = abs(a) // abs(b)
        return (-q if (a < 0) != (b < 0) else q) & m
    return (a // b) & m
def _mod(a, b, w, sg):
    m = (1 << w) - 1
    if b == 0:
        raise XS()
    if sg:
        h = 1 << (w - 1)
        a, b = (a ^ h) - h, (b ^ h) - h
        r = abs(a) % abs(b)
        return (-r if a < 0 else r) & m
    return (a % b) & m
def _shl(a, b, w):
    return (a << b) & ((1 << w) - 1) if b < w else 0
def _sra(a, b, w):
    h = 1 << (w - 1)
    return (((a ^ h) - h) >> min(b, w)) & ((1 << w) - 1)
def _pow(a, b, w, sg):
    m = (1 << w) - 1
    if sg:
        h = 1 << (w - 1)
        a = (a ^ h) - h
    if b > 4096:
        b = 4096
    return (a ** b) & m
def _loop():
    raise RuntimeError("loop limit")

# ---- four-state: a value is (v, x), x marks unknown bits, v is 0 there
def q_and(a, b):
    return (a[0] & b[0], (a[1] | b[1]) & (a[0] | a[1]) & (b[0] | b[1]))
def q_or(a, b):
    return (a[0] | b[0], (a[1] | b[1]) & ~a[0] & ~b[0])
def q_xor(a, b):
    x = a[1] | b[1]
    return ((a[0] ^ b[0]) & ~x, x)
def q_xnor(a, b, M):
    x = a[1] | b[1]
    return (~(a[0] ^ b[0]) & M & ~x, x)
def q_not(a, M):
    return (~a[0] & M & ~a[1], a[1])
def q_neg(a, M):
    return (0, M) if a[1] else ((-a[0]) & M, 0)
def q_add(a, b, M):
    return (0, M) if a[1] or b[1] else ((a[0] + b[0]) & M, 0)
def q_sub(a, b, M):
    return (0, M) if a[1] or b[1] else ((a[0] - b[0]) & M, 0)
def q_mul(a, b, M):
    return (0, M) if a[1] or b[1] else ((a[0] * b[0]) & M, 0)
def q_div(a, b, w, sg):
    M = (1 << w) - 1
    if a[1] or b[1] or b[0] == 0:
        return (0, M)
    return (_div(a[0], b[0], w, sg), 0)
def q_mod(a, b, w, sg):
    M = (1 << w) - 1
    if a[1] or b[1] or b[0] == 0:
        return (0, M)
    return (_mod(a[0], b[0], w, sg), 0)
def q_pow(a, b, w, sg):
    M = (1 << w) - 1
    if a[1] or b[1]:
        return (0, M)
    return (_pow(a[0], b[0], w, sg), 0)
def q_shl(a, b, w):
    M = (1 << w) - 1
    if b[1]:
        return (0, M)
    n = b[0]
    if n >= w:
        return (0, 0)
    return ((a[0] << n) & M, (a[1] << n) & M)
def q_shr(a, b, w):
    if b[1]:
        return (0, (1 << w) - 1)
    return (a[0] >> b[0], a[1] >> b[0])
def q_sra(a, b, w):
    M = (1 << w) - 1
    if b[1]:
        return (0, M)
    n = min(b[0], w)
    h = 1 << (w - 1)
    fill = M ^ (M >> n)
    if a[1] & h:
        return (a[0] >> n, (a[1] >> n) | fill)
    if a[0] & h:
        return ((a[0] >> n) | fill, a[1] >> n)
    return (a[0] >> n, a[1] >> n)
def q_eq(a, b):
    x = a[1] | b[1]
    if (a[0] ^ b[0]) & ~x:
        return (0, 0)
    return (0, 1) if x else (1, 0)
def q_ne(a, b):
    x = a[1] | b[1]
    if (a[0] ^ b[0]) & ~x:
        return (1, 0)
    return (0, 1) if x else (0, 0)
def q_ceq(a, b):
    return (+(a[0] == b[0] and a[1] == b[1]), 0)
def q_cne(a, b):
    return (+(a[0] != b[0] or a[1] != b[1]), 0)
def q_lt(a, b, h):
    if a[1] or b[1]:
        return (0, 1)
    return (+(((a[0] ^ h) - h) < ((b[0] ^ h) - h)), 0)
def q_le(a, b, h):
    if a[1] or b[1]:
        return (0, 1)
    return (+(((a[0] ^ h) - h) <= ((b[0] ^ h) - h)), 0)
def q_gt(a, b, h):
    return q_lt(b, a, h)
def q_ge(a, b, h):
    return q_le(b, a, h)
def q_true(a):
    return a[0] != 0
def q_lnot(a):
    return (0, 0) if a[0] else ((0, 1) if a[1] else (1, 0))
def q_land(a, b):
    if (not a[0] and not a[1]) or (not b[0] and not b[1]):
        return (0, 0)
    return (1, 0) if a[0] and b[0] else (0, 1)
def q_lor(a, b):
    if a[0] or b[0]:
        return (1, 0)
    return (0, 1) if a[1] or b[1] else (0, 0)
def q_rand(a, M):
    if (a[0] | a[1]) != M:
        return (0, 0)
    return (0, 1) if a[1] else (1, 0)
def q_ror(a):
    if a[0]:
        return (1, 0)
    return (0, 1) if a[1] else (0, 0)
def q_rxor(a):
    return (0, 1) if a[1] else (bin(a[0]).count("1") & 1, 0)
def q_inv1(a):
    return ((a[0] ^ 1) & ~a[1] & 1, a[1])
def q_cnt1(a):
    return (0, 0xFFFFFFFF) if a[1] else (bin(a[0]).count("1"), 0)
def q_tern(c, a, b):
    if c[0]:
        return a
    if not c[1]:
        return b
    x = a[1] | b[1] | (a[0] ^ b[0])
    return (a[0] & ~x, x)
def q_sx(a, L, W):
    h = 1 << (L - 1)
    ext = ((1 << W) - 1) ^ ((1 << L) - 1)
    if a[1] & h:
        return (a[0], a[1] | ext)
    if a[0] & h:
        return (a[0] | ext, a[1])
    return a
def q_tr(a, M):
    return (a[0] & M, a[1] & M)
def q_cat(hi, lo, lw):
    return ((hi[0] << lw) | lo[0], (hi[1] << lw) | lo[1])
def q_rep(a, mul):
    return (a[0] * mul, a[1] * mul)
def q_int(a, L, sg):
    if a[1]:
        return None
    v = a[0]
    if sg and v >> (L - 1):
        v -= 1 << L
    return v
def q_ps(a, lo, w, L):
    m = (1 << w) - 1
    if lo is None:
        return (0, m)
    if lo >= 0 and lo + w <= L:
        return ((a[0] >> lo) & m, (a[1] >> lo) & m)
    v = x = 0
    for i in range(w):
        p = lo + i
        if 0 <= p < L:
            v |= ((a[0] >> p) & 1) << i
            x |= ((a[1] >> p) & 1) << i
        else:
            x |= 1 << i
    return (v, x)
def q_pos(j, p0, desc):
    """bit position of index j in a vector whose index 0 sits at position p0 (descending: position grows with the index)"""
    if j is None:
        return None
    return j + p0 if desc else p0 - j
def q_arr(E, X, base, j, alo, n, m):
    if j is None or not 0 <= j - alo < n:
        return (0, m)
    return (E[base + j - alo], X[base + j - alo])
def q_set(E, X, s, lo, m, t):
    E[s] = (E[s] & ~(m << lo)) | (t[0] << lo)
    X[s] = (X[s] & ~(m << lo)) | (t[1] << lo)
def q_ins(old, lo, m, t):
    return ((old[0] & ~(m << lo)) | (t[0] << lo), (old[1] & ~(m << lo)) | (t[1] << lo))
def q_cz(t, v, x, care):
    return (t[0] & care) == (v & care) and (t[1] & care) == (x & care)
def q_cx(t, v, care):
    c = care & ~t[1]
    return (t[0] & c) == (v & c)
'''
HNS = {}
exec(HELPERS, HNS)
XS = HNS["XS"]

ARITH = {"+", "-", "*", "/", "%", "&", "|", "^", "~^", "^~"}
CMP = {"==", "!=", "===", "!==", "<", "<=", ">", ">="}
SHIFT = {"<<", ">>", "<<<", ">>>"}
QBIN = {"+": "q_add", "-": "q_sub", "*": "q_mul"}
QCMP = {"<": "q_lt", "<=": "q_le", ">": "q_gt", ">=": "q_ge"}
INTRE = re.compile(r"-?\d+")


class Blk:
    """One module compiled to Python source."""

    def __init__(self, mod, top=False):
        self.mod, self.name, self.top = mod, mod.name, top
        self.nslots = 1
        self.widths = [0]
        self.scope = Scope()
        self.ports = []       # (name, dir, Sig)
        self.src = []         # python source lines
        self.comb = []        # dict(fn, slow, reads, writes, auto)
        self.edge = []        # dict(fn, slow, sens [(slot, bit, 'pos'|'neg')], bwrites, reads)
        self.decl_init = []
        self.init_lines = []
        self.funcs = {}
        self.insts = []       # top module only
        self.tmp = 0
        self.fn_count = 0
        self.cur = None       # current process context
        self.lscope = None
        self.blockscopes = {}
        self._elab_items(mod.items, self.scope, "")
        self._finish()

    # ---------- declarations
    def _new_slot(self, width):
        self.widths.append(width)
        self.nslots += 1
        return self.nslots - 1

    def _declare(self, name, d, dims, sc, prefix, direction=None, local=False):
        if d.get("enum"):
            self._enum(d, sc)
        if d["rng"] is not None:
            left, right = self.cv(d["rng"][0], sc), self.cv(d["rng"][1], sc)
        elif d["intw"]:
            left, right = d["intw"] - 1, 0
        else:
            left = right = 0
        if name in sc.d and isinstance(sc.d[name], Sig):  # a port declared again in the body
            s = sc.d[name]
            if d["rng"] is not None or d["intw"]:
                if (s.left, s.right) != (left, right) and s.width == 1:
                    s.left, s.right, s.width = left, right, abs(left - right) + 1
                    self.widths[s.slot] = s.width
            if d["kind"] not in (None, "wire"):
                s.kind = d["kind"]
            s.signed = s.signed or d["signed"]
            return s
        s = Sig()
        s.name, s.left, s.right, s.width, s.signed = prefix + name, left, right, abs(left - right) + 1, d["signed"]
        s.kind = d["kind"] or "wire"
        s.local = local
        s.n = s.alo = None
        if dims:
            if len(dims) > 1:
                raise VErr("multi-dimensional array")
            if dims[0][0] == "size":
                a, b = 0, self.cv(dims[0][1], sc) - 1
            else:
                a, b = self.cv(dims[0][0], sc), self.cv(dims[0][1], sc)
            s.alo, s.n = min(a, b), abs(a - b) + 1
            if s.n > 4096:
                raise VErr("array too large")
            s.slot = self._new_slot(s.width)
            for _ in range(s.n - 1):
                self._new_slot(s.width)
        else:
            s.slot = self._new_slot(s.width)
        s.store = None
        sc.d[name] = s
        if direction:
            self.ports.append((name, direction, s))
        return s

    def _enum(self, d, sc):
        if d["rng"] is not None:
            w = abs(self.cv(d["rng"][0], sc) - self.cv(d["rng"][1], sc)) + 1
        else:
            w = d["intw"] or 1
        nxt = 0
        for n, val in d["enum"]:
            if val is not None:
                nxt = self.cv(val, sc)
            sc.d[n] = Const(nxt, w, d["signed"])
            nxt += 1
        d["enum"] = None

    def _param(self, it, sc):
        for name, d, e in it[1]:
            if d.get("enum"):
                self._enum(d, sc)
            L, S = self.sz(e, sc)
            v = self.cv(e, sc)
            if d["rng"] is not None:
                w = abs(self.cv(d["rng"][0], sc) - self.cv(d["rng"][1], sc)) + 1
                sc.d[name] = Const(v, w, d["signed"])
            elif d["intw"]:
                sc.d[name] = Const(v, d["intw"], d["signed"])
            else:
                sc.d[name] = Const(v, L, S)

    # ---------- module items
    def _elab_items(self, items, sc, prefix):
        for it in items:
            k = it[0]
            if k == "decl":
                d = it[1]
                for name, dims, init in it[2]:
                    s = self._declare(name, d, dims, sc, prefix, it[3])
                    if init is not None:
                        if s.kind in ("wire", "tri", "wand", "wor", "uwire") and it[3] != "input":
                            self._cassign(("id", name), init, sc)
                        else:
                            self.decl_init += self.hassign(("id", name), init, sc, False, 1)
            elif k == "param":
                self._param(it, sc)
            elif k == "typedef":
                if it[2].get("enum"):
                    self._enum(it[2], sc)
            elif k == "function":
                f = Func()
                f.name, f.ast, f.done, f.scope = it[1], it, False, sc
                f.pyname = f"{len(self.funcs)}_{re.sub(r'[^A-Za-z0-9_]', '_', it[1])}"
                d = it[2]
                if d["rng"] is not None:
                    f.width = abs(self.cv(d["rng"][0], sc) - self.cv(d["rng"][1], sc)) + 1
                else:
                    f.width = d["intw"] or 1
                f.signed = d["signed"]
                f.args, f.reads = None, set()
                sc.d[it[1]] = f
                self.funcs[it[1]] = f
        for it in items:
            k = it[0]
            if k == "cassign":
                self._cassign(it[1], it[2], sc)
            elif k == "multi":
                for x in it[1]:
                    self._cassign(x[1], x[2], sc)
            elif k == "always":
                self._always(it, sc)
            elif k == "initial":
                self.init_lines += self.hs(it[1], sc, 1)
            elif k == "genfor":
                self._genfor(it, sc, prefix)
            elif k == "genif":
                blk = it[2] if self.cv(it[1], sc) != 0 else it[3]
                if blk is not None:
                    sub = Scope(sc)
                    self._elab_items(blk[1], sub, prefix + (blk[0] + "." if blk[0] else ""))
            elif k == "genblk":
                sub = Scope(sc)
                self._elab_items(it[2], sub, prefix + (it[1] + "." if it[1] else ""))
            elif k == "inst":
                if not self.top:
                    raise VErr("instance inside a block")
                self.insts.append((it, sc))

    def _genfor(self, it, sc, prefix):
        _, var, init, cond, step, name, items = it
        v = self.cv(init, sc)
        n = 0
        while True:
            sub = Scope(sc)
            sub.d[var] = Const(v, 32, True)
            if self.cv(cond, sub) == 0:
                break
            self._elab_items(items, sub, f"{prefix}{name or 'genblk'}[{v}].")
            if step[2] != ("id", var):
                raise VErr("generate step")
            v = self.cv(step[3], sub)
            n += 1
            if n > 5000:
                raise VErr("generate loop too long")

    # ---------- processes
    def _begin(self, kind):
        self.cur = dict(kind=kind, reads=set(), writes=set(), first={}, nb=set())

    def _end(self):
        c, self.cur = self.cur, None
        return c

    def _read(self, slot, n=1):
        c = self.cur
        if c is None:
            return
        for s in range(slot, slot + n):
            c["first"].setdefault(s, "r")
            c["reads"].add(s)

    def _write(self, slot, n=1, whole=True, nb=False):
        c = self.cur
        if c is None:
            return
        for s in range(slot, slot + n):
            c["first"].setdefault(s, "w" if whole and n == 1 else "p")
            (c["nb"] if nb else c["writes"]).add(s)

    def _fn(self, prefix, body, args="E, N"):
        name = f"{prefix}{self.fn_count}"
        self.fn_count += 1
        self.src.append(f"def {name}({args}):")
        self.src += body if body else ["    pass"]
        return name

    def _cassign(self, lhs, rhs, sc):
        self._begin("comb")
        body = self.gassign(lhs, rhs, sc, False, 1)
        c = self._end()
        slow = self.hassign(lhs, rhs, sc, False, 1)
        self.comb.append(dict(fn=self._fn("C", body), slow=self._fn("S", slow, "E, X, N"), reads=self._deps(c),
                              allreads=c["reads"], writes=c["writes"] | c["nb"], auto=True))

    def _deps(self, c):
        return {s for s in c["reads"] if not (c["first"].get(s) == "w" and s in c["writes"])}

    def _always(self, it, sc):
        _, kind, sens, body, kw = it
        self._begin(kind)
        lines = self.gs(body, sc, 1)
        c = self._end()
        slow = self.hs(body, sc, 1)
        if kind == "comb":
            self.comb.append(dict(fn=self._fn("C", lines), slow=self._fn("S", slow, "E, X, N"), reads=self._deps(c),
                                  allreads=c["reads"], writes=c["writes"] | c["nb"], auto=kw in ("always_comb", "always_latch")))
        else:
            ss = []
            for edge, e in sens:
                if e[0] == "id":
                    s = sc.get(e[1])
                    if not isinstance(s, Sig) or s.n is not None:
                        raise VErr("edge on a non-signal")
                    ss.append((s.slot, 0, edge))
                elif e[0] == "sel" and e[1][0] == "id":
                    s = sc.get(e[1][1])
                    ss.append((s.slot, s.pos(self.cv(e[2], sc)), edge))
                else:
                    raise VErr("edge expression")
            self.edge.append(dict(fn=self._fn("P", lines), slow=self._fn("T", slow, "E, X, N"), sens=ss,
                                  bwrites=sorted(c["writes"]), nb=c["nb"], allreads=c["reads"]))

    def _finish(self):
        if self.top:
            return
        self.src.append("def INIT_D(E, X, N):")
        self.src += self.decl_init if self.decl_init else ["    pass"]
        self.src.append("def INIT_I(E, X, N):")
        self.src += self.init_lines if self.init_lines else ["    pass"]
        code = "\n".join(self.src) + "\n"
        self.code = code
        self.ns = dict(HNS)
        exec(compile(code, f"<blk {self.name}>", "exec"), self.ns)
        ns = self.ns
        self.comb_fn = [ns[c["fn"]] for c in self.comb]
        self.comb_slow = [ns[c["slow"]] for c in self.comb]
        self.comb_wr = [tuple(sorted(c["writes"])) for c in self.comb]
        self.dirty0 = [c["auto"] for c in self.comb]
        self.readers = [[] for _ in range(self.nslots)]
        for i, c in enumerate(self.comb):
            for s in c["reads"]:
                self.readers[s].append(i)
        n = len(self.comb)
        writers = {}
        for i, c in enumerate(self.comb):
            for s in c["writes"]:
                writers.setdefault(s, []).append(i)
        succ = [set() for _ in range(n)]
        indeg = [0] * n
        for i, c in enumerate(self.comb):
            for s in c["reads"]:
                for j in writers.get(s, ()):
                    if j != i and i not in succ[j]:
                        succ[j].add(i)
                        indeg[i] += 1
        order, ready, seen = [], [i for i in range(n) if indeg[i] == 0], set()
        while len(order) < n:
            if not ready:  # a cycle: take the first one left
                ready = [min(i for i in range(n) if i not in seen)]
            i = ready.pop(0)
            if i in seen:
                continue
            seen.add(i)
            order.append(i)
            for j in sorted(succ[i]):
                indeg[j] -= 1
                if indeg[j] <= 0 and j not in seen:
                    ready.append(j)
        self.order = order
        self.edge_fn = [ns[e["fn"]] for e in self.edge]
        self.edge_slow = [ns[e["slow"]] for e in self.edge]
        self.edge_bw = [tuple(e["bwrites"]) for e in self.edge]
        watch = {}
        for i, e in enumerate(self.edge):
            for slot, bit, edge in e["sens"]:
                watch.setdefault((slot, bit), []).append((i, edge))
        self.watch = list(watch.items())
        rel = set()
        for c in self.comb:
            rel |= c["allreads"]
        for e in self.edge:
            rel |= e["allreads"]
            rel |= {s for s, _, _ in e["sens"]}
        for _, d, s in self.ports:
            if d != "input":
                rel |= set(range(s.slot, s.slot + (s.n or 1)))
        self.relevant = [s in rel for s in range(self.nslots)]
        self.xinit = [mask(w) for w in self.widths]
        self.xinit[0] = 0
        self.INIT_D, self.INIT_I = ns["INIT_D"], ns["INIT_I"]

    # ---------- sizes
    def sz(self, n, sc):
        k = n[0]
        if k == "num":
            return (n[1] if n[1] is not None else 32), n[2]
        if k == "fill":
            return 1, False
        if k == "id":
            s = self.lookup(n[1], sc)
            return s.width, s.signed
        if k == "sel":
            b = n[1]
            if b[0] == "id":
                s = self.lookup(b[1], sc)
                if isinstance(s, Sig) and s.n is not None:
                    return s.width, s.signed
            return 1, False
        if k == "psel":
            return abs(self.cv(n[2], sc) - self.cv(n[3], sc)) + 1, False
        if k == "ipsel":
            return self.cv(n[3], sc), False
        if k == "un":
            if n[1] in ("+", "-", "~"):
                return self.sz(n[2], sc)
            return 1, False
        if k == "bin":
            op = n[1]
            if op in ARITH:
                (la, sa), (lb, sb) = self.sz(n[2], sc), self.sz(n[3], sc)
                return max(la, lb), sa and sb
            if op in SHIFT or op == "**":
                return self.sz(n[2], sc)
            return 1, False
        if k == "tern":
            (la, sa), (lb, sb) = self.sz(n[2], sc), self.sz(n[3], sc)
            return max(la, lb), sa and sb
        if k == "cat":
            return sum(self.sz(x, sc)[0] for x in n[1]), False
        if k == "rep":
            return self.cv(n[1], sc) * sum(self.sz(x, sc)[0] for x in n[2]), False
        if k == "call":
            f = n[1]
            if f == "$signed":
                return self.sz(n[2][0], sc)[0], True
            if f == "$unsigned":
                return self.sz(n[2][0], sc)[0], False
            if f in ("$clog2", "$bits", "$countones"):
                return 32, True
            if f in ("$onehot", "$onehot0"):
                return 1, False
            fn = self.lookup(f, sc)
            if not isinstance(fn, Func):
                raise VErr(f"call of {f}")
            return fn.width, fn.signed
        if k == "cast":
            t = n[1]
            if t[0] == "num":
                return t[3], self.sz(n[2], sc)[1]
            if t[1] == "signed":
                return self.sz(n[2], sc)[0], True
            if t[1] == "unsigned":
                return self.sz(n[2], sc)[0], False
            if t[1] in INT_TYPES:
                return INT_TYPES[t[1]], True
            td = getattr(self.mod, "types", {}).get(t[1])
            if td is not None:
                if td["rng"] is not None:
                    return abs(self.cv(td["rng"][0], sc) - self.cv(td["rng"][1], sc)) + 1, td["signed"]
                return (td["intw"] or 1), td["signed"]
            raise VErr("cast")
        raise VErr(f"size of {k}")

    def lookup(self, name, sc):
        if self.lscope is not None and name in self.lscope:
            return self.lscope[name]
        return sc.get(name)

    # ---------- two-state expressions
    def ext(self, code, L, S, W, sgn):
        if W < L:
            return f"({code} & {mask(W)})"
        if W > L and sgn and S:
            h = 1 << (L - 1)
            return f"((({code} ^ {h}) - {h}) & {mask(W)})"
        return code

    def cv(self, n, sc):
        """Constant value as a Python int (negative if the expression is signed and negative)."""
        L, S = self.sz(n, sc)
        save, self.cur = self.cur, None
        try:
            code = self.gx(n, sc, L, S)
        finally:
            self.cur = save
        if "E[" in code or "L[" in code or "F_" in code:
            raise VErr("constant expression expected")
        try:
            v = eval(code, HNS, {})
        except XS:
            raise VErr("unknown value in a constant expression")
        v &= mask(L)
        if S and L and v >> (L - 1):
            v -= 1 << L
        return v

    def fold(self, code):
        if "E[" in code or "L[" in code or "F_" in code or ":=" in code or "_xs" in code:
            return code
        try:
            return str(eval(code, HNS, {}))
        except Exception:
            return code

    def gidx(self, n, sc):
        """Self-determined value as a Python int expression (signed if the expression is)."""
        L, S = self.sz(n, sc)
        code = self.gx(n, sc, L, S)
        if S:
            h = 1 << (L - 1)
            code = f"(({code} ^ {h}) - {h})"
        return self.fold(code)

    def gself(self, n, sc):
        L, S = self.sz(n, sc)
        return self.gx(n, sc, L, S), L, S

    def nt(self):
        self.tmp += 1
        return f"_t{self.tmp}"

    def gx(self, n, sc, W, sgn):
        k = n[0]
        M = mask(W)
        if k == "num":
            L = n[1] if n[1] is not None else 32
            v = n[3]
            if n[4] | n[5]:
                return "_xs()"
            if W > L and sgn and n[2] and v >> (L - 1):
                v |= M ^ mask(L)
            return str(v & M)
        if k == "fill":
            return "0" if n[1] == "0" else str(M) if n[1] == "1" else "_xs()"
        if k == "un" and n[1] in ("+", "-", "~"):
            a = self.gx(n[2], sc, W, sgn)
            if n[1] == "+":
                return a
            return self.fold(f"((-{a}) & {M})" if n[1] == "-" else f"({a} ^ {M})")
        if k == "bin" and n[1] in ARITH:
            op = n[1]
            a, b = self.gx(n[2], sc, W, sgn), self.gx(n[3], sc, W, sgn)
            if op in ("+", "-", "*"):
                return self.fold(f"(({a} {op} {b}) & {M})")
            if op in ("&", "|", "^"):
                return self.fold(f"({a} {op} {b})")
            if op in ("~^", "^~"):
                return self.fold(f"(({a} ^ {b}) ^ {M})")
            return self.fold(f"{'_div' if op == '/' else '_mod'}({a}, {b}, {W}, {bool(sgn)})")
        if k == "bin" and (n[1] in SHIFT or n[1] == "**"):
            op = n[1]
            a = self.gx(n[2], sc, W, sgn)
            b, lb, sb = self.gself(n[3], sc)
            if op in ("<<", "<<<"):
                return self.fold(f"_shl({a}, {b}, {W})")
            if op == ">>" or (op == ">>>" and not sgn):
                return self.fold(f"({a} >> {b})")
            if op == ">>>":
                return self.fold(f"_sra({a}, {b}, {W})")
            return self.fold(f"_pow({a}, {b}, {W}, {bool(sgn)})")
        if k == "tern":
            c, _, _ = self.gself(n[1], sc)
            a, b = self.gx(n[2], sc, W, sgn), self.gx(n[3], sc, W, sgn)
            return self.fold(f"({a} if {c} else {b})")
        L, S = self.sz(n, sc)
        return self.ext(self.g0(n, sc, L, S), L, S, W, sgn)

    def g0(self, n, sc, L, S):
        """Value at the node's own width, for self-determined nodes."""
        k = n[0]
        if k == "id":
            s = self.lookup(n[1], sc)
            if isinstance(s, Const):
                return str(s.value)
            if isinstance(s, Func):
                raise VErr("function used as a value")
            if s.n is not None:
                raise VErr("array used without an index")
            if s.store is None:
                self._read(s.slot)
                return f"E[{s.slot}]"
            return s.store
        if k == "sel":
            return self.gsel(n, sc)
        if k == "psel":
            a, b = self.cv(n[2], sc), self.cv(n[3], sc)
            base, lb, pos = self.gbase(n[1], sc)
            pa, pb = pos(a), pos(b)
            lo, w = min(pa, pb), abs(pa - pb) + 1
            if 0 <= lo and lo + w <= lb:
                return self.fold(f"(({base} >> {lo}) & {mask(w)})")
            return "_xs()"
        if k == "ipsel":
            w = self.cv(n[3], sc)
            base, lb, pos = self.gbase(n[1], sc)
            st = self.gidx(n[2], sc)
            desc = pos(1) > pos(0)
            if n[4] == "+":
                lo = f"({st}) + {pos(0)}" if desc else f"{pos(0)} - (({st}) + {w - 1})"
            else:
                lo = f"({st}) - {w - 1} + {pos(0)}" if desc else f"{pos(0)} - ({st})"
            lo = self.fold(f"({lo})")
            return self.fold(f"_psel({base}, {lo}, {w}, {lb})")
        if k == "cat":
            parts, sh = [], 0
            for x in reversed(n[1]):
                c, lx, _ = self.gself(x, sc)
                parts.append(f"({c} << {sh})" if sh else c)
                sh += lx
            return self.fold("(" + " | ".join(reversed(parts)) + ")")
        if k == "rep":
            cnt = self.cv(n[1], sc)
            inner, li, _ = self.gself(("cat", n[2]), sc)
            if cnt <= 0:
                return "0"
            mul = sum(1 << (i * li) for i in range(cnt))
            return self.fold(f"({inner} * {mul})")
        if k == "un":
            op = n[1]
            a, la, _ = self.gself(n[2], sc)
            if op == "!":
                return self.fold(f"(+({a} == 0))")
            if op == "&":
                return self.fold(f"(+({a} == {mask(la)}))")
            if op == "~&":
                return self.fold(f"(+({a} != {mask(la)}))")
            if op == "|":
                return self.fold(f"(+({a} != 0))")
            if op == "~|":
                return self.fold(f"(+({a} == 0))")
            if op == "^":
                return self.fold(f"(bin({a}).count('1') & 1)")
            if op in ("~^", "^~"):
                return self.fold(f"((bin({a}).count('1') & 1) ^ 1)")
            raise VErr(f"unary {op}")
        if k == "bin":
            op = n[1]
            if op in CMP:
                (la, sa), (lb, sb) = self.sz(n[2], sc), self.sz(n[3], sc)
                wc, scmp = max(la, lb), sa and sb
                a, b = self.gx(n[2], sc, wc, scmp), self.gx(n[3], sc, wc, scmp)
                if scmp and op in ("<", "<=", ">", ">="):
                    h = 1 << (wc - 1)
                    a, b = f"(({a} ^ {h}) - {h})", f"(({b} ^ {h}) - {h})"
                pyop = {"===": "==", "!==": "!="}.get(op, op)
                return self.fold(f"(+({a} {pyop} {b}))")
            if op in ("&&", "||"):
                a, _, _ = self.gself(n[2], sc)
                b, _, _ = self.gself(n[3], sc)
                return self.fold(f"(+(({a}) != 0 {'and' if op == '&&' else 'or'} ({b}) != 0))")
            raise VErr(f"binary {op}")
        if k == "call":
            f = n[1]
            if f in ("$signed", "$unsigned"):
                return self.gself(n[2][0], sc)[0]
            if f == "$clog2":
                v = self.cv(n[2][0], sc)
                return str(max(0, (v - 1).bit_length()))
            if f == "$bits":
                return str(self.sz(n[2][0], sc)[0])
            if f == "$countones":
                return f"bin({self.gself(n[2][0], sc)[0]}).count('1')"
            if f == "$onehot":
                return f"(+(bin({self.gself(n[2][0], sc)[0]}).count('1') == 1))"
            if f == "$onehot0":
                return f"(+(bin({self.gself(n[2][0], sc)[0]}).count('1') <= 1))"
            fn = self.lookup(f, sc)
            if not isinstance(fn, Func):
                raise VErr(f"call of {f}")
            self._func(fn)
            if len(n[2]) != len(fn.args):
                raise VErr("function argument count")
            args = []
            for (wf, sf), a in zip(fn.args, n[2]):
                la, sa = self.sz(a, sc)
                c = self.gx(a, sc, max(wf, la), sa)
                args.append(f"({c} & {mask(wf)})" if la > wf else c)
            if self.cur is not None:
                for s in fn.reads:
                    self._read(s)
            return f"F_{fn.pyname}(E{''.join(', ' + a for a in args)})"
        if k == "cast":
            la, sa = self.sz(n[2], sc)
            if n[1][0] == "type" and n[1][1] in ("signed", "unsigned"):
                return self.gx(n[2], sc, la, sa)
            return self.gx(n[2], sc, max(L, la), sa) if la <= L else f"({self.gx(n[2], sc, la, sa)} & {mask(L)})"
        raise VErr(f"expression {k}")

    def gbase(self, b, sc):
        """(code, width, index -> bit position) of something that is being sliced."""
        if b[0] == "id":
            s = self.lookup(b[1], sc)
            if isinstance(s, Const):
                return str(s.value), s.width, (lambda i: i)
            if isinstance(s, Sig) and s.n is None:
                if s.store is None:
                    self._read(s.slot)
                    return f"E[{s.slot}]", s.width, s.pos
                return s.store, s.width, s.pos
            raise VErr("slice of an array")
        if b[0] == "sel" and b[1][0] == "id":
            s = self.lookup(b[1][1], sc)
            if isinstance(s, Sig) and s.n is not None:
                return self.gsel(b, sc), s.width, s.pos
        c, lb, _ = self.gself(b, sc)
        return c, lb, (lambda i: i)

    def gsel(self, n, sc):
        b = n[1]
        if b[0] == "id":
            s = self.lookup(b[1], sc)
            if isinstance(s, Sig) and s.n is not None:  # array element
                j = self.gidx(n[2], sc)
                if INTRE.fullmatch(j):
                    off = int(j) - s.alo
                    if 0 <= off < s.n:
                        self._read(s.slot + off)
                        return f"E[{s.slot + off}]"
                    return "_xs()"
                self._read(s.slot, s.n)
                t = self.nt()
                return f"(E[{s.slot} + {t}] if 0 <= ({t} := ({j}) - {s.alo}) < {s.n} else _xs())"
        base, lb, pos = self.gbase(b, sc)
        j = self.gidx(n[2], sc)
        if INTRE.fullmatch(j):
            p = pos(int(j))
            if 0 <= p < lb:
                return self.fold(f"(({base} >> {p}) & 1)")
            return "_xs()"
        t = self.nt()
        p = f"({j}) + {pos(0)}" if pos(1) > pos(0) else f"{pos(0)} - ({j})"
        return f"((({base}) >> {t}) & 1 if 0 <= ({t} := {p}) < {lb} else _xs())"

    # ---------- four-state expressions
    def hfold(self, code):
        if "E[" in code or "X[" in code or "L[" in code or "G_" in code:
            return code
        try:
            v = eval(code, HNS, {})
        except Exception:
            return code
        return repr(v) if isinstance(v, (tuple, int)) or v is None else code

    def hext(self, code, L, S, W, sgn):
        if W < L:
            return self.hfold(f"q_tr({code}, {mask(W)})")
        if W > L and sgn and S:
            return self.hfold(f"q_sx({code}, {L}, {W})")
        return code

    def hself(self, n, sc):
        L, S = self.sz(n, sc)
        return self.hx(n, sc, L, S), L, S

    def hidx(self, n, sc):
        """Python int or None (unknown) code for an index."""
        c, L, S = self.hself(n, sc)
        return self.hfold(f"q_int({c}, {L}, {bool(S)})")

    def hx(self, n, sc, W, sgn):
        k = n[0]
        M = mask(W)
        if k == "num":
            L = n[1] if n[1] is not None else 32
            v, xz = n[3], n[4] | n[5]
            if W > L and sgn and n[2]:
                if (xz >> (L - 1)) & 1:
                    xz |= M ^ mask(L)
                elif v >> (L - 1):
                    v |= M ^ mask(L)
            return f"({v & M & ~xz}, {xz & M})"
        if k == "fill":
            return "(0, 0)" if n[1] == "0" else f"({M}, 0)" if n[1] == "1" else f"(0, {M})"
        if k == "un" and n[1] in ("+", "-", "~"):
            a = self.hx(n[2], sc, W, sgn)
            if n[1] == "+":
                return a
            return self.hfold(f"q_neg({a}, {M})" if n[1] == "-" else f"q_not({a}, {M})")
        if k == "bin" and n[1] in ARITH:
            op = n[1]
            a, b = self.hx(n[2], sc, W, sgn), self.hx(n[3], sc, W, sgn)
            if op in QBIN:
                return self.hfold(f"{QBIN[op]}({a}, {b}, {M})")
            if op == "&":
                return self.hfold(f"q_and({a}, {b})")
            if op == "|":
                return self.hfold(f"q_or({a}, {b})")
            if op == "^":
                return self.hfold(f"q_xor({a}, {b})")
            if op in ("~^", "^~"):
                return self.hfold(f"q_xnor({a}, {b}, {M})")
            return self.hfold(f"{'q_div' if op == '/' else 'q_mod'}({a}, {b}, {W}, {bool(sgn)})")
        if k == "bin" and (n[1] in SHIFT or n[1] == "**"):
            op = n[1]
            a = self.hx(n[2], sc, W, sgn)
            b, lb, sb = self.hself(n[3], sc)
            if op in ("<<", "<<<"):
                return self.hfold(f"q_shl({a}, {b}, {W})")
            if op == ">>" or (op == ">>>" and not sgn):
                return self.hfold(f"q_shr({a}, {b}, {W})")
            if op == ">>>":
                return self.hfold(f"q_sra({a}, {b}, {W})")
            return self.hfold(f"q_pow({a}, {b}, {W}, {bool(sgn)})")
        if k == "tern":
            c, _, _ = self.hself(n[1], sc)
            a, b = self.hx(n[2], sc, W, sgn), self.hx(n[3], sc, W, sgn)
            return self.hfold(f"q_tern({c}, {a}, {b})")
        L, S = self.sz(n, sc)
        return self.hext(self.h0(n, sc, L, S), L, S, W, sgn)

    def h0(self, n, sc, L, S):
        k = n[0]
        if k == "id":
            s = self.lookup(n[1], sc)
            if isinstance(s, Const):
                return f"({s.value}, 0)"
            if isinstance(s, Func):
                raise VErr("function used as a value")
            if s.n is not None:
                raise VErr("array used without an index")
            if s.store is None:
                return f"(E[{s.slot}], X[{s.slot}])"
            return s.store
        if k == "sel":
            return self.hsel(n, sc)
        if k == "psel":
            a, b = self.cv(n[2], sc), self.cv(n[3], sc)
            base, lb, pos = self.hbase(n[1], sc)
            pa, pb = pos(a), pos(b)
            lo, w = min(pa, pb), abs(pa - pb) + 1
            return self.hfold(f"q_ps({base}, {lo}, {w}, {lb})")
        if k == "ipsel":
            w = self.cv(n[3], sc)
            base, lb, pos = self.hbase(n[1], sc)
            st = self.hidx(n[2], sc)
            desc = pos(1) > pos(0)
            t = self.nt()
            if n[4] == "+":
                lo = f"{t} + {pos(0)}" if desc else f"{pos(0)} - ({t} + {w - 1})"
            else:
                lo = f"{t} - {w - 1} + {pos(0)}" if desc else f"{pos(0)} - {t}"
            return f"q_ps({base}, (None if ({t} := {st}) is None else {lo}), {w}, {lb})"
        if k == "cat":
            acc, accw = None, 0
            for x in reversed(n[1]):
                c, lx, _ = self.hself(x, sc)
                acc = c if acc is None else f"q_cat({c}, {acc}, {accw})"
                accw += lx
            return self.hfold(acc)
        if k == "rep":
            cnt = self.cv(n[1], sc)
            inner, li, _ = self.hself(("cat", n[2]), sc)
            if cnt <= 0:
                return "(0, 0)"
            mul = sum(1 << (i * li) for i in range(cnt))
            return self.hfold(f"q_rep({inner}, {mul})")
        if k == "un":
            op = n[1]
            a, la, _ = self.hself(n[2], sc)
            code = {"!": f"q_lnot({a})", "&": f"q_rand({a}, {mask(la)})", "~&": f"q_inv1(q_rand({a}, {mask(la)}))",
                    "|": f"q_ror({a})", "~|": f"q_inv1(q_ror({a}))", "^": f"q_rxor({a})", "~^": f"q_inv1(q_rxor({a}))",
                    "^~": f"q_inv1(q_rxor({a}))"}.get(op)
            if code is None:
                raise VErr(f"unary {op}")
            return self.hfold(code)
        if k == "bin":
            op = n[1]
            if op in CMP:
                (la, sa), (lb, sb) = self.sz(n[2], sc), self.sz(n[3], sc)
                wc, scmp = max(la, lb), sa and sb
                a, b = self.hx(n[2], sc, wc, scmp), self.hx(n[3], sc, wc, scmp)
                if op in QCMP:
                    return self.hfold(f"{QCMP[op]}({a}, {b}, {(1 << (wc - 1)) if scmp else 0})")
                return self.hfold(f"{ {'==': 'q_eq', '!=': 'q_ne', '===': 'q_ceq', '!==': 'q_cne'}[op] }({a}, {b})")
            if op in ("&&", "||"):
                a, _, _ = self.hself(n[2], sc)
                b, _, _ = self.hself(n[3], sc)
                return self.hfold(f"{'q_land' if op == '&&' else 'q_lor'}({a}, {b})")
            raise VErr(f"binary {op}")
        if k == "call":
            f = n[1]
            if f in ("$signed", "$unsigned"):
                return self.hself(n[2][0], sc)[0]
            if f == "$clog2":
                v = self.cv(n[2][0], sc)
                return f"({max(0, (v - 1).bit_length())}, 0)"
            if f == "$bits":
                return f"({self.sz(n[2][0], sc)[0]}, 0)"
            if f == "$countones":
                return f"q_cnt1({self.hself(n[2][0], sc)[0]})"
            if f in ("$onehot", "$onehot0"):
                raise VErr(f)
            fn = self.lookup(f, sc)
            if not isinstance(fn, Func):
                raise VErr(f"call of {f}")
            self._func(fn)
            args = []
            for (wf, sf), a in zip(fn.args, n[2]):
                la, sa = self.sz(a, sc)
                c = self.hx(a, sc, max(wf, la), sa)
                args.append(f"q_tr({c}, {mask(wf)})" if la > wf else c)
            return f"G_{fn.pyname}(E, X{''.join(', ' + a for a in args)})"
        if k == "cast":
            la, sa = self.sz(n[2], sc)
            if n[1][0] == "type" and n[1][1] in ("signed", "unsigned"):
                return self.hx(n[2], sc, la, sa)
            return self.hx(n[2], sc, max(L, la), sa) if la <= L else f"q_tr({self.hx(n[2], sc, la, sa)}, {mask(L)})"
        raise VErr(f"expression {k}")

    def hbase(self, b, sc):
        if b[0] == "id":
            s = self.lookup(b[1], sc)
            if isinstance(s, Const):
                return f"({s.value}, 0)", s.width, (lambda i: i)
            if isinstance(s, Sig) and s.n is None:
                return (f"(E[{s.slot}], X[{s.slot}])" if s.store is None else s.store), s.width, s.pos
            raise VErr("slice of an array")
        if b[0] == "sel" and b[1][0] == "id":
            s = self.lookup(b[1][1], sc)
            if isinstance(s, Sig) and s.n is not None:
                return self.hsel(b, sc), s.width, s.pos
        c, lb, _ = self.hself(b, sc)
        return c, lb, (lambda i: i)

    def hsel(self, n, sc):
        b = n[1]
        if b[0] == "id":
            s = self.lookup(b[1], sc)
            if isinstance(s, Sig) and s.n is not None:
                j = self.hidx(n[2], sc)
                if INTRE.fullmatch(j):
                    off = int(j) - s.alo
                    if 0 <= off < s.n:
                        return f"(E[{s.slot + off}], X[{s.slot + off}])"
                    return f"(0, {mask(s.width)})"
                return f"q_arr(E, X, {s.slot}, {j}, {s.alo}, {s.n}, {mask(s.width)})"
        base, lb, pos = self.hbase(b, sc)
        j = self.hidx(n[2], sc)
        if INTRE.fullmatch(j):
            return self.hfold(f"q_ps({base}, {pos(int(j))}, 1, {lb})")
        return f"q_ps({base}, q_pos({j}, {pos(0)}, {pos(1) > pos(0)}), 1, {lb})"

    # ---------- functions
    def _func(self, f):
        if f.done:
            return
        if f.args is not None:
            raise VErr("recursive function")
        _, name, d, args, decls, body = f.ast
        sc = f.scope
        f.args = []
        save = (self.cur, self.lscope)
        self.lscope = {}
        self._begin("func")
        widths = [f.width]

        def local(nm, dd, dims=()):
            if dims:
                raise VErr("array inside a function")
            s = Sig()
            if dd["rng"] is not None:
                s.left, s.right = self.cv(dd["rng"][0], sc), self.cv(dd["rng"][1], sc)
            elif dd["intw"]:
                s.left, s.right = dd["intw"] - 1, 0
            else:
                s.left = s.right = 0
            s.width, s.signed, s.name, s.n, s.alo, s.kind, s.slot, s.local = abs(s.left - s.right) + 1, dd["signed"], nm, None, None, "reg", -1, True
            s.store = f"L[{len(widths)}]"
            widths.append(s.width)
            self.lscope[nm] = s
            return s

        ret = Sig()
        ret.width, ret.signed, ret.left, ret.right, ret.name, ret.n, ret.alo, ret.kind, ret.slot, ret.local = f.width, f.signed, f.width - 1, 0, name, None, None, "reg", -1, True
        ret.store = "L[0]"
        self.lscope[name] = ret
        self.lscope["$ret"] = ret
        params = []
        for an, ad in args:
            s = local(an, ad)
            f.args.append((s.width, s.signed))
            params.append(s.store)
        for dcl in decls:
            for nm, dims, init in dcl[2]:
                local(nm, dcl[1], dims)
        nfixed = len(widths)
        lines = self.gs(body, sc, 1, loc_alloc=local)
        c = self._end()
        if any(s >= 0 for s in c["writes"] | c["nb"]):
            raise VErr("function writes a module signal")
        f.reads = set(c["reads"])
        # the four-state version must give the locals of inner blocks the same places
        again = iter(widths[nfixed:])
        widths2 = list(widths)

        def local2(nm, dd, dims=()):
            s = Sig()
            s.width = next(again)
            s.signed, s.name, s.n, s.alo, s.kind, s.slot, s.local, s.left, s.right = dd["signed"], nm, None, None, "reg", -1, True, s.width - 1, 0
            if dd["rng"] is not None:
                s.left, s.right = self.cv(dd["rng"][0], sc), self.cv(dd["rng"][1], sc)
            s.store = f"L[{len(widths2)}]"
            widths2.append(s.width)
            self.lscope[nm] = s
            return s

        del widths2[nfixed:]
        slow = self.hs(body, sc, 1, loc_alloc=local2)
        na = len(params)
        self.src.append(f"def F_{f.pyname}(E{''.join(', a%d' % i for i in range(na))}):")
        self.src += [f"    L = [0] * {len(widths)}"] + [f"    {p} = a{i}" for i, p in enumerate(params)] + lines + ["    return L[0]"]
        self.src.append(f"def G_{f.pyname}(E, X{''.join(', a%d' % i for i in range(na))}):")
        self.src += [f"    L = [{', '.join('(0, %d)' % mask(w) for w in widths)}]"] + [f"    {p} = a{i}" for i, p in enumerate(params)] + slow + ["    return L[0]"]
        f.done = True
        self.cur, self.lscope = save

    # ---------- statements
    def lsize(self, lhs, sc):
        if lhs[0] == "cat":
            return sum(self.lsize(x, sc) for x in lhs[1])
        return self.sz(lhs, sc)[0]

    def gassign(self, lhs, rhs, sc, nb, ind):
        ll = self.lsize(lhs, sc)
        lr, sr = self.sz(rhs, sc)
        W = max(ll, lr)
        val = self.gx(rhs, sc, W, sr)
        if W > ll:
            val = self.fold(f"({val} & {mask(ll)})")
        return self.gstore(lhs, val, ll, sc, nb, ind)

    def hassign(self, lhs, rhs, sc, nb, ind):
        ll = self.lsize(lhs, sc)
        lr, sr = self.sz(rhs, sc)
        W = max(ll, lr)
        val = self.hx(rhs, sc, W, sr)
        if W > ll:
            val = self.hfold(f"q_tr({val}, {mask(ll)})")
        return self.hstore(lhs, val, ll, sc, nb, ind)

    def gstore(self, lhs, val, ll, sc, nb, ind):
        """Lines that store val (ll bits wide, already masked) into the lvalue."""
        p = "    " * ind
        k = lhs[0]
        if k == "cat":
            t = self.nt()
            lines = [f"{p}{t} = {val}"]
            sh = ll
            for x in lhs[1]:
                lx = self.lsize(x, sc)
                sh -= lx
                lines += self.gstore(x, f"(({t} >> {sh}) & {mask(lx)})", lx, sc, nb, ind)
            return lines
        if k == "id":
            s = self.lookup(lhs[1], sc)
            if not isinstance(s, Sig):
                raise VErr("assignment to a constant")
            if s.n is not None:
                raise VErr("assignment to a whole array")
            if s.store is not None:
                return [f"{p}{s.store} = {val}"]
            self._write(s.slot, nb=nb)
            if nb:
                return [f"{p}N.append(({s.slot}, -1, 0, {val}, 0))"]
            return [f"{p}E[{s.slot}] = {val}"]
        if k == "sel":
            b = lhs[1]
            if b[0] == "id":
                s = self.lookup(b[1], sc)
                if isinstance(s, Sig) and s.n is not None:  # array element
                    j = self.gidx(lhs[2], sc)
                    if INTRE.fullmatch(j):
                        off = int(j) - s.alo
                        if not 0 <= off < s.n:
                            return [f"{p}pass"]
                        self._write(s.slot + off, nb=nb)
                        return [f"{p}N.append(({s.slot + off}, -1, 0, {val}, 0))" if nb else f"{p}E[{s.slot + off}] = {val}"]
                    self._write(s.slot, s.n, whole=False, nb=nb)
                    t = self.nt()
                    return [f"{p}{t} = ({j}) - {s.alo}", f"{p}if 0 <= {t} < {s.n}:",
                            f"{p}    N.append(({s.slot} + {t}, -1, 0, {val}, 0))" if nb else f"{p}    E[{s.slot} + {t}] = {val}"]
            tgt, lb, pos, slot = self.ltarget(b, sc, nb)
            j = self.gidx(lhs[2], sc)
            if INTRE.fullmatch(j):
                pp = pos(int(j))
                if not 0 <= pp < lb:
                    return [f"{p}pass"]
                return self.gbits(tgt, slot, str(pp), 1, val, nb, p)
            t = self.nt()
            pe = f"({j}) + {pos(0)}" if pos(1) > pos(0) else f"{pos(0)} - ({j})"
            return [f"{p}{t} = {pe}", f"{p}if 0 <= {t} < {lb}:"] + self.gbits(tgt, slot, t, 1, val, nb, p + "    ")
        if k == "psel":
            tgt, lb, pos, slot = self.ltarget(lhs[1], sc, nb)
            a, b = self.cv(lhs[2], sc), self.cv(lhs[3], sc)
            pa, pb = pos(a), pos(b)
            lo, w = min(pa, pb), abs(pa - pb) + 1
            if lo < 0 or lo + w > lb:
                raise VErr("part select out of range on the left")
            return self.gbits(tgt, slot, str(lo), w, val, nb, p)
        if k == "ipsel":
            tgt, lb, pos, slot = self.ltarget(lhs[1], sc, nb)
            w = self.cv(lhs[3], sc)
            st = self.gidx(lhs[2], sc)
            desc = pos(1) > pos(0)
            if lhs[4] == "+":
                lo = f"({st}) + {pos(0)}" if desc else f"{pos(0)} - (({st}) + {w - 1})"
            else:
                lo = f"({st}) - {w - 1} + {pos(0)}" if desc else f"{pos(0)} - ({st})"
            t = self.nt()
            return [f"{p}{t} = {lo}", f"{p}if 0 <= {t} and {t} + {w} <= {lb}:"] + self.gbits(tgt, slot, t, w, val, nb, p + "    ")
        raise VErr(f"lvalue {k}")

    def ltarget(self, b, sc, nb, track=True):
        """(store code, width, position function, slot code or None) of a vector being partly assigned."""
        if b[0] == "id":
            s = self.lookup(b[1], sc)
            if not isinstance(s, Sig) or s.n is not None:
                raise VErr("bad partial assignment")
            if s.store is not None:
                return s.store, s.width, s.pos, None
            if track:
                self._write(s.slot, whole=False, nb=nb)
            return f"E[{s.slot}]", s.width, s.pos, str(s.slot)
        if b[0] == "sel" and b[1][0] == "id":
            s = self.lookup(b[1][1], sc)
            if isinstance(s, Sig) and s.n is not None:
                j = self.gidx(b[2], sc)
                if not INTRE.fullmatch(j):
                    raise VErr("variable array index with a bit select on the left")
                off = int(j) - s.alo
                if not 0 <= off < s.n:
                    raise VErr("array index out of range on the left")
                if track:
                    self._write(s.slot + off, whole=False, nb=nb)
                return f"E[{s.slot + off}]", s.width, s.pos, str(s.slot + off)
        raise VErr("lvalue base")

    def gbits(self, tgt, slot, lo, w, val, nb, p):
        m = mask(w)
        if nb:
            if slot is None:
                raise VErr("nonblocking assignment to a local")
            return [f"{p}N.append(({slot}, {lo}, {m}, {val}, 0))"]
        return [f"{p}{tgt} = ({tgt} & ~({m} << {lo})) | (({val}) << {lo})"]

    def hstore(self, lhs, val, ll, sc, nb, ind):
        p = "    " * ind
        k = lhs[0]
        if k == "cat":
            t = self.nt()
            lines = [f"{p}{t} = {val}"]
            sh = ll
            for x in lhs[1]:
                lx = self.lsize(x, sc)
                sh -= lx
                lines += self.hstore(x, f"q_ps({t}, {sh}, {lx}, {ll})", lx, sc, nb, ind)
            return lines
        if k == "id":
            s = self.lookup(lhs[1], sc)
            if not isinstance(s, Sig) or s.n is not None:
                raise VErr("bad assignment target")
            if s.store is not None:
                return [f"{p}{s.store} = {val}"]
            if nb:
                return [f"{p}N.append(({s.slot}, -1, 0) + {val})"]
            return [f"{p}E[{s.slot}], X[{s.slot}] = {val}"]
        if k == "sel":
            b = lhs[1]
            if b[0] == "id":
                s = self.lookup(b[1], sc)
                if isinstance(s, Sig) and s.n is not None:
                    j = self.hidx(lhs[2], sc)
                    if INTRE.fullmatch(j):
                        off = int(j) - s.alo
                        if not 0 <= off < s.n:
                            return [f"{p}pass"]
                        return [f"{p}N.append(({s.slot + off}, -1, 0) + {val})" if nb else f"{p}E[{s.slot + off}], X[{s.slot + off}] = {val}"]
                    t = self.nt()
                    return [f"{p}{t} = {j}", f"{p}if {t} is not None and 0 <= {t} - {s.alo} < {s.n}:",
                            f"{p}    N.append(({s.slot} + {t} - {s.alo}, -1, 0) + {val})" if nb else
                            f"{p}    E[{s.slot} + {t} - {s.alo}], X[{s.slot} + {t} - {s.alo}] = {val}"]
            tgt, lb, pos, slot = self.ltarget(b, sc, nb, track=False)
            j = self.hidx(lhs[2], sc)
            t = self.nt()
            return [f"{p}{t} = q_pos({j}, {pos(0)}, {pos(1) > pos(0)})", f"{p}if {t} is not None and 0 <= {t} < {lb}:"] + \
                self.hbits(tgt, slot, t, 1, val, nb, p + "    ")
        if k == "psel":
            tgt, lb, pos, slot = self.ltarget(lhs[1], sc, nb, track=False)
            a, b = self.cv(lhs[2], sc), self.cv(lhs[3], sc)
            pa, pb = pos(a), pos(b)
            lo, w = min(pa, pb), abs(pa - pb) + 1
            return self.hbits(tgt, slot, str(lo), w, val, nb, p)
        if k == "ipsel":
            tgt, lb, pos, slot = self.ltarget(lhs[1], sc, nb, track=False)
            w = self.cv(lhs[3], sc)
            st = self.hidx(lhs[2], sc)
            desc = pos(1) > pos(0)
            t = self.nt()
            if lhs[4] == "+":
                lo = f"{t} + {pos(0)}" if desc else f"{pos(0)} - ({t} + {w - 1})"
            else:
                lo = f"{t} - {w - 1} + {pos(0)}" if desc else f"{pos(0)} - {t}"
            return [f"{p}{t} = {st}", f"{p}if {t} is not None:", f"{p}    {t} = {lo}", f"{p}    if 0 <= {t} and {t} + {w} <= {lb}:"] + \
                self.hbits(tgt, slot, t, w, val, nb, p + "        ")
        raise VErr(f"lvalue {k}")

    def hbits(self, tgt, slot, lo, w, val, nb, p):
        m = mask(w)
        if nb:
            if slot is None:
                raise VErr("nonblocking assignment to a local")
            return [f"{p}N.append(({slot}, {lo}, {m}) + {val})"]
        if slot is None:
            return [f"{p}{tgt} = q_ins({tgt}, {lo}, {m}, {val})"]
        return [f"{p}q_set(E, X, {slot}, {lo}, {m}, {val})"]

    def gs(self, st, sc, ind, loc_alloc=None):
        p = "    " * ind
        k = st[0]
        if k == "null":
            return [f"{p}pass"]
        if k == "block":
            sub = sc
            if st[2]:
                sub = Scope(sc)
                for dcl in st[2]:
                    if dcl[0] == "param":
                        self._param(dcl, sub)
                        continue
                    for nm, dims, init in dcl[2]:
                        if init is not None:
                            raise VErr("initialised local")
                        if loc_alloc is not None:
                            loc_alloc(nm, dcl[1], dims)
                        else:
                            self._declare(nm, dcl[1], dims, sub, (st[1] or "blk") + ".", local=True)
                self.blockscopes[id(st)] = sub
            lines = []
            for x in st[3]:
                lines += self.gs(x, sub, ind, loc_alloc)
            return lines or [f"{p}pass"]
        if k == "assign":
            return self.gassign(st[2], st[3], sc, st[1] == "<=", ind)
        if k == "if":
            c, _, _ = self.gself(st[1], sc)
            lines = [f"{p}if {c}:"] + self.gs(st[2], sc, ind + 1, loc_alloc)
            if st[3] is not None:
                lines += [f"{p}else:"] + self.gs(st[3], sc, ind + 1, loc_alloc)
            return lines
        if k == "case":
            _, kind, sel, items = st
            sizes = [self.sz(sel, sc)] + [self.sz(l, sc) for labs, _ in items if labs for l in labs]
            wc, scs = max(s[0] for s in sizes), all(s[1] for s in sizes)
            t = self.nt()
            lines = [f"{p}{t} = {self.gx(sel, sc, wc, scs)}"]
            first, default = True, None
            for labs, body in items:
                if labs is None:
                    default = body
                    continue
                conds = []
                for l in labs:
                    if l[0] == "num" and (l[4] or l[5]):
                        wild = (l[5] if kind == "casez" else (l[4] | l[5]) if kind == "casex" else 0)
                        care = mask(wc) & ~wild
                        if kind == "case" or (kind == "casez" and l[4]):
                            conds.append("False")  # an x in a label never matches a known value
                            continue
                        conds.append(f"({t} & {care}) == {l[3] & care}")
                    else:
                        conds.append(f"{t} == {self.gx(l, sc, wc, scs)}")
                lines.append(f"{p}{'if' if first else 'elif'} {' or '.join(conds)}:")
                lines += self.gs(body, sc, ind + 1, loc_alloc)
                first = False
            if default is not None:
                if first:
                    lines += self.gs(default, sc, ind, loc_alloc)
                else:
                    lines += [f"{p}else:"] + self.gs(default, sc, ind + 1, loc_alloc)
            return lines
        if k == "for":
            _, init, cond, step, body, decl = st
            sub = sc
            if decl is not None:
                sub = Scope(sc)
                nm = decl[2][0][0]
                if loc_alloc is not None:
                    loc_alloc(nm, decl[1])
                else:
                    self._declare(nm, decl[1], [], sub, "for.", local=True)
                self.blockscopes[id(st)] = sub
            t = self.nt()
            lines = self.gs(init, sub, ind, loc_alloc)
            c, _, _ = self.gself(cond, sub)
            lines += [f"{p}{t} = 0", f"{p}while {c}:"]
            lines += self.gs(body, sub, ind + 1, loc_alloc) + self.gs(step, sub, ind + 1, loc_alloc)
            lines += [f"{p}    {t} += 1", f"{p}    if {t} > 200000: _loop()"]
            return lines
        if k == "while":
            t = self.nt()
            c, _, _ = self.gself(st[1], sc)
            return [f"{p}{t} = 0", f"{p}while {c}:"] + self.gs(st[2], sc, ind + 1, loc_alloc) + \
                   [f"{p}    {t} += 1", f"{p}    if {t} > 200000: _loop()"]
        if k == "repeat":
            c, _, _ = self.gself(st[1], sc)
            t = self.nt()
            return [f"{p}for {t} in range({c}):"] + self.gs(st[2], sc, ind + 1, loc_alloc)
        if k == "return":
            if loc_alloc is None:
                raise VErr("return outside a function")
            lines = []
            if st[1] is not None:
                ret = self.lscope["$ret"]
                lr, sr = self.sz(st[1], sc)
                v = self.gx(st[1], sc, max(ret.width, lr), sr)
                lines.append(f"{p}L[0] = ({v} & {mask(ret.width)})")
            return lines + [f"{p}return L[0]"]
        raise VErr(f"statement {k}")

    def hs(self, st, sc, ind, loc_alloc=None):
        p = "    " * ind
        k = st[0]
        if k == "null":
            return [f"{p}pass"]
        if k == "block":
            sub = sc
            if st[2]:
                if loc_alloc is not None:
                    sub = Scope(sc)
                    for dcl in st[2]:
                        if dcl[0] == "param":
                            self._param(dcl, sub)
                            continue
                        for nm, dims, init in dcl[2]:
                            loc_alloc(nm, dcl[1], dims)
                elif id(st) in self.blockscopes:
                    sub = self.blockscopes[id(st)]
                else:  # an initial block: its locals are declared here
                    sub = Scope(sc)
                    for dcl in st[2]:
                        if dcl[0] == "param":
                            self._param(dcl, sub)
                            continue
                        for nm, dims, init in dcl[2]:
                            self._declare(nm, dcl[1], dims, sub, (st[1] or "blk") + ".", local=True)
            lines = []
            for x in st[3]:
                lines += self.hs(x, sub, ind, loc_alloc)
            return lines or [f"{p}pass"]
        if k == "assign":
            return self.hassign(st[2], st[3], sc, st[1] == "<=", ind)
        if k == "if":
            c, _, _ = self.hself(st[1], sc)
            lines = [f"{p}if q_true({c}):"] + self.hs(st[2], sc, ind + 1, loc_alloc)
            if st[3] is not None:
                lines += [f"{p}else:"] + self.hs(st[3], sc, ind + 1, loc_alloc)
            return lines
        if k == "case":
            _, kind, sel, items = st
            sizes = [self.sz(sel, sc)] + [self.sz(l, sc) for labs, _ in items if labs for l in labs]
            wc, scs = max(s[0] for s in sizes), all(s[1] for s in sizes)
            M = mask(wc)
            t = self.nt()
            lines = [f"{p}{t} = {self.hx(sel, sc, wc, scs)}"]
            first, default = True, None
            for labs, body in items:
                if labs is None:
                    default = body
                    continue
                conds = []
                for l in labs:
                    if kind != "case" and l[0] == "num":
                        v, lx, lz = l[3] & M, l[4] & M, l[5] & M
                        if kind == "casez":
                            conds.append(f"q_cz({t}, {v}, {lx}, {M & ~lz})")
                        else:
                            conds.append(f"q_cx({t}, {v}, {M & ~(lx | lz)})")
                    elif kind == "casex":
                        conds.append(f"q_cx({t}, ({self.hx(l, sc, wc, scs)})[0], {M})")
                    else:
                        conds.append(f"{t} == {self.hx(l, sc, wc, scs)}")
                lines.append(f"{p}{'if' if first else 'elif'} {' or '.join(conds)}:")
                lines += self.hs(body, sc, ind + 1, loc_alloc)
                first = False
            if default is not None:
                if first:
                    lines += self.hs(default, sc, ind, loc_alloc)
                else:
                    lines += [f"{p}else:"] + self.hs(default, sc, ind + 1, loc_alloc)
            return lines
        if k == "for":
            _, init, cond, step, body, decl = st
            sub = sc
            if decl is not None:
                if loc_alloc is not None:
                    sub = Scope(sc)
                    loc_alloc(decl[2][0][0], decl[1])
                elif id(st) in self.blockscopes:
                    sub = self.blockscopes[id(st)]
                else:
                    sub = Scope(sc)
                    self._declare(decl[2][0][0], decl[1], [], sub, "for.", local=True)
            t = self.nt()
            lines = self.hs(init, sub, ind, loc_alloc)
            c, _, _ = self.hself(cond, sub)
            lines += [f"{p}{t} = 0", f"{p}while q_true({c}):"]
            lines += self.hs(body, sub, ind + 1, loc_alloc) + self.hs(step, sub, ind + 1, loc_alloc)
            lines += [f"{p}    {t} += 1", f"{p}    if {t} > 200000: _loop()"]
            return lines
        if k == "while":
            t = self.nt()
            c, _, _ = self.hself(st[1], sc)
            return [f"{p}{t} = 0", f"{p}while q_true({c}):"] + self.hs(st[2], sc, ind + 1, loc_alloc) + \
                   [f"{p}    {t} += 1", f"{p}    if {t} > 200000: _loop()"]
        if k == "repeat":
            c, L, S = self.hself(st[1], sc)
            t = self.nt()
            return [f"{p}for {t} in range(q_int({c}, {L}, False) or 0):"] + self.hs(st[2], sc, ind + 1, loc_alloc)
        if k == "return":
            if loc_alloc is None:
                raise VErr("return outside a function")
            lines = []
            if st[1] is not None:
                ret = self.lscope["$ret"]
                lr, sr = self.sz(st[1], sc)
                v = self.hx(st[1], sc, max(ret.width, lr), sr)
                lines.append(f"{p}L[0] = q_tr({v}, {mask(ret.width)})")
            return lines + [f"{p}return L[0]"]
        raise VErr(f"statement {k}")


class Run:
    """A running copy of a block."""
    __slots__ = ("b", "E", "X", "dirty", "N", "prev", "nx")

    def __init__(self, b):
        self.b = b
        E = self.E = [0] * b.nslots
        X = self.X = list(b.xinit)
        self.N = []
        self.dirty = [False] * len(b.comb)
        self.nx = 1
        b.INIT_D(E, X, self.N)       # declaration initialisers: no events
        self.apply_nba()
        self.dirty = list(b.dirty0)  # continuous assignments and always_comb run once at time 0
        before = (list(E), list(X))
        b.INIT_I(E, X, self.N)       # initial blocks: their assignments are events
        self.apply_nba()
        for s in range(b.nslots):
            if E[s] != before[0][s] or X[s] != before[1][s]:
                for q in b.readers[s]:
                    self.dirty[q] = True
        self.prev = [2] * len(b.watch)
        self.count()

    def count(self):
        X, rel = self.X, self.b.relevant
        self.nx = sum(1 for s in range(1, len(X)) if X[s] and rel[s])

    def poke(self, slot, v):
        """v is (value, unknown mask)."""
        E, X = self.E, self.X
        if E[slot] != v[0] or X[slot] != v[1]:
            if self.b.relevant[slot]:
                self.nx += (v[1] != 0) - (X[slot] != 0)
            E[slot], X[slot] = v
            dirty = self.dirty
            for q in self.b.readers[slot]:
                dirty[q] = True

    def apply_nba(self):
        E, X, N, readers, dirty, rel = self.E, self.X, self.N, self.b.readers, self.dirty, self.b.relevant
        for s, lo, m, v, x in N:
            if lo >= 0:
                v = (E[s] & ~(m << lo)) | (v << lo)
                x = (X[s] & ~(m << lo)) | (x << lo)
            if E[s] != v or X[s] != x:
                if rel[s]:
                    self.nx += (x != 0) - (X[s] != 0)
                E[s], X[s] = v, x
                for q in readers[s]:
                    dirty[q] = True
        del N[:]

    def _run(self, fast, slow, wr):
        """Run one process. Returns the written slots that changed."""
        E, X, N = self.E, self.X, self.N
        old = [E[s] for s in wr]
        if self.nx == 0:
            n0 = len(N)
            try:
                fast(E, N)
                return [s for s, o in zip(wr, old) if E[s] != o]
            except XS:
                for s, o in zip(wr, old):
                    E[s] = o
                del N[n0:]
        oldx = [X[s] for s in wr]
        slow(E, X, N)
        rel = self.b.relevant
        ch = []
        for k, s in enumerate(wr):
            if X[s] != oldx[k]:
                if rel[s]:
                    self.nx += (X[s] != 0) - (oldx[k] != 0)
                ch.append(s)
            elif E[s] != old[k]:
                ch.append(s)
        return ch

    def settle(self):
        b, dirty, N = self.b, self.dirty, self.N
        fns, slows, wrs, readers = b.comb_fn, b.comb_slow, b.comb_wr, b.readers
        for _ in range(300):
            for p in b.order:
                if dirty[p]:
                    dirty[p] = False
                    for s in self._run(fns[p], slows[p], wrs[p]):
                        for q in readers[s]:
                            if q != p:
                                dirty[q] = True
                    if N:
                        self.apply_nba()
            if True not in dirty:
                return
        raise RuntimeError("combinational logic does not settle")

    def state(self, i):
        (slot, bit), _ = self.b.watch[i]
        return 2 if (self.X[slot] >> bit) & 1 else (self.E[slot] >> bit) & 1

    def fire(self):
        b = self.b
        for _ in range(30):
            trig = set()
            prev = self.prev
            for i, (_, users) in enumerate(b.watch):
                cur = self.state(i)
                pv = prev[i]
                if pv != cur:
                    prev[i] = cur
                    for pidx, edge in users:
                        if edge == "pos":
                            if (pv == 0 and cur != 0) or (pv == 2 and cur == 1):
                                trig.add(pidx)
                        elif (pv == 1 and cur != 1) or (pv == 2 and cur == 0):
                            trig.add(pidx)
            if not trig:
                return
            for pidx in sorted(trig):
                for s in self._run(b.edge_fn[pidx], b.edge_slow[pidx], b.edge_bw[pidx]):
                    for q in b.readers[s]:
                        self.dirty[q] = True
            self.apply_nba()
            self.settle()
        raise RuntimeError("edge processes do not settle")

    def start(self, first, rest):
        """Time 0. The clock comes from an initialised variable (no event), the other inputs from an initial block."""
        for slot, v in first:
            self.poke(slot, v)
        slots = {slot for slot, _ in first}
        for i, ((slot, bit), _) in enumerate(self.b.watch):
            if slot in slots:
                self.prev[i] = self.state(i)
        for slot, v in rest:
            self.poke(slot, v)
        self.settle()
        self.fire()

    def step(self, first, rest):
        """first: the ports that follow the clock, set before the edge processes run. rest: the other ports."""
        if first:
            for slot, v in first:
                self.poke(slot, v)
            self.settle()
            self.fire()
        for slot, v in rest:
            self.poke(slot, v)
        self.settle()
        self.fire()


class Rnd:
    """Icarus Verilog's $random (seed 0)."""

    def __init__(self):
        self.seed = 0

    def next(self):
        old = self.seed or 259341593
        new = (69069 * old + 1) & 0xFFFFFFFF
        self.seed = new
        c = 1.0 + (new >> 9) * 0.00000011920928955078125
        c = c + (c * 0.00000011920928955078125)
        r = (4294967296.0 * (c - 1.0)) + -2147483648.0
        i = int(r) if r >= 0 else -int(-(r - 1))
        i = max(-2147483648, min(i, 2147483647))
        return i & 0xFFFFFFFF


class Stim:
    """The testbench's stimulus, read from tb.sv."""

    def __init__(self, tb):
        self.widths = {n: (int(h) + 1 if h else 1) for h, n in re.findall(r"^\s*logic\s+(?:\[(\d+):0\]\s+)?(\w+);", tb, re.M)}
        m = re.search(r"repeat \((\d+)\) begin\n\s*@\(negedge clk\);\n\s*#1;\n(.*?)\n\s*end\n", tb, re.S)
        if not m:
            raise VErr("stimulus not recognised")
        self.cycles = int(m.group(1))
        self.plan = []
        for l in m.group(2).split("\n"):
            n, e = [x.strip() for x in l.strip().rstrip(";").split("=", 1)]
            if n == "reset":
                if e.replace(" ", "") != "($random&255)==0":
                    raise VErr("reset stimulus not recognised")
                self.plan.append((n, -1))
            else:
                if not re.fullmatch(r"\$random|\{\$random(, \$random)*\}", e):
                    raise VErr("stimulus not recognised")
                self.plan.append((n, e.count("$random")))
        self.inputs = [n for n, _ in self.plan if n != "reset"]
        if not re.search(r"repeat \(3\) @\(negedge clk\);\n\s*#1 reset = 0;", tb):
            raise VErr("reset sequence not recognised")
        self.outputs = [(n, int(h) + 1 if h else 1) for h, n in re.findall(r"^\s*wire\s+(?:\[(\d+):0\]\s+)?(\w+);", tb, re.M)]
        self.rnd = Rnd()
        self.vals = []

    def at(self, k):
        """Inputs set in iteration k (time 41 + 10k)."""
        while len(self.vals) <= k:
            v = {}
            for n, c in self.plan:
                if c < 0:
                    v[n] = 1 if (self.rnd.next() & 255) == 0 else 0
                else:
                    x = 0
                    for _ in range(c):
                        x = (x << 32) | self.rnd.next()
                    v[n] = x & mask(self.widths[n])
            self.vals.append(v)
        return self.vals[k]


class Design:
    """TopModule and its blocks."""

    def __init__(self, text, mods=None, blks=None):
        self.text = text
        self.mods = mods or parse(text)
        if "TopModule" not in self.mods:
            raise VErr("no TopModule")
        self.topb = top = Blk(self.mods["TopModule"], top=True)
        self.nT = top.nslots
        self.TX0 = [mask(w) for w in top.widths]
        self.tsig = {n: s for n, s in top.scope.d.items() if isinstance(s, Sig)}
        self.insts = []
        ns = dict(HNS)
        src = []
        clk = self.tsig.get("clk")
        for k, (it, sc) in enumerate(top.insts):
            _, modname, iname, conns = it
            if modname not in self.mods:
                raise VErr(f"unknown module {modname}")
            b = (blks or {}).get(modname) or Blk(self.mods[modname])
            pmap = {n: (d, s) for n, d, s in b.ports}
            first, rest, outs, reads, writes = [], [], [], set(), set()
            for pn, e in conns:
                if not isinstance(pn, str):
                    raise VErr("positional connection")
                if pn not in pmap:
                    raise VErr(f"unknown port {pn}")
                d, s = pmap[pn]
                if e is None:
                    continue
                if d == "input":
                    top._begin("conn")
                    le, se = top.sz(e, sc)
                    top.gx(e, sc, max(le, s.width), se)
                    c = top._end()
                    code = top.hx(e, sc, max(le, s.width), se)
                    fn = f"I_{k}_{pn}"
                    src.append(f"def {fn}(E, X):\n    return q_tr({code}, {mask(s.width)})")
                    is_clk = clk is not None and c["reads"] == {clk.slot}
                    (first if is_clk else rest).append((s.slot, fn))
                    reads |= c["reads"]
                else:
                    top._begin("conn")
                    top.gstore(e, "v", top.lsize(e, sc), sc, False, 1)
                    c = top._end()
                    lines = top.hstore(e, "v", top.lsize(e, sc), sc, False, 1)
                    fn = f"O_{k}_{pn}"
                    src.append(f"def {fn}(E, X, v):\n" + "\n".join(lines))
                    outs.append((s.slot, fn, mask(min(top.lsize(e, sc), s.width))))
                    writes |= c["writes"]
            self.insts.append(dict(name=iname, mod=modname, blk=b, first=first, rest=rest, outs=outs, reads=reads, writes=writes))
        exec("\n".join(src) + "\n", ns)
        for i in self.insts:
            i["first"] = [(s, ns[f]) for s, f in i["first"]]
            i["rest"] = [(s, ns[f]) for s, f in i["rest"]]
            i["outs"] = [(s, ns[f], m) for s, f, m in i["outs"]]
        n = len(self.insts)
        order, done = [], set()
        while len(order) < n:
            progress = False
            for k, i in enumerate(self.insts):
                if k in done:
                    continue
                if not any(i["reads"] & j["writes"] for m, j in enumerate(self.insts) if m not in done and m != k):
                    order.append(k)
                    done.add(k)
                    progress = True
            if not progress:
                raise VErr("blocks are wired in a loop")
        self.order = order
        self.down = {}
        for k in range(n):  # blocks that read block k's outputs, directly or not
            seen, todo = set(), [k]
            while todo:
                a = todo.pop()
                for m, j in enumerate(self.insts):
                    if m not in seen and m != k and self.insts[a]["writes"] & j["reads"]:
                        seen.add(m)
                        todo.append(m)
            self.down[k] = seen
        self.in_slots = {nm: s.slot for nm, d, s in top.ports if d == "input"}
        self.out_sigs = [(nm, s) for nm, d, s in top.ports if d == "output"]


def steps(stim, nsamples):
    """The events up to sample nsamples-1: (kind, values). Sample n is taken at time 5(n+1), before that edge."""
    out = [("init", dict({n: 0 for n in stim.inputs}, clk=0, reset=1))]
    sample_at = []  # index into the trace (state after step i) seen by sample n
    n = 0
    while n < nsamples:
        t = 5 * (n + 1)
        sample_at.append(len(out) - 1)
        if t % 10 == 5:
            out.append(("edge", {"clk": 1}))
        else:
            out.append(("edge", {"clk": 0}))
            m = t // 10
            if m == 3:
                out.append(("in", {"reset": 0}))
            elif m >= 4 and m - 4 < stim.cycles:
                out.append(("in", stim.at(m - 4)))
        n += 1
    return out, sample_at


def simulate(design, stim, nsamples, replace=None, base=None, stop=None):
    """Trace of the top-level signals after every step: a list of (values, unknown masks).
    replace: {instance index: Blk} simulates only that block's cone, taking everything else from the trace `base`.
    stop(step index, T, TX) may return True to end early."""
    sts, sample_at = steps(stim, nsamples)
    D = design
    cone = None
    if replace:
        cone = set()
        for k in replace:
            cone |= {k} | D.down[k]
    order = [k for k in D.order if cone is None or k in cone]
    runs = {k: Run((replace or {}).get(k) or D.insts[k]["blk"]) for k in order}
    T, TX = [0] * D.nT, list(D.TX0)
    trace = []
    ins = D.in_slots
    for si, (kind, vals) in enumerate(sts):
        if base is not None:
            T, TX = list(base[si][0]), list(base[si][1])
        else:
            for nm, v in vals.items():
                T[ins[nm]], TX[ins[nm]] = v, 0
        for k in order:
            i = D.insts[k]
            r = runs[k]
            if kind == "init":
                r.start([(slot, fn(T, TX)) for slot, fn in i["first"]], [(slot, fn(T, TX)) for slot, fn in i["rest"]])
            elif kind == "edge":
                r.step([(slot, fn(T, TX)) for slot, fn in i["first"]], [(slot, fn(T, TX)) for slot, fn in i["rest"]])
            else:
                r.step(None, [(slot, fn(T, TX)) for slot, fn in i["rest"]])
            E, X = r.E, r.X
            for slot, fn, m in i["outs"]:
                fn(T, TX, (E[slot] & m, X[slot] & m))
        trace.append((T, TX) if base is not None else (list(T), list(TX)))
        if stop is not None and stop(si, T, TX):
            break
    return trace, sample_at


def bits(v, x, w):
    return "".join("x" if (x >> i) & 1 else str((v >> i) & 1) for i in range(w - 1, -1, -1))


# ======== injector (inject.py)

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


def signals(toks):
    """Declared signals and their range text ('' for one bit), in declaration order. Arrays, parameters, integers,
    genvars, clocks and resets are left out."""
    sig = [t for t in toks if t[0] not in ("ws", "comment")]
    out, i = {}, 0
    while i < len(sig):
        if sig[i][1] not in ("input", "output", "inout", "wire", "reg", "logic"):
            i += 1
            continue
        i += 1
        while i < len(sig) and sig[i][1] in ("wire", "reg", "logic", "signed", "unsigned"):
            i += 1
        width = ""
        if i < len(sig) and sig[i][1] == "[":
            j = next(k for k in range(i, len(sig)) if sig[k][1] == "]")
            width = "".join(t[1] for t in sig[i:j + 1])
            i = j + 1
        while i < len(sig) and sig[i][0] == "id" and sig[i][1] not in DECL:
            name = sig[i][1]
            i += 1
            if i < len(sig) and sig[i][1] == "[":  # an array
                i = next(k for k in range(i, len(sig)) if sig[k][1] == "]") + 1
            elif not (RESET_RE.search(name) or name.lower() in ("clk", "clock")):
                out[name] = width
            if i < len(sig) and sig[i][1] == ",":
                i += 1
                continue
            break
    return out


def sites(text, seq=True, wrong_signal=False):
    toks = tokenize(text)
    sig = [i for i, t in enumerate(toks) if t[0] not in ("ws", "comment")]
    out = []
    declared = signals(toks) if wrong_signal else {}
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

    sens = set()  # tokens inside @( ... ), never a wrong-signal site
    for n, ti in enumerate(body):
        if toks[ti][1] == "@" and n + 1 < len(body) and toks[body[n + 1]][1] == "(":
            j = _match(toks, body[n + 1], "(", ")")
            sens.update(t for t in body[n:] if t <= j)

    # walk again to decide which '<=' are comparisons
    paren, assigned, target = 0, False, set()  # target: the names the current statement assigns to
    for n, ti in enumerate(body):
        kind, v, _ = toks[ti]
        prev = toks[body[n - 1]][1] if n else ";"
        if prev in (";", "begin", "end", "else") or (prev == ":" and paren == 0):
            assigned, target = False, set()
        if kind == "id" and not assigned and paren == 0:
            target.add(v)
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
        elif (kind == "id" and v in declared and (assigned or paren > 0) and ti not in sens and prev != "."
              and not (n + 1 < len(body) and toks[body[n + 1]][1] == "(")):
            others = [s for s, w in declared.items() if w == declared[v] and s != v and s not in target]
            if others:  # a signal that is read, replaced by another of the same width
                out.append(dict(tok=ti, op="SIG", new=others[ti % len(others)]))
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


# ======== search

# ---- the log
def parse_log(text):
    mm = []
    for l in text.split("\n"):
        m = re.match(r"Mismatch at time (\d+)\. Inputs (.*?)\. Got (.*?)\. Expected (.*?)\.$", l.strip())
        if m:
            f = lambda s: dict(x.split("=") for x in s.split(", "))
            mm.append(dict(time=int(m.group(1)), ins=f(m.group(2)), got=f(m.group(3)), exp=f(m.group(4))))
    hints = {}
    for n, c, t in re.findall(r"Hint: Output '(\w+)' has (\d+) mismatches\. First mismatch occurred at time (\d+)\.", text):
        hints[n] = (int(c), int(t))
    for n in re.findall(r"Hint: Output '(\w+)' has no mismatches\.", text):
        hints[n] = (0, None)
    tot = re.search(r"Mismatches: (\d+) in (\d+) samples", text)
    return mm, hints, ((int(tot.group(1)), int(tot.group(2))) if tot else None)


# ---- constants in the original's style (as compose_expected.natural does)
SIZED = re.compile(r"(\d*)'([sS]?)([bBoOdDhH])([0-9a-fA-F_]+)")


def restyle(orig, new):
    mo, mn = SIZED.fullmatch(orig), SIZED.fullmatch(new)
    if not (mo and mn) or mo.group(3).lower() != mn.group(3).lower():
        return new
    base = {"b": 2, "o": 8, "d": 10, "h": 16}[mo.group(3).lower()]
    digits = mo.group(4).replace("_", "")
    s = format(int(mn.group(4).replace("_", ""), base), {2: "b", 8: "o", 10: "d", 16: "x"}[base])
    if len(s) < len(digits) and (digits[0] == "0" or base == 2):
        s = s.zfill(len(digits))
    if any(c.isupper() for c in digits):
        s = s.upper()
    if len(s) == len(digits) and "_" in mo.group(4):
        it = iter(s)
        s = "".join("_" if c == "_" else next(it) for c in mo.group(4))
    return f"{mn.group(1)}'{mn.group(2)}{mo.group(3)}{s}"


def canon(text):
    """A module text with spacing, constant style and the injector's (!(x)) form taken out, for comparing."""
    t = re.sub(r"//[^\n]*", "", text)
    t = re.sub(r"\(!\(([\w\[\]:.]+)\)\)", r"(!\1)", t)

    def num(m):
        b = {"b": 2, "o": 8, "d": 10, "h": 16}[m.group(3).lower()]
        return f"{m.group(1)}'{m.group(2).lower()}{m.group(3).lower()}{int(m.group(4).replace('_', ''), b)}"
    t = SIZED.sub(num, t)
    return re.sub(r"\s+", "", t)


# ---- candidate edits
def forward(inj, text):
    """Every edit the injector can make: (text, op, exact). exact is False for a wrong-signal edit that names a
    signal other than the one the injector would pick."""
    out = []
    try:
        toks = inj.tokenize(text)
        ss = inj.sites(text, True, True)
        declared = inj.signals(toks)
    except Exception:
        return out
    for s in ss:
        try:
            if s["op"] == "SIG":
                v = toks[s["tok"]][1]
                for o in declared:
                    if o != v and declared[o] == declared[v]:
                        out.append((inj.apply(text, dict(s, new=o))[0], "SIG", o == s["new"]))
            else:
                out.append((inj.apply(text, s)[0], s["op"], True))
        except Exception:
            pass
    return out


def backward(inj, text):
    """Edits that undo an injector edit and are not injector edits themselves: a constant one lower, an index one
    higher, a negation taken off an if."""
    out = []
    try:
        toks = inj.tokenize(text)
        ss = inj.sites(text, True, False)
    except Exception:
        return out
    for s in ss:
        if s["op"] in ("CON", "RST"):
            v = toks[s["tok"]][1]
            m = re.fullmatch(r"(\d*)\s*'([sS]?)([bBoOdDhH])\s*([0-9a-fA-F_]+)", v)
            if m:
                b = {"b": 2, "o": 8, "d": 10, "h": 16}[m.group(3).lower()]
                if b == 2:
                    continue
                val = int(m.group(4).replace("_", ""), b)
                new = [val - 1] if val > 0 else []
                new = [restyle(v.replace(" ", ""), f"{m.group(1)}'{m.group(2)}{m.group(3)}{format(n, {10: 'd', 8: 'o', 16: 'x'}[b])}") for n in new]
            elif re.fullmatch(r"\d[\d_]*", v) and int(v.replace("_", "")) > 0:
                new = [str(int(v.replace("_", "")) - 1)]
            else:
                new = []
            for n in new:
                out.append((inj.apply(text, dict(s, new=n))[0], "CON-", True))
        elif s["op"] == "IDX":
            v = toks[s["tok"]][1]
            out.append((inj.apply(text, dict(s, new=str(int(v) + 1)))[0], "IDX+", True))
    for m in re.finditer(r"\bif\s*\(\s*!\s*\(", text):   # if (!(x)) -> if (x)
        i = m.end() - 1
        d, j = 0, i
        while j < len(text):
            d += text[j] == "("
            d -= text[j] == ")"
            if d == 0:
                break
            j += 1
        k = j + 1
        while k < len(text) and text[k].isspace():
            k += 1
        if k < len(text) and text[k] == ")":
            out.append((text[:m.start()] + "if (" + text[i + 1:j] + ")" + text[k + 1:], "NEG-", True))
    for m in re.finditer(r"\bif\s*\(\s*!\s*([\w\[\]:.]+)\s*\)", text):   # if (!x) -> if (x)
        out.append((text[:m.start()] + "if (" + m.group(1) + ")" + text[m.end():], "NEG-", True))
    return out


def injector_makes(inj, src, dst):
    """Does one injector edit of src give dst (up to spacing and constant style)? Returns 2 if it does with the
    signal the injector picks, 1 if only another same-width signal does, 0 if not."""
    want = canon(dst)
    best = 0
    for t, op, exact in forward(inj, src):
        if canon(t) == want:
            best = max(best, 2 if exact else 1)
    return best


# ---- the search
class Reject(Exception):
    pass


def hexval(v, x, w):
    out = []
    for d in range((w + 3) // 4 - 1, -1, -1):
        xd = (x >> (4 * d)) & 15
        full = 15 if 4 * d + 4 <= w else (1 << (w - 4 * d)) - 1
        out.append("x" if xd == full else "X" if xd else format((v >> (4 * d)) & 15, "x"))
    return "".join(out)


def search(vs, inj, top, tb, log, budget=240):
    """Returns (status, found). found: list of dict(block, op, exact, text, fwd, rev)."""
    import time
    t0 = time.time()
    mm, hints, tot = parse_log(log)
    if not mm or not tot:
        return "no log", []
    NS = tot[1]
    D = vs.Design(top)
    st = vs.Stim(tb)
    base, sample_at = vs.simulate(D, st, NS)
    outs = [(nm, s.slot, s.width, vs.mask(s.width)) for nm, s in D.out_sigs]
    # the visible design must give the log's Got values
    for m in mm:
        n = m["time"] // 5 - 1
        T, TX = base[sample_at[n]]
        for nm, slot, w, M in outs:
            if hexval(T[slot], TX[slot], w).lower() != m["got"][nm].lower():
                return "replay differs", []
    listed = {m["time"] // 5 - 1: m for m in mm}
    last = max(listed)
    full = len(mm) < 5   # fewer than five mismatches in all: every one is shown
    samp_of = {}
    for n, si in enumerate(sample_at):
        samp_of[si] = n   # a step is sampled at most once
    bad_blocks = set()
    for k, i in enumerate(D.insts):
        cone = {k} | D.down[k]
        drives = set()
        for c in cone:
            drives |= D.insts[c]["writes"]
        if any(hints.get(nm, (1,))[0] and slot in drives for nm, slot, w, M in outs):
            bad_blocks.add(k)
    want_counts = [hints.get(nm, (None, None)) for nm, _, _, _ in outs]
    texts, pos = {}, 0
    for m in re.finditer(r"^module\s+(\w+)\b.*?^endmodule", top, re.S | re.M):
        lead = top[pos:m.start()].lstrip()   # comments above the module belong to its text, as the injector saw it
        texts[m.group(1)] = lead + m.group(0)
        pos = m.end()
    found, tried, status = [], 0, "ok"
    for k in sorted(bad_blocks):
        name = D.insts[k]["mod"]
        text = texts.get(name)
        if text is None:
            continue
        cands = [(t, op, ex, "f") for t, op, ex in forward(inj, text)] + [(t, op, ex, "b") for t, op, ex in backward(inj, text)]
        seen = set()
        for mt, op, exact, way in cands:
            key = canon(mt)
            if key in seen or key == canon(text):
                continue
            seen.add(key)
            if budget and time.time() - t0 > budget:
                status = "budget"
                break
            tried += 1
            try:
                blk = vs.Blk(vs.parse(mt)[name])
            except Exception:
                continue
            counts = [0] * len(outs)
            firsts = [None] * len(outs)
            total = [0]

            def stop(si, T, TX):
                n = samp_of.get(si)
                if n is None:
                    return False
                BT, BX = base[si]
                any_mm = False
                for q, (nm, slot, w, M) in enumerate(outs):
                    mv, mx, bv, bx = T[slot], TX[slot], BT[slot], BX[slot]
                    if mv == bv and mx == bx:
                        continue
                    care = M & ~mx
                    if (bx & care) or ((bv ^ mv) & care):
                        any_mm = True
                        counts[q] += 1
                        if firsts[q] is None:
                            firsts[q] = 5 * (n + 1)
                if n <= last:
                    lm = listed.get(n)
                    if (lm is not None) != any_mm:
                        raise Reject()
                    if lm is not None:
                        for nm, slot, w, M in outs:
                            if hexval(T[slot], TX[slot], w).lower() != lm["exp"][nm].lower():
                                raise Reject()
                total[0] += any_mm
                return False
            try:
                vs.simulate(D, st, NS, replace={k: blk}, base=base, stop=stop)
            except Reject:
                continue
            except Exception:
                continue
            if total[0] != tot[0]:
                continue
            if any(wc[0] is not None and (wc[0] != counts[q] or (wc[0] and wc[1] != firsts[q])) for q, wc in enumerate(want_counts)):
                continue
            found.append(dict(block=name, k=k, op=op, exact=exact, way=way, text=mt, src=text))
        if status != "ok":
            break
    for f in found:
        f["fwd"] = injector_makes(inj, f["src"], f["text"])
        f["rev"] = injector_makes(inj, f["text"], f["src"])
    # activity of the visible design and of each two-way candidate: how often the top-level signals change
    sym = [f for f in found if f["fwd"] == f["rev"]]
    if sym and not any(f["fwd"] != f["rev"] for f in found):
        tb0 = toggles(base)
        for f in sorted(sym, key=lambda f: -f["fwd"])[:6]:
            try:
                tr, _ = vs.simulate(D, st, NS, replace={f["k"]: vs.Blk(vs.parse(f["text"])[f["block"]])}, base=base)
                f["tog"] = (tb0, toggles(tr))
            except Exception:
                pass
    return status + f" tried={tried}", found


def toggles(trace):
    n, prev = 0, None
    for T, _ in trace:
        if prev is not None and T != prev:
            n += sum(1 for a, b in zip(T, prev) if a != b)
        prev = T
    return n


# ---- the rule
class _Here:
    pass


_H = _Here()
_WTOK = re.compile(r"[A-Za-z_$]\w*|\d*'[sS]?[bBdDhHoO][0-9a-fA-F_]+|\d+|\S")


def _lit(t):
    m = SIZED.fullmatch(t)
    if not m:
        return None
    return (m.group(1), int(m.group(4).replace("_", ""), {"b": 2, "o": 8, "d": 10, "h": 16}[m.group(3).lower()]))


def text_prior(f):
    """For a two-way candidate: +1 if the visible text looks like the clean one, -1 if the other does, 0 if no view.
    A signal that also stands elsewhere in its line (or the lines next to it) is taken as the right one, a constant
    that repeats a sibling less often is taken as the right one, and index 0 is taken over index 1."""
    a, b = f["src"].split("\n"), f["text"].split("\n")
    if len(a) != len(b):
        return 0
    d = [i for i in range(len(a)) if a[i] != b[i]]
    if len(d) != 1:
        return 0
    i = d[0]
    ta, tb = _WTOK.findall(a[i]), _WTOK.findall(b[i])
    if len(ta) != len(tb):
        return 0
    dt = [j for j in range(len(ta)) if ta[j] != tb[j]]
    if len(dt) != 1:
        return 0
    j = dt[0]
    x, y = ta[j], tb[j]
    rest = ta[:j] + ta[j + 1:]
    if re.fullmatch(r"[A-Za-z_$]\w*", x) and re.fullmatch(r"[A-Za-z_$]\w*", y):
        cx, cy = rest.count(x), rest.count(y)
        if cx == cy:
            near = [t for l in a[max(0, i - 1):i] + a[i + 1:i + 2] for t in _WTOK.findall(l)]
            cx, cy = near.count(x), near.count(y)
        return (cx > cy) - (cx < cy)
    if _lit(x) and _lit(y):
        others = [_lit(t) for k, l in enumerate(a) for t in _WTOK.findall(l) if k != i or True]
        cx, cy = others.count(_lit(x)) - 1, others.count(_lit(y))
        return (cx < cy) - (cx > cy)
    if x.isdigit() and y.isdigit() and {x, y} == {"0", "1"} and j and ta[j - 1] in ("[", ":"):
        return 1 if x == "0" else -1
    return 0


def analyse(case_dir):
    import builtins, hashlib, os
    cache = builtins.__dict__.setdefault("_hunt_v4_code_lens_cache", {})
    rd = lambda n: open(os.path.join(case_dir, n), encoding="utf-8", errors="replace").read()
    top, tb, log = rd("TopModule.sv"), rd("tb.sv"), rd("sim.log")
    key = hashlib.md5((top + "\0" + tb + "\0" + log).encode()).hexdigest()
    if key not in cache:
        if not _H.__dict__:
            _H.__dict__.update(globals())
        try:
            status, found = search(_H, _H, top, tb, log)
        except Exception as e:
            status, found = "error " + repr(e)[:100], []
        cache[key] = (status, found)
    return cache[key]


def decide(case_dir, prior):
    """prior: 'design', 'tb', 'activity' or 'text' (text, then activity), used only when every candidate is two-way."""
    status, found = analyse(case_dir)
    if not status.startswith(("ok", "budget")):
        return "design"                      # the replay failed: no view
    if not found:
        return "design"                      # no injector edit of this text gives the expected values
    if any(f["fwd"] > f["rev"] for f in found):
        return "tb"                          # an injector edit of this text gives them, and cannot be undone by one
    if any(f["rev"] > f["fwd"] for f in found):
        return "design"                      # this text is an injector edit of a text that gives them
    if prior in ("design", "tb"):
        return prior
    best = max(f["fwd"] for f in found)
    cands = [f for f in found if f["fwd"] == best]
    if prior == "text":
        v = sum(text_prior(f) for f in cands)
        if v:
            return "tb" if v > 0 else "design"
    v = sum((f["tog"][0] > f["tog"][1]) - (f["tog"][0] < f["tog"][1]) for f in cands if "tog" in f)
    return "tb" if v > 0 else "design"       # the more active version is taken as the clean one


def rule(case_dir):
    return decide(case_dir, "text")
