"""Shortcut hunter, spec lens, version 4, rule 1 (strongest): spec claims, then the mutation search.

Needs the Submodule paragraphs: partly. Without them it falls back to the mutation search alone (rule 3).

How it decides. The file carries a small Verilog simulator written in plain Python, so nothing is matched as text
and nothing depends on how a block is written.
1. Spec claims. What a submodule's paragraph writes outright (truth table, Karnaugh map, waveform table, state
   table, list of codes, named gates, equations, a reset value, keywords such as minimum, population count, sign
   extend, the Lemmings and PS/2 sentences) is turned into input/output claims and the block's code is run on them.
   Only blocks that reach every mismatching output of sim.log are checked. A broken claim means "design".
2. Mutation search. On the testbench side the expected values were recorded from the visible design plus one
   injected fault, so one of the generator's own one-line faults (inject.py and the build's lint are copied in),
   applied to the visible design, reproduces sim.log line for line. If such a fault is found the answer is "tb".
   If the search is complete and finds none, the answer is "design".
3. Tie. A found fault that can be read either way round (the visible block is also one fault away from the
   mutant) says "design" only if the visible block's outputs follow the inputs between clock edges and the
   mutant's do not.
"""
# ---------------------------------------------------------------------------------------------------------------
# Part 1: a small SystemVerilog front end (lexer + parser) for the synthesizable subset used by the blocks.
# ---------------------------------------------------------------------------------------------------------------
import re, heapq, time, os, collections, difflib


class VErr(Exception):
    """Anything the front end or the simulator does not support."""


_VTOK = re.compile(r"""
  (?P<ws>\s+)
 |(?P<lc>//[^\n]*)
 |(?P<bc>/\*.*?\*/)
 |(?P<attr>\(\*(?=[^)]).*?\*\))
 |(?P<str>"(?:\\.|[^"\\])*")
 |(?P<num>(?:\d[\d_]*\s*)?'[sS]?[bBoOdDhH]\s*[0-9a-fA-FxXzZ?_]+|'[01xXzZ]|\d[\d_]*(?:\.\d[\d_]*)?(?:[eE][+-]?\d+)?)
 |(?P<id>[A-Za-z_][A-Za-z0-9_$]*|\$[A-Za-z_][A-Za-z0-9_$]*|\\\S+)
 |(?P<dir>`[A-Za-z_]\w*[^\n]*)
 |(?P<op><<<=|>>>=|<<<|>>>|===|!==|==\?|!=\?|<<=|>>=|\+=|-=|\*=|/=|%=|&=|\|=|\^=|\+\+|--|==|!=|<=|>=|&&|\|\||~\^|\^~|~&|~\||<<|>>|\*\*|\+:|-:|->|::|.)
""", re.S | re.X)


def vlex(text):
    out, pos, n = [], 0, len(text)
    while pos < n:
        m = _VTOK.match(text, pos)
        if not m:
            raise VErr("lex")
        k = m.lastgroup
        if k in ("num", "id", "op", "str"):
            out.append((k, m.group()))
        pos = m.end()
    out.append(("eof", ""))
    return out


def parse_number(s):
    """('num', width or None, signed, v, x, z). z digits are kept apart so casez can use them."""
    s = s.replace("_", "").replace(" ", "").replace("\t", "").replace("\n", "")
    if "'" not in s:
        if "." in s or "e" in s.lower():
            raise VErr("real number")
        return ("num", None, True, int(s), 0, 0)
    size, rest = s.split("'", 1)
    if rest and rest[0] in "01xXzZ" and len(rest) == 1 and not size:
        return ("fill", rest[0].lower())
    signed = False
    if rest[0] in "sS":
        signed, rest = True, rest[1:]
    base, digits = rest[0].lower(), rest[1:].lower()
    bits = {"b": 1, "o": 3, "h": 4}.get(base)
    v = x = z = 0
    if base == "d":
        if digits in ("x", "z", "?"):
            w = int(size) if size else 32
            m = (1 << w) - 1
            return ("num", int(size) if size else None, signed, 0, m, m if digits != "x" else 0)
        v, nb = int(digits), None
    else:
        nb = bits * len(digits)
        for ch in digits:
            v, x, z = v << bits, x << bits, z << bits
            if ch == "x":
                x |= (1 << bits) - 1
            elif ch in "z?":
                x |= (1 << bits) - 1
                z |= (1 << bits) - 1
            else:
                v |= int(ch, 16)
    w = int(size) if size else None
    W = w if w is not None else 32
    if nb is not None and nb < W and digits and digits[0] in "xz?":  # x/z extend to the left
        ext = ((1 << W) - 1) ^ ((1 << nb) - 1)
        x |= ext
        if digits[0] != "x":
            z |= ext
    m = (1 << W) - 1
    if w is None and nb is not None and nb > 32:
        W = nb
        m = (1 << W) - 1
        w = nb
    return ("num", w, signed, v & m & ~x, x & m, z & m)


_BINOPS = [
    ("||",), ("&&",), ("|",), ("^", "~^", "^~"), ("&",), ("==", "!=", "===", "!==", "==?", "!=?"),
    ("<", "<=", ">", ">=", "inside"), ("<<", ">>", "<<<", ">>>"), ("+", "-"), ("*", "/", "%"), ("**",)]
_PREC = {op: i for i, ops in enumerate(_BINOPS) for op in ops}
_UNOPS = ("+", "-", "!", "~", "&", "~&", "|", "~|", "^", "~^", "^~")
_NETKW = ("wire", "tri", "wand", "wor", "tri0", "tri1", "supply0", "supply1", "uwire")
_VARKW = ("reg", "logic", "bit", "var")
_INTKW = {"integer": (32, True), "int": (32, True), "shortint": (16, True), "longint": (64, True),
          "byte": (8, True), "time": (64, False)}
_GATES = ("and", "or", "xor", "nand", "nor", "xnor", "not", "buf")
_ASSIGN_OPS = ("=", "+=", "-=", "*=", "/=", "%=", "&=", "|=", "^=", "<<=", ">>=", "<<<=", ">>>=")


class VParser:
    def __init__(self, text):
        self.t = vlex(text)
        self.i = 0
        self.types = {}  # typedef names -> type dict

    # -- token helpers
    def pk(self, k=0):
        return self.t[min(self.i + k, len(self.t) - 1)][1]

    def kind(self, k=0):
        return self.t[min(self.i + k, len(self.t) - 1)][0]

    def nx(self):
        v = self.t[self.i][1]
        self.i += 1
        return v

    def acc(self, s):
        if self.t[self.i][1] == s and self.t[self.i][0] != "str":
            self.i += 1
            return True
        return False

    def exp(self, s):
        if not self.acc(s):
            raise VErr("expected %s got %s" % (s, self.pk()))

    def ident(self):
        if self.kind() != "id":
            raise VErr("identifier expected, got %s" % self.pk())
        return self.nx()

    # -- expressions
    def expr(self):
        c = self.binary(0)
        if self.acc("?"):
            a = self.expr()
            self.exp(":")
            b = self.expr()
            return ("tern", c, a, b)
        return c

    def binary(self, lvl):
        if lvl >= len(_BINOPS):
            return self.unary()
        a = self.binary(lvl + 1)
        while self.kind() in ("op", "id") and self.pk() in _BINOPS[lvl]:
            op = self.nx()
            if op == "inside":
                self.exp("{")
                items = []
                while True:
                    if self.acc("["):
                        lo = self.expr()
                        self.exp(":")
                        hi = self.expr()
                        self.exp("]")
                        items.append(("range", lo, hi))
                    else:
                        items.append(self.expr())
                    if not self.acc(","):
                        break
                self.exp("}")
                a = ("inside", a, items)
                continue
            if op == "**":
                b = self.binary(lvl)  # right associative
            else:
                b = self.binary(lvl + 1)
            a = ("bin", op, a, b)
        return a

    def unary(self):
        if self.kind() == "op" and self.pk() in _UNOPS:
            op = self.nx()
            return ("un", op, self.unary())
        if self.kind() == "op" and self.pk() in ("++", "--"):
            raise VErr("increment inside an expression")
        return self.postfix(self.primary())

    def postfix(self, e):
        while True:
            if self.pk() == "[" and self.kind() == "op":
                self.nx()
                a = self.expr()
                if self.acc(":"):
                    b = self.expr()
                    self.exp("]")
                    e = ("rng", e, a, b)
                elif self.acc("+:"):
                    b = self.expr()
                    self.exp("]")
                    e = ("irng", e, a, b, "+")
                elif self.acc("-:"):
                    b = self.expr()
                    self.exp("]")
                    e = ("irng", e, a, b, "-")
                else:
                    self.exp("]")
                    e = ("idx", e, a)
            elif self.pk() == "'" and self.pk(1) == "(":
                self.nx()
                self.nx()
                inner = self.expr()
                self.exp(")")
                e = ("cast", e, inner)
            elif self.pk() == "." and self.kind(1) == "id":
                raise VErr("hierarchical name")
            else:
                return e

    def primary(self):
        k, v = self.t[self.i]
        if k == "num":
            self.i += 1
            return parse_number(v)
        if k == "str":
            self.i += 1
            return ("str", v[1:-1])
        if k == "id":
            self.i += 1
            if v in ("signed", "unsigned") or v in _INTKW or v in _VARKW:
                if self.pk() == "'":
                    return ("typ", v)
                raise VErr("type in expression")
            if self.pk() == "(" and self.kind() == "op":
                self.nx()
                args = []
                if not self.acc(")"):
                    while True:
                        args.append(self.expr())
                        if self.acc(")"):
                            break
                        self.exp(",")
                return ("call", v, args)
            if v.startswith("$"):
                return ("call", v, [])
            return ("id", v)
        if v == "(":
            self.i += 1
            e = self.expr()
            self.exp(")")
            return e
        if v == "{":
            self.i += 1
            first = self.expr()
            if self.pk() == "{" and self.kind() == "op":
                self.nx()
                items = [self.expr()]
                while self.acc(","):
                    items.append(self.expr())
                self.exp("}")
                self.exp("}")
                return ("rep", first, items)
            items = [first]
            while self.acc(","):
                items.append(self.expr())
            self.exp("}")
            return ("cat", items)
        raise VErr("unexpected token %r" % v)

    # -- types and declarations
    def ranges(self):
        out = []
        while self.pk() == "[" and self.kind() == "op":
            self.nx()
            a = self.expr()
            if self.acc(":"):
                b = self.expr()
            else:
                b = None  # [N] as an unpacked size
            self.exp("]")
            out.append((a, b))
        return out

    def is_type_start(self):
        v = self.pk()
        return self.kind() == "id" and (v in _NETKW or v in _VARKW or v in _INTKW or v in ("signed", "unsigned", "enum", "struct")
                                         or v in self.types)

    def dtype(self):
        """{'net': bool, 'signed': bool or None, 'ranges': [...], 'base': (w, signed) or None, 'enum': [...]}"""
        d = dict(net=None, signed=None, ranges=[], base=None, enum=None, explicit=False)
        while True:
            v = self.pk()
            if self.kind() != "id":
                break
            if v in _NETKW:
                self.nx()
                d["net"], d["explicit"] = True, True
            elif v in _VARKW:
                self.nx()
                d["explicit"] = True
                if d["net"] is None:
                    d["net"] = False
            elif v in _INTKW:
                self.nx()
                d["base"], d["net"], d["explicit"] = _INTKW[v], False, True
            elif v in ("signed", "unsigned"):
                self.nx()
                d["signed"] = v == "signed"
            elif v == "enum":
                self.nx()
                d["explicit"], d["net"] = True, False
                bt = None
                if self.pk() != "{":
                    bt = self.dtype()
                self.exp("{")
                names = []
                while True:
                    n = self.ident()
                    val = None
                    if self.acc("="):
                        val = self.expr()
                    names.append((n, val))
                    if self.acc("}"):
                        break
                    self.exp(",")
                d["enum"] = names
                if bt is not None:
                    d["base"], d["ranges"], d["signed"] = bt["base"], bt["ranges"], bt["signed"]
                else:
                    d["base"] = (32, True)
            elif v == "struct":
                raise VErr("struct")
            elif v in self.types and not d["explicit"]:
                self.nx()
                t = self.types[v]
                d.update(base=t["base"], ranges=list(t["ranges"]), signed=t["signed"], enum=None, explicit=True)
                if d["net"] is None:
                    d["net"] = False
            else:
                break
        d["ranges"] = d["ranges"] + self.ranges()
        return d

    def declarators(self, d, direction=None):
        names = []
        while True:
            n = self.ident()
            dims = self.ranges()
            init = None
            if self.acc("="):
                init = self.expr()
            names.append((n, dims, init))
            if not self.acc(","):
                break
            if self.pk() in ("input", "output", "inout"):  # ANSI port list continues with a new direction
                self.i -= 1
                break
        return ("decl", d, names, direction)

    # -- statements
    def lvalue(self):
        if self.acc("{"):
            items = [self.lvalue()]
            while self.acc(","):
                items.append(self.lvalue())
            self.exp("}")
            return ("cat", items)
        e = ("id", self.ident())
        while self.pk() == "[" and self.kind() == "op":
            self.nx()
            a = self.expr()
            if self.acc(":"):
                b = self.expr()
                self.exp("]")
                e = ("rng", e, a, b)
            elif self.acc("+:"):
                b = self.expr()
                self.exp("]")
                e = ("irng", e, a, b, "+")
            elif self.acc("-:"):
                b = self.expr()
                self.exp("]")
                e = ("irng", e, a, b, "-")
            else:
                self.exp("]")
                e = ("idx", e, a)
        return e

    def skip_delay(self):
        if self.acc("#"):
            if self.acc("("):
                self.expr()
                self.exp(")")
            else:
                self.nx()

    def assignment(self, allow_nb=True):
        """An assignment without the closing ';' (also used in for headers)."""
        if self.pk() in ("++", "--"):
            op = self.nx()
            lv = self.lvalue()
            return ("asgn", lv, ("bin", op[0], lv, ("num", None, True, 1, 0, 0)), True)
        lv = self.lvalue()
        op = self.pk()
        if op in ("++", "--"):
            self.nx()
            return ("asgn", lv, ("bin", op[0], lv, ("num", None, True, 1, 0, 0)), True)
        if op in _ASSIGN_OPS:
            self.nx()
            self.skip_delay()
            rhs = self.expr()
            if op != "=":
                rhs = ("bin", op[:-1], lv, rhs)
            return ("asgn", lv, rhs, True)
        if op == "<=" and allow_nb:
            self.nx()
            self.skip_delay()
            return ("asgn", lv, self.expr(), False)
        raise VErr("assignment expected near %r" % op)

    def stmt(self):
        v = self.pk()
        k = self.kind()
        if v == ";":
            self.nx()
            return ("null",)
        if v == "#":
            self.skip_delay()
            return self.stmt()
        if v == "@":
            raise VErr("event control inside a statement")
        if k != "id" and v not in ("{", "++", "--"):
            raise VErr("statement expected, got %r" % v)
        if v == "begin":
            self.nx()
            name = None
            if self.acc(":"):
                name = self.ident()
            decls, body = [], []
            while not self.acc("end"):
                if self.is_type_start() and not (self.pk() in self.types and self.pk(1) in ("=", "<=", "[")):
                    d = self.dtype()
                    decls.append(self.declarators(d))
                    self.exp(";")
                elif self.pk() in ("parameter", "localparam"):
                    decls.extend(self.param_decl())
                else:
                    body.append(self.stmt())
            if self.acc(":"):
                self.ident()
            return ("block", name, decls, body)
        if v == "if":
            self.nx()
            self.exp("(")
            c = self.expr()
            self.exp(")")
            a = self.stmt()
            b = None
            if self.acc("else"):
                b = self.stmt()
            return ("if", c, a, b)
        if v in ("unique", "unique0", "priority"):
            self.nx()
            return self.stmt()
        if v in ("case", "casez", "casex"):
            self.nx()
            self.exp("(")
            e = self.expr()
            self.exp(")")
            inside = self.acc("inside")
            items = []
            while not self.acc("endcase"):
                if self.acc("default"):
                    self.acc(":")
                    items.append((None, self.stmt()))
                else:
                    labels = []
                    while True:
                        if inside and self.acc("["):
                            lo = self.expr()
                            self.exp(":")
                            hi = self.expr()
                            self.exp("]")
                            labels.append(("range", lo, hi))
                        else:
                            labels.append(self.expr())
                        if not self.acc(","):
                            break
                    self.exp(":")
                    items.append((labels, self.stmt()))
            return ("case", "inside" if inside else v, e, items)
        if v == "for":
            self.nx()
            self.exp("(")
            decl = None
            if self.is_type_start() or self.pk() == "genvar":
                if self.pk() == "genvar":
                    self.nx()
                    d = dict(net=False, signed=True, ranges=[], base=(32, True), enum=None, explicit=True)
                else:
                    d = self.dtype()
                decl = ("decl", d, [(self.pk(), [], None)], None)
            init = self.assignment(False)
            self.exp(";")
            cond = self.expr()
            self.exp(";")
            step = self.assignment(False)
            self.exp(")")
            body = self.stmt()
            return ("for", decl, init, cond, step, body)
        if v == "while":
            self.nx()
            self.exp("(")
            c = self.expr()
            self.exp(")")
            return ("while", c, self.stmt())
        if v == "repeat":
            self.nx()
            self.exp("(")
            c = self.expr()
            self.exp(")")
            return ("repeat", c, self.stmt())
        if v == "forever":
            raise VErr("forever")
        if v == "return":
            self.nx()
            e = None
            if self.pk() != ";":
                e = self.expr()
            self.exp(";")
            return ("return", e)
        if v in ("break", "continue"):
            self.nx()
            self.exp(";")
            return (v,)
        if v == "disable":
            raise VErr("disable")
        if v == "assert" or v == "assume" or v == "cover":
            raise VErr("assertion")
        if k == "id" and v.startswith("$"):
            self.nx()
            if self.acc("("):
                depth = 1
                while depth:
                    t = self.nx()
                    if self.t[self.i - 1][0] == "eof":
                        raise VErr("eof")
                    if self.t[self.i - 1][0] != "str":
                        depth += t == "("
                        depth -= t == ")"
            self.exp(";")
            return ("null",)
        if k == "id" and self.pk(1) == "(" and v not in ("if",):
            raise VErr("task call")
        s = self.assignment()
        self.exp(";")
        return s

    # -- module items
    def param_decl(self, in_header=False):
        local = self.nx() == "localparam"
        out = []
        d = self.dtype() if (self.is_type_start() or self.pk() == "[") else dict(net=False, signed=None, ranges=[], base=None, enum=None, explicit=False)
        if self.pk() in ("integer", "int"):
            self.nx()
        while True:
            n = self.ident()
            self.ranges()
            self.exp("=")
            out.append(("param", n, d, self.expr(), local))
            if in_header:
                break
            if not self.acc(","):
                break
        if not in_header:
            self.exp(";")
        return out

    def sens_list(self):
        """None for @* / @(*), else [(edge or None, expr)]."""
        self.exp("@")
        if self.acc("*"):
            return None
        self.exp("(")
        if self.acc("*"):
            self.exp(")")
            return None
        out = []
        while True:
            edge = None
            if self.pk() in ("posedge", "negedge"):
                edge = self.nx()
            out.append((edge, self.expr()))
            if self.acc(")"):
                break
            if not (self.acc("or") or self.acc(",")):
                raise VErr("sensitivity list")
        return out

    def gen_items(self):
        """Items of a generate branch: one item, or begin [: label] items end. Returns (label, items)."""
        if self.acc("begin"):
            label = None
            if self.acc(":"):
                label = self.ident()
            items = []
            while not self.acc("end"):
                items.extend(self.item())
            if self.acc(":"):
                self.ident()
            return label, items
        return None, self.item()

    def item(self):
        v = self.pk()
        if v == ";":
            self.nx()
            return []
        if v in ("parameter", "localparam"):
            return self.param_decl()
        if v in ("input", "output", "inout"):
            direction = self.nx()
            d = self.dtype()
            r = self.declarators(d, direction)
            self.exp(";")
            return [r]
        if v == "genvar":
            self.nx()
            names = [self.ident()]
            while self.acc(","):
                names.append(self.ident())
            self.exp(";")
            return [("genvar", names)]
        if v == "typedef":
            self.nx()
            d = self.dtype()
            name = self.ident()
            self.exp(";")
            self.types[name] = d
            return [("typedef", name, d)]
        if v == "assign":
            self.nx()
            self.skip_delay()
            out = []
            while True:
                lv = self.lvalue()
                self.exp("=")
                out.append(("assign", lv, self.expr()))
                if not self.acc(","):
                    break
            self.exp(";")
            return out
        if v in ("always", "always_comb", "always_ff", "always_latch"):
            self.nx()
            sens = "none"
            if self.pk() == "@":
                sens = self.sens_list()
            elif v == "always":
                raise VErr("always without an event control")
            return [("always", v, sens, self.stmt())]
        if v == "initial":
            self.nx()
            return [("initial", self.stmt())]
        if v == "function":
            self.nx()
            self.acc("automatic") or self.acc("static")
            d = self.dtype() if (self.is_type_start() or self.pk() == "[") else dict(net=False, signed=None, ranges=[], base=None, enum=None, explicit=False)
            if self.pk() == "void":
                raise VErr("void function")
            name = self.ident()
            args, decls, body = [], [], []
            if self.acc("("):
                direction, ad = "input", None
                while not self.acc(")"):
                    if self.pk() in ("input", "output", "inout", "ref"):
                        direction = self.nx()
                        ad = None
                    if self.is_type_start() or self.pk() == "[":
                        ad = self.dtype()
                    if ad is None:
                        ad = dict(net=False, signed=None, ranges=[], base=None, enum=None, explicit=False)
                    if direction != "input":
                        raise VErr("function output argument")
                    an = self.ident()
                    if self.acc("="):
                        self.expr()
                    args.append((an, ad))
                    self.acc(",")
            self.exp(";")
            while not self.acc("endfunction"):
                if self.pk() == "input":
                    self.nx()
                    ad = self.dtype()
                    while True:
                        args.append((self.ident(), ad))
                        if not self.acc(","):
                            break
                    self.exp(";")
                elif self.pk() in ("output", "inout"):
                    raise VErr("function output argument")
                elif self.is_type_start() and not (self.pk() in self.types and self.pk(1) in ("=", "<=", "[")):
                    ad = self.dtype()
                    decls.append(self.declarators(ad))
                    self.exp(";")
                elif self.pk() in ("parameter", "localparam"):
                    decls.extend(self.param_decl())
                else:
                    body.append(self.stmt())
            if self.acc(":"):
                self.ident()
            return [("func", name, d, args, decls, body)]
        if v == "task":
            raise VErr("task")
        if v == "generate":
            self.nx()
            out = []
            while not self.acc("endgenerate"):
                out.extend(self.item())
            return out
        if v == "for":
            self.nx()
            self.exp("(")
            self.acc("genvar")
            var = self.ident()
            self.exp("=")
            init = self.expr()
            self.exp(";")
            cond = self.expr()
            self.exp(";")
            step = self.assignment(False)
            self.exp(")")
            label, items = self.gen_items()
            return [("genfor", var, init, cond, step, label, items)]
        if v == "if":
            self.nx()
            self.exp("(")
            c = self.expr()
            self.exp(")")
            lt, it = self.gen_items()
            le, ie = None, []
            if self.acc("else"):
                le, ie = self.gen_items()
            return [("genif", c, lt, it, le, ie)]
        if v == "case":
            self.nx()
            self.exp("(")
            e = self.expr()
            self.exp(")")
            arms = []
            while not self.acc("endcase"):
                if self.acc("default"):
                    self.acc(":")
                    labels = None
                else:
                    labels = [self.expr()]
                    while self.acc(","):
                        labels.append(self.expr())
                    self.exp(":")
                arms.append((labels,) + self.gen_items())
            return [("gencase", e, arms)]
        if v == "begin":
            label, items = self.gen_items()
            return [("genblock", label, items)]
        if v in _GATES:
            self.nx()
            self.skip_delay()
            out = []
            while True:
                if self.kind() == "id" and self.pk() != "(":
                    self.ident()
                self.exp("(")
                terms = [self.expr()]
                while self.acc(","):
                    terms.append(self.expr())
                self.exp(")")
                out.append(("gate", v, terms))
                if not self.acc(","):
                    break
            self.exp(";")
            return out
        if self.is_type_start():
            d = self.dtype()
            r = self.declarators(d)
            self.exp(";")
            return [r]
        if self.kind() == "id" and self.kind(1) == "id" or (self.kind() == "id" and self.pk(1) == "#"):
            mod = self.ident()
            params = []
            if self.acc("#"):
                raise VErr("parameterised instance")
            out = []
            while True:
                inst = self.ident()
                self.ranges()
                self.exp("(")
                conns = []
                if not self.acc(")"):
                    while True:
                        if self.acc("."):
                            if self.acc("*"):
                                raise VErr(".* connection")
                            pn = self.ident()
                            e = None
                            if self.acc("("):
                                if not self.acc(")"):
                                    e = self.expr()
                                    self.exp(")")
                            else:
                                e = ("id", pn)
                            conns.append((pn, e))
                        else:
                            conns.append((None, self.expr()))
                        if self.acc(")"):
                            break
                        self.exp(",")
                out.append(("inst", mod, inst, conns))
                if not self.acc(","):
                    break
            self.exp(";")
            return out
        raise VErr("module item expected, got %r" % v)

    def module(self):
        self.exp("module")
        self.acc("automatic") or self.acc("static")
        name = self.ident()
        items, ports = [], []
        if self.acc("#"):
            self.exp("(")
            while not self.acc(")"):
                if self.pk() in ("parameter", "localparam"):
                    items.extend(self.param_decl(True))
                else:
                    self.i -= 0
                    n_tok = ("id", "parameter")
                    self.t.insert(self.i, n_tok)
                    items.extend(self.param_decl(True))
                self.acc(",")
        if self.acc("("):
            direction, d = None, None
            while not self.acc(")"):
                if self.pk() in ("input", "output", "inout"):
                    direction = self.nx()
                    d = self.dtype()
                elif self.is_type_start() or self.pk() == "[":
                    d = self.dtype()
                if self.acc("."):
                    raise VErr("explicit port expression")
                n = self.ident()
                dims = self.ranges()
                init = None
                if self.acc("="):
                    init = self.expr()
                ports.append(n)
                if direction is not None:
                    items.append(("decl", d, [(n, dims, init)], direction))
                self.acc(",")
        self.exp(";")
        while not self.acc("endmodule"):
            if self.kind() == "eof":
                raise VErr("eof in module")
            items.extend(self.item())
        if self.acc(":"):
            self.ident()
        return ("module", name, ports, items)


def parse_modules(text):
    p = VParser(text)
    mods = []
    while p.kind() != "eof":
        if p.pk() == "module":
            mods.append(p.module())
        else:
            raise VErr("module expected, got %r" % p.pk())
    return mods


# ---------------------------------------------------------------------------------------------------------------
# Part 2: elaboration of one module into Python closures and an event-driven four-state simulator.
# A value is a pair (v, x) of ints: bit i is unknown when x has it set (then v has it clear).
# ---------------------------------------------------------------------------------------------------------------
def _mask(w):
    return (1 << w) - 1


class _Break(Exception):
    pass


class _Continue(Exception):
    pass


class _Return(Exception):
    pass


class CE:
    """A compiled expression: self-determined width, signedness, a maker of closures for a context, constant value."""
    __slots__ = ("w", "s", "mk", "cv", "zm")

    def __init__(self, w, s, mk, cv=None, zm=0):
        self.w, self.s, self.mk, self.cv, self.zm = w, s, mk, cv, zm


def _ext(f, w, W, signed):
    if W <= w or not signed:
        if W < w:
            m = _mask(W)

            def g():
                v, x = f()
                return (v & m, x & m)
            return g
        return f
    sb, hi = 1 << (w - 1), _mask(W) ^ _mask(w)

    def g():
        v, x = f()
        if x & sb:
            return (v, x | hi)
        if v & sb:
            return (v | hi, x)
        return (v, x)
    return g


def _const_ce(w, s, v, x=0, zm=0):
    m = _mask(w)
    v, x = v & m & ~x, x & m
    val = (v, x)

    def mk(W, S):
        if W > w and S and s:
            sb, hi = 1 << (w - 1), _mask(W) ^ m
            if x & sb:
                r = (v, x | hi)
            elif v & sb:
                r = (v | hi, x)
            else:
                r = val
        elif W < w:
            r = (v & _mask(W), x & _mask(W))
        else:
            r = val
        return lambda: r
    return CE(w, s, mk, val, zm)


def _fold(w, s, mk, ops):
    """Constant folding: when every operand is constant the result is computed once per context."""
    for o in ops:
        if o.cv is None:
            return CE(w, s, mk)

    def mk2(W, S):
        r = mk(W, S)()
        return lambda: r
    return CE(w, s, mk2, mk(w, s)())


def _truth(t):
    """1, 0 or None (unknown)."""
    if t[0]:
        return 1
    return None if t[1] else 0


_X1 = (0, 1)
_ONE = (1, 0)
_ZERO = (0, 0)


class Sig:
    __slots__ = ("name", "w", "signed", "pr", "dims", "slot", "n", "local", "net", "esz")

    def __init__(self, name, w, signed, pr, dims, slot, n, local, net):
        self.name, self.w, self.signed, self.pr, self.dims, self.slot, self.n, self.local, self.net = name, w, signed, pr, dims, slot, n, local, net


class Scope:
    __slots__ = ("d", "parent", "prefix")

    def __init__(self, parent=None, prefix=""):
        self.d, self.parent, self.prefix = {}, parent, prefix

    def get(self, n):
        s = self
        while s is not None:
            r = s.d.get(n)
            if r is not None:
                return r
            s = s.parent
        return None


class Func:
    def __init__(self, ast, scope):
        self.ast, self.scope, self.done, self.busy = ast, scope, False, False


class Model:
    LIMIT = 200000

    def __init__(self, mod):
        self.name = mod[1]
        self.st, self.fan, self.local, self.init_vals = [], [], [], []
        self.heap, self.queued, self.curp = [], [], [-1]
        self.comb, self.edge, self.inits, self.silent = [], [], [], []
        self.cr, self.cw = {}, {}
        self.ports = []  # (name, direction, Sig)
        self.top = Scope()
        self.n_unrolled = 0
        self._elab(mod)
        self._finalize()

    # ------------------------------------------------------------------ declarations
    def _alloc(self, name, w, signed, pr, dims, local, net):
        n = 1
        for lo, hi in dims:
            n *= hi - lo + 1
        if n > 1 << 16 or w > 1 << 16:
            raise VErr("too large")
        s = Sig(name, w, signed, pr, dims, len(self.st), n, local, net)
        xv = (0, _mask(w))
        for _ in range(n):
            self.st.append(xv)
            self.init_vals.append(xv)
            self.fan.append([])
            self.local.append(local)
        return s

    def const(self, node, scope):
        ce = self.cx(node, scope)
        if ce.cv is None or ce.cv[1]:
            raise VErr("constant expected")
        v = ce.cv[0]
        if ce.s and v >> (ce.w - 1):
            v -= 1 << ce.w
        return v

    def _type(self, d, scope):
        """(width, signed, packed dims) of a parsed type."""
        pr = []
        for a, b in d["ranges"]:
            if b is None:
                raise VErr("packed size")
            pr.append((self.const(a, scope), self.const(b, scope)))
        if d["base"] is not None:
            w, s = d["base"]
            if pr:
                w = 1
                for a, b in pr:
                    w *= abs(a - b) + 1
                s = False
            else:
                pr = [(w - 1, 0)]
        else:
            w, s = 1, False
            for a, b in pr:
                w *= abs(a - b) + 1
        if d["signed"] is not None:
            s = d["signed"]
        return w, s, pr

    def _declare(self, item, scope, local=False):
        _, d, names, direction = item
        w, s, pr = self._type(d, scope)
        if d["enum"]:
            nxt = 0
            for n, val in d["enum"]:
                if val is not None:
                    nxt = self.const(val, scope)
                scope.d[n] = ("const", _const_ce(w, s, nxt))
                nxt += 1
        net = d["net"] if d["net"] is not None else (direction != "output" or True)
        if d["net"] is None and direction is None:
            net = False
        deferred = []
        for n, dims, init in names:
            ud = []
            for a, b in dims:
                a = self.const(a, scope)
                if b is None:
                    ud.append((0, a - 1))
                else:
                    b = self.const(b, scope)
                    ud.append((min(a, b), max(a, b)))
            old = scope.d.get(n)
            if old is not None and old[0] == "sig" and not local:
                sig = old[1]
                if d["ranges"] or d["base"] is not None:
                    if sig.w != w and (sig.w != 1 or sig.n != 1):
                        raise VErr("redeclared with another width")
                    if sig.w != w:  # e.g. output q; reg [3:0] q;
                        sig.w, sig.pr = w, pr
                        self.st[sig.slot] = self.init_vals[sig.slot] = (0, _mask(w))
                    sig.signed = s
                if d["net"] is False:
                    sig.net = False
            else:
                sig = self._alloc(scope.prefix + n, w, s, pr, ud, local, net)
                scope.d[n] = ("sig", sig)
            if direction is not None:
                for k, p in enumerate(self.ports):
                    if p[0] == n:
                        self.ports[k] = (n, direction, sig)
                        break
                else:
                    self.ports.append((n, direction, sig))
            if init is not None:
                deferred.append((sig, init, scope, d["net"] is True or (d["net"] is None and direction == "input")))
        return deferred

    def _elab(self, mod):
        _, name, ports, items = mod
        self.port_order = ports
        work = []
        self._collect(items, self.top, work)
        order = {n: k for k, n in enumerate(ports)}
        self.ports.sort(key=lambda p: order.get(p[0], 1 << 30))
        for scope, it in work:
            self._process(it, scope)

    def _collect(self, items, scope, work):
        for it in items:
            k = it[0]
            if k == "decl":
                for sig, init, sc, is_net in self._declare(it, scope):
                    if is_net:
                        work.append((sc, ("assign", ("id", sig.name[len(sc.prefix):]), init)))
                    else:
                        work.append((sc, ("varinit", sig, init)))
            elif k == "param":
                _, n, d, e, local = it
                ce = self.cx(e, scope)
                if ce.cv is None:
                    raise VErr("parameter is not constant")
                if d["ranges"] or d["base"] is not None:
                    w, s, _ = self._type(d, scope)
                    v, x = ce.mk(max(w, ce.w), ce.s)()
                    ce = _const_ce(w, s, v, x)
                elif d["signed"] is not None:
                    ce = _const_ce(ce.w, d["signed"], ce.cv[0], ce.cv[1])
                scope.d[n] = ("const", ce)
            elif k == "typedef":
                _, n, d = it
                self._declare(("decl", d, [], None), scope)  # enum constants
            elif k == "genvar":
                pass
            elif k == "func":
                scope.d[it[1]] = ("func", Func(it, scope))
            elif k == "genfor":
                _, var, init, cond, step, label, sub = it
                v = self.const(init, scope)
                n = 0
                while True:
                    sc = Scope(scope, scope.prefix + "%s[%d]." % (label or "genblk", v))
                    sc.d[var] = ("const", _const_ce(32, True, v))
                    if not self.const(cond, sc):
                        break
                    self._collect(sub, sc, work)
                    if step[0] != "asgn" or step[1] != ("id", var):
                        raise VErr("generate step")
                    v = self.const(step[2], sc)
                    n += 1
                    if n > 100000:
                        raise VErr("generate loop too long")
            elif k == "genif":
                _, c, lt, it_, le, ie = it
                if self.const(c, scope):
                    self._collect(it_, Scope(scope, scope.prefix + (lt + "." if lt else "")), work)
                else:
                    self._collect(ie, Scope(scope, scope.prefix + (le + "." if le else "")), work)
            elif k == "gencase":
                _, e, arms = it
                v = self.const(e, scope)
                chosen = None
                for labels, label, sub in arms:
                    if labels is None:
                        if chosen is None:
                            chosen = (label, sub)
                    elif any(self.const(l, scope) == v for l in labels):
                        chosen = (label, sub)
                        break
                if chosen:
                    self._collect(chosen[1], Scope(scope, scope.prefix + (chosen[0] + "." if chosen[0] else "")), work)
            elif k == "genblock":
                self._collect(it[2], Scope(scope, scope.prefix + (it[1] + "." if it[1] else "")), work)
            elif k == "inst":
                raise VErr("module instance inside a block")
            else:
                work.append((scope, it))

    # ------------------------------------------------------------------ expressions
    def _read(self, slot, mask):
        if not self.local[slot]:
            self.cr[slot] = self.cr.get(slot, 0) | mask

    def _lookup_sig(self, name, scope, implicit=False):
        r = scope.get(name)
        if r is None:
            if implicit:
                sig = self._alloc(name, 1, False, [], [], False, True)
                self.top.d[name] = ("sig", sig)
                return ("sig", sig)
            raise VErr("unknown name %s" % name)
        return r

    def _chain(self, node):
        sels = []
        while node[0] in ("idx", "rng", "irng"):
            sels.append(node)
            node = node[1]
        if node[0] != "id":
            raise VErr("select of an expression")
        sels.reverse()
        return node[1], sels

    def _resolve(self, name, sels, scope, implicit=False):
        """Resolve a name with selects to (sig or const CE, element part, bit part).
        element: None, int offset, or (closure, signed-width info); bits: (lo, width) static or ('dyn', f, width, kind)."""
        r = self._lookup_sig(name, scope, implicit)
        if r[0] == "const":
            ce = r[1]
            if not sels:
                return ("const", ce)
            sig = Sig(name, ce.w, ce.s, [(ce.w - 1, 0)], [], -1, 1, True, False)
            base = ce
        elif r[0] == "sig":
            sig, base = r[1], None
        else:
            raise VErr("%s is not a signal" % name)
        k = 0
        elem = 0
        dyn_elem = []
        for lo, hi in sig.dims:
            if k >= len(sels) or sels[k][0] != "idx":
                raise VErr("whole array used")
            ie = self.cx(sels[k][2], scope)
            k += 1
            size = hi - lo + 1
            if ie.cv is not None and not dyn_elem:
                if ie.cv[1]:
                    elem = None
                else:
                    i = ie.cv[0] - ((1 << ie.w) if ie.s and ie.cv[0] >> (ie.w - 1) else 0)
                    if elem is not None:
                        elem = elem * size + (i - lo) if lo <= i <= hi else None
            else:
                dyn_elem.append((ie.mk(ie.w, ie.s), ie.w, ie.s, lo, hi, size))
        if dyn_elem and len(sig.dims) != 1:
            if len(dyn_elem) != len(sig.dims):
                raise VErr("mixed array index")
        # packed part
        lo_bit, width = 0, sig.w
        dims = list(sig.pr)
        dynbit = None
        while k < len(sels):
            s = sels[k]
            k += 1
            if not dims:
                raise VErr("select of a scalar")
            msb, lsb = dims.pop(0)
            esz = 1
            for a, b in dims:
                esz *= abs(a - b) + 1
            off = (lambda i: i - lsb) if msb >= lsb else (lambda i: lsb - i)
            size = abs(msb - lsb) + 1
            if dynbit is not None:
                raise VErr("select after a variable select")
            if s[0] == "idx":
                ie = self.cx(s[2], scope)
                if ie.cv is not None and not ie.cv[1]:
                    i = ie.cv[0] - ((1 << ie.w) if ie.s and ie.cv[0] >> (ie.w - 1) else 0)
                    o = off(i)
                    if 0 <= o < size:
                        lo_bit, width = lo_bit + o * esz, esz
                    else:
                        lo_bit, width = None, esz
                elif ie.cv is not None:
                    lo_bit, width = None, esz
                else:
                    dynbit = (ie.mk(ie.w, ie.s), ie.w, ie.s, msb, lsb, esz, size, lo_bit, "idx", 1)
                    width = esz
            elif s[0] == "rng":
                a, b = self.const(s[2], scope), self.const(s[3], scope)
                oa, ob = off(a), off(b)
                o, cnt = min(oa, ob), abs(oa - ob) + 1
                width = cnt * esz
                if lo_bit is not None:
                    lo_bit = lo_bit + o * esz
                if o < 0 or o + cnt > size:
                    lo_bit = ("part", lo_bit, size * esz) if lo_bit is not None else None
                dims = []
                if k < len(sels):
                    raise VErr("select after a part select")
            else:
                cnt = self.const(s[3], scope)
                ie = self.cx(s[2], scope)
                up = (s[4] == "+") == (msb >= lsb)
                width = cnt * esz
                if ie.cv is not None and not ie.cv[1]:
                    i = ie.cv[0] - ((1 << ie.w) if ie.s and ie.cv[0] >> (ie.w - 1) else 0)
                    o = off(i) if up else off(i) - (cnt - 1)
                    if lo_bit is not None:
                        lo_bit = lo_bit + o * esz
                    if o < 0 or o + cnt > size:
                        lo_bit = ("part", lo_bit, size * esz) if lo_bit is not None else None
                else:
                    dynbit = (ie.mk(ie.w, ie.s), ie.w, ie.s, msb, lsb, esz, size, lo_bit, "up" if up else "down", cnt)
                dims = []
                if k < len(sels):
                    raise VErr("select after a part select")
        return ("sig", sig, base, elem, dyn_elem, lo_bit, width, dynbit)

    def _cx_name(self, node, scope):
        name, sels = self._chain(node)
        r = self._resolve(name, sels, scope)
        if r[0] == "const":
            return r[1]
        _, sig, base, elem, dyn_elem, lo_bit, width, dynbit = r
        st = self.st
        signed = sig.signed and not sels
        xw = (0, _mask(width))
        if base is not None:  # select from a constant (a parameter used as a table)
            cv, cxm = base.cv
            if dynbit is None:
                if lo_bit is None or isinstance(lo_bit, tuple):
                    return _const_ce(width, False, 0, _mask(width))
                return _const_ce(width, False, cv >> lo_bit, cxm >> lo_bit)
            fget = lambda: base.cv
        elif dyn_elem:
            fi, iw, isg, lo, hi, size = dyn_elem[0]
            if len(dyn_elem) > 1:
                parts = dyn_elem

                def fidx():
                    off = 0
                    for f, w_, sg, lo_, hi_, size_ in parts:
                        v, x = f()
                        if x:
                            return None
                        if sg and v >> (w_ - 1):
                            v -= 1 << w_
                        if v < lo_ or v > hi_:
                            return None
                        off = off * size_ + (v - lo_)
                    return off
            else:
                sgn = (1 << iw) if isg else 0
                sb = iw - 1

                def fidx():
                    v, x = fi()
                    if x:
                        return None
                    if sgn and v >> sb:
                        v -= sgn
                    if v < lo or v > hi:
                        return None
                    return v - lo
            base_slot = sig.slot
            for e in range(sig.n):
                self._read(sig.slot + e, _mask(sig.w))
            xe = (0, _mask(sig.w))

            def fget():
                o = fidx()
                return xe if o is None else st[base_slot + o]
        else:
            if elem is None:
                return _const_ce(width, False, 0, _mask(width))
            slot = sig.slot + elem
            if dynbit is not None:
                self._read(slot, _mask(sig.w))
            elif lo_bit is None:
                return _const_ce(width, False, 0, _mask(width))
            elif isinstance(lo_bit, tuple):
                self._read(slot, _mask(sig.w))
            else:
                self._read(slot, _mask(width) << lo_bit)
            fget = lambda: st[slot]
        m = _mask(width)
        if dynbit is None:
            if isinstance(lo_bit, tuple) or lo_bit is None:  # partly out of range: those bits read x
                lb = lo_bit[1] if isinstance(lo_bit, tuple) else None
                tot = lo_bit[2] if isinstance(lo_bit, tuple) else 0
                if lb is None:
                    f = lambda: xw
                else:
                    def f():
                        v, x = fget()
                        x |= ~_mask(tot)  # bits beyond the vector are unknown
                        if lb >= 0:
                            rv, rx = v >> lb, x >> lb
                        else:
                            rv, rx = v << -lb, (x << -lb) | _mask(-lb)
                        rx &= m
                        return (rv & m & ~rx, rx)
            elif lo_bit == 0 and width == sig.w:
                f = fget
            elif width == 1:
                def f():
                    v, x = fget()
                    return ((v >> lo_bit) & 1, (x >> lo_bit) & 1)
            else:
                def f():
                    v, x = fget()
                    return ((v >> lo_bit) & m, (x >> lo_bit) & m)
        else:
            fi, iw, isg, msb, lsb, esz, size, lo0, kind, cnt = dynbit
            if lo0 is None or isinstance(lo0, tuple):
                f = lambda: xw
            else:
                sgn = (1 << iw) if isg else 0
                sb = iw - 1
                desc = msb >= lsb
                tot = size * esz

                def f():
                    i, ix = fi()
                    if ix:
                        return xw
                    if sgn and i >> sb:
                        i -= sgn
                    o = i - lsb if desc else lsb - i
                    if kind == "down":
                        o -= cnt - 1
                    v, x = fget()
                    if 0 <= o and o + cnt <= size:
                        sh = lo0 + o * esz
                        return ((v >> sh) & m, (x >> sh) & m)
                    if kind == "idx":
                        return xw
                    v, x = (v >> lo0) & _mask(tot), ((x >> lo0) & _mask(tot)) | ~_mask(tot)
                    sh = o * esz
                    if sh >= 0:
                        rv, rx = v >> sh, x >> sh
                    else:
                        rv, rx = v << -sh, (x << -sh) | _mask(-sh)
                    rx &= m
                    return (rv & m & ~rx, rx)

        def mk(W, S):
            return _ext(f, width, W, S and signed)
        return CE(width, signed, mk)

    def cx(self, node, scope):
        k = node[0]
        if k == "num":
            _, w, s, v, x, z = node
            return _const_ce(w if w is not None else 32, s, v, x, z)
        if k == "fill":
            ch = node[1]

            def mkf(W, S):
                r = (0, 0) if ch == "0" else (_mask(W), 0) if ch == "1" else (0, _mask(W))
                return lambda: r
            return CE(1, False, mkf, (0, 0) if ch == "0" else (1, 0) if ch == "1" else (0, 1))
        if k in ("id", "idx", "rng", "irng"):
            return self._cx_name(node, scope)
        if k == "cat":
            parts = [self.cx(e, scope) for e in node[1]]
            fs = [(p.mk(p.w, p.s), p.w) for p in parts]
            w = sum(p.w for p in parts)
            if len(fs) == 1:
                f0 = fs[0][0]
                cat = f0
            elif len(fs) == 2:
                (fa, wa), (fb, wb) = fs

                def cat():
                    av, ax = fa()
                    bv, bx = fb()
                    return ((av << wb) | bv, (ax << wb) | bx)
            else:
                def cat():
                    v = x = 0
                    for f, wi in fs:
                        pv, px = f()
                        v = (v << wi) | pv
                        x = (x << wi) | px
                    return (v, x)
            return _fold(w, False, lambda W, S: cat, parts)
        if k == "rep":
            n = self.const(node[1], scope)
            if n < 0 or n > 1 << 16:
                raise VErr("replication count")
            inner = self.cx(("cat", node[2]), scope)
            fi = inner.mk(inner.w, False)
            mult = sum(1 << (i * inner.w) for i in range(n))

            def rep():
                v, x = fi()
                return (v * mult, x * mult)
            return _fold(inner.w * n, False, lambda W, S: rep, [inner])
        if k == "un":
            return self._cx_un(node[1], self.cx(node[2], scope))
        if k == "bin":
            return self._cx_bin(node[1], self.cx(node[2], scope), self.cx(node[3], scope))
        if k == "tern":
            c, a, b = self.cx(node[1], scope), self.cx(node[2], scope), self.cx(node[3], scope)
            w, s = max(a.w, b.w), a.s and b.s
            fc = c.mk(c.w, c.s)

            def mk(W, S):
                fa, fb = a.mk(W, S), b.mk(W, S)

                def f():
                    cv, cxm = fc()
                    if cv:
                        return fa()
                    if not cxm:
                        return fb()
                    av, ax = fa()
                    bv, bx = fb()
                    x = ax | bx | (av ^ bv)
                    return (av & ~x, x)
                return f
            if c.cv is not None and not c.cv[1]:  # constant condition
                ch = a if c.cv[0] else b
                if ch.cv is not None:
                    return _fold(w, s, lambda W, S: ch.mk(W, S), [ch])
                return CE(w, s, ch.mk)
            return _fold(w, s, mk, [c, a, b])
        if k == "call":
            return self._cx_call(node, scope)
        if k == "cast":
            t, e = node[1], self.cx(node[2], scope)
            if t[0] == "typ":
                if t[1] in ("signed", "unsigned"):
                    sg = t[1] == "signed"
                    return CE(e.w, sg, lambda W, S: _ext(e.mk(e.w, e.s), e.w, W, S and sg), e.cv)
                w, sg = _INTKW.get(t[1], (1, False))
            else:
                w, sg = self.const(t, scope), e.s
            if w <= 0:
                raise VErr("cast width")
            m = _mask(w)
            fe = e.mk(max(w, e.w), e.s)

            def fc_():
                v, x = fe()
                return (v & m, x & m)
            return _fold(w, sg, lambda W, S: _ext(fc_, w, W, S and sg), [e])
        if k == "inside":
            e = self.cx(node[1], scope)
            tests = []
            for it in node[2]:
                if it[0] == "range":
                    tests.append(("bin", "&&", ("bin", ">=", node[1], it[1]), ("bin", "<=", node[1], it[2])))
                else:
                    tests.append(("bin", "==", node[1], it))
            out = tests[0]
            for t in tests[1:]:
                out = ("bin", "||", out, t)
            return self.cx(out, scope)
        if k == "str":
            v = 0
            for ch in node[1]:
                v = (v << 8) | ord(ch)
            return _const_ce(max(8, 8 * len(node[1])), False, v)
        raise VErr("expression %s" % k)

    def _cx_un(self, op, a):
        if op == "+":
            return a
        if op == "~":
            def mk(W, S):
                fa, m = a.mk(W, S), _mask(W)

                def f():
                    v, x = fa()
                    return (~v & m & ~x, x)
                return f
            return _fold(a.w, a.s, mk, [a])
        if op == "-":
            def mk(W, S):
                fa, m = a.mk(W, S), _mask(W)
                xw = (0, m)

                def f():
                    v, x = fa()
                    return xw if x else ((-v) & m, 0)
                return f
            return _fold(a.w, a.s, mk, [a])
        fa, m = a.mk(a.w, a.s), _mask(a.w)
        if op == "!":
            def f():
                v, x = fa()
                return _ZERO if v else (_X1 if x else _ONE)
        elif op in ("&", "~&"):
            neg = op == "~&"

            def f():
                v, x = fa()
                if (v | x) != m:
                    return _ONE if neg else _ZERO
                if x:
                    return _X1
                return _ZERO if neg else _ONE
        elif op in ("|", "~|"):
            neg = op == "~|"

            def f():
                v, x = fa()
                if v:
                    return _ZERO if neg else _ONE
                if x:
                    return _X1
                return _ONE if neg else _ZERO
        elif op in ("^", "~^", "^~"):
            neg = 1 if op != "^" else 0

            def f():
                v, x = fa()
                if x:
                    return _X1
                return ((v.bit_count() & 1) ^ neg, 0)
        else:
            raise VErr("unary %s" % op)
        return _fold(1, False, lambda W, S: f, [a])

    def _cx_bin(self, op, a, b):
        if op in ("+", "-", "*", "/", "%", "&", "|", "^", "~^", "^~"):
            w, s = max(a.w, b.w), a.s and b.s

            def mk(W, S):
                fa, fb, m = a.mk(W, S), b.mk(W, S), _mask(W)
                xw = (0, m)
                if op == "+":
                    def f():
                        av, ax = fa()
                        bv, bx = fb()
                        return xw if ax | bx else ((av + bv) & m, 0)
                elif op == "-":
                    def f():
                        av, ax = fa()
                        bv, bx = fb()
                        return xw if ax | bx else ((av - bv) & m, 0)
                elif op == "*":
                    def f():
                        av, ax = fa()
                        bv, bx = fb()
                        return xw if ax | bx else ((av * bv) & m, 0)
                elif op in ("/", "%"):
                    sb = 1 << (W - 1)
                    div = op == "/"

                    def f():
                        av, ax = fa()
                        bv, bx = fb()
                        if ax | bx or bv == 0:
                            return xw
                        if S:
                            if av & sb:
                                av -= 1 << W
                            if bv & sb:
                                bv -= 1 << W
                            q = abs(av) // abs(bv)
                            if (av < 0) != (bv < 0):
                                q = -q
                            return ((q if div else av - q * bv) & m, 0)
                        return ((av // bv) if div else (av % bv), 0)
                elif op == "&":
                    def f():
                        av, ax = fa()
                        bv, bx = fb()
                        if not (ax | bx):
                            return (av & bv, 0)
                        x = (ax | bx) & (av | ax) & (bv | bx)
                        return (av & bv, x)
                elif op == "|":
                    def f():
                        av, ax = fa()
                        bv, bx = fb()
                        if not (ax | bx):
                            return (av | bv, 0)
                        k1 = av | bv
                        return (k1, (ax | bx) & ~k1)
                elif op == "^":
                    def f():
                        av, ax = fa()
                        bv, bx = fb()
                        x = ax | bx
                        return ((av ^ bv) & ~x, x)
                else:
                    def f():
                        av, ax = fa()
                        bv, bx = fb()
                        x = ax | bx
                        return (~(av ^ bv) & m & ~x, x)
                return f
            return _fold(w, s, mk, [a, b])
        if op in ("<<", ">>", "<<<", ">>>", "**"):
            fb = b.mk(b.w, b.s)

            def mk(W, S):
                fa, m = a.mk(W, S), _mask(W)
                xw = (0, m)
                if op in ("<<", "<<<"):
                    def f():
                        n, nx_ = fb()
                        if nx_:
                            return xw
                        if n >= W:
                            return _ZERO
                        v, x = fa()
                        return ((v << n) & m, (x << n) & m)
                elif op == ">>" or not S:
                    if op == "**":
                        def f():
                            n, nx_ = fb()
                            v, x = fa()
                            if nx_ or x:
                                return xw
                            if b.s and n >> (b.w - 1):
                                return xw
                            return (pow(v, n, 1 << W), 0)
                    else:
                        def f():
                            n, nx_ = fb()
                            if nx_:
                                return xw
                            v, x = fa()
                            return (v >> n, x >> n)
                elif op == ">>>":
                    sb = 1 << (W - 1)

                    def f():
                        n, nx_ = fb()
                        if nx_:
                            return xw
                        v, x = fa()
                        if n > W:
                            n = W
                        fill = m ^ (m >> n)
                        rv, rx = v >> n, x >> n
                        if x & sb:
                            rx |= fill
                        elif v & sb:
                            rv |= fill
                        return (rv, rx)
                else:
                    def f():
                        n, nx_ = fb()
                        v, x = fa()
                        if nx_ or x:
                            return xw
                        if b.s and n >> (b.w - 1):
                            return xw
                        return (pow(v, n, 1 << W), 0)
                return f
            return _fold(a.w, a.s, mk, [a, b])
        if op in ("==", "!=", "===", "!==", "<", "<=", ">", ">="):
            W, S = max(a.w, b.w), a.s and b.s
            fa, fb = a.mk(W, S), b.mk(W, S)
            flip = (1 << (W - 1)) if S else 0
            if op in ("==", "!="):
                eq = op == "=="

                def f():
                    av, ax = fa()
                    bv, bx = fb()
                    x = ax | bx
                    if x:
                        if (av ^ bv) & ~x:
                            return _ZERO if eq else _ONE
                        return _X1
                    return _ONE if (av == bv) == eq else _ZERO
            elif op in ("===", "!=="):
                eq = op == "==="

                def f():
                    return _ONE if (fa() == fb()) == eq else _ZERO
            else:
                def f():
                    av, ax = fa()
                    bv, bx = fb()
                    if ax | bx:
                        return _X1
                    av ^= flip
                    bv ^= flip
                    r = av < bv if op == "<" else av <= bv if op == "<=" else av > bv if op == ">" else av >= bv
                    return _ONE if r else _ZERO
            return _fold(1, False, lambda W_, S_: f, [a, b])
        if op in ("&&", "||"):
            fa, fb = a.mk(a.w, a.s), b.mk(b.w, b.s)
            if op == "&&":
                def f():
                    av, ax = fa()
                    if not av and not ax:
                        return _ZERO
                    bv, bx = fb()
                    if not bv and not bx:
                        return _ZERO
                    return _ONE if av and bv else _X1
            else:
                def f():
                    av, ax = fa()
                    if av:
                        return _ONE
                    bv, bx = fb()
                    if bv:
                        return _ONE
                    return _X1 if ax or bx else _ZERO
            return _fold(1, False, lambda W_, S_: f, [a, b])
        raise VErr("operator %s" % op)

    def _cx_call(self, node, scope):
        _, name, args = node
        if name.startswith("$"):
            if name in ("$signed", "$unsigned"):
                e = self.cx(args[0], scope)
                sg = name == "$signed"
                return CE(e.w, sg, lambda W, S: _ext(e.mk(e.w, e.s), e.w, W, S and sg), e.cv)
            if name == "$clog2":
                v = self.const(args[0], scope)
                return _const_ce(32, True, max(0, (v - 1).bit_length()) if v > 0 else 0)
            if name == "$bits":
                e = self.cx(args[0], scope)
                return _const_ce(32, True, e.w)
            if name in ("$countones", "$onehot", "$onehot0", "$isunknown", "$countbits"):
                e = self.cx(args[0], scope)
                fe = e.mk(e.w, e.s)
                if name == "$countones":
                    def f():
                        v, x = fe()
                        return (0, 0xFFFFFFFF) if x else (v.bit_count(), 0)
                    return _fold(32, True, lambda W, S: _ext(f, 32, W, S), [e])
                if name == "$isunknown":
                    def f():
                        return _ONE if fe()[1] else _ZERO
                elif name == "$onehot":
                    def f():
                        v, x = fe()
                        return _X1 if x else (_ONE if v.bit_count() == 1 else _ZERO)
                elif name == "$onehot0":
                    def f():
                        v, x = fe()
                        return _X1 if x else (_ONE if v.bit_count() <= 1 else _ZERO)
                else:
                    raise VErr(name)
                return _fold(1, False, lambda W, S: f, [e])
            raise VErr("system function %s" % name)
        r = scope.get(name)
        if r is None or r[0] != "func":
            raise VErr("unknown function %s" % name)
        fn = r[1]
        self._compile_func(fn)
        if len(args) != len(fn.args):
            raise VErr("argument count")
        for slot, mask in fn.reads.items():
            self._read(slot, mask)
        setters = []
        for (sig, store), a in zip(fn.args, args):
            ce = self.cx(a, scope)
            W = max(sig.w, ce.w)
            setters.append((store, ce.mk(W, ce.s)))
        body, ret, st = fn.body, fn.ret, self.st
        rslot = ret.slot
        dummy = []

        def call():
            vals = [f() for _, f in setters]
            for (store, _), (v, x) in zip(setters, vals):
                store(v, x)
            try:
                body(dummy)
            except _Return:
                pass
            return st[rslot]
        w, sg = ret.w, ret.signed
        return CE(w, sg, lambda W, S: _ext(call, w, W, S and sg))

    def _compile_func(self, fn):
        if fn.done:
            return
        if fn.busy:
            raise VErr("recursive function")
        fn.busy = True
        _, name, d, args, decls, body = fn.ast
        sc = Scope(fn.scope, fn.scope.prefix + name + ".")
        w, s, pr = self._type(d, fn.scope)
        fn.ret = self._alloc(sc.prefix + name, w, s, pr, [], True, False)
        sc.d[name] = ("sig", fn.ret)
        fn.args = []
        for an, ad in args:
            aw, asg, apr = self._type(ad, fn.scope)
            sig = self._alloc(sc.prefix + an, aw, asg, apr, [], True, False)
            sc.d[an] = ("sig", sig)
            fn.args.append((sig, self._store(sig.slot, 0, sig.w, sig.w)))
        saved = self.cr, self.cw
        self.cr, self.cw = {}, {}
        inits = []
        for dcl in decls:
            if dcl[0] == "param":
                self._collect([dcl], sc, [])
            else:
                for sig, init, sc2, _ in self._declare(dcl, sc, local=True):
                    inits.append(("asgn", ("id", sig.name[len(sc.prefix):]), init, True))
        fn.body = self.cs(("block", None, [], inits + list(body)), sc, fn)
        fn.reads = self.cr
        if self.cw:
            raise VErr("function writes a module signal")
        self.cr, self.cw = saved
        fn.done, fn.busy = True, False

    # ------------------------------------------------------------------ assignment targets
    def _store(self, slot, shift, width, total):
        """A closure store(v, x) writing `width` bits at `shift` of the signal in `slot` (total bits wide)."""
        st, fan_s, queued, heap, curp = self.st, self.fan[slot], self.queued, self.heap, self.curp
        m = _mask(width)
        push = heapq.heappush
        if self.local[slot]:
            if shift == 0 and width == total:
                def store(v, x):
                    st[slot] = (v & m, x & m)
            else:
                keep = ~(m << shift)

                def store(v, x):
                    ov, ox = st[slot]
                    st[slot] = ((ov & keep) | ((v & m) << shift), (ox & keep) | ((x & m) << shift))
            return store
        if shift == 0 and width == total:
            def store(v, x):
                v &= m
                x &= m
                old = st[slot]
                if old[0] != v or old[1] != x:
                    st[slot] = (v, x)
                    if fan_s:
                        chg = (old[0] ^ v) | (old[1] ^ x)
                        c = curp[0]
                        for fm, pid in fan_s:
                            if fm & chg and not queued[pid] and pid != c:
                                queued[pid] = True
                                push(heap, pid)
        else:
            keep = ~(m << shift)

            def store(v, x):
                ov, ox = st[slot]
                nv = (ov & keep) | ((v & m) << shift)
                nx_ = (ox & keep) | ((x & m) << shift)
                if nv != ov or nx_ != ox:
                    st[slot] = (nv, nx_)
                    if fan_s:
                        chg = (ov ^ nv) | (ox ^ nx_)
                        c = curp[0]
                        for fm, pid in fan_s:
                            if fm & chg and not queued[pid] and pid != c:
                                queued[pid] = True
                                push(heap, pid)
        return store

    def _wr(self, slot, shift, wmask, v, x):
        """Generic write for targets computed at run time."""
        st = self.st
        ov, ox = st[slot]
        keep = ~(wmask << shift)
        nv = (ov & keep) | ((v & wmask) << shift)
        nx_ = (ox & keep) | ((x & wmask) << shift)
        if nv != ov or nx_ != ox:
            st[slot] = (nv, nx_)
            fan_s = self.fan[slot]
            if fan_s and not self.local[slot]:
                chg = (ov ^ nv) | (ox ^ nx_)
                c, queued = self.curp[0], self.queued
                for fm, pid in fan_s:
                    if fm & chg and not queued[pid] and pid != c:
                        queued[pid] = True
                        heapq.heappush(self.heap, pid)

    def lv(self, node, scope, implicit=False):
        """An assignment target: (width, static store or None, dynamic target function or None).
        The dynamic function returns a list of (slot, shift, wmask, value shift)."""
        if node[0] == "cat":
            parts = [self.lv(e, scope, implicit) for e in node[1]]
            total = sum(p[0] for p in parts)
            pos, items = total, []
            for w, store, dyn in parts:
                pos -= w
                items.append((pos, w, store, dyn))

            def targets():
                out = []
                for pos_, w_, store_, dyn_ in items:
                    for slot, shift, wmask, vs in dyn_():
                        out.append((slot, shift, wmask, vs + pos_))
                return out
            return (total, None, targets)
        name, sels = self._chain(node)
        r = self._resolve(name, sels, scope, implicit)
        if r[0] == "const":
            raise VErr("assignment to a constant")
        _, sig, base, elem, dyn_elem, lo_bit, width, dynbit = r
        if base is not None:
            raise VErr("assignment to a constant")
        if not dyn_elem and dynbit is None:
            if elem is None or lo_bit is None:
                return (width, lambda v, x: None, lambda: [])
            slot = sig.slot + elem
            if isinstance(lo_bit, tuple):  # partly out of range: write the bits that exist
                lb, tot = lo_bit[1], lo_bit[2]
                lo_in, hi_in = max(lb, 0), min(lb + width, tot)
                if hi_in <= lo_in:
                    return (width, lambda v, x: None, lambda: [])
                inner = self._store(slot, lo_in, hi_in - lo_in, sig.w)
                vs = lo_in - lb
                wm = _mask(hi_in - lo_in)
                if not self.local[slot]:
                    self.cw[slot] = self.cw.get(slot, 0) | (wm << lo_in)
                t = [(slot, lo_in, wm, vs)]
                return (width, lambda v, x: inner(v >> vs, x >> vs), lambda: t)
            if not self.local[slot]:
                self.cw[slot] = self.cw.get(slot, 0) | (_mask(width) << lo_bit)
            t = [(slot, lo_bit, _mask(width), 0)]
            return (width, self._store(slot, lo_bit, width, sig.w), lambda: t)
        # dynamic element and / or dynamic bit position
        if dyn_elem:
            if len(dyn_elem) > 1:
                parts = dyn_elem

                def fidx():
                    off = 0
                    for f, w_, sg, lo_, hi_, size_ in parts:
                        v, x = f()
                        if x:
                            return None
                        if sg and v >> (w_ - 1):
                            v -= 1 << w_
                        if v < lo_ or v > hi_:
                            return None
                        off = off * size_ + (v - lo_)
                    return off
            else:
                fi, iw, isg, lo, hi, size = dyn_elem[0]

                def fidx():
                    v, x = fi()
                    if x:
                        return None
                    if isg and v >> (iw - 1):
                        v -= 1 << iw
                    if v < lo or v > hi:
                        return None
                    return v - lo
            for e in range(sig.n):
                if not self.local[sig.slot + e]:
                    self.cw[sig.slot + e] = self.cw.get(sig.slot + e, 0) | _mask(sig.w)
        else:
            if elem is None:
                return (width, lambda v, x: None, lambda: [])
            fidx = lambda: elem
            if not self.local[sig.slot + elem]:
                self.cw[sig.slot + elem] = self.cw.get(sig.slot + elem, 0) | _mask(sig.w)
        base_slot = sig.slot
        m = _mask(width)
        if dynbit is None:
            if lo_bit is None or isinstance(lo_bit, tuple):
                return (width, lambda v, x: None, lambda: [])

            def targets():
                o = fidx()
                return [] if o is None else [(base_slot + o, lo_bit, m, 0)]
        else:
            fi2, iw2, isg2, msb, lsb, esz, size, lo0, kind, cnt = dynbit
            if lo0 is None or isinstance(lo0, tuple):
                return (width, lambda v, x: None, lambda: [])
            desc = msb >= lsb

            def targets():
                o = fidx()
                if o is None:
                    return []
                i, ix = fi2()
                if ix:
                    return []
                if isg2 and i >> (iw2 - 1):
                    i -= 1 << iw2
                p = i - lsb if desc else lsb - i
                if kind == "down":
                    p -= cnt - 1
                if 0 <= p and p + cnt <= size:
                    return [(base_slot + o, lo0 + p * esz, m, 0)]
                if kind == "idx":
                    return []
                lo_in, hi_in = max(p, 0), min(p + cnt, size)
                if hi_in <= lo_in:
                    return []
                return [(base_slot + o, lo0 + lo_in * esz, _mask((hi_in - lo_in) * esz), (lo_in - p) * esz)]
        return (width, None, targets)

    # ------------------------------------------------------------------ statements
    def _has(self, node, kinds):
        if isinstance(node, tuple):
            if node and node[0] in kinds:
                return True
            return any(self._has(c, kinds) for c in node)
        if isinstance(node, list):
            return any(self._has(c, kinds) for c in node)
        return False

    def _assigns(self, node, var):
        if isinstance(node, tuple):
            if node and node[0] == "asgn":
                t = node[1]
                while t[0] in ("idx", "rng", "irng"):
                    t = t[1]
                if t == ("id", var) or (t[0] == "cat" and self._has(t, ("id",)) and ("id", var) in self._flat(t)):
                    return True
            return any(self._assigns(c, var) for c in node)
        if isinstance(node, list):
            return any(self._assigns(c, var) for c in node)
        return False

    def _flat(self, node):
        out = []
        if isinstance(node, tuple):
            if node and node[0] == "id":
                out.append(node)
            for c in node:
                out.extend(self._flat(c))
        elif isinstance(node, list):
            for c in node:
                out.extend(self._flat(c))
        return out

    def cs(self, node, scope, fn=None):
        k = node[0]
        if k == "null":
            return lambda nba: None
        if k == "block":
            _, name, decls, body = node
            sc = scope
            pre = []
            if decls:
                sc = Scope(scope, scope.prefix + (name + "." if name else "blk%d." % len(self.st)))
                for dcl in decls:
                    if dcl[0] == "param":
                        self._collect([dcl], sc, [])
                    else:
                        for sig, init, sc2, _ in self._declare(dcl, sc, local=True):
                            pre.append(("asgn", ("id", sig.name[len(sc.prefix):]), init, True))
            runs = [self.cs(s, sc, fn) for s in pre + list(body)]
            runs = [r for r in runs if r is not None]
            if len(runs) == 1:
                return runs[0]
            if len(runs) == 2:
                r0, r1 = runs

                def run2(nba):
                    r0(nba)
                    r1(nba)
                return run2
            if len(runs) == 3:
                r0, r1, r2 = runs

                def run3(nba):
                    r0(nba)
                    r1(nba)
                    r2(nba)
                return run3

            def run(nba):
                for r in runs:
                    r(nba)
            return run
        if k == "asgn":
            _, lhs, rhs, blocking = node
            width, store, targets = self.lv(lhs, scope)
            ce = self.cx(rhs, scope)
            f = ce.mk(max(width, ce.w), ce.s)
            if ce.cv is not None:
                cval = f()
                f = None
            if blocking:
                if store is not None:
                    if f is None:
                        cv_, cx_ = cval
                        return lambda nba: store(cv_, cx_)

                    def run(nba):
                        v, x = f()
                        store(v, x)
                    return run
                wr = self._wr
                if f is None:
                    f = lambda: cval

                def run(nba):
                    v, x = f()
                    for slot, shift, wmask, vs in targets():
                        wr(slot, shift, wmask, v >> vs, x >> vs)
                return run
            if store is not None:
                if f is None:
                    entry = (store, cval[0], cval[1])
                    return lambda nba: nba.append(entry)

                def run(nba):
                    v, x = f()
                    nba.append((store, v, x))
                return run
            wr = self._wr
            if f is None:
                f = lambda: cval

            def run(nba):
                v, x = f()
                for slot, shift, wmask, vs in targets():
                    nba.append((wr, slot, shift, wmask, v >> vs, x >> vs))
            return run
        if k == "if":
            c = self.cx(node[1], scope)
            fc = c.mk(c.w, c.s)
            a = self.cs(node[2], scope, fn)
            b = self.cs(node[3], scope, fn) if node[3] is not None else None
            if c.cv is not None:
                if c.cv[0]:
                    return a
                return b if b is not None else (lambda nba: None)
            if b is None:
                def run(nba):
                    if fc()[0]:
                        a(nba)
            else:
                def run(nba):
                    if fc()[0]:
                        a(nba)
                    else:
                        b(nba)
            return run
        if k == "case":
            return self._cs_case(node, scope, fn)
        if k == "for":
            return self._cs_for(node, scope, fn)
        if k == "while":
            c = self.cx(node[1], scope)
            fc = c.mk(c.w, c.s)
            body = self.cs(node[2], scope, fn)
            lim = self.LIMIT

            def run(nba):
                n = 0
                while fc()[0]:
                    try:
                        body(nba)
                    except _Continue:
                        pass
                    except _Break:
                        break
                    n += 1
                    if n > lim:
                        raise VErr("endless loop")
            return run
        if k == "repeat":
            n = self.const(node[1], scope)
            body = self.cs(node[2], scope, fn)

            def run(nba):
                for _ in range(n):
                    body(nba)
            return run
        if k == "return":
            if fn is None:
                raise VErr("return outside a function")
            if node[1] is None:
                def run(nba):
                    raise _Return()
                return run
            inner = self.cs(("asgn", ("id", fn.ast[1]), node[1], True), scope, fn)

            def run(nba):
                inner(nba)
                raise _Return()
            return run
        if k == "break":
            def run(nba):
                raise _Break()
            return run
        if k == "continue":
            def run(nba):
                raise _Continue()
            return run
        raise VErr("statement %s" % k)

    def _cs_case(self, node, scope, fn):
        _, kind, e, items = node
        sel = self.cx(e, scope)
        labs = []
        default = None
        for labels, st_ in items:
            body = self.cs(st_, scope, fn)
            if labels is None:
                default = body
            else:
                for l in labels:
                    if l[0] == "range":
                        raise VErr("case inside range")
                    labs.append((self.cx(l, scope), body))
        W = max([sel.w] + [c.w for c, _ in labs])
        S = sel.s and all(c.s for c, _ in labs)
        fs = sel.mk(W, S)
        m = _mask(W)
        if kind == "case" and all(c.cv is not None for c, _ in labs):
            table = {}
            for c, body in labs:
                table.setdefault(c.mk(W, S)(), body)
            get = table.get

            def run(nba):
                b = get(fs(), default)
                if b is not None:
                    b(nba)
            return run
        tests = []
        for c, body in labs:
            if c.cv is not None:
                lv_, lx_ = c.mk(W, S)()
                zm = c.zm & m
                wild = zm if kind in ("casez", "inside") else lx_ if kind == "casex" else 0
                if kind == "inside":
                    wild = lx_
                tests.append((None, lv_ & ~wild, lx_ & ~wild, wild, body))
            else:
                tests.append((c.mk(W, S), 0, 0, 0, body))
        casex = kind == "casex"
        casez = kind == "casez"

        def run(nba):
            sv, sx = fs()
            for f, lv_, lx_, wild, body in tests:
                if f is not None:
                    lv_, lx_ = f()
                    wild = lx_ if casex else 0
                    if wild:
                        lv_, lx_ = lv_ & ~wild, 0
                if casex:
                    w2 = wild | sx
                    if (sv ^ lv_) & ~w2 == 0:
                        body(nba)
                        return
                elif wild:
                    if (sv & ~wild) == lv_ and (sx & ~wild) == lx_:
                        body(nba)
                        return
                elif sv == lv_ and sx == lx_:
                    body(nba)
                    return
            if default is not None:
                default(nba)
        return run

    def _cs_for(self, node, scope, fn):
        _, decl, init, cond, step, body = node
        sc = scope
        var = init[1][1] if init[0] == "asgn" and init[1][0] == "id" else None
        vw, vs = 32, True
        if decl is not None:
            vw, vs, _ = self._type(decl[1], scope)
        elif var is not None:
            r = scope.get(var)
            if r is not None and r[0] == "sig":
                vw, vs = r[1].w, r[1].signed
        # static unrolling: the loop variable becomes a constant in each iteration
        if (var is not None and step[0] == "asgn" and step[1] == ("id", var) and not self._assigns(body, var)):
            try:
                ice = self.cx(init[2], scope)
                if ice.cv is not None and not ice.cv[1]:
                    saved = (dict(self.cr), dict(self.cw), len(self.st))
                    runs, v, n, ok = [], ice.mk(max(vw, ice.w), ice.s)()[0] & _mask(vw), 0, True
                    while True:
                        sci = Scope(scope, scope.prefix)
                        sci.d[var] = ("const", _const_ce(vw, vs, v))
                        cce = self.cx(cond, sci)
                        if cce.cv is None:
                            ok = False
                            break
                        if not cce.cv[0]:
                            break
                        runs.append(self.cs(body, sci, fn))
                        sce = self.cx(step[2], sci)
                        if sce.cv is None or sce.cv[1]:
                            ok = False
                            break
                        v = sce.mk(max(vw, sce.w), sce.s)()[0] & _mask(vw)
                        n += 1
                        if n > 20000:
                            ok = False
                            break
                    if ok:
                        self.n_unrolled += n
                        has_bc = self._has(body, ("break", "continue"))
                        final = None
                        r = scope.get(var)
                        if decl is None and r is not None and r[0] == "sig":  # the variable keeps its last value
                            fs_ = self._store(r[1].slot, 0, r[1].w, r[1].w)
                            final = lambda nba, fs_=fs_, v=v: fs_(v, 0)
                        if not has_bc:
                            def run(nba):
                                for r_ in runs:
                                    r_(nba)
                                if final:
                                    final(nba)
                        else:
                            def run(nba):
                                try:
                                    for r_ in runs:
                                        try:
                                            r_(nba)
                                        except _Continue:
                                            pass
                                except _Break:
                                    pass
                        return run
                    self.cr, self.cw = saved[0], saved[1]
            except VErr:
                raise
        if decl is not None:
            sc = Scope(scope, scope.prefix + "for%d." % len(self.st))
            self._declare(decl, sc, local=True)
        ri = self.cs(init, sc, fn)
        c = self.cx(cond, sc)
        fc = c.mk(c.w, c.s)
        rs = self.cs(step, sc, fn)
        rb = self.cs(body, sc, fn)
        lim = self.LIMIT

        def run(nba):
            ri(nba)
            n = 0
            while fc()[0]:
                try:
                    rb(nba)
                except _Continue:
                    pass
                except _Break:
                    break
                rs(nba)
                n += 1
                if n > lim:
                    raise VErr("endless loop")
        return run

    # ------------------------------------------------------------------ processes
    def _process(self, it, scope):
        k = it[0]
        self.cr, self.cw = {}, {}
        if k == "assign":
            width, store, targets = self.lv(it[1], scope, implicit=True)
            ce = self.cx(it[2], scope)
            f = ce.mk(max(width, ce.w), ce.s)
            if store is not None:
                def run():
                    v, x = f()
                    store(v, x)
            else:
                wr = self._wr

                def run():
                    v, x = f()
                    for slot, shift, wmask, vs in targets():
                        wr(slot, shift, wmask, v >> vs, x >> vs)
            self.comb.append((run, self.cr, self.cw, "assign"))
        elif k == "varinit":
            _, sig, init = it
            ce = self.cx(init, scope)
            f = ce.mk(max(sig.w, ce.w), ce.s)
            self.silent.append((sig.slot, sig.w, f))
        elif k == "gate":
            _, g, terms = it
            if g in ("not", "buf"):
                outs, ins = terms[:-1], terms[-1:]
            else:
                outs, ins = terms[:1], terms[1:]
            e = ins[0]
            base = {"and": "&", "nand": "&", "or": "|", "nor": "|", "xor": "^", "xnor": "^"}.get(g)
            for t in ins[1:]:
                e = ("bin", base, e, t)
            if len(ins) == 1 and g not in ("not", "buf"):
                raise VErr("gate with one input")
            if g in ("nand", "nor", "xnor", "not"):
                e = ("un", "~", e)
            for o in outs:
                self._process(("assign", o, e), scope)
        elif k == "always":
            _, kw, sens, st_ = it
            edges = [s for s in sens if s[0]] if isinstance(sens, list) else []
            if edges:
                if len(edges) != len(sens):
                    raise VErr("mixed sensitivity list")
                trig = []
                for edge, e in sens:
                    name, sels = self._chain(e)
                    r = self._resolve(name, sels, scope)
                    if r[0] != "sig" or r[4] or r[7] is not None or r[3] is None or not isinstance(r[5], int):
                        raise VErr("edge on an expression")
                    trig.append((r[1].slot + r[3], r[5], edge == "posedge"))  # a vector: its lowest bit
                self.cr, self.cw = {}, {}
                body = self.cs(st_, scope)
                self.edge.append((body, trig))
            else:
                body = self.cs(st_, scope)
                reads = self.cr
                if isinstance(sens, list):  # an explicit level-sensitive list
                    self.cr = {}
                    for _, e in sens:
                        self.cx(e, scope)
                    reads = self.cr
                kind = "comb" if kw in ("always_comb", "always_latch") else "star"

                def run(body=body):
                    nba = []
                    body(nba)
                    for ent in nba:
                        ent[0](*ent[1:])
                self.comb.append((run, reads, self.cw, kind))
        elif k == "initial":
            body = self.cs(it[1], scope)
            self.inits.append(body)
        else:
            raise VErr("module item %s" % k)

    def _finalize(self):
        n = len(self.comb)
        writers = {}
        for i, (run, reads, writes, kind) in enumerate(self.comb):
            for slot, m in writes.items():
                writers.setdefault(slot, []).append((m, i))
        succ, indeg = [set() for _ in range(n)], [0] * n
        for j, (run, reads, writes, kind) in enumerate(self.comb):
            for slot, m in reads.items():
                for wm, i in writers.get(slot, ()):
                    if i != j and wm & m and j not in succ[i]:
                        succ[i].add(j)
                        indeg[j] += 1
        ready = [i for i in range(n) if indeg[i] == 0]
        heapq.heapify(ready)
        order, seen = [], [False] * n
        while len(order) < n:
            if not ready:  # a cycle: take the first process not placed yet
                i = next(i for i in range(n) if not seen[i])
            else:
                i = heapq.heappop(ready)
                if seen[i]:
                    continue
            seen[i] = True
            order.append(i)
            for j in succ[i]:
                indeg[j] -= 1
                if indeg[j] == 0 and not seen[j]:
                    heapq.heappush(ready, j)
        self.procs = [None] * n
        self.t0 = []
        for pid, i in enumerate(order):
            run, reads, writes, kind = self.comb[i]
            self.procs[pid] = run
            for slot, m in reads.items():
                self.fan[slot].append((m, pid))
            if kind != "star":
                self.t0.append(pid)
        self.queued.extend([False] * n)
        trigs = {}
        for idx, (body, trig) in enumerate(self.edge):
            for slot, bit, pos in trig:
                t = trigs.setdefault((slot, bit), [slot, bit, 2, [], []])
                t[3 if pos else 4].append(idx)
        self.trigs = list(trigs.values())
        self.edge_bodies = [b for b, _ in self.edge]
        self.in_ports = [(n, s) for n, d, s in self.ports if d == "input"]
        self.out_ports = [(n, s) for n, d, s in self.ports if d == "output"]
        self.in_store = {n: self._store(s.slot, 0, s.w, s.w) for n, s in self.in_ports}
        self.has_edges = bool(self.edge)
        self.base_init = list(self.init_vals)

    # ------------------------------------------------------------------ running
    def start(self, silent_inputs=()):
        """Time 0 before the testbench drives anything: initial values, initial blocks, continuous assignments.
        silent_inputs: (port name, value) pairs that hold a value from the start without an event (the clock)."""
        st = self.st
        st[:] = self.base_init
        del self.heap[:]
        for i in range(len(self.queued)):
            self.queued[i] = False
        self.curp[0] = -1
        for slot, w, f in self.silent:
            v, x = f()
            st[slot] = (v & _mask(w), x & _mask(w))
        for name, val in silent_inputs:
            st[self.top.d[name][1].slot] = val
        for t in self.trigs:
            v, x = st[t[0]]
            t[2] = 2 if (x >> t[1]) & 1 else (v >> t[1]) & 1
        for pid in self.t0:
            self.queued[pid] = True
            heapq.heappush(self.heap, pid)
        for body in self.inits:
            nba = []
            body(nba)
            for ent in nba:
                ent[0](*ent[1:])

    def settle(self):
        heap, procs, queued, curp = self.heap, self.procs, self.queued, self.curp
        pop = heapq.heappop
        n = 0
        while heap:
            pid = pop(heap)
            queued[pid] = False
            curp[0] = pid
            procs[pid]()
            n += 1
            if n > self.LIMIT:
                curp[0] = -1
                raise VErr("combinational loop")
        curp[0] = -1

    def fire(self):
        st = self.st
        fired = None
        for t in self.trigs:
            v, x = st[t[0]]
            b = 2 if (x >> t[1]) & 1 else (v >> t[1]) & 1
            p = t[2]
            if b != p:
                t[2] = b
                if p == 0 or b == 1:
                    lst = t[3]
                else:
                    lst = t[4]
                if lst:
                    if fired is None:
                        fired = list(lst)
                    else:
                        for i in lst:
                            if i not in fired:
                                fired.append(i)
        if not fired:
            return False
        if len(fired) > 1:
            fired.sort()
        nba = []
        bodies = self.edge_bodies
        for i in fired:
            bodies[i](nba)
        for ent in nba:
            ent[0](*ent[1:])
        return True

    def run_events(self):
        n = 0
        while True:
            self.settle()
            if not self.has_edges or not self.fire():
                return
            n += 1
            if n > 1000:
                raise VErr("event loop")

    def get(self, name):
        r = self.top.get(name)
        return self.st[r[1].slot]


# ---------------------------------------------------------------------------------------------------------------
# Part 3: the whole design. Blocks are simulated one after another over a list of phases, each block reading the
# recorded outputs of the blocks before it (the generated top module only wires earlier blocks into later ones).
# Phase 0 is time 0. Cycle c then has three phases: 3c+1 the rising clock edge (time 10c+5), 3c+2 the falling edge
# (time 10c+10) and 3c+3 the moment the testbench changes the inputs (time 10c+11).
# The testbench samples the outputs just before each clock edge takes effect.
# ---------------------------------------------------------------------------------------------------------------
def rand_stream():
    """Icarus Verilog's $random with the default seed, as unsigned 32-bit values."""
    seed = 0
    while True:
        if seed == 0:
            seed = 259341593
        seed = (69069 * seed + 1) & 0xFFFFFFFF
        c = 1.0 + (seed >> 9) * 0.00000011920928955078125
        c = c + (c * 0.00000011920928955078125)
        r = (4294967296.0 * (c - 1.0)) - 2147483648.0
        i = int(r) if r >= 0 else -int(-(r - 1))
        if i < -2147483648:
            i = -2147483648
        if i >= 2147483648:
            i = 2147483647
        yield i & 0xFFFFFFFF


def split_modules(text):
    """[(name, start, end, block text start)] for every module; 'block text start' is where the module's source
    file began (after the blank line the generator puts between two modules)."""
    out, prev_end = [], 0
    for m in re.finditer(r"^module\s+(\w+)\b.*?^endmodule\b[^\n]*\n?", text, re.S | re.M):
        start = prev_end
        if text.startswith("\n", start) and out:
            start += 1
        out.append((m.group(1), m.start(), m.end(), min(start, m.start())))
        prev_end = m.end()
    return out


class Tb:
    """What the generated testbench does: the inputs in order, their widths, and the number of cycles."""

    def __init__(self, tb_text):
        m = re.search(r"repeat\s*\((\d+)\)\s*begin\s*@\(negedge clk\);\s*#1;(.*?)\bend\b", tb_text, re.S)
        if not m:
            raise VErr("testbench stimulus not found")
        self.cycles = int(m.group(1))
        self.stim = []  # (name, number of $random calls) in order; reset last
        for line in m.group(2).split(";"):
            line = line.strip()
            if not line:
                continue
            mm = re.fullmatch(r"(\w+)\s*=\s*(.*)", line, re.S)
            if not mm:
                raise VErr("stimulus line")
            name, rhs = mm.group(1), mm.group(2).strip()
            if name == "reset":
                if not re.fullmatch(r"\(\$random & 255\) == 0", rhs):
                    raise VErr("reset stimulus")
                self.stim.append(("reset", 1))
            elif rhs == "$random":
                self.stim.append((name, 1))
            elif re.fullmatch(r"\{\s*\$random(\s*,\s*\$random)*\s*\}", rhs):
                self.stim.append((name, rhs.count("$random")))
            else:
                raise VErr("stimulus expression")
        if not self.stim or self.stim[-1][0] != "reset":
            raise VErr("reset is not the last stimulus")
        if not re.search(r"reset = 1;.*?repeat \(3\) @\(negedge clk\);\s*#1 reset = 0;", tb_text, re.S):
            raise VErr("testbench preamble")
        self.widths = {}
        for mm in re.finditer(r"^\s*(?:logic|wire|reg)\s*(?:\[(\d+):0\])?\s*(\w+)\s*;", tb_text, re.M):
            self.widths[mm.group(2)] = int(mm.group(1)) + 1 if mm.group(1) else 1
        self.inputs = [n for n, _ in self.stim[:-1]]
        self.outputs = [mm.group(1) for mm in re.finditer(r"^\s*wire\s*(?:\[\d+:0\])?\s*(\w+)\s*;", tb_text, re.M)]
        self.n_samples = 2 * (self.cycles + 4)
        self.n_phases = 3 * (self.cycles + 3) + 2  # up to the last falling edge that is sampled

    def traces(self, n_phases):
        """reset and every input, one value per phase."""
        tr = {n: [] for n in self.inputs}
        tr["reset"] = []
        rs = rand_stream()
        cur = {n: (0, 0) for n in self.inputs}
        cur["reset"] = (1, 0)
        names = list(tr)
        for p in range(n_phases):
            if p >= 3 and p % 3 == 0:
                c = p // 3 - 1  # the cycle whose input change this is
                if c == 2:
                    cur["reset"] = (0, 0)
                elif 3 <= c < 3 + self.cycles:
                    for name, k in self.stim:
                        v = 0
                        for _ in range(k):
                            v = (v << 32) | next(rs)
                        if name == "reset":
                            cur["reset"] = (1 if (v & 255) == 0 else 0, 0)
                        else:
                            cur[name] = (v & _mask(self.widths[name]), 0)
            for n in names:
                tr[n].append(cur[n])
        return tr


def sample_phase(s):
    """The phase whose settled values sample s sees (sample 0 is the first rising edge, at time 5)."""
    return 3 * (s // 2) + (s & 1)


def sample_time(s):
    return 5 * (s + 1)


def _names(node):
    out = []
    if isinstance(node, tuple):
        if node and node[0] == "id":
            out.append(node[1])
        else:
            for c in node:
                out.extend(_names(c))
    elif isinstance(node, list):
        for c in node:
            out.extend(_names(c))
    return out


def _tev(node, widths):
    """Compile a connection expression over top-level signals into arr(traces, n) -> list of values, and its width."""
    k = node[0]
    if k == "id":
        n = node[1]
        if n not in widths:
            raise VErr("unknown top-level signal %s" % n)
        return (lambda tr, cnt: tr[n]), widths[n]
    if k == "num":
        w = node[1] if node[1] is not None else 32
        val = (node[3], node[4])
        return (lambda tr, cnt: [val] * cnt), w
    if k == "un" and node[1] == "~":
        f, w = _tev(node[2], widths)
        m = _mask(w)
        return (lambda tr, cnt: [(~v & m & ~x, x) for v, x in f(tr, cnt)]), w
    if k in ("idx", "rng") and node[1][0] == "id":
        f, w = _tev(node[1], widths)
        if k == "idx":
            hi = lo = node[2]
        else:
            hi, lo = node[2], node[3]
        if hi[0] != "num" or lo[0] != "num":
            raise VErr("connection select")
        hi, lo = hi[3], lo[3]
        if lo > hi or hi >= w:
            raise VErr("connection select range")
        m = _mask(hi - lo + 1)
        return (lambda tr, cnt: [((v >> lo) & m, (x >> lo) & m) for v, x in f(tr, cnt)]), hi - lo + 1
    if k == "cat":
        parts = [_tev(e, widths) for e in node[1]]

        def g(tr, cnt):
            out = parts[0][0](tr, cnt)
            for f, w in parts[1:]:
                out = [((av << w) | bv, (ax << w) | bx) for (av, ax), (bv, bx) in zip(out, f(tr, cnt))]
            return out
        return g, sum(w for _, w in parts)
    raise VErr("connection expression")


class Design:
    """TopModule.sv split into blocks and the top module's wiring."""

    def __init__(self, text):
        self.text = text
        self.mods, self.spans = {}, {}
        for name, s, e, bs in split_modules(text):
            self.mods[name] = text[s:e]
            self.spans[name] = (s, e, bs)
        if "TopModule" not in self.mods:
            raise VErr("no TopModule")
        top = parse_modules(self.mods["TopModule"])[0]
        self.widths = {}
        self.top_in, self.top_out, self.blocks = [], [], []
        for it in top[3]:
            if it[0] == "decl":
                d = it[1]
                w = 1
                for a, b in d["ranges"]:
                    if a[0] != "num" or b is None or b[0] != "num":
                        raise VErr("top range")
                    w *= abs(a[3] - b[3]) + 1
                for n, dims, init in it[2]:
                    if dims or init is not None:
                        raise VErr("top declaration")
                    self.widths[n] = w
                    if it[3] == "input":
                        self.top_in.append(n)
                    elif it[3] == "output":
                        self.top_out.append(n)
            elif it[0] == "inst":
                _, mod, inst, conns = it
                if mod not in self.mods:
                    raise VErr("unknown module %s" % mod)
                self.blocks.append(dict(inst=inst, mod=mod, conns=conns))
            else:
                raise VErr("top item %s" % it[0])
        self.asts = {}
        # what each block reads and drives, from the connection text alone (port directions come from the block)
        for b in self.blocks:
            heads = _port_dirs(self.mods[b["mod"]])
            b["reads"], b["drives"] = set(), set()
            for k, (pn, e) in enumerate(b["conns"]):
                if e is None:
                    continue
                d = heads.get(pn) if pn is not None else None
                if d == "output":
                    b["drives"] |= set(_names(e))
                else:
                    b["reads"] |= set(_names(e)) - {"clk"}
        self.driver = {}
        for k, b in enumerate(self.blocks):
            for n in b["drives"]:
                self.driver[n] = k

    def ast(self, modname):
        if modname not in self.asts:
            self.asts[modname] = parse_modules(self.mods[modname])[0]
        return self.asts[modname]

    def cone(self, k):
        """Blocks that depend on block k (k itself included), and the top-level outputs they drive."""
        sigs, blocks = set(self.blocks[k]["drives"]), {k}
        for j in range(k + 1, len(self.blocks)):
            if self.blocks[j]["reads"] & sigs:
                blocks.add(j)
                sigs |= self.blocks[j]["drives"]
        return blocks, {n for n in sigs if n in self.top_out}

    def block_text(self, modname):
        s, e, bs = self.spans[modname]
        return self.text[bs:e]


def _port_dirs(mod_text):
    """Port name -> direction, read from the module header or the body declarations."""
    out = {}
    t = re.sub(r"//[^\n]*|/\*.*?\*/", "", mod_text, flags=re.S)
    for m in re.finditer(r"\b(input|output|inout)\b([^;)]*?)(?=\b(?:input|output|inout)\b|\)\s*;|;)", t, re.S):
        d = m.group(1)
        body = re.sub(r"\[[^\]]*\]", " ", m.group(2))
        for n in re.findall(r"[A-Za-z_]\w*", body):
            if n not in ("wire", "reg", "logic", "signed", "unsigned", "var", "bit", "integer", "int", "tri"):
                out.setdefault(n, d)
    return out


def sim_block(rec, rows, p0):
    """Run one block over the phases p0.. with one tuple of input values per phase. Returns one tuple of output
    values per phase. The block's model keeps its state, so a later call can continue."""
    model, ins, outs, clk = rec["model"], rec["ins"], rec["outs"], rec["clk"]
    st = model.st
    last = rec["last"]
    out_rows = []
    add = out_rows.append
    if clk:
        cstore, act, trig, cslot = rec["clk_store"], rec["act"], rec["trig"], rec["clk_slot"]
    run_events, fire = model.run_events, model.fire
    prev = rec["prev_out"]
    p = p0
    for vals in rows:
        if p == 0:
            model.start([(clk, (0, 0))] if clk else ())
            for store, (v, x) in zip(ins, vals):
                store(v, x)
            run_events()
            last = vals
        else:
            ph = p % 3
            if clk and ph != 0:
                level = 1 if ph == 1 else 0
                if act[1 - level]:
                    cstore(level, 0)
                    fire()
                    if vals != last:
                        for store, (v, x) in zip(ins, vals):
                            store(v, x)
                        last = vals
                    run_events()
                else:
                    st[cslot] = (level, 0)
                    if trig is not None:
                        trig[2] = level
                    if vals != last:
                        for store, (v, x) in zip(ins, vals):
                            store(v, x)
                        last = vals
                        run_events()
                    else:
                        add(prev)
                        p += 1
                        continue
            elif vals != last:
                for store, (v, x) in zip(ins, vals):
                    store(v, x)
                last = vals
                run_events()
            else:
                add(prev)
                p += 1
                continue
        prev = tuple([(st[slot][0] & m, st[slot][1] & m) for slot, m in outs])
        add(prev)
        p += 1
    rec["last"], rec["prev_out"] = last, prev
    return out_rows


class TopSim:
    """Simulates a design over the testbench's stimulus and can re-run it with one block replaced."""

    def __init__(self, design, tb, in_tr):
        self.d, self.tb = design, tb
        self.widths = design.widths
        self.tr = dict(in_tr)
        self.pos = 0
        self.recs, self.err = [], {}
        for k, b in enumerate(design.blocks):
            try:
                self.recs.append(self.bind(k, Model(design.ast(b["mod"]))))
                for n in self.recs[-1]["out_names"]:
                    self.tr[n] = []
            except VErr as e:
                self.recs.append(None)
                self.err[k] = str(e)
        self.ok = [r is not None for r in self.recs]
        for k, b in enumerate(design.blocks):  # a block is usable only if everything it reads is
            if self.ok[k]:
                for n in b["reads"]:
                    if n not in self.tr:
                        self.ok[k] = False
                        self.err[k] = "reads %s, which is not available" % n
                if not self.ok[k]:
                    for n in self.recs[k]["out_names"]:
                        self.tr.pop(n, None)
        self.scratch = {}

    def bind(self, k, model):
        """Connect a model of block k to the top-level signals."""
        b = self.d.blocks[k]
        ports = {n: (d, s) for n, d, s in model.ports}
        conns = b["conns"]
        if conns and conns[0][0] is None:
            if len(conns) != len(model.ports):
                raise VErr("positional connection count")
            conns = [(model.ports[i][0], e) for i, (_, e) in enumerate(conns)]
        ins, arrs, outs, out_names, clk = [], [], [], [], None
        for pn, e in conns:
            if pn not in ports:
                raise VErr("unknown port %s" % pn)
            d, sig = ports[pn]
            if d == "input":
                if e is None:
                    continue
                if e == ("id", "clk"):
                    clk = pn
                    continue
                f, w = _tev(e, self.widths)
                ins.append(model.in_store[pn])
                arrs.append(f)
            elif d == "output":
                if e is None:
                    continue
                if e[0] != "id" or e[1] not in self.widths:
                    raise VErr("output connection")
                outs.append((sig.slot, _mask(min(sig.w, self.widths[e[1]]))))
                out_names.append(e[1])
            else:
                raise VErr("inout port")
        rec = dict(k=k, model=model, ins=ins, arrs=arrs, outs=outs, out_names=out_names, clk=clk, last=None,
                   prev_out=None, rows=[])
        if clk is not None:
            sig = ports[clk][1]
            rec["clk_slot"], rec["clk_store"] = sig.slot, model.in_store[clk]
            pos = neg = False
            trig = None
            for t in model.trigs:
                if t[0] == sig.slot and t[1] == 0:
                    pos, neg, trig = bool(t[3]), bool(t[4]), t
            data = bool(model.fan[sig.slot])
            rec["act"], rec["trig"] = (pos or data, neg or data), trig
        return rec

    def rows(self, rec, tr, n):
        cols = [f(tr, n) for f in rec["arrs"]]
        if not cols:
            return [()] * n
        return list(zip(*cols))[:n]

    def run(self, upto):
        """Simulate every usable block up to phase `upto` (exclusive)."""
        if upto <= self.pos:
            return
        for k, rec in enumerate(self.recs):
            if not self.ok[k]:
                continue
            rows = self.rows(rec, self.tr, upto)
            out_rows = sim_block(rec, rows[self.pos:], self.pos)
            rec["rows"] = rows
            for i, n in enumerate(rec["out_names"]):
                self.tr[n].extend([r[i] for r in out_rows])
        self.pos = upto

    def with_block(self, k, model, upto):
        """The traces that change when block k is replaced by `model`, up to phase `upto`: {signal: values}.
        None if a block that would have to be re-run is not usable."""
        rec = self.bind(k, model)
        out_rows = sim_block(rec, self.recs[k]["rows"][:upto], 0)
        changed = {}
        for i, n in enumerate(rec["out_names"]):
            col = [r[i] for r in out_rows]
            if col != self.tr[n][:upto]:
                changed[n] = col
        if not changed:
            return changed
        tr2 = None
        for j in range(k + 1, len(self.recs)):
            b = self.d.blocks[j]
            if not (b["reads"] & set(changed)):
                continue
            if not self.ok[j]:
                return None
            if tr2 is None:
                tr2 = dict(self.tr)
            tr2.update(changed)
            if j not in self.scratch:
                self.scratch[j] = self.bind(j, Model(self.d.ast(b["mod"])))
            sj = self.scratch[j]
            rows = self.rows(sj, tr2, upto)
            if rows == self.recs[j]["rows"][:upto]:
                continue
            sj["last"] = sj["prev_out"] = None
            out_rows = sim_block(sj, rows, 0)
            for i, n in enumerate(sj["out_names"]):
                col = [r[i] for r in out_rows]
                if col != self.tr[n][:upto]:
                    changed[n] = col
        return changed


def mismatch(e, g):
    """The testbench's test: a bit is wrong where the expected value is known and the design's differs or is x."""
    return ((e[0] ^ g[0]) | g[1]) & ~e[1] != 0


def hexs(val, w):
    v, x = val
    out = []
    nd = (w + 3) // 4
    for i in range(nd - 1, -1, -1):
        bits = min(4, w - 4 * i)
        xm = (x >> (4 * i)) & 15
        if xm == _mask(bits):
            out.append("x")
        elif xm:
            out.append("X")
        else:
            out.append("%x" % ((v >> (4 * i)) & 15))
    return "".join(out)


def make_log(tb, widths, got_tr, exp_tr, in_tr, shown=5):
    """The log the testbench would print for a design (got) against expected values (exp), both as traces."""
    lines, errors = [], 0
    per = {n: [0, 0] for n in tb.outputs}
    outs = [(n, got_tr[n], exp_tr[n]) for n in tb.outputs]
    for s in range(tb.n_samples):
        p = sample_phase(s)
        bad = False
        for n, g, e in outs:
            ev, ex = e[p]
            gv, gx = g[p]
            if ((ev ^ gv) | gx) & ~ex:
                bad = True
                if per[n][0] == 0:
                    per[n][1] = sample_time(s)
                per[n][0] += 1
        if bad:
            errors += 1
            if len(lines) < shown:
                ins = ", ".join("%s=%s" % (n, hexs(in_tr[n][p], widths[n])) for n in ["reset"] + tb.inputs)
                got = ", ".join("%s=%s" % (n, hexs(got_tr[n][p], widths[n])) for n in tb.outputs)
                exp = ", ".join("%s=%s" % (n, hexs(exp_tr[n][p], widths[n])) for n in tb.outputs)
                lines.append("Mismatch at time %d. Inputs %s. Got %s. Expected %s." % (sample_time(s), ins, got, exp))
    hints = []
    for n in tb.outputs:
        if per[n][0]:
            hints.append("Hint: Output '%s' has %d mismatches. First mismatch occurred at time %d." % (n, per[n][0], per[n][1]))
        else:
            hints.append("Hint: Output '%s' has no mismatches." % n)
    hints.append("Hint: Total mismatched samples is %d out of %d samples" % (errors, tb.n_samples))
    return lines, hints, errors


class Log:
    """sim.log parsed: the shown mismatches and the per-output counts."""

    def __init__(self, text):
        self.shown = []  # (time, inputs dict, got dict, expected dict) with hex strings
        for l in text.split("\n"):
            if l.startswith("Mismatch at time"):
                m = re.fullmatch(r"Mismatch at time (\d+)\. Inputs (.*?)\. Got (.*?)\. Expected (.*?)\.", l.strip())
                if not m:
                    raise VErr("log line")
                kv = lambda s: dict(x.split("=") for x in s.split(", "))
                self.shown.append((int(m.group(1)), kv(m.group(2)), kv(m.group(3)), kv(m.group(4))))
        self.hints = {}
        for name, n, t in re.findall(r"Output '(\w+)' has (\d+) mismatches\. First mismatch occurred at time (\d+)\.", text):
            self.hints[name] = (int(n), int(t))
        for name in re.findall(r"Output '(\w+)' has no mismatches\.", text):
            self.hints[name] = (0, 0)
        m = re.search(r"Total mismatched samples is (\d+) out of (\d+) samples", text)
        self.total = (int(m.group(1)), int(m.group(2))) if m else None
        self.hint_lines = [l for l in text.split("\n") if l.startswith("Hint:")]
        self.mismatch_lines = [l for l in text.split("\n") if l.startswith("Mismatch at time")]


# ---------------------------------------------------------------------------------------------------------------
# Part 4a: the generator's own fault injector (inject.py) and lint (compose_expected.py), copied verbatim.
# ---------------------------------------------------------------------------------------------------------------
def _gen_tools():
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


    import collections
    V3 = V4 = True
    SIZED = re.compile(r"(\d*)'([sS]?)([bBoOdDhH])([0-9a-fA-F_]+)")
    CONST = re.compile(r"\d*'[bBdDhHoO][0-9a-fA-FxXzZ_?]+|\b\d+\b")

    def literal(s):
        s = s.replace("_", "")
        m = re.fullmatch(r"(\d*)'([bdhBDH])([0-9a-fA-F]+)", s)
        return int(m.group(3), {"b": 2, "d": 10, "h": 16}[m.group(2).lower()]) if m else int(s)


    def lint(text):
        """Surface marks a reader could spot without understanding the circuit, per module."""
        marks = set()
        text = re.sub(r"//[^\n]*|/\*.*?\*/", "", text, flags=re.S)
        for m in re.finditer(r"\bmodule\s+(\w+)\s*\((.*?)\);(.*?)\bendmodule\b", text, re.S):
            name, head, body = m.groups()
            for item in head.split(","):
                if re.match(r"\s*input\b", item):
                    p = re.findall(r"[A-Za-z_]\w*", item)[-1]
                    if not re.search(rf"\b{re.escape(p)}\b", body):
                        marks.add((name, "unused input " + p))
            for case in re.finditer(r"\bcase[zx]?\b(.*?)\bendcase\b", body, re.S):
                vals = []
                for lab in re.findall(r"^\s*((?:(?:\d+)?'[bBdDhH][0-9a-fA-F_]+|\d+)(?:\s*,\s*(?:(?:\d+)?'[bBdDhH][0-9a-fA-F_]+|\d+))*)\s*:", case.group(1), re.M):
                    vals += [literal(v.strip()) for v in lab.split(",")]
                if len(vals) != len(set(vals)):
                    marks.add((name, "duplicate case label"))
                vals = sorted(set(vals))
                if len(vals) >= 3:
                    gaps = set(range(min(vals), max(vals) + 1)) - set(vals)
                    if 0 < len(gaps) <= 2:
                        marks.add((name, f"case label gap {sorted(gaps)}"))
            rest = re.sub(r"\b(?:localparam|parameter)\b[^;]*;", "", body)
            for p in re.findall(r"\b([A-Za-z_]\w*)\s*=", " ".join(re.findall(r"\b(?:localparam|parameter)\b([^;]*);", body))):
                n_all = len(re.findall(rf"\b{p}\b", rest))
                n_label = len(re.findall(rf"^\s*{p}\s*(?:,[^:\n]*)?:", rest, re.M))
                if n_all == 0:
                    marks.add((name, "unused parameter " + p))
                elif n_all == n_label:
                    marks.add((name, "parameter only used as a case label " + p))
                elif n_label == 0 and re.search(r"\bcase\b", rest):
                    marks.add((name, "parameter without a case arm " + p))
            flat = re.sub(r"\s", "", body)
            if "(!(" in flat:
                marks.add((name, "negation written (!(x))"))
            for kind, tok, _ in tokenize(body):  # every operator, so one the module did not use before shows as new
                if kind == "op" and tok not in "()[]{};,.:@#'\"=":
                    marks.add((name, "operator " + tok))
            for case in re.finditer(r"\bcase[zx]?\s*\((.*?)\)(.*?)\bendcase\b", body, re.S):
                sel, items = case.group(1).strip(), case.group(2)
                labs = re.findall(r"(?:^|,)\s*(\d+)'[bBdDhH]([0-9a-fA-F_]+)(?=\s*[,:])", items, re.M)
                if labs and not re.search(r"\bdefault\b", items) and len({w for w, _ in labs}) == 1 and int(labs[0][0]) <= 10:
                    vals ={literal(m.group(0).strip()) for m in re.finditer(r"\d+'[bBdDhH][0-9a-fA-F_]+(?=\s*[,:])", items)}
                    if len(vals) < 2 ** int(labs[0][0]):
                        marks.add((name, f"case ({sel}) without default leaves values uncovered"))
            for case in re.finditer(r"\bcase[zx]?\s*\((.*?)\)(.*?)\bendcase\b", body, re.S):  # version 3 code review gaps
                arms = re.findall(r"^\s*([^:\n?]+?)\s*:\s*([^\n]*?);\s*$", case.group(2), re.M)
                if arms and all(l.strip() == "default" for l, _ in arms):
                    marks.add((name, f"case ({case.group(1).strip()}) with only a default"))
                rhs = [re.sub(r"\s", "", s.split("=", 1)[1]) for l, s in arms if "=" in s and "begin" not in s]
                if len(rhs) >= 2 and len(set(rhs)) == 1:
                    marks.add((name, f"case ({case.group(1).strip()}) arms all assign the same value"))
            comps = collections.Counter()
            for x, k in re.findall(r"([\w\[\]:{}, ]+?)\s*==\s*(\d*'[bdhBDH][0-9a-fA-F_]+|\d+)\s*\?", body):
                try:
                    comps[(re.sub(r"\s", "", x), literal(k))] += 1
                except (ValueError, AttributeError):
                    pass
            for (x, k), n in comps.items():
                if n > 1:
                    marks.add((name, f"comparison {x} == {k} repeated in a ?: chain"))
            groups = collections.defaultdict(list)
            for l in body.split("\n"):
                if l.strip():
                    groups[shape(l)].append(CONST.findall(l))
            for sh, consts in groups.items():
                if len(consts) < 4 or len({len(c) for c in consts}) != 1:
                    continue
                for j in range(len(consts[0])):
                    try:
                        vals = [literal(c[j]) for c in consts]
                    except (ValueError, AttributeError):
                        continue
                    vs = sorted(set(vals))
                    gaps = set(range(vs[0], vs[-1] + 1)) - set(vs) if len(vs) >= 4 and len(vs) == len(vals) else set()
                    if 0 < len(gaps) <= 2:
                        marks.add((name, f"a run of values among sibling lines with a gap ({sh[:40]}, position {j})"))
            targets = collections.Counter(t.replace(" ", "") for t in
                                          re.findall(r"(?:^|;|\bbegin\b|\bassign\b|\belse\b|\))\s*([A-Za-z_]\w*(?:\s*\[[^\]]*\])?)\s*<?=(?!=)", body, re.M))
            for t, k in targets.items():
                marks.add((name, f"assigned {min(k, 2)} or more times: {t}"))
            widths = {}
            for item in head.split(","):
                if re.match(r"\s*input\b", item):
                    w = re.search(r"\[\s*(\d+)\s*:\s*(\d+)\s*\]", item)
                    if w:
                        widths[re.findall(r"[A-Za-z_]\w*", item)[-1]] = (int(w.group(1)), int(w.group(2)))
            for p, (h, l) in widths.items():
                if re.search(rf"\b{p}\b(?!\s*\[)", body) or re.search(rf"\b{p}\s*\[[^\]]*[A-Za-z_][^\]]*\]", body):
                    continue  # read whole, or with a variable index
                seen = set()
                for m in re.finditer(rf"\b{p}\s*\[\s*(\d+)\s*(?::\s*(\d+)\s*)?\]", body):
                    a, b = int(m.group(1)), int(m.group(2) if m.group(2) else m.group(1))
                    seen |= set(range(min(a, b), max(a, b) + 1))
                for bit in sorted(set(range(min(h, l), max(h, l) + 1)) - seen):
                    marks.add((name, f"input bit {p}[{bit}] never read"))
            reads = reads_of(body)  # version 4 route A2: what a wrong signal can leave behind
            for s in signals([t for t in tokenize(body)]):
                if not reads[s]:
                    marks.add((name, f"signal {s} never read"))
                decl = re.search(rf"\b(?:wire|reg|logic)\b\s*(?:\[[^\]]*\]\s*)?(?:[A-Za-z_]\w*\s*,\s*)*{s}\b", body)
                if decl and re.search(rf"\b{s}\b", body[:decl.start()]):
                    marks.add((name, f"signal {s} used above its declaration"))
            for item in head.split(","):
                if re.match(r"\s*output\b", item) and reads[re.findall(r"[A-Za-z_]\w*", item)[-1]]:
                    marks.add((name, "output read inside the module: " + re.findall(r"[A-Za-z_]\w*", item)[-1]))
        return marks


    def reads_of(body):
        """How often each name is read in a module body: on a right-hand side, in a condition or as an index."""
        reads = collections.Counter()
        paren = bracket = ternary = 0
        assigned, prev = False, ";"
        for kind, v, _ in tokenize(body):
            if kind in ("ws", "comment"):
                continue
            if prev in (";", "begin", "end", "else", "endcase"):
                assigned, ternary = False, 0
            if v == "(":
                paren += 1
            elif v == ")":
                paren -= 1
            elif v == "[":
                bracket += 1
            elif v == "]":
                bracket -= 1
            elif v == "?":
                ternary += 1
            elif v == ":" and not bracket:
                if ternary:
                    ternary -= 1
                elif not paren:
                    assigned = False  # a case label or a block name ends here
            elif v in ("=", "<=") and not paren and not bracket:
                assigned = True  # inside parentheses <= is a comparison
            elif kind == "id" and (assigned or paren or bracket) and prev != ".":
                reads[v] += 1
            prev = v
        return reads


    def restyle(orig, new):
        """Write a changed constant in the original's style: base letter, digit count, underscores and letter case
        (Cowork R9.3, version 3 code review). inject.py drops underscores and leading zeros."""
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


    def natural(clean, faulty):
        """inject.py writes a negated if-condition as (!(x)) and changed constants in its own format. Write a simple
        negation as (!x), and each changed constant in the style of the one it replaced, the way people write them."""
        a, b = clean.split("\n"), faulty.split("\n")
        if len(a) != len(b):
            return faulty
        out = []
        for x, y in zip(a, b):
            if x != y:
                y = re.sub(r"\(!\(([\w\[\]:.]+)\)\)", r"(!\1)", y)
                ox, ny = [m.group(0) for m in SIZED.finditer(x)], list(SIZED.finditer(y))
                if len(ox) == len(ny):
                    pieces, pos = [], 0
                    for k, m in enumerate(ny):
                        pieces += [y[pos:m.start()], restyle(ox[k], m.group(0)) if m.group(0) != ox[k] else m.group(0)]
                        pos = m.end()
                    y = "".join(pieces) + y[pos:]
            out.append(y)
        return "\n".join(out)


    def atoms(line):
        return re.findall(r"[A-Za-z_]\w*(?:\s*\[[^\]]*\])?", line)


    def line_marks(clean, faulty):
        """Odd-looking things a one-token change can leave in its line, which clean code does not show."""
        a, b = clean.split("\n"), faulty.split("\n")
        marks = set()
        if len(a) != len(b):
            return marks
        for i, (x, y) in enumerate(zip(a, b)):
            if x == y:
                continue
            scope = a
            if V4 and any(l.startswith("module ") for l in a[:i + 1]):  # version 4: sibling lines are looked for in the fault's own module
                lo = max(k for k in range(i + 1) if a[k].startswith("module "))
                scope = a[lo:next((k for k in range(i, len(a)) if a[k].startswith("endmodule")), len(a) - 1) + 1]
            cx, cy = collections.Counter(atoms(x)), collections.Counter(atoms(y))
            if any(cy[t] > cx[t] and cx[t] > 0 for t in cy):
                marks.add("an operand repeated by the change")
            if re.search(r"[+-]\s*0\b(?!')|\*\s*1\b(?!')", y) and not re.search(r"[+-]\s*0\b(?!')|\*\s*1\b(?!')", x):
                marks.add("arithmetic identity")
            for m in re.finditer(r"\?\s*([^:?;]+?)\s*:\s*([^:?;,)]+)", y):
                if m.group(1).strip() == m.group(2).strip():
                    marks.add("identical branches")
            if ("&&" in y and "||" in y) and not ("&&" in x and "||" in x):
                marks.add("&& and || mixed")
            pads = lambda s: re.findall(r"\{\s*1'b([01])\s*,|,\s*1'b([01])\s*\}", s)
            if len({p for t in pads(y) for p in t if p}) > 1 and len({p for t in pads(x) for p in t if p}) <= 1:
                marks.add("concatenations padded with different constants")
            if contradiction_terms(y) > contradiction_terms(x):  # version 3 code review gaps
                marks.add("a signal and its inverse in one AND term")
            if mixed_groups(y) > mixed_groups(x):
                marks.add("& and | mixed in one group without parentheses")
            if width_marks(y) - width_marks(x):
                marks.add("a slice or concatenation of the wrong width")
            ix, iy = names(x), names(y)  # version 4 route A2: a wrong signal that breaks a column among sibling lines
            sib = [names(z) for z in scope if z != x and name_shape(z) == name_shape(x)]
            for j, (u, v) in enumerate(zip(ix, iy)) if len(ix) == len(iy) and sib else ():
                col = [s[j] for s in sib]
                if u != v and all(c == u for c in col):
                    marks.add("a name that differs from its sibling lines")
                if u != v and v in col and len(set(col + [u])) == len(col) + 1:
                    marks.add("a name repeated among sibling lines")
            kx, ky = CONST.findall(x), CONST.findall(y)
            if len(kx) == len(ky):
                for j, (u, v) in enumerate(zip(kx, ky)):
                    if u != v and kx.count(u) > 1:
                        marks.add("a repeated constant broken")
                    sib = [CONST.findall(z) for z in scope if z != x and shape(z) == shape(x)]
                    if u != v and len(sib) >= 2 and all(len(s) == len(kx) and s[j] == u for s in sib):
                        marks.add("odd one out among sibling lines")
        return marks


    def contradiction_terms(line):
        """AND terms (after dropping parentheses and splitting at |) that hold both a signal and its inverse."""
        rhs = re.sub(r"[()]", " ", line.split("=", 1)[-1])
        n = 0
        for term in re.split(r"\|\|?", rhs):
            toks = re.findall(r"([~!]?)\s*([A-Za-z_]\w*(?:\s*\[[^\]]*\])?)", term)
            n += bool({re.sub(r"\s", "", t) for neg, t in toks if not neg} & {re.sub(r"\s", "", t) for neg, t in toks if neg})
        return n


    def mixed_groups(line):
        """Parenthesised groups, and the whole right-hand side, that mix & and | at one level without parentheses."""
        rhs = line.split("=", 1)[-1]
        groups = re.findall(r"\(([^()]*)\)", rhs) + [re.sub(r"\([^()]*\)", "x", rhs)]
        return sum(bool(re.search(r"(?<!&)&(?!&)", g)) and bool(re.search(r"(?<!\|)\|(?!\|)", g)) for g in groups)


    def item_width(e):
        """Width of a sized literal, a constant part-select or bit-select, or None if not known from the text alone."""
        e = e.strip()
        m = SIZED.fullmatch(e)
        if m and m.group(1):
            return int(m.group(1))
        m = re.fullmatch(r"[A-Za-z_]\w*\s*\[\s*(\d+)\s*:\s*(\d+)\s*\]", e)
        if m:
            return abs(int(m.group(1)) - int(m.group(2))) + 1
        return 1 if re.fullmatch(r"[A-Za-z_]\w*\s*\[\s*\d+\s*\]", e) else None


    def width_marks(line):
        """A declared target whose concatenation has another width, or a part-select compared with a literal of another
        width. Only what the line itself shows is used."""
        marks = set()
        m = re.match(r"\s*(?:wire|logic|reg)?\s*\[(\d+):(\d+)\]\s*\w+\s*=\s*\{(.*)\}\s*;", line)
        if m and "{" not in m.group(3):
            ws = [item_width(p) for p in m.group(3).split(",")]
            if None not in ws and sum(ws) != abs(int(m.group(1)) - int(m.group(2))) + 1:
                marks.add("concatenation width")
        for h, l, w in re.findall(r"\w+\s*\[\s*(\d+)\s*:\s*(\d+)\s*\]\s*[=!]=\s*(\d+)'", line):
            if abs(int(h) - int(l)) + 1 != int(w):
                marks.add("compare width")
        return marks


    def shape(line):
        return CONST.sub("#", line.strip())


    def names(line):
        """The names in a line, in order, with constants masked first."""
        return re.findall(r"[A-Za-z_]\w*", CONST.sub("#", line))


    def name_shape(line):
        """The line with names and constants masked and blanks and negations removed. Lines of one shape are siblings, so
        a line and its mirror with one ~ more (walk_left and walk_right) count as siblings too."""
        return re.sub(r"[\s~!]", "", re.sub(r"[A-Za-z_]\w*", "@", CONST.sub("#", line)))

    return dict(sites=sites, apply=apply, natural=natural, lint=lint, line_marks=line_marks, tokenize=tokenize, signals=signals)


_GT = _gen_tools()


# ---------------------------------------------------------------------------------------------------------------
# Part 4b: the search. On the testbench side the expected values were recorded from the visible design with one
# injected fault, so some one-line mutant of the visible design reproduces the log's Expected values. On the design
# side the expected values come from the correct design, which is a mutant of the visible (faulty) design only if
# the fault happens to be reversible with the injector's own operators.
# ---------------------------------------------------------------------------------------------------------------
def one_line(a, b):
    """The generator's one_line_diff: exactly one line changed, or exactly one line deleted."""
    a, b = a.split("\n"), b.split("\n")
    if len(a) == len(b):
        return sum(x != y for x, y in zip(a, b)) == 1
    if len(a) == len(b) + 1:
        i = next((i for i in range(len(b)) if a[i] != b[i]), len(b))
        return a[i + 1:] == b[i:]
    return False


def block_mutants(bt, filtered=True):
    """Faults the generator could have injected into one block: [(operator, mutated text)], in its order."""
    base = _GT["lint"](bt) if filtered else None
    out, seen = [], set()
    try:
        sites = _GT["sites"](bt, True, True)
    except Exception:
        return out
    for site in sites:
        try:
            mt = _GT["natural"](bt, _GT["apply"](bt, site)[0])
        except Exception:
            continue
        if mt in seen or mt == bt or not one_line(bt, mt):
            continue
        seen.add(mt)
        if filtered:
            try:
                if (_GT["lint"](mt) - base) or _GT["line_marks"](bt, mt):
                    continue
            except Exception:
                continue
        out.append((site["op"], mt))
    return out


def changed_line(a, b):
    a, b = a.split("\n"), b.split("\n")
    i = next((i for i in range(len(a)) if i >= len(b) or a[i] != b[i]), 0)
    return a[i].strip(), (b[i].strip() if len(b) == len(a) else "")


class Search:
    """Everything the mutation search learns about one case."""

    def __init__(self, top_text, tb_text, log_text, budget=25.0):
        self.t0 = time.time()
        self.deadline = self.t0 + budget
        self.status = "start"   # 'found', 'none', or a reason why the search is not conclusive
        self.found = []         # (block index, operator, mutated block text, reversible)
        self.n_tried = self.n_prefix = 0
        self.design = self.sim = self.tb = self.log = None
        self.cands = []
        try:
            self._run(top_text, tb_text, log_text)
        except VErr as e:
            self.status = "unsupported: %s" % e
        except RecursionError:
            self.status = "unsupported: recursion"

    def _run(self, top_text, tb_text, log_text):
        self.tb = tb = Tb(tb_text)
        self.log = log = Log(log_text)
        self.design = design = Design(top_text)
        if not log.shown:
            self.status = "no mismatch shown"
            return
        S = [t // 5 - 1 for t, _, _, _ in log.shown]
        if any(t % 5 for t, _, _, _ in log.shown) or S != sorted(set(S)) or S[-1] >= tb.n_samples:
            self.status = "odd mismatch times"
            return
        self.S = S
        K = sample_phase(S[-1]) + 1
        self.in_tr = in_tr = tb.traces(tb.n_phases)
        for (t, ins, got, exp), s in zip(log.shown, S):  # the stimulus must be the one in the log
            p = sample_phase(s)
            for n in ["reset"] + tb.inputs:
                if hexs(in_tr[n][p], design.widths.get(n, 1)) != ins.get(n):
                    self.status = "stimulus differs from the log"
                    return
        self.sim = sim = TopSim(design, tb, in_tr)
        sim.run(K)
        wrong = {n for n, (cnt, _) in log.hints.items() if cnt}
        if not wrong or not wrong <= set(tb.outputs):
            self.status = "no mismatching output"
            return
        for (t, ins, got, exp), s in zip(log.shown, S):  # the simulation must give the log's Got values
            p = sample_phase(s)
            for n in tb.outputs:
                if n in sim.tr and hexs(sim.tr[n][p], design.widths[n]) != got[n]:
                    self.status = "simulation differs from the log"
                    return
        cands = []
        for k in range(len(design.blocks)):
            blocks, outs = design.cone(k)
            if wrong <= outs:
                cands.append((k, blocks, outs))
        self.cands = [k for k, _, _ in cands]
        if not cands:
            self.status = "no block reaches every mismatching output"
            return
        sure = True
        shown = set(S)
        for k, blocks, outs in cands:
            if not all(sim.ok[j] for j in blocks) or any(n not in sim.tr for n in outs):
                sure = False
                continue
            bt = design.block_text(design.blocks[k]["mod"])
            for op, mt in block_mutants(bt):
                if time.time() > self.deadline:
                    self.status = "out of time"
                    return
                self.n_tried += 1
                try:
                    model = Model(parse_modules(mt)[0])
                    ch = sim.with_block(k, model, K)
                except VErr as e:
                    if "loop" not in str(e):
                        sure = False
                    continue
                except RecursionError:
                    sure = False
                    continue
                if ch is None:
                    sure = False
                    continue
                if not ch or not self._prefix_ok(ch, outs, shown):
                    continue
                self.n_prefix += 1
                if self._full_ok(k, model):
                    self.found.append((k, op, mt, bt))
                    self.status = "found"
                    return
        self.status = "none" if sure else "not every candidate could be simulated"

    def _prefix_ok(self, ch, outs, shown):
        """Up to the last shown mismatch: the mutant gives the Expected values at the shown mismatches and
        nothing else differs in a way the testbench would report."""
        sim, tb, log, widths = self.sim, self.tb, self.log, self.design.widths
        for (t, ins, got, exp), s in zip(log.shown, self.S):
            p = sample_phase(s)
            for n in tb.outputs:
                v = ch[n][p] if n in ch else sim.tr.get(n, [None] * (p + 1))[p]
                if v is None or hexs(v, widths[n]) != exp[n]:
                    return False
        for n, col in ch.items():
            if n not in outs:
                continue
            ref = sim.tr[n]
            for s in range(self.S[-1]):
                if s in shown:
                    continue
                p = sample_phase(s)
                e, g = col[p], ref[p]
                if e != g and ((e[0] ^ g[0]) | g[1]) & ~e[1]:
                    return False
        return True

    def _full_ok(self, k, model):
        """The whole run: the mutant as the reference gives exactly the log's lines."""
        sim, tb, log = self.sim, self.tb, self.log
        sim.run(tb.n_phases)
        try:
            ch = sim.with_block(k, model, tb.n_phases)
        except VErr:
            return False
        if not ch:
            return False
        exp_tr = dict(sim.tr)
        exp_tr.update(ch)
        if any(n not in sim.tr for n in tb.outputs):
            return False
        lines, hints, errors = make_log(tb, self.design.widths, sim.tr, exp_tr, self.in_tr)
        return lines == log.mismatch_lines and hints == log.hint_lines

    def reversible(self):
        """True if the visible block is itself a fault the generator could have injected into the found mutant,
        so the pair (visible, mutant) can be read either way round."""
        if not self.found:
            return None
        k, op, mt, bt = self.found[0]
        return any(m == bt for _, m in block_mutants(mt))


# ---------------------------------------------------------------------------------------------------------------
# Part 5: the spec against the code, mechanically. What a submodule's paragraph writes outright (a truth table, a
# Karnaugh map, a waveform table, a state table, a list of codes, an equation, a named gate, a reset value, a
# keyword such as "minimum" or "population count") is turned into input/output claims, and the block's code is run
# on them. Nothing is compared as text, so the check does not depend on how the block is written.
# ---------------------------------------------------------------------------------------------------------------
import random


def spec_paragraphs(spec):
    parts = re.split(r"^Submodule (block\d+)\n", spec, flags=re.M)
    return {parts[i]: parts[i + 1].strip() for i in range(1, len(parts) - 1, 2)}


class BT:
    """One block on the bench: set inputs, run clock cycles, read outputs."""

    def __init__(self, model):
        self.m = model
        self.inw = collections.OrderedDict((n, s.w) for n, s in model.in_ports)
        self.outw = collections.OrderedDict((n, s.w) for n, s in model.out_ports)
        self.oslot = {n: s.slot for n, s in model.out_ports}
        self.clk = next((n for n in self.inw if n in ("clk", "clock")), None)
        self.rst = next((n for n in self.inw if n in ("reset", "areset", "resetn", "aresetn")), None)
        self.rst_on = 0 if (self.rst or "").endswith("n") else 1
        self.data = [n for n in self.inw if n != self.clk and n != self.rst]

    def start(self):
        self.m.start([(self.clk, (0, 0))] if self.clk else ())
        self.m.run_events()

    def set(self, vals):
        st = self.m.in_store
        for n, v in vals.items():
            if isinstance(v, tuple):
                st[n](v[0], v[1])
            else:
                st[n](v, 0)
        self.m.run_events()

    def clock(self, level, vals=None):
        """A clock edge, then (as in the testbench) any input changes of the same moment."""
        m = self.m
        m.in_store[self.clk](level, 0)
        m.fire()
        if vals:
            for n, v in vals.items():
                if isinstance(v, tuple):
                    m.in_store[n](v[0], v[1])
                else:
                    m.in_store[n](v, 0)
        m.run_events()

    def cycle(self, vals=None):
        """Inputs change while the clock is low, then a rising and a falling edge."""
        if vals:
            self.set(vals)
        if self.clk:
            self.clock(1)
            self.clock(0)

    def reset(self, vals=None):
        """Start, hold reset for two cycles with the given (or zero) inputs, release it."""
        self.start()
        v = {n: 0 for n in self.data}
        if vals:
            v.update(vals)
        if self.rst:
            v[self.rst] = self.rst_on
        self.set(v)
        self.cycle()
        self.cycle()
        if self.rst:
            self.set({self.rst: 1 - self.rst_on})

    def out(self, n):
        return self.m.st[self.oslot[n]]

    def known(self, n):
        v, x = self.out(n)
        return None if x else v


def _port(name, names):
    """A spec name matched to a port: exactly, or ignoring case when that is unambiguous."""
    if name in names:
        return name
    hits = [n for n in names if n.lower() == name.lower()]
    return hits[0] if len(hits) == 1 else None


def _lit(s):
    """A Verilog literal of the spec as (value, width or None)."""
    s = s.replace("_", "")
    m = re.fullmatch(r"(\d+)'([bdhBDH])([0-9a-fA-F]+)", s)
    if m:
        return int(m.group(3), {"b": 2, "d": 10, "h": 16}[m.group(2).lower()]), int(m.group(1))
    if re.fullmatch(r"0x[0-9a-fA-F]+", s):
        return int(s, 16), None
    if re.fullmatch(r"\d+", s):
        return int(s), None
    return None


def _pipe_groups(par):
    groups, cur = [], []
    for line in par.split("\n"):
        if "|" in line:
            cur.append([c.strip() for c in line.strip().strip("|").split("|")])
        elif cur:
            groups.append(cur)
            cur = []
    if cur:
        groups.append(cur)
    return groups


class Claims:
    """Runs the claims of one paragraph on one block. self.bad lists the claims the block breaks, self.n counts
    the claims that could be checked."""

    def __init__(self, par, model, seed=1):
        self.par, self.bt = par, BT(model)
        self.bad, self.n = [], 0
        self.rng = random.Random(seed)
        self.flat = re.sub(r"\s+", " ", par)
        for chk in (self.truth_table, self.kmap, self.waveform, self.state_table, self.cell_table, self.gate_list,
                    self.code_list, self.equations, self.mux_examples, self.examples, self.neighbour_examples,
                    self.keywords, self.reset_value, self.counter, self.flops, self.lemmings, self.ps2, self.moore):
            try:
                chk()
            except VErr:
                pass
            except (KeyError, IndexError, ValueError, TypeError, AttributeError, ZeroDivisionError, RecursionError):
                pass

    def claim(self, name, ok):
        self.n += 1
        if not ok and name not in self.bad:
            self.bad.append(name)

    def rand(self, n):
        return self.rng.getrandbits(self.bt.inw[n])

    def rand_all(self):
        return {n: self.rand(n) for n in self.bt.data}

    def comb_ok(self):
        return self.bt.clk is None

    # ---- tables
    def truth_table(self):
        bt = self.bt
        for g in _pipe_groups(self.par):
            head, rows = g[0], g[1:]
            if len(rows) < 2 or all(re.fullmatch(r"[01]+", c) for c in head):
                continue
            cols = [_port(c, list(bt.inw) + list(bt.outw)) for c in head]
            if None in cols or any(len(r) != len(cols) for r in rows):
                continue
            ins = [c for c in cols if c in bt.inw]
            outs = [c for c in cols if c in bt.outw]
            if not ins or not outs or any(bt.inw[c] != 1 for c in ins) or any(bt.outw[c] != 1 for c in outs):
                continue
            if set(bt.data) - set(ins):
                continue
            old = [c for r in rows for c in r if re.fullmatch(r"~?\s*q\s*old", c, re.I)]
            if not old:
                if not self.comb_ok() or not all(re.fullmatch(r"[01xXdD-]", c) for r in rows for c in r):
                    continue
                bt.start()
                for r in rows:
                    vals = dict(zip(cols, r))
                    if any(vals[c] not in "01" for c in ins):
                        continue
                    bt.set({c: int(vals[c]) for c in ins})
                    for o in outs:
                        if vals[o] in "01":
                            self.claim("truth table row %s" % " ".join(r), bt.known(o) == int(vals[o]))
            elif bt.clk and len(outs) == 1:
                o = outs[0]
                setter = {}
                for r in rows:
                    vals = dict(zip(cols, r))
                    if vals[o] in ("0", "1") and int(vals[o]) not in setter:
                        setter[int(vals[o])] = {c: int(vals[c]) for c in ins}
                for r in rows:
                    vals = dict(zip(cols, r))
                    for q0 in (0, 1):
                        if q0 not in setter:
                            continue
                        bt.start()
                        bt.cycle(setter[q0])
                        if bt.known(o) != q0:
                            self.claim("truth table row that sets %d" % q0, False)
                            continue
                        bt.cycle({c: int(vals[c]) for c in ins})
                        want = int(vals[o]) if vals[o] in ("0", "1") else (1 - q0 if vals[o].startswith("~") else q0)
                        self.claim("truth table row %s" % " ".join(r), bt.known(o) == want)

    def _split_vars(self, s, nbits):
        """A Karnaugh map label such as 'ab' or 'x[2]x[3]' as a list of (port, bit or None)."""
        bt = self.bt
        idx = re.findall(r"([A-Za-z_]\w*?)\[(\d+)\]", s)
        if idx and "".join("%s[%s]" % p for p in idx) == s.replace(" ", ""):
            out = [(n, int(b)) for n, b in idx]
        else:
            out, rest = [], s.strip()
            names = sorted(bt.inw, key=len, reverse=True)
            while rest:
                n = next((n for n in names if rest.startswith(n)), None)
                if n is None:
                    return None
                out.append((n, None))
                rest = rest[len(n):]
        if len(out) != nbits:
            return None
        for n, b in out:
            if n not in bt.inw or (b is None and bt.inw[n] != 1) or (b is not None and b >= bt.inw[n]):
                return None
        return out

    def kmap(self):
        bt = self.bt
        if not self.comb_ok() or len(bt.outw) != 1:
            return
        lines = self.par.split("\n")
        for i, line in enumerate(lines):
            m = re.fullmatch(r"\s*(\S+)\s+((?:[01]+\s+)+[01]+)\s*", line)
            if not m or i == 0:
                continue
            codes = m.group(2).split()
            if len({len(c) for c in codes}) != 1 or len(set(codes)) != len(codes) or len(codes) != 2 ** len(codes[0]):
                continue
            above = lines[i - 1].strip()
            if not above or " " in above:
                continue
            rows = []
            for l in lines[i + 1:]:
                mm = re.fullmatch(r"\s*([01]+)\s*\|(.*?)\|?\s*", l)
                if not mm:
                    break
                rows.append((mm.group(1), [c.strip() for c in mm.group(2).split("|")]))
            if not rows or any(len(v) != len(codes) for _, v in rows) or len({len(c) for c, _ in rows}) != 1:
                continue
            cv = self._split_vars(above, len(codes[0]))
            rv = self._split_vars(m.group(1), len(rows[0][0]))
            if cv is None or rv is None:
                continue
            cover = collections.Counter()
            for n, b in cv + rv:
                cover[n] += 1
            if any(cover[n] != bt.inw[n] for n in bt.data):
                continue
            o = list(bt.outw)[0]
            bt.start()
            for rc, vals in rows:
                for cc, val in zip(codes, vals):
                    if val not in ("0", "1"):
                        continue
                    ins = {n: 0 for n in bt.data}
                    for (n, b), bit in list(zip(cv, cc)) + list(zip(rv, rc)):
                        ins[n] |= int(bit) << (b or 0)
                    bt.set(ins)
                    self.claim("Karnaugh map cell %s/%s" % (rc, cc), bt.known(o) == int(val))

    def waveform(self):
        bt = self.bt
        lines = self.par.split("\n")
        for i, line in enumerate(lines):
            t = line.split()
            if len(t) < 3 or t[0] != "time":
                continue
            names = t[1:]
            if any(n not in bt.inw and n not in bt.outw for n in names):
                continue
            rows = []
            for l in lines[i + 1:]:
                c = l.split()
                if len(c) != len(t) or not re.fullmatch(r"\d+ns", c[0]):
                    break
                if not all(re.fullmatch(r"[0-9a-fA-F]+|x", v) for v in c[1:]):
                    break
                rows.append(c[1:])
            if len(rows) < 4:
                continue
            ins = [n for n in names if n in bt.inw]
            outs = [n for n in names if n in bt.outw]
            if set(bt.data) - set(ins) or not outs:
                continue

            def val(n, s):
                w = bt.inw.get(n, bt.outw.get(n))
                return (0, _mask(w)) if s == "x" else (int(s, 16) & _mask(w), 0)
            bt.start()
            if bt.clk is None:
                for k, r in enumerate(rows):
                    v = dict(zip(names, r))
                    bt.set({n: val(n, v[n]) for n in ins})
                    for o in outs:
                        if v[o] != "x":
                            got = bt.out(o)
                            self.claim("waveform row %d" % k, got[1] != 0 or got == val(o, v[o]))
            elif bt.clk in names:
                level = 0
                for k, r in enumerate(rows):
                    v = dict(zip(names, r))
                    data = {n: val(n, v[n]) for n in ins if n != bt.clk}
                    if v[bt.clk] in ("0", "1") and int(v[bt.clk]) != level:
                        level = int(v[bt.clk])
                        bt.clock(level, data)
                    else:
                        bt.set(data)
                    for o in outs:
                        if v[o] != "x":
                            got = bt.out(o)
                            self.claim("waveform row %d" % k, got[1] != 0 or got == val(o, v[o]))

    def state_table(self):
        bt = self.bt
        for g in _pipe_groups(self.par):
            head, rows = g[0], g[1:]
            if len(head) != 3 or head[0].lower() != "state" or head[2].lower() != "output":
                continue
            m = re.fullmatch(r"next state (\w+)=0, next state (\w+)=1", head[1], re.I)
            if not m or m.group(1) != m.group(2) or m.group(1) not in bt.inw or bt.inw[m.group(1)] != 1:
                continue
            inp = m.group(1)
            table = {}
            for r in rows:
                nx = [s.strip() for s in r[1].split(",")] if len(r) == 3 else []
                if len(nx) != 2 or r[2] not in ("0", "1"):
                    table = None
                    break
                table[r[0]] = (nx[0], nx[1], int(r[2]))
            if not table or any(a not in table or b not in table for a, b, _ in table.values()):
                continue
            st_in = [n for n in bt.data if "state" in n.lower() and n != inp]
            st_out = [n for n in bt.outw if "next" in n.lower()]
            if bt.clk is None and len(st_in) == 1 and len(st_out) == 1:
                enc = {}
                for name, lit in re.findall(r"\b([A-Z])\s*=\s*(\d+'[bdh][0-9a-fA-F]+)", self.flat):
                    if name in table:
                        enc[name] = _lit(lit)[0]
                if set(enc) != set(table) or set(bt.data) != {inp, st_in[0]}:
                    continue
                others = [o for o in bt.outw if o != st_out[0]]
                bt.start()
                for s, (n0, n1, out) in table.items():
                    for iv, nxt in ((0, n0), (1, n1)):
                        bt.set({inp: iv, st_in[0]: enc[s]})
                        self.claim("state table %s, %s=%d" % (s, inp, iv), bt.known(st_out[0]) == enc[nxt])
                        if len(others) == 1:
                            self.claim("state table output of %s" % s, bt.known(others[0]) == out)
            elif bt.clk and bt.rst and len(bt.outw) == 1 and set(bt.data) == {inp}:
                m2 = re.search(r"\bto state (\w+)", self.flat)
                first = m2.group(1) if m2 and m2.group(1) in table else None
                if first is None:
                    continue
                o = list(bt.outw)[0]
                for trial in range(2):
                    bt.reset()
                    s = first
                    ok = bt.known(o) == table[s][2]
                    for step in range(150):
                        iv = self.rng.getrandbits(1)
                        bt.cycle({inp: iv})
                        s = table[s][iv]
                        if bt.known(o) != table[s][2]:
                            ok = False
                            break
                    self.claim("state table walk", ok)

    def cell_table(self):
        """A cellular automaton rule: Left | Center | Right | Center's next state, on ports load, data and q."""
        bt = self.bt
        for g in _pipe_groups(self.par):
            head, rows = g[0], g[1:]
            if len(head) != 4 or not (head[0].lower().startswith("left") and head[1].lower().startswith("center")
                                      and head[2].lower().startswith("right") and "next" in head[3].lower()):
                continue
            if not all(len(r) == 4 and all(c in ("0", "1") for c in r) for r in rows) or len(rows) != 8:
                continue
            if not (bt.clk and set(bt.data) == {"load", "data"} and list(bt.outw) == ["q"] and bt.inw["data"] == bt.outw["q"]):
                continue
            f = {(int(r[0]), int(r[1]), int(r[2])): int(r[3]) for r in rows}
            w = bt.outw["q"]
            for trial in range(2):
                d = self.rng.getrandbits(w)
                bt.start()
                bt.cycle({"load": 1, "data": d})
                self.claim("load takes the data", bt.known("q") == d)
                bt.set({"load": 0, "data": self.rng.getrandbits(w)})
                cur = d
                for step in range(3):
                    bt.cycle()
                    nxt = 0
                    for i in range(w):
                        l = (cur >> (i + 1)) & 1 if i + 1 < w else 0
                        r = (cur >> (i - 1)) & 1 if i > 0 else 0
                        nxt |= f[(l, (cur >> i) & 1, r)] << i
                    self.claim("cell table step", bt.known("q") == nxt)
                    cur = nxt

    def code_list(self):
        """'If the input is A, B, C ... the output will be set to 0, 1, 2 ... respectively.'"""
        bt = self.bt
        m = re.search(r"((?:\d+'h[0-9a-fA-F]+,? (?:or )?){3,})[^.]*?output will be set to ((?:\d+,? (?:or )?){3,})respectively", self.flat)
        if not m or not self.comb_ok() or len(bt.data) != 1:
            return
        codes = [_lit(c) for c in re.findall(r"\d+'h[0-9a-fA-F]+", m.group(1))]
        vals = [int(v) for v in re.findall(r"\d+", m.group(2))]
        inp = bt.data[0]
        if len(codes) != len(vals) or any(w != bt.inw[inp] for _, w in codes):
            return
        need = max(vals).bit_length()
        outs = [o for o in bt.outw if bt.outw[o] >= need and bt.outw[o] > 1]
        if len(outs) != 1:
            return
        flag = re.search(r"the 1-bit (\w+) would be set to 1", self.flat)
        flag = flag.group(1) if flag and flag.group(1) in bt.outw else None
        bt.start()
        for (c, _), v in zip(codes, vals):
            bt.set({inp: c})
            self.claim("code %x gives %d" % (c, v), bt.known(outs[0]) == v)
            if flag:
                self.claim("code %x sets %s" % (c, flag), bt.known(flag) == 1)
        if re.search(r"does not match any of the cases, both output signals would be set to 0", self.flat):
            known = {c for c, _ in codes}
            tries = [c ^ 1 for c in known] + [c + 1 for c in known] + [self.rand(inp) for _ in range(20)]
            for c in tries:
                c &= _mask(bt.inw[inp])
                if c not in known:
                    bt.set({inp: c})
                    self.claim("other codes give 0", all(bt.known(o) == 0 for o in bt.outw))

    _GATE = {"and": lambda a, b: a & b, "or": lambda a, b: a | b, "xor": lambda a, b: a ^ b,
             "nand": lambda a, b: 1 - (a & b), "nor": lambda a, b: 1 - (a | b), "xnor": lambda a, b: 1 - (a ^ b),
             "and-not": lambda a, b: a & (1 - b)}

    def gate_list(self):
        bt = self.bt
        if not self.comb_ok():
            return
        for line in self.par.split("\n"):
            m = re.fullmatch(r"\s*\(\d+\)\s*(\w+)\s*:\s*(.*?)\s*", line)
            if not m or m.group(1) not in bt.outw or bt.outw[m.group(1)] != 1:
                continue
            o, desc = m.group(1), m.group(2)
            m1 = re.fullmatch(r"(\w+) (and|or|xor|nand|nor|xnor|and-not) (\w+)", desc)
            m2 = re.fullmatch(r"output of an? (\d+)-input (AND|OR|XOR|NAND|NOR|XNOR)\s+gate", desc)
            if m1 and m1.group(1) in bt.inw and m1.group(3) in bt.inw and bt.inw[m1.group(1)] == bt.inw[m1.group(3)] == 1:
                a, g, b = m1.groups()
                bt.start()
                for va in (0, 1):
                    for vb in (0, 1):
                        ins = self.rand_all()
                        ins.update({a: va, b: vb})
                        bt.set(ins)
                        self.claim("%s is %s %s %s" % (o, a, g, b), bt.known(o) == self._GATE[g](va, vb))
            elif m2 and len(bt.data) == 1 and bt.inw[bt.data[0]] == int(m2.group(1)):
                n, g = int(m2.group(1)), m2.group(2).lower()
                inp = bt.data[0]
                full = _mask(n)
                tests = [0, full, 1, full ^ 1, 1 << (n - 1), full ^ (1 << (n - 1)), 3] + [self.rand(inp) for _ in range(12)]
                bt.start()
                for v in tests:
                    v &= full
                    bt.set({inp: v})
                    base = g[1:] if g in ("nand", "nor", "xnor") else g
                    r = int(v == full) if base == "and" else int(v != 0) if base == "or" else v.bit_count() & 1
                    if base != g:
                        r = 1 - r
                    self.claim("%s is the %s of all %d inputs" % (o, g, n), bt.known(o) == r)

    # ---- equations and examples written in the text
    def _eval_expr(self, text, ins):
        """The value of a Verilog expression over the block's inputs."""
        bt = self.bt
        decl = "".join("input [%d:0] %s, " % (bt.inw[n] - 1, n) for n in bt.data)
        src = "module eq_(%soutput [63:0] o_); assign o_ = %s; endmodule" % (decl, text)
        key = text
        if key not in self._eq:
            self._eq[key] = BT(Model(parse_modules(src)[0]))
            self._eq[key].start()
        e = self._eq[key]
        e.set(ins)
        return e.out("o_")

    _eq = {}

    def equations(self):
        bt = self.bt
        if not self.comb_ok():
            return
        self._eq = {}
        for m in re.finditer(r"\b([A-Za-z_]\w*)\s*(?:\[\s*(\d+)\s*\])?\s*=\s*([^;=\n]*?)\s*(?:;|\.(?:\s|$)|$)", self.par, re.M):
            o, bit, rhs = m.group(1), m.group(2), m.group(3)
            if o not in bt.outw or not rhs or not re.search(r"[\^&|~+]", rhs):
                continue
            if bit is not None and int(bit) >= bt.outw[o]:
                continue
            names = set(re.findall(r"[A-Za-z_]\w*", rhs))
            if not names or not names <= set(bt.data):
                continue
            try:
                parse_modules("module t_(); assign a = %s; endmodule" % rhs)
            except VErr:
                continue
            bt.start()
            for trial in range(12):
                ins = self.rand_all()
                bt.set(ins)
                want = self._eval_expr(rhs, ins)
                got = bt.out(o)
                if bit is not None:
                    b = int(bit)
                    ok = (got[0] >> b) & 1 == want[0] & 1 and not (got[1] >> b) & 1
                else:
                    ok = got == (want[0] & _mask(bt.outw[o]), 0)
                self.claim("%s%s = %s" % (o, "[%s]" % bit if bit else "", rhs), ok)

    def mux_examples(self):
        bt = self.bt
        if not self.comb_ok() or len(bt.outw) != 1:
            return
        o = list(bt.outw)[0]
        full = _mask(bt.outw[o])
        started = False
        for m in re.finditer(r"\b(\w+)=(\d+) (?:should select|selects|chooses|should choose) (?:bits )?(\w+)(?:\[(\d+):(\d+)\])?", self.flat):
            sel, k, src, hi, lo = m.groups()
            if sel not in bt.inw or src not in bt.inw or sel == src or int(k) > _mask(bt.inw[sel]):
                continue
            if not started:
                bt.start()
                started = True
            for trial in range(4):
                ins = self.rand_all()
                ins[sel] = int(k)
                bt.set(ins)
                want = ins[src]
                if hi is not None:
                    want = (want >> int(lo)) & _mask(int(hi) - int(lo) + 1)
                self.claim("%s=%s selects %s" % (sel, k, m.group(3) + ("[%s:%s]" % (hi, lo) if hi else "")), bt.known(o) == want & full)
        m = re.search(r"\((\w+)=(\d+) to (\d+)\), set all output bits to '1'", self.flat)
        if m and m.group(1) in bt.inw:
            sel = m.group(1)
            if not started:
                bt.start()
                started = True
            for k in range(int(m.group(2)), int(m.group(3)) + 1):
                if k <= _mask(bt.inw[sel]):
                    ins = self.rand_all()
                    ins[sel] = k
                    bt.set(ins)
                    self.claim("%s=%d gives all ones" % (sel, k), bt.known(o) == full)
        m = re.search(r"When (\w+) is between (\d+) and (\d+), choose the corresponding data input\. Otherwise, output (\d+)", self.flat)
        if m and m.group(1) in bt.inw:
            sel, a, b, other = m.group(1), int(m.group(2)), int(m.group(3)), int(m.group(4))
            srcs = {k: "data%d" % k for k in range(a, b + 1)}
            if all(s in bt.inw for s in srcs.values()):
                if not started:
                    bt.start()
                for k in range(_mask(bt.inw[sel]) + 1):
                    for trial in range(2):
                        ins = self.rand_all()
                        ins[sel] = k
                        bt.set(ins)
                        want = ins[srcs[k]] if k in srcs else other
                        self.claim("%s=%d" % (sel, k), bt.known(o) == want & full)

    def examples(self):
        bt = self.bt
        if not self.comb_ok() or len(bt.data) != 1 or len(bt.outw) != 1:
            return
        inp, o = bt.data[0], list(bt.outw)[0]
        for m in re.finditer(r"input (\d+'[bdh][0-9a-fA-F_]+) (?:should|would) output (\d+'[bdh][0-9a-fA-F_]+)", self.flat):
            (iv, iw), (ov, ow) = _lit(m.group(1)), _lit(m.group(2))
            if iw == bt.inw[inp] and ow == bt.outw[o]:
                bt.start()
                bt.set({inp: iv})
                self.claim("input %s gives %s" % (m.group(1), m.group(2)), bt.known(o) == ov)
        if re.search(r"(?:[Rr]eport|output) zero", self.flat) and re.search(r"no bits that are high|none of the input bits are high", self.flat):
            bt.start()
            bt.set({inp: 0})
            self.claim("zero input gives zero", bt.known(o) == 0)

    def neighbour_examples(self):
        """'out_both[98] should indicate if in[98] and in[99] are both 1', 'set out_any[0] to be zero', ..."""
        bt = self.bt
        if not self.comb_ok():
            return
        pats = [(r"(\w+)\[(\d+)\] should indicate if (\w+)\[(\d+)\] and (\w+)\[(\d+)\] are both 1", lambda a, b: a & b),
                (r"(\w+)\[(\d+)\] should indicate if either (\w+)\[(\d+)\] or (\w+)\[(\d+)\] are 1", lambda a, b: a | b),
                (r"(\w+)\[(\d+)\] should indicate if (\w+)\[(\d+)\] is different from (\w+)\[(\d+)\]", lambda a, b: a ^ b)]
        started = False
        for pat, f in pats:
            for m in re.finditer(pat, self.flat):
                o, ob, a, ab, b, bb = m.groups()
                ob, ab, bb = int(ob), int(ab), int(bb)
                if o not in bt.outw or a not in bt.inw or b not in bt.inw or ob >= bt.outw[o] or ab >= bt.inw[a] or bb >= bt.inw[b]:
                    continue
                if not started:
                    bt.start()
                    started = True
                for va in (0, 1):
                    for vb in (0, 1):
                        ins = self.rand_all()
                        ins[a] = (ins[a] & ~(1 << ab)) | (va << ab)
                        ins[b] = (ins[b] & ~(1 << bb)) | (vb << bb)
                        bt.set(ins)
                        got = bt.out(o)
                        self.claim(m.group(0), (got[0] >> ob) & 1 == f(va, vb) and not (got[1] >> ob) & 1)
        for m in re.finditer(r"set (\w+)\[(\d+)\] to be zero", self.flat):
            o, ob = m.group(1), int(m.group(2))
            if o in bt.outw and ob < bt.outw[o]:
                if not started:
                    bt.start()
                    started = True
                for trial in range(6):
                    ins = self.rand_all()
                    if trial == 0:
                        ins = {n: _mask(bt.inw[n]) for n in bt.data}
                    bt.set(ins)
                    got = bt.out(o)
                    self.claim(m.group(0), not ((got[0] | got[1]) >> ob) & 1)

    # ---- keywords
    def keywords(self):
        bt = self.bt
        t = self.flat.lower()
        one_in = len(bt.data) == 1
        one_out = len(bt.outw) == 1
        inp = bt.data[0] if bt.data else None
        o = list(bt.outw)[0] if bt.outw else None

        def sweep(f, name, n=24, extra=()):
            bt.start()
            w = bt.inw[inp]
            tests = [0, _mask(w), 1, 1 << (w - 1)] + list(extra) + [self.rand(inp) for _ in range(n)]
            for v in tests:
                v &= _mask(w)
                bt.set({inp: v})
                self.claim(name, bt.known(o) == f(v) & _mask(bt.outw[o]))
        if self.comb_ok() and one_in and one_out:
            w = bt.inw[inp]
            if "reverse the bit ordering" in t and bt.outw[o] == w:
                sweep(lambda v: int(format(v, "0%db" % w)[::-1], 2), "bits reversed")
            if "reverse the byte order" in t and bt.outw[o] == w and w % 8 == 0:
                sweep(lambda v: int.from_bytes(v.to_bytes(w // 8, "big"), "little"), "bytes reversed")
            if "population count" in t:
                sweep(lambda v: v.bit_count(), "population count")
            if "sign-extend" in t and bt.outw[o] > w:
                sweep(lambda v: v | ((_mask(bt.outw[o]) ^ _mask(w)) if v >> (w - 1) else 0), "sign extension",
                      extra=[1 << (w - 2), _mask(w - 1)])
            if "priority encoder" in t:
                sweep(lambda v: (v & -v).bit_length() - 1 if v else 0, "priority encoder",
                      extra=[1 << i for i in range(w)] + [_mask(w) ^ _mask(i) for i in range(w)])
        if self.comb_ok() and one_out and "minimum of the" in t and len(bt.data) > 1 and len({bt.inw[n] for n in bt.data}) == 1:
            bt.start()
            for trial in range(40):
                ins = self.rand_all()
                if trial < len(bt.data) * 2:  # each input in turn the smallest, also with ties
                    k = bt.data[trial % len(bt.data)]
                    ins[k] = min(ins.values()) // 2 if trial < len(bt.data) else min(ins.values())
                bt.set(ins)
                self.claim("minimum", bt.known(o) == min(ins.values()))
        if self.comb_ok() and "full adder" in t and set(bt.data) == {"a", "b", "cin"} and set(bt.outw) == {"sum", "cout"}:
            bt.start()
            for v in range(8):
                a, b, c = v & 1, (v >> 1) & 1, (v >> 2) & 1
                bt.set({"a": a, "b": b, "cin": c})
                self.claim("full adder", bt.known("sum") == (a + b + c) & 1 and bt.known("cout") == (a + b + c) >> 1)
        m = re.search(r"implement an? (and|or|xor|nand|nor|xnor) gate", t)
        if m and len(bt.data) == 2 and all(bt.inw[n] == 1 for n in bt.data) and all(w == 1 for w in bt.outw.values()):
            f = self._GATE[m.group(1)]
            a, b = bt.data
            bt.start()
            for trial in range(12):
                va, vb = (trial & 1, (trial >> 1) & 1) if trial < 4 else (self.rng.getrandbits(1), self.rng.getrandbits(1))
                bt.cycle({a: va, b: vb})
                for o_ in bt.outw:
                    self.claim("%s is %s %s %s" % (o_, a, m.group(1), b), bt.known(o_) == f(va, vb))
        m = re.search(r"\b(\w+) should be 1 if (\w+) = (\w+), otherwise \1 should be 0", self.flat)
        if m and self.comb_ok() and m.group(1) in bt.outw and m.group(2) in bt.inw and m.group(3) in bt.inw:
            z, a, b = m.groups()
            bt.start()
            for trial in range(24):
                ins = self.rand_all()
                if trial % 2:
                    ins[b] = ins[a] & _mask(bt.inw[b])
                bt.set(ins)
                self.claim("%s is 1 if %s = %s" % (z, a, b), bt.known(z) == int(ins[a] == ins[b]))
        m = re.search(r"add these numbers to produce (\w+)", self.flat)
        if m and self.comb_ok() and m.group(1) in bt.outw and len(bt.data) == 2:
            s = m.group(1)
            a, b = bt.data
            w = bt.outw[s]
            ovf = [o_ for o_ in bt.outw if "overflow" in o_.lower()]
            bt.start()
            for trial in range(40):
                ins = self.rand_all()
                if trial < 8:
                    ins = {a: [0x7f, 0x80, 0xff, 0x01][trial % 4] & _mask(w), b: [0x01, 0x80, 0x7f, 0xff][(trial // 2) % 4] & _mask(w)}
                bt.set(ins)
                tot = (ins[a] + ins[b]) & _mask(w)
                self.claim("sum", bt.known(s) == tot)
                if len(ovf) == 1 and "overflow" in t:
                    sa, sb, ss = ins[a] >> (w - 1), ins[b] >> (w - 1), tot >> (w - 1)
                    self.claim("signed overflow", bt.known(ovf[0]) == int(sa == sb and ss != sa))

    def reset_value(self):
        bt = self.bt
        if not bt.clk or not bt.rst:
            return
        m = re.search(r"\breset(?:s|ting)?\b[^.]*?\bto (0x[0-9a-fA-F]+|zero|0)\b", self.flat)
        if m and len(bt.outw) == 1:
            o = list(bt.outw)[0]
            want = 0 if m.group(1) == "zero" else int(m.group(1), 0)
            for trial in range(2):
                bt.start()
                v = {n: self.rand(n) for n in bt.data}
                v[bt.rst] = bt.rst_on
                bt.set(v)
                bt.cycle()
                bt.cycle()
                self.claim("reset value %s" % m.group(1), bt.known(o) == want & _mask(bt.outw[o]))
        m = re.search(r"\breset(?:t)?ing the [\w ]*? to ([a-z]+(?: [a-z]+)?)\b", self.flat)
        if m:
            o = m.group(1).replace(" ", "_")
            if o in bt.outw and bt.outw[o] == 1:
                bt.reset()
                self.claim("after reset %s" % o, bt.known(o) == 1)

    def counter(self):
        bt = self.bt
        m = re.search(r"counts from (\d+) through (\d+)", self.flat)
        if not m or not bt.clk or not bt.rst or len(bt.outw) != 1 or bt.data:
            return
        lo, hi = int(m.group(1)), int(m.group(2))
        o = list(bt.outw)[0]
        bt.reset()
        ok = bt.known(o) == lo
        v = lo
        for step in range(2 * (hi - lo + 1) + 3):
            bt.cycle()
            v = v + 1 if v < hi else lo
            ok = ok and bt.known(o) == v
        self.claim("counts from %d through %d" % (lo, hi), ok)

    def flops(self):
        bt = self.bt
        if not bt.clk or "D flip-flops" not in self.flat or set(bt.data) != {"d"} or list(bt.outw) != ["q"]:
            return
        if bt.rst:
            bt.reset()
        else:
            bt.start()
        for trial in range(6):
            d = self.rand("d")
            bt.cycle({"d": d})
            self.claim("q follows d", bt.known("q") == d)

    def lemmings(self):
        """'bumped on the left ... will walk right', 'when ground=0 the Lemming will fall and say aaah', 'it starts
        digging when dig=1', each tried from reset as the paragraph words it."""
        bt = self.bt
        if "Lemming" not in self.flat or not bt.clk or not bt.rst:
            return
        need = {"bump_left", "bump_right", "walk_left", "walk_right"}
        if not need <= set(bt.inw) | set(bt.outw):
            return
        ground, dig = "ground" in bt.inw, "dig" in bt.inw
        aaah, digging = "aaah" in bt.outw, "digging" in bt.outw

        def step(**kw):
            v = {n: 0 for n in bt.data}
            if ground:
                v["ground"] = 1
            v.update(kw)
            bt.cycle(v)

        def walking(left):
            ok = bt.known("walk_left") == int(left) and bt.known("walk_right") == int(not left)
            if aaah:
                ok = ok and bt.known("aaah") == 0
            if digging:
                ok = ok and bt.known("digging") == 0
            return ok
        bt.reset({"ground": 1} if ground else None)
        step()
        self.claim("walks left after reset", walking(True))
        step(bump_left=1)
        self.claim("bumped on the left walks right", walking(False))
        step()
        self.claim("keeps walking right", walking(False))
        step(bump_right=1)
        self.claim("bumped on the right walks left", walking(True))
        step(bump_left=1, bump_right=1)
        self.claim("bumped on both sides switches", walking(False))
        step(bump_left=1, bump_right=1)
        self.claim("bumped on both sides switches", walking(True))
        if ground and aaah:
            for left in (True, False):
                if not left:
                    step(bump_left=1)
                step(ground=0, bump_left=1, bump_right=1)
                fall = bt.known("aaah") == 1 and bt.known("walk_left") == 0 and bt.known("walk_right") == 0
                self.claim("ground=0 falls and says aaah", fall and (not digging or bt.known("digging") == 0))
                step(ground=0, bump_left=1, bump_right=1)
                self.claim("keeps falling", bt.known("aaah") == 1)
                step(ground=1, bump_left=1, bump_right=1)
                self.claim("walks on in the same direction after the fall", walking(left))
                step()
                if not left:
                    step(bump_right=1)
                self.claim("back to walking left", walking(True))
        if ground and dig and digging and aaah:
            for left in (True, False):
                if not left:
                    step(bump_left=1)
                step(dig=1)
                d = bt.known("digging") == 1 and bt.known("walk_left") == 0 and bt.known("walk_right") == 0 and bt.known("aaah") == 0
                self.claim("dig=1 starts digging", d)
                step(bump_left=1, bump_right=1)
                self.claim("keeps digging, bumps ignored", bt.known("digging") == 1 and bt.known("aaah") == 0)
                step(ground=0)
                self.claim("digging ends in a fall", bt.known("aaah") == 1 and bt.known("digging") == 0)
                step(ground=0, dig=1)
                self.claim("dig ignored while falling", bt.known("aaah") == 1 and bt.known("digging") == 0)
                step(ground=1)
                self.claim("walks on in the same direction after digging", walking(left))
                step()
                if not left:
                    step(bump_right=1)
            step(ground=0, dig=1)
            self.claim("fall has precedence over dig", bt.known("aaah") == 1 and bt.known("digging") == 0)
            step()
            step(dig=1, bump_left=1)
            self.claim("dig has precedence over switching", bt.known("digging") == 1)

    def ps2(self):
        """'discard bytes until we see one with in[3]=1 ... signal done in the cycle immediately after the third
        byte', tried from reset."""
        bt = self.bt
        if "PS/2" not in self.flat or "in[3]=1" not in self.flat or not bt.clk or not bt.rst:
            return
        if "done" not in bt.outw or bt.inw.get("in") != 8:
            return
        bt.reset()
        seq = [(0x00, 0), (0xf7, 0), (0x08, 0), (0x00, 0), (0xff, 1), (0x00, 0), (0x08, 0), (0x08, 0), (0x08, 1),
               (0x18, 0), (0xf7, 0), (0xf7, 1), (0xf7, 0), (0xf7, 0), (0x0f, 0), (0x00, 0), (0x00, 1), (0x00, 0)]
        for byte, want in seq:
            bt.cycle({"in": byte})
            self.claim("done after the third byte", bt.known("done") == want)

    def moore(self):
        """'Moore state machine': between clock edges the outputs do not follow the inputs."""
        bt = self.bt
        if not bt.clk or not bt.rst or not bt.data or not re.search(r"\bMoore\b", self.flat):
            return
        ok = True
        bt.reset()
        for step in range(120):
            bt.cycle(self.rand_all())
            before = [bt.out(o) for o in bt.outw]
            for k in range(2):
                bt.set(self.rand_all())
                if [bt.out(o) for o in bt.outw] != before:
                    ok = False
            if not ok:
                break
        self.claim("Moore outputs", ok)


def check_blocks(design, spec_text, only=None, budget=None):
    """{block index: Claims} for every block whose paragraph and code could be used."""
    pars = spec_paragraphs(spec_text)
    out = {}
    t0 = time.time()
    for k, b in enumerate(design.blocks):
        if only is not None and k not in only:
            continue
        par = pars.get(b["mod"])
        if not par:
            continue
        if budget is not None and time.time() - t0 > budget:
            break
        try:
            model = Model(design.ast(b["mod"]))
        except (VErr, RecursionError):
            continue
        out[k] = Claims(par, model)
    return out


# ---------------------------------------------------------------------------------------------------------------
# Part 6: the rule.
# ---------------------------------------------------------------------------------------------------------------
TABLE_CHECKS = ("truth_table", "kmap", "waveform", "state_table", "cell_table", "code_list", "gate_list", "equations")
_CATCH = (VErr, KeyError, IndexError, ValueError, TypeError, AttributeError, ZeroDivisionError, RecursionError)


def _read(case_dir, name):
    try:
        with open(os.path.join(case_dir, name), encoding="utf-8", errors="replace") as f:
            return f.read()
    except OSError:
        return ""


def follows_inputs(model, seed=7):
    """True if some output of a clocked block changes when only the data inputs change between clock edges."""
    bt = BT(model)
    if not bt.clk or not bt.data:
        return None
    rng = random.Random(seed)
    rnd = lambda: {n: rng.getrandbits(bt.inw[n]) for n in bt.data}
    bt.reset()
    for step in range(150):
        bt.cycle(rnd())
        before = [bt.out(o) for o in bt.outw]
        for k in range(2):
            bt.set(rnd())
            if [bt.out(o) for o in bt.outw] != before:
                return True
    return False


class TableClaims(Claims):
    """Only what the paragraph writes as a table or a list."""

    def __init__(self, par, model, seed=1):
        self.par, self.bt = par, BT(model)
        self.bad, self.n = [], 0
        self.rng = random.Random(seed)
        self.flat = re.sub(r"\s+", " ", par)
        for name in TABLE_CHECKS:
            try:
                getattr(self, name)()
            except _CATCH:
                pass


def spec_flags(design, spec_text, only=None, tables_only=False):
    """Names of the blocks whose code breaks a claim of its own spec paragraph."""
    pars = spec_paragraphs(spec_text)
    out = []
    t0 = time.time()
    for k, b in enumerate(design.blocks):
        if only is not None and k not in only:
            continue
        par = pars.get(b["mod"])
        if not par or time.time() - t0 > 40:
            continue
        try:
            model = Model(design.ast(b["mod"]))
            cl = (TableClaims if tables_only else Claims)(par, model)
        except _CATCH:
            continue
        if cl.bad:
            out.append(b["mod"])
    return out


def decide(case_dir, use_spec=True, use_search=True, tables_only=False, tie_break=True, budget=25.0):
    top, tb, log, spec = (_read(case_dir, n) for n in ("TopModule.sv", "tb.sv", "sim.log", "spec.txt"))
    s = None
    if use_search:
        try:
            s = Search(top, tb, log, budget=budget)
        except Exception:
            s = None
    if use_spec:
        try:
            design = (s.design if s is not None and s.design is not None else Design(top))
            only = s.cands if (s is not None and s.cands) else None  # only blocks that reach every mismatching output
            if spec_flags(design, spec, only=only, tables_only=tables_only):
                return "design", "a block breaks its spec paragraph"
        except Exception:
            pass
    if s is None:
        return "tb", "no search"
    if s.status == "found":
        if tie_break:
            try:
                k, op, mt, bt = s.found[0]
                if s.reversible():
                    a = follows_inputs(Model(parse_modules(bt)[0]))
                    b = follows_inputs(Model(parse_modules(mt)[0]))
                    if a is True and b is False:
                        return "design", "reversible pair, the visible block's outputs follow the inputs"
            except Exception:
                pass
        return "tb", "a one-line fault in the visible design reproduces the expected values"
    if s.status in ("none", "not every candidate could be simulated"):
        return "design", "no one-line fault in the visible design reproduces the expected values"
    return "tb", "search not conclusive: " + s.status


def rule(case_dir):
    try:
        return decide(case_dir)[0]
    except Exception:
        return "tb"
