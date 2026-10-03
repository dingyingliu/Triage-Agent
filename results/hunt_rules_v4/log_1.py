"""log_1: replay the testbench with a built-in simulator and try every edit inject.py can make.

Idea: the hidden reference of a testbench-side case is this design plus one inject.py edit, so some forward edit of
TopModule.sv reproduces the Expected values and mismatch counts of sim.log exactly. A faulty design usually cannot be
repaired by a forward edit (a deleted case item, a constant plus one, an index minus one, a wrong signal chosen by
token position). No forward edit reproduces the log: design. Only a forward edit does: tb. Both directions possible
(operator swaps, binary constants, neighbouring signals): tie-break, first 'a constant at its top value is the
fault', then 'the side with the larger shown values is the faulty one'. Needs no spec. Pure standard library; holds
a copy of inject.py and a small Verilog simulator.
"""


"""Verilog/SystemVerilog subset parser (pure standard library). Part of the log-lens hunter's scratch work."""
import re


class VErr(Exception):
    pass


_TOKRE = re.compile(r"""
 (?P<ws>\s+|//[^\n]*|/\*.*?\*/|\(\*(?!\s*\)).*?\*\)|`\w+[^\n]*)
|(?P<num>(?:\d[\d_]*)?\s*'[sS]?[bBoOdDhH]\s*[0-9a-fA-FxXzZ_?]+|'[01xXzZ]|\d[\d_]*)
|(?P<id>[A-Za-z_][A-Za-z0-9_$]*)
|(?P<sys>\$[A-Za-z_][A-Za-z0-9_$]*)
|(?P<str>"(?:\\.|[^"\\])*")
|(?P<op><<<=|>>>=|<<<|>>>|===|!==|==\?|!=\?|<<=|>>=|\*\*|==|!=|<=|>=|&&|\|\||~&|~\||~\^|\^~|<<|>>|\+:|-:|\+\+|--|\+=|-=|\*=|/=|%=|&=|\|=|\^=|->|::|'\{|.)
""", re.S | re.X)


def lex(text):
    out, pos, n = [], 0, len(text)
    m = _TOKRE.match
    while pos < n:
        t = m(text, pos)
        if t is None:
            raise VErr("lex error at %d" % pos)
        k = t.lastgroup
        if k != "ws":
            out.append((k, t.group()))
        pos = t.end()
    out.append(("eof", ""))
    return out


def parse_number(s):
    """-> ('num', width or None, signed, v, x, z). x covers x and z digits, z only z digits."""
    s = s.replace("_", "").replace(" ", "").replace("\t", "").replace("\n", "")
    if "'" not in s:
        v = int(s)
        return ("num", None, True, v, 0, 0)
    size, rest = s.split("'", 1)
    if rest in ("0", "1", "x", "X", "z", "Z"):
        return ("fill", rest.lower())
    signed = False
    if rest[0] in "sS":
        signed, rest = True, rest[1:]
    base, digits = rest[0].lower(), rest[1:]
    width = int(size) if size else None
    v = x = z = 0
    if base == "d":
        if digits[0] in "xXzZ?":
            nb = width or 32
            x = (1 << nb) - 1
            z = x if digits[0] in "zZ?" else 0
            return ("num", width, signed, 0, x, z)
        v = int(digits)
        nbits = max(v.bit_length(), 1)
    else:
        bits = {"b": 1, "o": 3, "h": 4}[base]
        for ch in digits:
            v <<= bits
            x <<= bits
            z <<= bits
            if ch in "xX":
                x |= (1 << bits) - 1
            elif ch in "zZ?":
                x |= (1 << bits) - 1
                z |= (1 << bits) - 1
            else:
                v |= int(ch, 16)
        nbits = len(digits) * bits
        top = digits[0]
        if width is not None and width > nbits and top in "xXzZ?":  # x/z extend to the left
            ext = ((1 << width) - 1) ^ ((1 << nbits) - 1)
            x |= ext
            if top in "zZ?":
                z |= ext
        if width is None and top in "xXzZ?":
            ext = ((1 << 32) - 1) ^ ((1 << nbits) - 1) if nbits < 32 else 0
            x |= ext
            if top in "zZ?":
                z |= ext
    if width is not None:
        m = (1 << width) - 1
        v &= m
        x &= m
        z &= m
    return ("num", width, signed, v, x, z)


NET_TYPES = {"wire", "tri", "wand", "wor", "uwire", "tri0", "tri1", "supply0", "supply1"}
VAR_TYPES = {"reg", "logic", "bit", "var"}
INT_TYPES = {"integer": (32, True, False), "int": (32, True, True), "byte": (8, True, True), "shortint": (16, True, True),
             "longint": (64, True, True), "time": (64, False, False)}
GATES = {"and", "or", "nand", "nor", "xor", "xnor", "not", "buf"}
BINPREC = {"**": 12, "*": 11, "/": 11, "%": 11, "+": 10, "-": 10, "<<": 9, ">>": 9, "<<<": 9, ">>>": 9,
           "<": 8, "<=": 8, ">": 8, ">=": 8, "==": 7, "!=": 7, "===": 7, "!==": 7, "==?": 7, "!=?": 7,
           "&": 6, "^": 5, "~^": 5, "^~": 5, "|": 4, "&&": 3, "||": 2}
UNOPS = {"+", "-", "!", "~", "&", "~&", "|", "~|", "^", "~^", "^~"}
ASSIGN_OPS = {"+=": "+", "-=": "-", "*=": "*", "/=": "/", "%=": "%", "&=": "&", "|=": "|", "^=": "^", "<<=": "<<", ">>=": ">>",
              "<<<=": "<<<", ">>>=": ">>>"}
STMT_END_KW = {"end", "endcase", "endmodule", "endfunction", "endtask", "endgenerate", "else"}


class Parser:
    def __init__(self, text):
        self.t = lex(text)
        self.i = 0
        self.types = {}  # typedef names -> type info (per file; good enough)

    # -- token helpers
    def pk(self, k=0):
        return self.t[self.i + k][1]

    def kind(self, k=0):
        return self.t[self.i + k][0]

    def nx(self):
        v = self.t[self.i][1]
        self.i += 1
        return v

    def acc(self, v):
        if self.t[self.i][1] == v and self.t[self.i][0] != "str":
            self.i += 1
            return True
        return False

    def exp(self, v):
        if self.t[self.i][1] != v:
            raise VErr("expected %r, got %r near token %d" % (v, self.t[self.i][1], self.i))
        self.i += 1

    def ident(self):
        k, v = self.t[self.i]
        if k != "id":
            raise VErr("expected identifier, got %r" % v)
        self.i += 1
        return v

    # -- file
    def parse_file(self):
        mods = {}
        order = []
        while self.kind() != "eof":
            v = self.pk()
            if v in ("module", "macromodule"):
                m = self.parse_module()
                mods[m["name"]] = m
                order.append(m["name"])
            elif v == "typedef":
                self.parse_typedef()
            else:
                raise VErr("unexpected %r at file level" % v)
        return mods, order

    # -- types
    def parse_range(self):
        self.exp("[")
        a = self.expr()
        self.exp(":")
        b = self.expr()
        self.exp("]")
        return (a, b)

    def parse_type(self, allow_none=True):
        """-> dict(kind net|var, signed, rng, fixed, two) or None if no type keyword/range is present."""
        v = self.pk()
        info = dict(kind=None, signed=False, rng=None, fixed=None, two=False, enum=None)
        seen = False
        if v in NET_TYPES:
            self.nx()
            info["kind"] = "net"
            seen = True
            if self.pk() in ("logic", "reg"):
                self.nx()
        elif v in VAR_TYPES:
            self.nx()
            info["kind"] = "var"
            seen = True
            if v == "bit":
                info["two"] = True
            if v == "var" and self.pk() in ("logic", "reg", "bit"):
                if self.nx() == "bit":
                    info["two"] = True
        elif v in INT_TYPES:
            self.nx()
            w, sg, two = INT_TYPES[v]
            info.update(kind="var", signed=sg, fixed=w, two=two)
            seen = True
        elif v == "enum":
            info = self.parse_enum()
            seen = True
        elif self.kind() == "id" and v in self.types and self.kind(1) == "id":
            self.nx()
            info = dict(self.types[v])
            seen = True
        if self.pk() in ("signed", "unsigned"):
            info["signed"] = self.nx() == "signed"
            seen = True
        if self.pk() == "[" and info.get("fixed") is None:
            info["rng"] = self.parse_range()
            seen = True
            if self.pk() == "[":
                raise VErr("multi-dimensional packed type")
        return info if seen else None

    def parse_enum(self):
        self.exp("enum")
        base = dict(kind="var", signed=False, rng=None, fixed=None, two=False, enum=None)
        v = self.pk()
        if v in VAR_TYPES:
            self.nx()
            if v == "bit":
                base["two"] = True
        elif v in INT_TYPES:
            self.nx()
            w, sg, two = INT_TYPES[v]
            base.update(signed=sg, fixed=w, two=two)
        elif v != "{" and v not in ("signed", "unsigned", "["):
            raise VErr("enum base type")
        else:
            if v == "{":
                base.update(signed=True, fixed=32, two=True)  # default enum base is int
        if self.pk() in ("signed", "unsigned"):
            base["signed"] = self.nx() == "signed"
        if self.pk() == "[":
            base["rng"] = self.parse_range()
        self.exp("{")
        members = []
        while True:
            n = self.ident()
            if self.pk() == "[":
                raise VErr("enum range member")
            e = None
            if self.acc("="):
                e = self.expr()
            members.append((n, e))
            if not self.acc(","):
                break
        self.exp("}")
        base["enum"] = members
        return base

    def parse_typedef(self):
        self.exp("typedef")
        if self.pk() in ("struct", "union"):
            raise VErr("struct typedef")
        info = self.parse_type()
        if info is None:
            raise VErr("typedef")
        name = self.ident()
        if self.pk() == "[":
            raise VErr("typedef unpacked")
        self.exp(";")
        self.types[name] = info
        return ("typedef", name, info)

    def declarators(self, allow_init=True):
        out = []
        while True:
            name = self.ident()
            dims = []
            while self.pk() == "[":
                self.nx()
                a = self.expr()
                if self.acc(":"):
                    b = self.expr()
                else:
                    b = None  # [N] means [0:N-1]
                self.exp("]")
                dims.append((a, b))
            init = None
            if self.acc("="):
                init = self.expr()
            out.append((name, dims, init))
            if self.pk() == "," and self.kind(1) == "id" and self.pk(1) not in ("input", "output", "inout", "parameter", "localparam") \
                    and self.pk(1) not in NET_TYPES and self.pk(1) not in VAR_TYPES and self.pk(1) not in INT_TYPES:
                self.nx()
                continue
            break
        return out

    # -- module
    def parse_param_decl(self, local):
        """after the keyword; -> list of ('param', name, typeinfo, expr, local)"""
        info = self.parse_type()
        if self.pk() == "type":
            raise VErr("type parameter")
        out = []
        while True:
            name = self.ident()
            self.exp("=")
            e = self.expr()
            out.append(("param", name, info, e, local))
            if self.pk() == "," and self.kind(1) == "id" and self.pk(1) not in ("parameter", "localparam", "input", "output", "inout"):
                self.nx()
                continue
            break
        return out

    def parse_module(self):
        self.nx()
        if self.pk() in ("automatic", "static"):
            self.nx()
        name = self.ident()
        items, ports = [], []
        if self.acc("#"):
            self.exp("(")
            while not self.acc(")"):
                local = False
                if self.pk() in ("parameter", "localparam"):
                    local = self.nx() == "localparam"
                items += self.parse_param_decl(local)
                self.acc(",")
        if self.acc("("):
            if self.pk() == ")":
                self.nx()
            elif self.pk() in ("input", "output", "inout") or self.pk() in NET_TYPES or self.pk() in VAR_TYPES:
                d, info = None, None
                while True:
                    if self.pk() in ("input", "output", "inout"):
                        d = self.nx()
                        info = self.parse_type() or dict(kind=None, signed=False, rng=None, fixed=None, two=False, enum=None)
                    else:
                        t = self.parse_type()
                        if t is not None:
                            info = t
                    pname = self.ident()
                    if self.pk() == "[":
                        raise VErr("unpacked port")
                    init = None
                    if self.acc("="):
                        init = self.expr()
                    ports.append(pname)
                    items.append(("port", d, info, [(pname, [], init)]))
                    if self.acc(","):
                        continue
                    self.exp(")")
                    break
            else:
                while True:
                    ports.append(self.ident())
                    if self.acc(","):
                        continue
                    self.exp(")")
                    break
        self.exp(";")
        while not self.acc("endmodule"):
            items += self.parse_item()
        if self.acc(":"):
            self.ident()
        return dict(name=name, ports=ports, items=items)

    def parse_item(self):
        v = self.pk()
        k = self.kind()
        if v == ";":
            self.nx()
            return []
        if v in ("input", "output", "inout"):
            d = self.nx()
            info = self.parse_type() or dict(kind=None, signed=False, rng=None, fixed=None, two=False, enum=None)
            decls = self.declarators()
            self.exp(";")
            return [("port", d, info, decls)]
        if v in ("parameter", "localparam"):
            local = self.nx() == "localparam"
            out = self.parse_param_decl(local)
            self.exp(";")
            return out
        if v == "typedef":
            return [self.parse_typedef()]
        if v == "genvar":
            self.nx()
            names = [self.ident()]
            while self.acc(","):
                names.append(self.ident())
            self.exp(";")
            return [("genvar", names)]
        if v in NET_TYPES or v in VAR_TYPES or v in INT_TYPES or v == "enum" or (k == "id" and v in self.types and self.kind(1) == "id"):
            info = self.parse_type()
            decls = self.declarators()
            self.exp(";")
            return [("decl", info, decls)]
        if v == "assign":
            self.nx()
            if self.pk() == "#":
                raise VErr("assign delay")
            out = []
            while True:
                lhs = self.lvalue()
                self.exp("=")
                rhs = self.expr()
                out.append(("assign", lhs, rhs))
                if not self.acc(","):
                    break
            self.exp(";")
            return out
        if v in ("always", "always_comb", "always_ff", "always_latch"):
            self.nx()
            sens = None
            if v == "always_comb" or v == "always_latch":
                sens = "*"
            if self.acc("@"):
                sens = self.sens_list()
            elif v in ("always", "always_ff"):
                raise VErr("always without event control")
            body = self.stmt()
            return [("always", v, sens, body)]
        if v == "initial":
            self.nx()
            return [("initial", self.stmt())]
        if v == "final":
            self.nx()
            self.stmt()
            return []
        if v == "function":
            return [self.parse_function()]
        if v == "task":
            raise VErr("task")
        if v == "generate":
            self.nx()
            out = []
            while not self.acc("endgenerate"):
                out += self.parse_item()
            return out
        if v == "for":
            return [self.gen_for()]
        if v == "if":
            return [self.gen_if()]
        if v == "begin":
            self.nx()
            label = None
            if self.acc(":"):
                label = self.ident()
            its = []
            while not self.acc("end"):
                its += self.parse_item()
            if self.acc(":"):
                self.ident()
            return [("genblock", label, its)]
        if v == "case":
            raise VErr("generate case")
        if v in GATES and k == "id":
            self.nx()
            out = []
            if self.pk() == "#":
                raise VErr("gate delay")
            while True:
                gname = None
                if self.kind() == "id":
                    gname = self.ident()
                self.exp("(")
                args = [self.expr()]
                while self.acc(","):
                    args.append(self.expr())
                self.exp(")")
                out.append(("gate", v, gname, args))
                if not self.acc(","):
                    break
            self.exp(";")
            return out
        if k == "id" and self.kind(1) in ("id",) or (k == "id" and self.pk(1) == "#"):
            return self.parse_instance()
        if k == "sys":  # elaboration system task, e.g. $error
            self.skip_to_semi()
            return []
        raise VErr("unexpected module item %r" % v)

    def skip_to_semi(self):
        d = 0
        while True:
            v = self.nx()
            if v in ("(", "[", "{"):
                d += 1
            elif v in (")", "]", "}"):
                d -= 1
            elif v == ";" and d == 0:
                return
            if self.kind() == "eof":
                raise VErr("eof")

    def parse_instance(self):
        mod = self.ident()
        params = []
        if self.acc("#"):
            self.exp("(")
            while not self.acc(")"):
                if self.acc("."):
                    pn = self.ident()
                    self.exp("(")
                    pe = None if self.pk() == ")" else self.expr()
                    self.exp(")")
                    params.append((pn, pe))
                else:
                    params.append((None, self.expr()))
                self.acc(",")
        out = []
        while True:
            iname = self.ident()
            if self.pk() == "[":
                raise VErr("instance array")
            self.exp("(")
            conns = []
            while not self.acc(")"):
                if self.acc("."):
                    if self.pk() == "*":
                        raise VErr(".* connection")
                    pn = self.ident()
                    if self.acc("("):
                        pe = None if self.pk() == ")" else self.expr()
                        self.exp(")")
                    else:
                        pe = ("id", pn)
                    conns.append((pn, pe))
                else:
                    conns.append((None, self.expr()))
                self.acc(",")
            out.append(("inst", mod, iname, params, conns))
            if not self.acc(","):
                break
        self.exp(";")
        return out

    def gen_for(self):
        self.exp("for")
        self.exp("(")
        if self.pk() == "genvar":
            self.nx()
        var = self.ident()
        self.exp("=")
        init = self.expr()
        self.exp(";")
        cond = self.expr()
        self.exp(";")
        step = self.for_step()
        self.exp(")")
        label, its = self.gen_body()
        return ("genfor", var, init, cond, step, label, its)

    def gen_body(self):
        label, its = None, []
        if self.acc("begin"):
            if self.acc(":"):
                label = self.ident()
            while not self.acc("end"):
                its += self.parse_item()
            if self.acc(":"):
                self.ident()
        else:
            its = self.parse_item()
        return label, its

    def gen_if(self):
        self.exp("if")
        self.exp("(")
        cond = self.expr()
        self.exp(")")
        lt, it = self.gen_body()
        lf, if_ = None, None
        if self.acc("else"):
            if self.pk() == "if":
                if_ = [self.gen_if()]
            else:
                lf, if_ = self.gen_body()
        return ("genif", cond, lt, it, lf, if_)

    def parse_function(self):
        self.exp("function")
        if self.pk() in ("automatic", "static"):
            self.nx()
        info = None
        if self.pk() == "void":
            raise VErr("void function")
        # return type (optional) then name
        if not (self.kind() == "id" and self.pk(1) in (";", "(") and self.pk() not in NET_TYPES and self.pk() not in VAR_TYPES
                and self.pk() not in INT_TYPES):
            info = self.parse_type()
        name = self.ident()
        ports, decls = [], []
        if self.acc("("):
            d, pinfo = "input", None
            while not self.acc(")"):
                if self.pk() in ("input", "output", "inout", "ref"):
                    d = self.nx()
                    pinfo = self.parse_type()
                else:
                    t = self.parse_type()
                    if t is not None:
                        pinfo = t
                pn = self.ident()
                if self.acc("="):
                    self.expr()
                ports.append((d, pinfo, pn))
                self.acc(",")
        self.exp(";")
        stmts = []
        while not self.acc("endfunction"):
            v = self.pk()
            if v in ("input", "output", "inout"):
                d = self.nx()
                pinfo = self.parse_type()
                for pn, dims, init in self.declarators():
                    ports.append((d, pinfo, pn))
                self.exp(";")
            elif v in NET_TYPES or v in VAR_TYPES or v in INT_TYPES or (self.kind() == "id" and v in self.types and self.kind(1) == "id"):
                tinfo = self.parse_type()
                decls.append(("decl", tinfo, self.declarators()))
                self.exp(";")
            elif v in ("parameter", "localparam"):
                local = self.nx() == "localparam"
                decls += self.parse_param_decl(local)
                self.exp(";")
            else:
                stmts.append(self.stmt())
        if self.acc(":"):
            self.ident()
        body = stmts[0] if len(stmts) == 1 else ("block", None, [], stmts)
        return ("func", name, info, ports, decls, body)

    # -- statements
    def sens_list(self):
        if self.acc("*"):
            return "*"
        self.exp("(")
        if self.acc("*"):
            self.exp(")")
            return "*"
        out = []
        while True:
            edge = None
            if self.pk() in ("posedge", "negedge"):
                edge = self.nx()
            e = self.expr()
            out.append((edge, e))
            if self.acc("or") or self.acc(","):
                continue
            break
        self.exp(")")
        return out

    def for_step(self):
        """i = i + 1 | i++ | ++i | i += 1  -> ('ba', lhs, rhs)"""
        if self.pk() in ("++", "--"):
            op = self.nx()
            lhs = self.lvalue()
            return ("ba", lhs, ("bin", op[0], lhs, ("num", None, True, 1, 0, 0)))
        lhs = self.lvalue()
        v = self.pk()
        if v in ("++", "--"):
            self.nx()
            return ("ba", lhs, ("bin", v[0], lhs, ("num", None, True, 1, 0, 0)))
        if v in ASSIGN_OPS:
            self.nx()
            return ("ba", lhs, ("bin", ASSIGN_OPS[v], lhs, self.expr()))
        self.exp("=")
        return ("ba", lhs, self.expr())

    def stmt(self):
        v = self.pk()
        k = self.kind()
        if v == ";":
            self.nx()
            return ("null",)
        if v == "begin":
            self.nx()
            label = None
            if self.acc(":"):
                label = self.ident()
            decls, stmts = [], []
            while not self.acc("end"):
                w = self.pk()
                if w in VAR_TYPES or w in INT_TYPES or (self.kind() == "id" and w in self.types and self.kind(1) == "id"):
                    info = self.parse_type()
                    decls.append(("decl", info, self.declarators()))
                    self.exp(";")
                elif w in ("parameter", "localparam"):
                    local = self.nx() == "localparam"
                    decls += self.parse_param_decl(local)
                    self.exp(";")
                else:
                    stmts.append(self.stmt())
            if self.acc(":"):
                self.ident()
            return ("block", label, decls, stmts)
        if v in ("unique", "unique0", "priority"):
            self.nx()
            return self.stmt()
        if v == "if":
            self.nx()
            self.exp("(")
            c = self.expr()
            self.exp(")")
            s1 = self.stmt()
            s2 = None
            if self.acc("else"):
                s2 = self.stmt()
            return ("if", c, s1, s2)
        if v in ("case", "casez", "casex"):
            self.nx()
            self.exp("(")
            e = self.expr()
            self.exp(")")
            if self.pk() == "inside":
                raise VErr("case inside")
            items = []
            while not self.acc("endcase"):
                if self.acc("default"):
                    self.acc(":")
                    items.append((None, self.stmt()))
                else:
                    labs = [self.expr()]
                    while self.acc(","):
                        labs.append(self.expr())
                    self.exp(":")
                    items.append((labs, self.stmt()))
            return ("case", v, e, items)
        if v == "for":
            self.nx()
            self.exp("(")
            decl = None
            if self.pk() in INT_TYPES or self.pk() in VAR_TYPES or self.pk() == "genvar":
                if self.pk() == "genvar":
                    self.nx()
                    info = dict(kind="var", signed=True, rng=None, fixed=32, two=True, enum=None)
                else:
                    info = self.parse_type()
                decl = ("decl", info, [(self.pk(), [], None)])
            lhs = self.lvalue()
            self.exp("=")
            init = ("ba", lhs, self.expr())
            self.exp(";")
            cond = self.expr()
            self.exp(";")
            step = self.for_step()
            self.exp(")")
            body = self.stmt()
            return ("for", init, cond, step, body, decl)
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
        if v == "return":
            self.nx()
            e = None if self.pk() == ";" else self.expr()
            self.exp(";")
            return ("return", e)
        if v == "break":
            self.nx()
            self.exp(";")
            return ("break",)
        if v == "continue":
            self.nx()
            self.exp(";")
            return ("continue",)
        if v == "disable":
            self.nx()
            n = self.ident()
            self.exp(";")
            return ("disable", n)
        if v in ("forever", "wait", "fork", "#", "@", "assign", "deassign", "force", "release"):
            raise VErr("unsupported statement %r" % v)
        if k == "sys":
            self.skip_to_semi()
            return ("null",)
        if v in ("++", "--"):
            s = self.for_step()
            self.exp(";")
            return s
        # assignment
        lhs = self.lvalue()
        v = self.pk()
        if v in ("++", "--"):
            self.nx()
            self.exp(";")
            return ("ba", lhs, ("bin", v[0], lhs, ("num", None, True, 1, 0, 0)))
        if v in ASSIGN_OPS:
            self.nx()
            e = self.expr()
            self.exp(";")
            return ("ba", lhs, ("bin", ASSIGN_OPS[v], lhs, e))
        if v == "=":
            self.nx()
            if self.pk() in ("#", "@"):
                raise VErr("intra-assignment delay")
            e = self.expr()
            self.exp(";")
            return ("ba", lhs, e)
        if v == "<=":
            self.nx()
            if self.pk() == "#":
                self.nx()
                if self.pk() == "(":
                    raise VErr("delay expr")
                d = self.nx()
                if parse_number(d)[3] != 0:
                    raise VErr("nonzero delay")
            e = self.expr()
            self.exp(";")
            return ("nba", lhs, e)
        raise VErr("unexpected token %r in statement" % v)

    def lvalue(self):
        if self.acc("{"):
            parts = [self.lvalue()]
            while self.acc(","):
                parts.append(self.lvalue())
            self.exp("}")
            return ("cat", parts)
        name = self.ident()
        if self.pk() == ".":
            raise VErr("hierarchical name")
        node = ("id", name)
        return self.selects(node)

    def selects(self, node):
        while self.pk() == "[":
            self.nx()
            a = self.expr()
            if self.acc(":"):
                b = self.expr()
                node = ("part", node, a, b)
            elif self.acc("+:"):
                b = self.expr()
                node = ("ipart", node, a, b, 1)
            elif self.acc("-:"):
                b = self.expr()
                node = ("ipart", node, a, b, -1)
            else:
                node = ("sel", node, a)
            self.exp("]")
        return node

    # -- expressions
    def expr(self):
        c = self.binary(0)
        if self.acc("?"):
            a = self.expr()
            self.exp(":")
            b = self.expr()
            return ("tern", c, a, b)
        return c

    def binary(self, minp):
        left = self.unary()
        while True:
            k, v = self.t[self.i]
            if k != "op":
                if v == "inside" and k == "id":
                    raise VErr("inside operator")
                break
            p = BINPREC.get(v)
            if p is None or p < minp:
                break
            self.i += 1
            if v == "**":
                right = self.binary(p)  # right associative
            else:
                right = self.binary(p + 1)
            left = ("bin", v, left, right)
        return left

    def unary(self):
        k, v = self.t[self.i]
        if k == "op" and v in UNOPS:
            self.i += 1
            a = self.unary()
            return ("un", v, a)
        if k == "op" and v in ("++", "--"):
            raise VErr("increment in expression")
        return self.primary()

    def primary(self):
        k, v = self.t[self.i]
        if k == "num":
            self.i += 1
            node = parse_number(v)
            if self.pk() == "'" and self.pk(1) == "(" and node[0] == "num":
                self.nx()
                self.nx()
                e = self.expr()
                self.exp(")")
                return ("cast", ("w", node), e)
            return node
        if k == "str":
            self.i += 1
            s = v[1:-1]
            val = 0
            for ch in s:
                val = (val << 8) | ord(ch)
            return ("num", max(8 * len(s), 8), False, val, 0, 0)
        if v == "(":
            self.i += 1
            e = self.expr()
            self.exp(")")
            if self.pk() == "'" and self.pk(1) == "(":
                self.nx()
                self.nx()
                e2 = self.expr()
                self.exp(")")
                return ("cast", ("w", e), e2)
            return e
        if v == "{":
            self.i += 1
            first = self.expr()
            if self.pk() == "{":
                self.nx()
                parts = [self.expr()]
                while self.acc(","):
                    parts.append(self.expr())
                self.exp("}")
                self.exp("}")
                return ("rep", first, parts)
            parts = [first]
            while self.acc(","):
                parts.append(self.expr())
            self.exp("}")
            node = ("cat", parts)
            if self.pk() == "[":
                raise VErr("select of concatenation")
            return node
        if k == "sys":
            self.i += 1
            args = []
            if self.acc("("):
                while not self.acc(")"):
                    args.append(self.expr())
                    self.acc(",")
            return ("sys", v, args)
        if k == "id":
            if v in ("signed", "unsigned") and self.pk(1) == "'":
                self.i += 3 if self.pk(2) == "(" else 0
                if self.t[self.i - 1][1] != "(":
                    raise VErr("cast")
                e = self.expr()
                self.exp(")")
                return ("cast", v, e)
            if v in INT_TYPES and self.pk(1) == "'" and self.pk(2) == "(":
                self.i += 3
                e = self.expr()
                self.exp(")")
                w, sg, _ = INT_TYPES[v]
                return ("cast", ("ws", w, sg), e)
            self.i += 1
            if self.pk() == "(":
                self.nx()
                args = []
                while not self.acc(")"):
                    args.append(self.expr())
                    self.acc(",")
                return ("call", v, args)
            if self.pk() == "'" and self.pk(1) == "(":
                self.nx()
                self.nx()
                e = self.expr()
                self.exp(")")
                return ("cast", ("w", ("id", v)), e)
            if self.pk() == "." or self.pk() == "::":
                raise VErr("hierarchical or scoped name")
            return self.selects(("id", v))
        raise VErr("unexpected token %r in expression" % v)


def parse(text):
    return Parser(text).parse_file()


"""Four-state event-driven simulator for a synthesizable Verilog/SystemVerilog subset (pure standard library).
Values are (v, x) pairs of Python ints: bit i of x set means unknown, and then bit i of v is 0."""
from collections import deque


_pc = int.bit_count if hasattr(int, "bit_count") else (lambda v: bin(v).count("1"))
ZERO, ONE, X1 = (0, 0), (1, 0), (0, 1)


def M(w):
    return (1 << w) - 1


class _Return(Exception):
    pass


class _Break(Exception):
    pass


class _Continue(Exception):
    pass


class Proc(object):
    __slots__ = ("run", "run0", "q", "alw", "name")

    def __init__(self, run, alw, name="", run0=None):
        self.run, self.q, self.alw, self.name = run, False, alw, name
        self.run0 = run0 or run


class Kernel(object):
    def __init__(self):
        self.active = deque()
        self.nba = []
        self.cur = None
        self.silent = False
        self.hold = None  # a list while always blocks are held back (start of time 0)
        self.steps = 0

    def sched(self, p):
        if not p.q:
            p.q = True
            self.active.append(p)

    def settle(self):
        active, nba = self.active, self.nba
        n = 0
        while True:
            if self.silent:
                while active:
                    p = active.popleft()
                    p.q = False
                    if not p.alw:
                        self.cur = p
                        p.run0()
                        n += 1
                        if n > 200000:
                            raise VErr("no convergence")
            elif self.hold is not None:
                hold = self.hold
                while active:
                    p = active.popleft()
                    if p.alw:
                        hold.append(p)  # stays marked as queued
                        continue
                    p.q = False
                    self.cur = p
                    p.run()
                    n += 1
                    if n > 200000:
                        raise VErr("no convergence")
            else:
                while active:
                    p = active.popleft()
                    p.q = False
                    self.cur = p
                    p.run()
                    n += 1
                    if n > 200000:
                        raise VErr("no convergence")
            self.cur = None
            if not nba:
                break
            lst = nba[:]
            del nba[:]
            for w, v in lst:
                w(v)
        self.steps += n


class Sig(object):
    __slots__ = ("inst", "slot", "w", "sg", "left", "right", "arr", "isvar", "two", "name")


class Par(object):
    __slots__ = ("v", "x", "w", "sg")

    def __init__(self, v, x, w, sg):
        self.v, self.x, self.w, self.sg = v, x, w, sg


class Func(object):
    __slots__ = ("node", "scope", "inst", "done", "ret", "args", "frame", "body", "reads", "busy", "has_ret", "locs")


class Scope(object):
    __slots__ = ("d", "parent")

    def __init__(self, parent=None):
        self.d, self.parent = {}, parent

    def find(self, name):
        s = self
        while s is not None:
            r = s.d.get(name)
            if r is not None:
                return r
            s = s.parent
        return None


class Inst(object):
    def __init__(self, name):
        self.name = name
        self.L, self.FO, self.EO, self.x0 = [], [], [], []
        self.arrs = []
        self.inits = []      # (Sig, closure) variable initializers, in order
        self.procs, self.assigns, self.combs0, self.initials = [], [], [], []
        self.children = []
        self.ports = {}      # name -> (dir, Sig)
        self.port_order = []
        self.ext = []        # (list, entry) registrations made in other instances' fanout lists
        self.sigs = {}       # name -> Sig (module level only)
        self.link = None     # (parent inst, parent scope, inst item) for re-elaboration
        self.has_negedge = False

    def new_slot(self, w, n=None, two=False):
        s = len(self.L)
        x = (0, 0) if two else (0, M(w))
        if n is None:
            self.L.append(x)
            self.x0.append(x)
        else:
            self.L.append([x] * n)
            self.x0.append((x, n))
            self.arrs.append(s)
        self.FO.append([])
        self.EO.append([])
        return s

    def reset_state(self):
        L, x0 = self.L, self.x0
        for i in range(len(L)):
            L[i] = x0[i]
        for a in self.arrs:
            x, n = x0[a]
            L[a] = [x] * n

    def save(self):
        s = self.L[:]
        for a in self.arrs:
            s[a] = s[a][:]
        return s

    def load(self, s):
        L = self.L
        L[:] = s
        for a in self.arrs:
            L[a] = s[a][:]

    def all_insts(self):
        out = [self]
        for c in self.children:
            out += c.all_insts()
        return out


class E(object):
    """An analysed expression: self-determined width w, signedness sg, const flag, and gen(W, S) -> closure."""
    __slots__ = ("w", "sg", "const", "gen", "z", "lit")

    def __init__(self, w, sg, const, gen):
        self.w, self.sg, self.const, self.gen, self.z, self.lit = w, sg, const, gen, 0, None


class Cx(object):
    __slots__ = ("inst", "scope", "reads", "func")

    def __init__(self, inst, scope):
        self.inst, self.scope, self.reads, self.func = inst, scope, set(), None


def _sext(f, w, W):
    sb = 1 << (w - 1)
    hi = M(W) ^ M(w)

    def g():
        v, x = f()
        if x & sb:
            return (v, x | hi)
        if v & sb:
            return (v | hi, x)
        return (v, x)
    return g


def _const(val):
    return lambda: val


def _padx(f, w, W):
    """start-up only: the padding bits are constants that have not arrived (z, written as v=1 and x=1)"""
    hi = M(W) ^ M(w)

    def g():
        v, x = f()
        return (v | hi, x | hi)
    return g


def _nz(f):
    """start-up only: z bits read as x"""
    def g():
        v, x = f()
        return (v & ~x, x)
    return g


def _psel(v, x, lo, n, w):
    """bits lo .. lo+n-1 of a w-bit value; bits outside 0..w-1 read as x."""
    mn = (1 << n) - 1
    if lo >= 0:
        rv = (v >> lo) & mn
        rx = (x >> lo) & mn
        valid = w - lo
        if valid < n:
            rx |= mn ^ ((1 << valid) - 1) if valid > 0 else mn
            rv &= ~rx
        return (rv, rx)
    k = -lo
    if k >= n:
        return (0, mn)
    rv = (v << k) & mn
    rx = ((x << k) | ((1 << k) - 1)) & mn
    if w + k < n:
        rx |= mn ^ ((1 << (w + k)) - 1)
    return (rv & ~rx, rx)


def _contains(node, kinds):
    if isinstance(node, tuple):
        if node and node[0] in kinds:
            return True
        return any(_contains(c, kinds) for c in node)
    if isinstance(node, list):
        return any(_contains(c, kinds) for c in node)
    return False


class Design(object):
    def __init__(self, mods, top="TopModule"):
        self.K = Kernel()
        self.mods = mods
        self.xinit = False  # True while building the start-up closures, where constants have not arrived yet
        self.top = self.elab_module(mods[top], top, [], None)
        self.insts = self.top.all_insts()

    # ------------------------------------------------------------------ notification
    def _writer_whole(self, inst, s):
        L, FO, EO, K = inst.L, inst.FO[s], inst.EO[s], self.K
        act = K.active

        def w(val):
            old = L[s]
            if old != val:
                L[s] = val
                if FO:
                    cur = K.cur
                    for p in FO:
                        if not p.q and p is not cur:
                            p.q = True
                            act.append(p)
                if EO:
                    _edges(act, EO, old, val)
        return w

    # ------------------------------------------------------------------ elaboration
    def elab_module(self, mod, name, overrides, link):
        inst = Inst(name)
        inst.link = link
        scope = Scope(None)
        self._defer = getattr(self, "_defer", None)
        saved, self._defer = self._defer, []
        ports = list(mod["ports"])
        inst.port_order = ports
        pidx = [0]
        self.elab_items(mod["items"], inst, scope, overrides, pidx, True)
        for pn in ports:
            if pn not in inst.ports:
                raise VErr("port %s not declared" % pn)
        deferred, self._defer = self._defer, saved
        for fn in deferred:
            fn()
        return inst

    def typeinfo(self, info, scope, inst):
        """-> (w, sg, left, right, two, kind)"""
        if info is None:
            return (1, False, 0, 0, False, None)
        if info.get("enum") is not None:
            w, sg, left, right, two, kind = self.typeinfo(dict(info, enum=None), scope, inst)
            nxt = 0
            for n, e in info["enum"]:
                if e is not None:
                    nxt = self.cint(e, scope, inst)
                scope.d[n] = Par(nxt & M(w), 0, w, sg)
                nxt += 1
            return (w, sg, left, right, two, kind)
        if info.get("fixed") is not None:
            w = info["fixed"]
            return (w, info["signed"], w - 1, 0, info["two"], info["kind"])
        if info.get("rng") is not None:
            left = self.cint(info["rng"][0], scope, inst)
            right = self.cint(info["rng"][1], scope, inst)
            return (abs(left - right) + 1, info["signed"], left, right, info["two"], info["kind"])
        return (1, info["signed"], 0, 0, info["two"], info["kind"])

    def declare(self, inst, scope, name, ti, dims, isvar, modlevel):
        w, sg, left, right, two, kind = ti
        sig = Sig()
        sig.inst, sig.w, sig.sg, sig.left, sig.right, sig.isvar, sig.two, sig.name = inst, w, sg, left, right, isvar, two, name
        if dims:
            if len(dims) > 1:
                raise VErr("multi-dimensional array")
            a, b = dims[0]
            if b is None:
                lo, hi = 0, self.cint(a, scope, inst) - 1
            else:
                lo, hi = self.cint(a, scope, inst), self.cint(b, scope, inst)
            n = abs(hi - lo) + 1
            if n > 1 << 20:
                raise VErr("array too large")
            sig.arr = (lo, hi, n)
            sig.slot = inst.new_slot(w, n, two)
        else:
            sig.arr = None
            sig.slot = inst.new_slot(w, None, two)
        scope.d[name] = sig
        if modlevel:
            inst.sigs[name] = sig
        return sig

    def elab_items(self, items, inst, scope, overrides, pidx, modlevel):
        defer = self._defer
        for it in items:
            k = it[0]
            if k == "port":
                _, d, info, decls = it
                ti = self.typeinfo(info, scope, inst)
                isvar = ti[5] == "var"
                for name, dims, init in decls:
                    ex = scope.d.get(name)
                    if isinstance(ex, Sig):
                        raise VErr("port redeclared")
                    sig = self.declare(inst, scope, name, ti, dims, isvar, True)
                    inst.ports[name] = (d, sig)
                    if init is not None:
                        self.add_init(inst, scope, sig, init, isvar)
            elif k == "decl":
                _, info, decls = it
                ti = self.typeinfo(info, scope, inst)
                isvar = ti[5] == "var"
                for name, dims, init in decls:
                    ex = scope.d.get(name)
                    if isinstance(ex, Sig) and name in inst.ports:
                        # non-ANSI style: "output [7:0] q; reg [7:0] q;"
                        if info is not None and (info.get("rng") is not None or info.get("fixed") is not None) and ti[0] != ex.w:
                            raise VErr("port redeclared with another width")
                        ex.isvar = isvar or ex.isvar
                        ex.sg = ex.sg or ti[1]
                        sig = ex
                    else:
                        sig = self.declare(inst, scope, name, ti, dims, isvar, modlevel)
                    if init is not None:
                        self.add_init(inst, scope, sig, init, isvar)
            elif k == "param":
                _, name, info, e, local = it
                ov = None
                if not local and overrides is not None:
                    for pn, pv in overrides:
                        if pn == name:
                            ov = pv
                    if ov is None and pidx[0] < len(overrides) and overrides[pidx[0]][0] is None:
                        ov = overrides[pidx[0]][1]
                    pidx[0] += 1
                if ov is not None:
                    v, x, w, sg = ov
                else:
                    v, x, w, sg = self.const_eval(e, scope, inst)
                if info is not None and (info.get("rng") is not None or info.get("fixed") is not None):
                    tw, tsg = self.typeinfo(info, scope, inst)[:2]
                    if sg and w < tw and (v >> (w - 1)) & 1:
                        v |= M(tw) ^ M(w)
                    v, x, w, sg = v & M(tw), x & M(tw), tw, tsg
                elif info is not None and info.get("signed"):
                    sg = True
                scope.d[name] = Par(v, x, w, sg)
            elif k == "typedef":
                scope.d[it[1]] = ("T", it[2])
                if it[2].get("enum") is not None:
                    self.typeinfo(it[2], scope, inst)
            elif k == "genvar":
                pass
            elif k == "func":
                f = Func()
                f.node, f.scope, f.inst, f.done, f.busy = it, scope, inst, False, False
                scope.d[it[1]] = f
            elif k == "genfor":
                _, var, init, cond, step, label, its = it
                val = self.cint(init, scope, inst)
                n = 0
                while True:
                    sc = Scope(scope)
                    sc.d[var] = Par(val & M(32), 0, 32, True)
                    if not self.const_eval(cond, sc, inst)[0]:
                        break
                    self.elab_items(its, inst, sc, None, pidx, False)
                    val = self.cint(step[2], sc, inst)
                    n += 1
                    if n > 100000:
                        raise VErr("generate loop too long")
            elif k == "genif":
                _, cond, lt, itt, lf, itf = it
                v, x = self.const_eval(cond, scope, inst)[:2]
                if v:
                    self.elab_items(itt, inst, Scope(scope), None, pidx, False)
                elif itf is not None:
                    self.elab_items(itf, inst, Scope(scope), None, pidx, False)
            elif k == "genblock":
                self.elab_items(it[2], inst, Scope(scope), None, pidx, False)
            elif k == "assign":
                defer.append(lambda it=it, scope=scope: self.elab_assign(inst, scope, it[1], it[2]))
            elif k == "always":
                defer.append(lambda it=it, scope=scope: self.elab_always(inst, scope, it))
            elif k == "initial":
                defer.append(lambda it=it, scope=scope: self.elab_initial(inst, scope, it))
            elif k == "gate":
                defer.append(lambda it=it, scope=scope: self.elab_gate(inst, scope, it))
            elif k == "inst":
                defer.append(lambda it=it, scope=scope: self.elab_inst(inst, scope, it, None))
            else:
                raise VErr("unsupported item %s" % k)

    def add_init(self, inst, scope, sig, init, isvar):
        if isvar:
            def late(sig=sig, init=init, scope=scope):
                cx = Cx(inst, scope)
                e = self.ex(init, cx)
                W = max(sig.w, e.w)
                f = e.gen(W, e.sg)
                m = M(sig.w)
                inst.inits.append((sig, (lambda: (lambda r: (r[0] & m, r[1] & m))(f()))))
            self._defer.append(late)
        else:
            self._defer.append(lambda: self.elab_assign(inst, scope, ("id", sig.name), init))

    # ------------------------------------------------------------------ constants
    def const_eval(self, node, scope, inst):
        cx = Cx(inst, scope)
        e = self.ex(node, cx)
        if not e.const:
            raise VErr("constant expression expected")
        was, self.xinit = self.xinit, False
        try:
            v, x = e.gen(e.w, e.sg)()
        finally:
            self.xinit = was
        return (v, x, e.w, e.sg)

    def cint(self, node, scope, inst):
        v, x, w, sg = self.const_eval(node, scope, inst)
        if x:
            raise VErr("x in constant")
        if sg and (v >> (w - 1)) & 1:
            v -= 1 << w
        return v

    # ------------------------------------------------------------------ expressions
    def lookup(self, name, cx):
        sym = cx.scope.find(name)
        if sym is None:
            # implicit 1-bit net at module level
            root = cx.scope
            while root.parent is not None:
                root = root.parent
            sym = self.declare(cx.inst, root, name, (1, False, 0, 0, False, "net"), None, False, True)
        return sym

    def ex(self, node, cx):
        k = node[0]
        if k == "num":
            _, w, sg, v, x, z = node
            if w is None:
                w = max(32, v.bit_length() + (1 if sg else 0))
            e = E(w, sg, True, None)
            e.z = z
            e.lit = (v, x)

            def gen(W, S, v=v, x=x, w=w, sg=sg):
                if self.xinit:
                    return _const((M(W), M(W)))
                if W > w and S and sg:
                    sb = 1 << (w - 1)
                    hi = M(W) ^ M(w)
                    if x & sb:
                        return _const((v, x | hi))
                    if v & sb:
                        return _const((v | hi, x))
                return _const((v, x))
            e.gen = gen
            return e
        if k == "fill":
            b = node[1]

            def gen(W, S, b=b):
                m = M(W)
                if self.xinit:
                    return _const((m, m))
                return _const((m, 0) if b == "1" else (0, 0) if b == "0" else (0, m))
            e = E(1, False, True, gen)
            if b == "z":
                e.z = 1
            return e
        if k == "id":
            sym = self.lookup(node[1], cx)
            if isinstance(sym, Par):
                return self.par_e(sym)
            if isinstance(sym, Sig):
                if sym.arr is not None:
                    raise VErr("whole array in expression")
                return self.sig_e(sym, cx)
            raise VErr("bad identifier use %s" % node[1])
        if k in ("sel", "part", "ipart"):
            return self.select_e(node, cx)
        if k == "un":
            return self.un_e(node, cx)
        if k == "bin":
            return self.bin_e(node, cx)
        if k == "tern":
            c, a, b = self.ex(node[1], cx), self.ex(node[2], cx), self.ex(node[3], cx)

            def gen(W, S):
                fc, fa, fb = c.gen(c.w, c.sg), a.gen(W, S), b.gen(W, S)
                m = M(W)
                if self.xinit:
                    fc = _nz(fc)

                    def f0():
                        cv, cxx = fc()
                        if cv:
                            return fa()
                        if not cxx:
                            return fb()
                        av, ax = fa()
                        bv, bx = fb()
                        same = ~(av ^ bv) & ~(ax | bx) & m
                        bothz = av & ax & bv & bx
                        return ((av & same) | bothz, m ^ same)
                    return f0

                def f():
                    cv, cxx = fc()
                    if cv:
                        return fa()
                    if not cxx:
                        return fb()
                    av, ax = fa()
                    bv, bx = fb()
                    same = ~(av ^ bv) & ~(ax | bx) & m
                    return (av & same, m ^ same)
                return f
            return E(max(a.w, b.w), a.sg and b.sg, c.const and a.const and b.const, gen)
        if k == "cat":
            parts = [self.ex(p, cx) for p in node[1]]
            return self.cat_e(parts)
        if k == "rep":
            n = self.cint(node[1], cx.scope, cx.inst)
            if n <= 0:
                raise VErr("replication count")
            inner = self.cat_e([self.ex(p, cx) for p in node[2]])
            wi = inner.w
            if n * wi > 1 << 20:
                raise VErr("replication too large")
            mult = sum(1 << (i * wi) for i in range(n))

            def gen(W, S):
                g = inner.gen(wi, False)

                def f():
                    v, x = g()
                    return (v * mult, x * mult)
                return f
            return E(n * wi, False, inner.const, gen)
        if k == "call":
            return self.call_e(node, cx)
        if k == "sys":
            return self.sys_e(node, cx)
        if k == "cast":
            return self.cast_e(node, cx)
        raise VErr("unsupported expression %s" % k)

    def par_e(self, sym):
        v, x, w, sg = sym.v, sym.x, sym.w, sym.sg

        def gen(W, S):
            if self.xinit:
                return _const((M(W), M(W)))
            if W > w and S and sg:
                sb = 1 << (w - 1)
                hi = M(W) ^ M(w)
                if x & sb:
                    return _const((v, x | hi))
                if v & sb:
                    return _const((v | hi, x))
            return _const((v, x))
        e = E(w, sg, True, gen)
        e.lit = (v, x)
        return e

    def sig_e(self, sym, cx):
        L, s, w, sg = sym.inst.L, sym.slot, sym.w, sym.sg
        cx.reads.add((sym.inst, s))

        def gen(W, S):
            f = lambda: L[s]
            if W > w:
                if S and sg:
                    return _sext(f, w, W)
                if self.xinit:
                    return _padx(f, w, W)
            return f
        return E(w, sg, False, gen)

    def wrap(self, w, sg, const, mk):
        """A self-determined node: mk() builds the closure at its own width; extension follows the context."""
        def gen(W, S):
            f = mk()
            if W > w:
                if S and sg:
                    return _sext(f, w, W)
                if self.xinit:
                    return _padx(f, w, W)
            return f
        return E(w, sg, const, gen)

    def cat_e(self, parts):
        if len(parts) == 1:
            p = parts[0]
            return self.wrap(p.w, False, p.const, lambda: p.gen(p.w, p.sg))
        tw = sum(p.w for p in parts)

        def mk():
            gs = [(p.gen(p.w, p.sg), p.w) for p in parts]
            if len(gs) == 2:
                (g0, w0), (g1, w1) = gs

                def f2():
                    a, ax = g0()
                    b, bx = g1()
                    return ((a << w1) | b, (ax << w1) | bx)
                return f2

            def f():
                v = x = 0
                for g, w in gs:
                    pv, px = g()
                    v = (v << w) | pv
                    x = (x << w) | px
                return (v, x)
            return f
        return self.wrap(tw, False, all(p.const for p in parts), mk)

    def ref(self, node, cx):
        """Decompose a signal reference: (sym, array index E or None, kind, a, b) with kind whole|bit|part|ipart."""
        k = node[0]
        if k == "id":
            sym = self.lookup(node[1], cx)
            return (sym, None, "whole", None, None)
        base = node[1]
        if base[0] == "id":
            sym = self.lookup(base[1], cx)
            if isinstance(sym, Sig) and sym.arr is not None:
                if k != "sel":
                    raise VErr("part select of an array")
                return (sym, self.ex(node[2], cx), "whole", None, None)
            aidx = None
        elif base[0] == "sel" and base[1][0] == "id":
            sym = self.lookup(base[1][1], cx)
            if not (isinstance(sym, Sig) and sym.arr is not None):
                raise VErr("select of a select")
            aidx = self.ex(base[2], cx)
        else:
            raise VErr("unsupported select base")
        if k == "sel":
            return (sym, aidx, "bit", node[2], None)
        if k == "part":
            return (sym, aidx, "part", node[2], node[3])
        return (sym, aidx, "ipart", node[2], (node[3], node[4]))

    def idx_fn(self, e):
        """closure -> python int index or None when unknown"""
        f = e.gen(e.w, e.sg)
        if e.sg:
            w = e.w
            sb = 1 << (w - 1)
            full = 1 << w

            def g():
                v, x = f()
                if x:
                    return None
                return v - full if v & sb else v
            return g

        def g():
            v, x = f()
            if x:
                return None
            return v
        return g

    def elem_getter(self, sym, aidx, cx):
        """closure returning the (v, x) of the signal or of the selected array element"""
        L, s, w = sym.inst.L, sym.slot, sym.w
        cx.reads.add((sym.inst, s))
        if aidx is None:
            return lambda: L[s]
        lo, hi, n = sym.arr
        XW = (0, M(w))
        if aidx.const:
            i = self.e_int(aidx)
            if i is None:
                return _const(XW)
            kk = i - lo if hi >= lo else lo - i
            if not 0 <= kk < n:
                return _const(XW)
            return lambda: L[s][kk]
        fi = self.idx_fn(aidx)
        up = hi >= lo

        def g():
            i = fi()
            if i is None:
                return XW
            kk = i - lo if up else lo - i
            if 0 <= kk < n:
                return L[s][kk]
            return XW
        return g

    def e_int(self, e):
        was, self.xinit = self.xinit, False
        try:
            v, x = e.gen(e.w, e.sg)()
        finally:
            self.xinit = was
        if x:
            return None
        if e.sg and (v >> (e.w - 1)) & 1:
            v -= 1 << e.w
        return v

    def select_e(self, node, cx):
        sym, aidx, kind, a, b = self.ref(node, cx)
        if isinstance(sym, Par):
            return self.par_select(sym, kind, a, b, cx)
        if not isinstance(sym, Sig):
            raise VErr("select of non-signal")
        if kind == "whole":  # array element
            w, sg = sym.w, sym.sg

            def gen(W, S):
                f = self.elem_getter(sym, aidx, cx)
                if W > w and S and sg:
                    return _sext(f, w, W)
                return f
            cx.reads.add((sym.inst, sym.slot))
            return E(w, sg, False, gen)
        w, left, right = sym.w, sym.left, sym.right
        desc = left >= right
        cx.reads.add((sym.inst, sym.slot))
        direct = aidx is None
        L, s = sym.inst.L, sym.slot
        if kind == "bit":
            ie = self.ex(a, cx)
            if ie.const:
                i = self.e_int(ie)
                o = None if i is None else (i - right if desc else right - i)
                if o is None or not 0 <= o < w:
                    return self.wrap(1, False, True, lambda: _const(X1))

                def mk():
                    if direct:
                        def f():
                            v, x = L[s]
                            return ((v >> o) & 1, (x >> o) & 1)
                        return f
                    ge = self.elem_getter(sym, aidx, cx)

                    def f2():
                        v, x = ge()
                        return ((v >> o) & 1, (x >> o) & 1)
                    return f2
                return self.wrap(1, False, False, mk)

            def mk():
                fi = self.idx_fn(ie)
                ge = self.elem_getter(sym, aidx, cx)

                def f():
                    i = fi()
                    if i is None:
                        return X1
                    o = i - right if desc else right - i
                    if 0 <= o < w:
                        v, x = ge()
                        return ((v >> o) & 1, (x >> o) & 1)
                    return X1
                return f
            return self.wrap(1, False, False, mk)
        if kind == "part":
            ia, ib = self.cint(a, cx.scope, cx.inst), self.cint(b, cx.scope, cx.inst)
            n = abs(ia - ib) + 1
            lo = (min(ia, ib) - right) if desc else (right - max(ia, ib))
            mn = M(n)
            inr = lo >= 0 and lo + n <= w

            def mk():
                ge = self.elem_getter(sym, aidx, cx)
                if inr:
                    if direct:
                        def f():
                            v, x = L[s]
                            return ((v >> lo) & mn, (x >> lo) & mn)
                        return f

                    def f1():
                        v, x = ge()
                        return ((v >> lo) & mn, (x >> lo) & mn)
                    return f1

                def f2():
                    v, x = ge()
                    return _psel(v, x, lo, n, w)
                return f2
            return self.wrap(n, False, False, mk)
        # indexed part select
        wnode, dirn = b
        n = self.cint(wnode, cx.scope, cx.inst)
        if n <= 0:
            raise VErr("part select width")
        ie = self.ex(a, cx)
        XN = (0, M(n))
        mn = M(n)

        def lo_of(i):
            if desc:
                return (i - right) if dirn > 0 else (i - n + 1 - right)
            return (right - i - n + 1) if dirn > 0 else (right - i)

        def mk():
            ge = self.elem_getter(sym, aidx, cx)
            if ie.const:
                i = self.e_int(ie)
                if i is None:
                    return _const(XN)
                lo = lo_of(i)
                if lo >= 0 and lo + n <= w:
                    def f0():
                        v, x = ge()
                        return ((v >> lo) & mn, (x >> lo) & mn)
                    return f0
                return lambda: _psel(ge()[0], ge()[1], lo, n, w)
            fi = self.idx_fn(ie)

            def f():
                i = fi()
                if i is None:
                    return XN
                lo = lo_of(i)
                v, x = ge()
                if lo >= 0 and lo + n <= w:
                    return ((v >> lo) & mn, (x >> lo) & mn)
                return _psel(v, x, lo, n, w)
            return f
        return self.wrap(n, False, False, mk)

    def par_select(self, sym, kind, a, b, cx):
        v, x, w = sym.v, sym.x, sym.w
        if kind == "whole":
            return self.par_e(sym)
        if kind == "bit":
            ie = self.ex(a, cx)
            if ie.const:
                i = self.e_int(ie)
                r = X1 if i is None or not 0 <= i < w else ((v >> i) & 1, (x >> i) & 1)
                return self.wrap(1, False, True, lambda: _const(r))

            def mk():
                fi = self.idx_fn(ie)

                def f():
                    i = fi()
                    if i is None or not 0 <= i < w:
                        return X1
                    return ((v >> i) & 1, (x >> i) & 1)
                return f
            return self.wrap(1, False, False, mk)
        if kind == "part":
            ia, ib = self.cint(a, cx.scope, cx.inst), self.cint(b, cx.scope, cx.inst)
            n = abs(ia - ib) + 1
            r = _psel(v, x, min(ia, ib), n, w)
            return self.wrap(n, False, True, lambda: _const(r))
        wnode, dirn = b
        n = self.cint(wnode, cx.scope, cx.inst)
        ie = self.ex(a, cx)

        def mk():
            fi = self.idx_fn(ie)

            def f():
                i = fi()
                if i is None:
                    return (0, M(n))
                return _psel(v, x, i if dirn > 0 else i - n + 1, n, w)
            return f
        return self.wrap(n, False, ie.const, mk)

    def un_e(self, node, cx):
        op = node[1]
        a = self.ex(node[2], cx)
        if op == "+":
            return E(a.w, a.sg, a.const, a.gen)
        if op == "-":
            def gen(W, S):
                fa = a.gen(W, S)
                m = M(W)
                if self.xinit:
                    return _const((0, m))

                def f():
                    v, x = fa()
                    if x:
                        return (0, m)
                    return ((-v) & m, 0)
                return f
            return E(a.w, a.sg, a.const, gen)
        if op == "~":
            def gen(W, S):
                fa = a.gen(W, S)
                m = M(W)

                def f():
                    v, x = fa()
                    return (~v & m & ~x, x)
                return f
            return E(a.w, a.sg, a.const, gen)
        aw = a.w
        ma = M(aw)

        def mk():
            fa = a.gen(aw, a.sg)
            if self.xinit:
                fa = _nz(fa)
            if op == "!":
                def f():
                    v, x = fa()
                    if v:
                        return ZERO
                    if x:
                        return X1
                    return ONE
            elif op in ("&", "~&"):
                t, u = (ONE, ZERO) if op == "&" else (ZERO, ONE)

                def f():
                    v, x = fa()
                    if v == ma:
                        return t
                    if (v | x) != ma:
                        return u
                    return X1
            elif op in ("|", "~|"):
                t, u = (ONE, ZERO) if op == "|" else (ZERO, ONE)

                def f():
                    v, x = fa()
                    if v:
                        return t
                    if x:
                        return X1
                    return u
            else:
                inv = 0 if op == "^" else 1

                def f():
                    v, x = fa()
                    if x:
                        return X1
                    return ((_pc(v) & 1) ^ inv, 0)
            return f
        return self.wrap(1, False, a.const, mk)

    def bin_e(self, node, cx):
        op = node[1]
        a, b = self.ex(node[2], cx), self.ex(node[3], cx)
        const = a.const and b.const
        if op in ("&", "|", "^", "~^", "^~", "+", "-", "*", "/", "%"):
            def gen(W, S):
                fa, fb = a.gen(W, S), b.gen(W, S)
                m = M(W)
                if self.xinit and op in ("&", "|", "^", "~^", "^~"):
                    # the spare inputs of the gate are constants, which have not arrived yet
                    fa, fb = _nz(fa), _nz(fb)
                    if op == "&":
                        def f():
                            av, ax = fa()
                            bv, bx = fb()
                            return (0, ((ax | bx) & (av | ax) & (bv | bx)) | (av & bv))
                    elif op == "|":
                        def f():
                            av, ax = fa()
                            bv, bx = fb()
                            r = av | bv
                            return (r, m & ~r)
                    else:
                        f = _const((0, m))
                    return f
                if op == "&":
                    def f():
                        av, ax = fa()
                        bv, bx = fb()
                        if ax or bx:
                            return (av & bv, (ax | bx) & (av | ax) & (bv | bx))
                        return (av & bv, 0)
                elif op == "|":
                    def f():
                        av, ax = fa()
                        bv, bx = fb()
                        if ax or bx:
                            r = av | bv
                            return (r, (ax | bx) & ~r)
                        return (av | bv, 0)
                elif op == "^":
                    def f():
                        av, ax = fa()
                        bv, bx = fb()
                        if ax or bx:
                            x = ax | bx
                            return ((av ^ bv) & ~x, x)
                        return (av ^ bv, 0)
                elif op in ("~^", "^~"):
                    def f():
                        av, ax = fa()
                        bv, bx = fb()
                        x = ax | bx
                        return (~(av ^ bv) & m & ~x, x)
                elif op == "+":
                    def f():
                        av, ax = fa()
                        bv, bx = fb()
                        if ax or bx:
                            return (0, m)
                        return ((av + bv) & m, 0)
                elif op == "-":
                    def f():
                        av, ax = fa()
                        bv, bx = fb()
                        if ax or bx:
                            return (0, m)
                        return ((av - bv) & m, 0)
                elif op == "*":
                    def f():
                        av, ax = fa()
                        bv, bx = fb()
                        if ax or bx:
                            return (0, m)
                        return ((av * bv) & m, 0)
                else:
                    sb = 1 << (W - 1)
                    full = 1 << W
                    isdiv = op == "/"

                    def f():
                        av, ax = fa()
                        bv, bx = fb()
                        if ax or bx or bv == 0:
                            return (0, m)
                        if S:
                            if av & sb:
                                av -= full
                            if bv & sb:
                                bv -= full
                            q = abs(av) // abs(bv)
                            if isdiv:
                                r = -q if (av < 0) != (bv < 0) else q
                            else:
                                r = abs(av) - q * abs(bv)
                                if av < 0:
                                    r = -r
                            return (r & m, 0)
                        return ((av // bv) if isdiv else (av % bv), 0)
                return f
            return E(max(a.w, b.w), a.sg and b.sg, const, gen)
        if op in ("<<", ">>", "<<<", ">>>", "**"):
            def gen(W, S):
                was = self.xinit
                self.xinit = False
                fb = b.gen(b.w, b.sg)
                self.xinit = was
                fa = a.gen(W, S)
                m = M(W)
                if was and b.const and op != "**":
                    n = fb()[0]
                    if fb()[1]:
                        return _const((0, m))
                    left = op in ("<<", "<<<")

                    def f():  # a constant shift is wiring plus constant fill bits, which are still z
                        av, ax = fa()
                        if n >= W:
                            return (m, m)
                        if left:
                            fill = (1 << n) - 1
                            return (((av << n) | fill) & m, ((ax << n) | fill) & m)
                        fill = m ^ (m >> n)
                        return ((av >> n) | fill, (ax >> n) | fill)
                    return f
                if was:
                    fa = _nz(fa)
                if op in ("<<", "<<<"):
                    def f():
                        av, ax = fa()
                        n, nx = fb()
                        if nx:
                            return (0, m)
                        if n >= W:
                            return ZERO
                        return ((av << n) & m, (ax << n) & m)
                elif op == ">>" or (op == ">>>" and not S):
                    def f():
                        av, ax = fa()
                        n, nx = fb()
                        if nx:
                            return (0, m)
                        if n >= W:
                            return ZERO
                        return (av >> n, ax >> n)
                elif op == ">>>":
                    sb = 1 << (W - 1)

                    def f():
                        av, ax = fa()
                        n, nx = fb()
                        if nx:
                            return (0, m)
                        if n >= W:
                            n = W
                        hi = m ^ (m >> n)
                        if ax & sb:
                            return (av >> n, (ax >> n) | hi)
                        if av & sb:
                            return ((av >> n) | hi, ax >> n)
                        return (av >> n, ax >> n)
                else:
                    bsg, bw = b.sg, b.w

                    def f():
                        av, ax = fa()
                        n, nx = fb()
                        if ax or nx:
                            return (0, m)
                        if bsg and (n >> (bw - 1)) & 1:
                            return (0, m)
                        if n > 4096 and av > 1:
                            raise VErr("power too large")
                        return (pow(av, n, 1 << W), 0)
                return f
            return E(a.w, a.sg if op != "**" else (a.sg and b.sg), const, gen)
        if op in ("<", "<=", ">", ">=", "==", "!=", "===", "!=="):
            wc = max(a.w, b.w)
            sc = a.sg and b.sg

            def mk():
                fa, fb = a.gen(wc, sc), b.gen(wc, sc)
                sb = 1 << (wc - 1)
                full = 1 << wc
                if op == "==" or op == "!=":
                    t, u = (ONE, ZERO) if op == "==" else (ZERO, ONE)

                    def f():
                        av, ax = fa()
                        bv, bx = fb()
                        if ax or bx:
                            if (av ^ bv) & ~(ax | bx):
                                return u
                            return X1
                        return t if av == bv else u
                elif op == "===" or op == "!==":
                    t, u = (ONE, ZERO) if op == "===" else (ZERO, ONE)

                    def f():
                        return t if fa() == fb() else u
                else:
                    def f():
                        av, ax = fa()
                        bv, bx = fb()
                        if ax or bx:
                            return X1
                        if sc:
                            if av & sb:
                                av -= full
                            if bv & sb:
                                bv -= full
                        if op == "<":
                            r = av < bv
                        elif op == "<=":
                            r = av <= bv
                        elif op == ">":
                            r = av > bv
                        else:
                            r = av >= bv
                        return ONE if r else ZERO
                return f
            return self.wrap(1, False, const, mk)
        if op in ("&&", "||"):
            def mk():
                if self.xinit:
                    return _const(X1)
                fa, fb = a.gen(a.w, a.sg), b.gen(b.w, b.sg)
                if op == "&&":
                    def f():
                        av, ax = fa()
                        bv, bx = fb()
                        if (not av and not ax) or (not bv and not bx):
                            return ZERO
                        if av and bv:
                            return ONE
                        return X1
                else:
                    def f():
                        av, ax = fa()
                        bv, bx = fb()
                        if av or bv:
                            return ONE
                        if ax or bx:
                            return X1
                        return ZERO
                return f
            return self.wrap(1, False, const, mk)
        raise VErr("unsupported operator %s" % op)

    def cast_e(self, node, cx):
        tgt = node[1]
        a = self.ex(node[2], cx)
        if tgt in ("signed", "unsigned"):
            return self.wrap(a.w, tgt == "signed", a.const, lambda: a.gen(a.w, a.sg))
        if tgt[0] == "ws":
            n, sg = tgt[1], tgt[2]
        elif tgt[1][0] == "id" and isinstance(cx.scope.find(tgt[1][1]), tuple):
            n, sg = self.typeinfo(dict(cx.scope.find(tgt[1][1])[1], enum=None), cx.scope, cx.inst)[:2]
        else:
            n, sg = self.cint(tgt[1], cx.scope, cx.inst), a.sg
        m = M(n)

        def mk():
            f = a.gen(max(n, a.w), a.sg)
            if self.xinit:
                f = _nz(f)
            if a.w <= n:
                return f

            def g():
                v, x = f()
                return (v & m, x & m)
            return g
        return self.wrap(n, sg, a.const, mk)

    def sys_e(self, node, cx):
        name, args = node[1], node[2]
        if name in ("$signed", "$unsigned"):
            a = self.ex(args[0], cx)
            return self.wrap(a.w, name == "$signed", a.const, lambda: a.gen(a.w, a.sg))
        if name == "$clog2":
            a = self.ex(args[0], cx)

            def mk():
                f = a.gen(a.w, a.sg)

                def g():
                    v, x = f()
                    if x:
                        return (0, M(32))
                    return ((v - 1).bit_length() if v > 1 else 0, 0)
                return g
            return self.wrap(32, True, a.const, mk)
        if name == "$bits":
            a = self.ex(args[0], Cx(cx.inst, cx.scope))
            return self.wrap(32, True, True, lambda: _const((a.w, 0)))
        if name in ("$countones", "$onehot", "$onehot0", "$isunknown"):
            a = self.ex(args[0], cx)

            def mk():
                f = a.gen(a.w, a.sg)
                if self.xinit:
                    f = _nz(f)
                if name == "$countones":
                    return lambda: (_pc(f()[0]), 0)
                if name == "$isunknown":
                    return lambda: ONE if f()[1] else ZERO
                if name == "$onehot":
                    def g():
                        v, x = f()
                        if x:
                            return X1
                        return ONE if _pc(v) == 1 else ZERO
                    return g

                def g0():
                    v, x = f()
                    if x:
                        return X1
                    return ONE if _pc(v) <= 1 else ZERO
                return g0
            return self.wrap(32 if name == "$countones" else 1, name == "$countones", a.const, mk)
        raise VErr("unsupported system function %s" % name)

    # ------------------------------------------------------------------ functions
    def func_prepare(self, fn):
        if fn.done:
            return
        if fn.busy:
            raise VErr("recursive function")
        fn.busy = True
        _, name, info, ports, decls, body = fn.node
        inst = fn.inst
        sc = Scope(fn.scope)
        ti = self.typeinfo(info, fn.scope, inst) if info is not None else (1, False, 0, 0, False, "var")
        fn.ret = self.declare(inst, sc, name, ti, None, True, False)
        fn.args = []
        for d, pinfo, pn in ports:
            if d != "input":
                raise VErr("function output argument")
            pti = self.typeinfo(pinfo, sc, inst) if pinfo is not None else (1, False, 0, 0, False, "var")
            fn.args.append(self.declare(inst, sc, pn, pti, None, True, False))
        first_local = len(inst.L)
        saved, self._defer = self._defer, []
        self.elab_items(decls, inst, sc, None, [0], False)
        for late in self._defer:
            late()
        self._defer = saved
        fn.locs = list(range(first_local, len(inst.L)))
        cx = Cx(inst, sc)
        cx.func = fn
        fn.has_ret = _contains(body, ("return",))
        fn.body = self.st(body, cx)
        frame = set([fn.ret.slot] + [a.slot for a in fn.args] + fn.locs)
        fn.frame = sorted(frame)
        fn.reads = set(r for r in cx.reads if not (r[0] is inst and r[1] in frame))
        fn.done, fn.busy = True, False

    def call_e(self, node, cx):
        fn = cx.scope.find(node[1])
        if not isinstance(fn, Func):
            raise VErr("call of non-function %s" % node[1])
        self.func_prepare(fn)
        args = [self.ex(a, cx) for a in node[2]]
        if len(args) != len(fn.args):
            raise VErr("function argument count")
        cx.reads |= fn.reads
        w, sg = fn.ret.w, fn.ret.sg
        L = fn.inst.L
        frame, ret, body, has_ret = fn.frame, fn.ret.slot, fn.body, fn.has_ret
        x0 = fn.inst.x0
        locs = [ret] + fn.locs

        def mk():
            if self.xinit:
                return _const((0, M(w)))
            gs = []
            for a, formal in zip(args, fn.args):
                g = a.gen(max(a.w, formal.w), a.sg)
                gs.append((g, formal.slot, M(formal.w), a.w > formal.w))

            def f():
                vals = []
                for g, s, m, trunc in gs:
                    v, x = g()
                    vals.append((v & m, x & m) if trunc else (v, x))
                saved = [L[s] for s in frame]
                i = 0
                for g, s, m, trunc in gs:
                    L[s] = vals[i]
                    i += 1
                for s in locs:
                    L[s] = x0[s]
                if has_ret:
                    try:
                        body()
                    except _Return:
                        pass
                else:
                    body()
                r = L[ret]
                i = 0
                for s in frame:
                    L[s] = saved[i]
                    i += 1
                return r
            return f
        return self.wrap(w, sg, False, mk)

    # ------------------------------------------------------------------ left-hand sides
    def lhs(self, node, cx):
        """-> (width, write(val), prep(val) -> (fn, val) for a nonblocking assignment)"""
        K = self.K
        act = K.active
        if node[0] == "cat":
            parts = [self.lhs(p, cx) for p in node[1]]
            tw = sum(p[0] for p in parts)
            offs = []
            o = tw
            for w, wr, pr in parts:
                o -= w
                offs.append((o, M(w), wr, pr))

            def write(val):
                v, x = val
                for o, m, wr, pr in offs:
                    wr(((v >> o) & m, (x >> o) & m))

            def prep(val):
                v, x = val
                subs = [pr(((v >> o) & m, (x >> o) & m)) for o, m, wr, pr in offs]

                def go(_):
                    for fn, vv in subs:
                        fn(vv)
                return (go, None)
            return (tw, write, prep)
        sym, aidx, kind, a, b = self.ref(node, cx)
        if not isinstance(sym, Sig):
            raise VErr("assignment to non-signal")
        inst = sym.inst
        L, s, w = inst.L, sym.slot, sym.w
        FO, EO = inst.FO[s], inst.EO[s]
        left, right = sym.left, sym.right
        desc = left >= right

        def note(old, new):
            if FO:
                cur = K.cur
                for p in FO:
                    if not p.q and p is not cur:
                        p.q = True
                        act.append(p)
            if EO:
                _edges(act, EO, old, new)

        if sym.arr is None:
            if kind == "whole":
                def write(val):
                    old = L[s]
                    if old != val:
                        L[s] = val
                        if FO:
                            cur = K.cur
                            for p in FO:
                                if not p.q and p is not cur:
                                    p.q = True
                                    act.append(p)
                        if EO:
                            _edges(act, EO, old, val)
                return (w, write, lambda val: (write, val))

            def put(lo, n, val):
                """write n bits at offset lo (bits outside the vector are dropped)"""
                v, x = val
                if lo < 0:
                    v >>= -lo
                    x >>= -lo
                    n += lo
                    lo = 0
                if lo + n > w:
                    n = w - lo
                if n <= 0:
                    return
                mk_ = ((1 << n) - 1) << lo
                old = L[s]
                new = ((old[0] & ~mk_) | ((v << lo) & mk_), (old[1] & ~mk_) | ((x << lo) & mk_))
                if new != old:
                    L[s] = new
                    note(old, new)
        else:
            alo, ahi, an = sym.arr
            up = ahi >= alo
            if aidx is None:
                raise VErr("assignment to whole array")
            fa = self.idx_fn(aidx)

            def aput(kk, lo, n, val):
                if kk is None or not 0 <= kk < an:
                    return
                arr = L[s]
                old = arr[kk]
                if lo is None:
                    new = val
                else:
                    v, x = val
                    if lo < 0:
                        v >>= -lo
                        x >>= -lo
                        n += lo
                        lo = 0
                    if lo + n > w:
                        n = w - lo
                    if n <= 0:
                        return
                    mk_ = ((1 << n) - 1) << lo
                    new = ((old[0] & ~mk_) | ((v << lo) & mk_), (old[1] & ~mk_) | ((x << lo) & mk_))
                if new != old:
                    arr[kk] = new
                    note(old, new)

            def akk():
                i = fa()
                if i is None:
                    return None
                return i - alo if up else alo - i
            if kind == "whole":
                def write(val):
                    aput(akk(), None, 0, val)

                def prep(val):
                    kk = akk()
                    return ((lambda v: aput(kk, None, 0, v)), val)
                return (w, write, prep)
        # bit / part / indexed part of a vector or of an array element
        if kind == "bit":
            ie = self.ex(a, cx)
            n = 1
            if ie.const:
                i = self.e_int(ie)
                lo_c = None if i is None else (i - right if desc else right - i)
                lo_fn = lambda: lo_c
            else:
                fi = self.idx_fn(ie)

                def lo_fn():
                    i = fi()
                    if i is None:
                        return None
                    return i - right if desc else right - i
        elif kind == "part":
            ia, ib = self.cint(a, cx.scope, cx.inst), self.cint(b, cx.scope, cx.inst)
            n = abs(ia - ib) + 1
            lo_c = (min(ia, ib) - right) if desc else (right - max(ia, ib))
            lo_fn = lambda: lo_c
        else:
            wnode, dirn = b
            n = self.cint(wnode, cx.scope, cx.inst)
            ie = self.ex(a, cx)
            fi = self.idx_fn(ie)

            def lo_fn():
                i = fi()
                if i is None:
                    return None
                if desc:
                    return (i - right) if dirn > 0 else (i - n + 1 - right)
                return (right - i - n + 1) if dirn > 0 else (right - i)
        if sym.arr is None:
            def write(val):
                lo = lo_fn()
                if lo is not None:
                    put(lo, n, val)

            def prep(val):
                lo = lo_fn()
                if lo is None:
                    return ((lambda v: None), val)
                return ((lambda v: put(lo, n, v)), val)
        else:
            def write(val):
                lo = lo_fn()
                if lo is not None:
                    aput(akk(), lo, n, val)

            def prep(val):
                lo, kk = lo_fn(), akk()
                if lo is None:
                    return ((lambda v: None), val)
                return ((lambda v: aput(kk, lo, n, v)), val)
        return (n, write, prep)

    def rhs_for(self, lw, e):
        """closure giving the value of e as assigned to an lw-bit target"""
        W = max(lw, e.w)
        f = e.gen(W, e.sg)
        if W == lw:
            return f
        m = M(lw)

        def g():
            v, x = f()
            return (v & m, x & m)
        return g

    # ------------------------------------------------------------------ statements
    def st(self, node, cx):
        k = node[0]
        K = self.K
        if k == "null":
            return lambda: None
        if k == "block":
            _, label, decls, stmts = node
            if decls:
                sc = Scope(cx.scope)
                saved, self._defer = self._defer, []
                self.elab_items(decls, cx.inst, sc, None, [0], False)
                for late in self._defer:
                    late()
                self._defer = saved
                old = cx.scope
                cx.scope = sc
                fs = [self.st(s, cx) for s in stmts]
                cx.scope = old
            else:
                fs = [self.st(s, cx) for s in stmts]
            if len(fs) == 1:
                return fs[0]
            if len(fs) == 2:
                f0, f1 = fs

                def run2():
                    f0()
                    f1()
                return run2
            fs = tuple(fs)

            def run():
                for f in fs:
                    f()
            return run
        if k == "ba" or k == "nba":
            lw, wr, pr = self.lhs(node[1], cx)
            e = self.ex(node[2], cx)
            f = self.rhs_for(lw, e)
            if k == "ba":
                return lambda: wr(f())
            nba = K.nba
            return lambda: nba.append(pr(f()))
        if k == "if":
            c = self.ex(node[1], cx)
            fc = c.gen(c.w, c.sg)
            s1 = self.st(node[2], cx)
            if node[3] is None:
                def run():
                    if fc()[0]:
                        s1()
                return run
            s2 = self.st(node[3], cx)

            def run():
                if fc()[0]:
                    s1()
                else:
                    s2()
            return run
        if k == "case":
            return self.case_st(node, cx)
        if k == "for":
            _, init, cond, step, body, decl = node
            old = cx.scope
            if decl is not None:
                sc = Scope(cx.scope)
                saved, self._defer = self._defer, []
                self.elab_items([decl], cx.inst, sc, None, [0], False)
                self._defer = saved
                cx.scope = sc
            fi = self.st(init, cx)
            c = self.ex(cond, cx)
            fc = c.gen(c.w, c.sg)
            fs = self.st(step, cx)
            fb = self.st(body, cx)
            cx.scope = old
            brk = _contains(body, ("break", "continue"))

            def run():
                fi()
                n = 0
                while fc()[0]:
                    if brk:
                        try:
                            fb()
                        except _Break:
                            break
                        except _Continue:
                            pass
                    else:
                        fb()
                    fs()
                    n += 1
                    if n > 2000000:
                        raise VErr("loop too long")
            return run
        if k == "while":
            c = self.ex(node[1], cx)
            fc = c.gen(c.w, c.sg)
            fb = self.st(node[2], cx)

            def run():
                n = 0
                while fc()[0]:
                    try:
                        fb()
                    except _Break:
                        break
                    except _Continue:
                        pass
                    n += 1
                    if n > 2000000:
                        raise VErr("loop too long")
            return run
        if k == "repeat":
            c = self.ex(node[1], cx)
            fc = c.gen(c.w, c.sg)
            fb = self.st(node[2], cx)

            def run():
                v, x = fc()
                if x:
                    return
                for _ in range(v):
                    try:
                        fb()
                    except _Break:
                        break
                    except _Continue:
                        pass
            return run
        if k == "return":
            fn = cx.func
            if fn is None:
                raise VErr("return outside function")
            if node[1] is None:
                def run():
                    raise _Return()
                return run
            lw, wr, pr = self.lhs(("id", fn.node[1]), cx)
            f = self.rhs_for(lw, self.ex(node[1], cx))

            def run():
                wr(f())
                raise _Return()
            return run
        if k == "break":
            def run():
                raise _Break()
            return run
        if k == "continue":
            def run():
                raise _Continue()
            return run
        raise VErr("unsupported statement %s" % k)

    def case_st(self, node, cx):
        _, kind, sel, items = node
        se = self.ex(sel, cx)
        labs = []
        default = None
        for labels, stmt in items:
            f = self.st(stmt, cx)
            if labels is None:
                default = f
            else:
                labs.append(([self.ex(l, cx) for l in labels], f))
        W = max([se.w] + [l.w for ls, _ in labs for l in ls])
        S = se.sg and all(l.sg for ls, _ in labs for l in ls)
        fs = se.gen(W, S)
        m = M(W)
        allconst = all(l.const for ls, _ in labs for l in ls)
        if kind == "case" and allconst:
            table = {}
            anyx = False
            for ls, f in labs:
                for l in ls:
                    v, x = l.gen(W, S)()
                    if x:
                        anyx = True
                    if (v, x) not in table:
                        table[(v, x)] = f
            if not anyx:
                t2 = dict((key[0], f) for key, f in table.items())

                def run():
                    v, x = fs()
                    if x:
                        if default is not None:
                            default()
                        return
                    f = t2.get(v, default)
                    if f is not None:
                        f()
                return run

            def run():
                f = table.get(fs(), default)
                if f is not None:
                    f()
            return run
        if allconst:
            ents = []
            for ls, f in labs:
                for l in ls:
                    v, x = l.gen(W, S)()
                    z = l.z if l.z else 0
                    if kind == "casez":
                        care = m & ~z
                        ents.append((v & care, (x & ~z) & care, care, f))
                    else:
                        care = m & ~x
                        ents.append((v & care, 0, care, f))
            if kind == "casez":
                def run():
                    v, x = fs()
                    for lv, lx, care, f in ents:
                        if (v & care) == lv and (x & care) == lx:
                            f()
                            return
                    if default is not None:
                        default()
            else:
                def run():
                    v, x = fs()
                    for lv, lx, care, f in ents:
                        c2 = care & ~x
                        if (v & c2) == (lv & c2):
                            f()
                            return
                    if default is not None:
                        default()
            return run
        # labels are expressions (for example case (1'b1))
        ents = []
        for ls, f in labs:
            for l in ls:
                ents.append((l.gen(W, S), l.z if l.const else 0, f))

        def run():
            v, x = fs()
            for g, z, f in ents:
                lv, lx = g()
                if kind == "case":
                    hit = lv == v and lx == x
                elif kind == "casez":
                    care = m & ~z
                    hit = (v & care) == (lv & care) and (x & care) == (lx & ~z & care)
                else:
                    care = m & ~lx & ~x
                    hit = (v & care) == (lv & care)
                if hit:
                    f()
                    return
            if default is not None:
                default()
        return run

    # ------------------------------------------------------------------ module items
    def reg_level(self, inst, p, reads):
        for ri, rs in reads:
            lst = ri.FO[rs]
            lst.append(p)
            if ri is not inst:
                inst.ext.append((lst, p))

    def elab_assign(self, inst, scope, lhs, rhs, owner=None):
        cx = Cx(inst, scope)
        lw, wr, pr = self.lhs(lhs, cx)
        e = self.ex(rhs, cx)
        f = self.rhs_for(lw, e)
        self.xinit = True
        try:
            f0 = self.rhs_for(lw, e)
        finally:
            self.xinit = False
        p = Proc(lambda: wr(f()), False, "assign", lambda: wr(f0()))
        own = owner or inst
        own.procs.append(p)
        own.assigns.append(p)
        self.reg_level(own, p, cx.reads)
        return p

    def elab_always(self, inst, scope, it):
        _, atype, sens, body = it
        cx = Cx(inst, scope)
        run = self.st(body, cx)
        p = Proc(run, True, atype)
        inst.procs.append(p)
        if sens == "*":
            self.reg_level(inst, p, cx.reads)
            if atype in ("always_comb", "always_latch"):
                inst.combs0.append(p)
            return
        for edge, e in sens:
            cx2 = Cx(inst, scope)
            sym, aidx, kind, a, b = self.ref(e, cx2) if e[0] in ("id", "sel") else (None, None, None, None, None)
            if not isinstance(sym, Sig) or sym.arr is not None or kind not in ("whole", "bit"):
                raise VErr("unsupported event expression")
            bit = 0
            if kind == "bit":
                i = self.cint(a, scope, inst)
                bit = i - sym.right if sym.left >= sym.right else sym.right - i
            if edge is None:
                self.reg_level(inst, p, [(sym.inst, sym.slot)])
            else:
                ent = (p, 0 if edge == "posedge" else 1, bit)
                lst = sym.inst.EO[sym.slot]
                lst.append(ent)
                if sym.inst is not inst:
                    inst.ext.append((lst, ent))
                if edge == "negedge":
                    inst.has_negedge = True

    def elab_initial(self, inst, scope, it):
        cx = Cx(inst, scope)
        run = self.st(it[1], cx)
        p = Proc(run, False, "initial")
        inst.procs.append(p)
        inst.initials.append(p)

    def elab_gate(self, inst, scope, it):
        _, gt, name, args = it
        if gt in ("not", "buf"):
            src = args[-1]
            for out in args[:-1]:
                self.elab_assign(inst, scope, out, ("un", "~", src) if gt == "not" else src)
            return
        op = {"and": "&", "nand": "&", "or": "|", "nor": "|", "xor": "^", "xnor": "^"}[gt]
        e = args[1]
        for a in args[2:]:
            e = ("bin", op, e, a)
        if gt in ("nand", "nor", "xnor"):
            e = ("un", "~", e)
        self.elab_assign(inst, scope, args[0], e)

    def elab_inst(self, parent, scope, it, mod):
        _, modname, iname, params, conns = it
        if mod is None:
            mod = self.mods.get(modname)
        if mod is None:
            raise VErr("unknown module %s" % modname)
        ov = [(pn, self.const_eval(pe, scope, parent)) for pn, pe in params if pe is not None]
        saved = self._defer
        child = self.elab_module(mod, iname, ov, (parent, scope, it))
        self._defer = saved
        parent.children.append(child)
        for i, (pn, pe) in enumerate(conns):
            if pn is None:
                if i >= len(child.port_order):
                    raise VErr("too many connections")
                pn = child.port_order[i]
            if pn not in child.ports:
                raise VErr("no port %s" % pn)
            if pe is None:
                continue
            d, sig = child.ports[pn]
            if d == "input":
                cx = Cx(parent, scope)
                e = self.ex(pe, cx)
                f = self.rhs_for(sig.w, e)
                self.xinit = True
                try:
                    f0 = self.rhs_for(sig.w, e)
                finally:
                    self.xinit = False
                wr = self._writer_whole(child, sig.slot)
                p = Proc((lambda wr=wr, f=f: wr(f())), False, "port", (lambda wr=wr, f0=f0: wr(f0())))
                child.procs.append(p)
                child.assigns.append(p)
                self.reg_level(child, p, cx.reads)
            elif d == "output":
                cx = Cx(parent, scope)
                lw, wr, pr = self.lhs(pe, cx)
                L, s = child.L, sig.slot
                if lw >= sig.w:
                    run = lambda wr=wr, L=L, s=s: wr(L[s])
                else:
                    m = M(lw)

                    def run(wr=wr, L=L, s=s, m=m):
                        v, x = L[s]
                        wr((v & m, x & m))
                p = Proc(run, False, "port")
                child.procs.append(p)
                child.assigns.append(p)
                child.FO[s].append(p)
                for ri, rs in cx.reads:  # index expressions on the parent side
                    self.reg_level(child, p, [(ri, rs)])
            else:
                raise VErr("inout port")
        return child

    # ------------------------------------------------------------------ run-time helpers
    def detach(self, child):
        for lst, ent in child.ext:
            lst.remove(ent)
        parent = child.link[0]
        parent.children.remove(child)
        self.insts = self.top.all_insts()

    def attach(self, child, pos=None):
        for lst, ent in child.ext:
            lst.append(ent)
        parent = child.link[0]
        if pos is None:
            parent.children.append(child)
        else:
            parent.children.insert(pos, child)
        self.insts = self.top.all_insts()

    def new_child(self, old, mod, pos=None):
        """Elaborate another module text in the place of child instance old (which must be detached)."""
        parent, scope, it = old.link
        self._defer = []
        child = self.elab_inst(parent, scope, it, mod)
        if pos is not None:
            parent.children.remove(child)
            parent.children.insert(pos, child)
        self.insts = self.top.all_insts()
        return child

    def init_silent(self, insts, presets=None):
        """Before time 0: initial values of variables spread through the nets, constants have not arrived, and no
        always block is waiting yet, so nothing is triggered."""
        K = self.K
        for inst in insts:
            inst.reset_state()
        if presets:
            presets()
        for inst in insts:
            for sig, f in inst.inits:
                inst.L[sig.slot] = f()
        K.silent = True
        for inst in insts:
            for p in inst.assigns:
                K.sched(p)
        K.settle()
        K.silent = False

    def time0(self, insts):
        """Start of time 0: constants arrive and initial blocks run. Whatever changes is an event, but the always
        blocks it wakes only run after release()."""
        K = self.K
        K.hold = []
        for inst in insts:
            for p in inst.assigns:
                K.sched(p)
        for inst in insts:
            for p in inst.initials:
                K.sched(p)
        K.settle()

    def release(self, insts):
        K = self.K
        held, K.hold = K.hold, None
        for p in held:
            K.active.append(p)
        for inst in insts:
            for p in inst.combs0:
                K.sched(p)
        K.settle()

    def poke(self, sig, val):
        """write a top-level signal with notification (no settle)"""
        inst, s = sig.inst, sig.slot
        L = inst.L
        old = L[s]
        if old != val:
            L[s] = val
            K = self.K
            for p in inst.FO[s]:
                if not p.q:
                    p.q = True
                    K.active.append(p)
            if inst.EO[s]:
                _edges(K.active, inst.EO[s], old, val)


def _edges(act, EO, old, new):
    ov, ox = old
    nv, nx = new
    for p, mode, bit in EO:
        o = 2 if (ox >> bit) & 1 else (ov >> bit) & 1
        n = 2 if (nx >> bit) & 1 else (nv >> bit) & 1
        if o == n:
            continue
        if mode == 0:
            hit = n == 1 or o == 0
        else:
            hit = n == 0 or o == 1
        if hit and not p.q:
            p.q = True
            act.append(p)


def build(text, top="TopModule"):
    mods, order = parse(text)
    return Design(mods, top)


"""Testbench emulation for the composed designs: stimulus replay ($random of Icarus Verilog) and the clocking of
compose_expected.judge_tb. Scratch work of the log-lens hunter."""
import re



def _uniform(seed, start, end):
    d = 0.00000011920928955078125
    if seed == 0:
        seed = 259341593
    if start >= end:
        a, b = 0.0, 2147483647.0
    else:
        a, b = float(start), float(end)
    seed = (69069 * seed + 1) & 0xFFFFFFFF
    c = 1.0 + (seed >> 9) * 0.00000011920928955078125
    c = c + (c * d)
    c = ((b - a) * (c - 1.0)) + a
    return c, seed


class Rnd(object):
    """$random of Icarus Verilog (vpi/sys_random.c), default seed."""

    def __init__(self):
        self.seed = 0

    def next(self):
        r, self.seed = _uniform(self.seed, -2147483648, 2147483648)
        i = int(r) if r >= 0 else -int(-(r - 1))
        if i < -2147483648:
            i = -2147483648
        if i >= 2147483648:
            i = 2147483647
        return i & 0xFFFFFFFF


def parse_tb(tb):
    m = re.search(r"repeat\s*\((\d+)\)\s*begin\s*@\(negedge clk\);\s*#1;(.*?)\n\s*end\n", tb, re.S)
    if not m:
        raise VErr("stimulus loop not found")
    n = int(m.group(1))
    stim = []
    for line in m.group(2).split("\n"):
        line = line.strip()
        if not line:
            continue
        mm = re.match(r"(\w+)\s*=\s*(.*);$", line)
        if not mm:
            raise VErr("stimulus line")
        name, rhs = mm.group(1), mm.group(2)
        if name == "reset":
            if rhs.replace(" ", "") != "($random&255)==0":
                raise VErr("reset stimulus")
            stim.append(("reset", 1))
        else:
            if re.sub(r"[\s{},]|\$random", "", rhs):
                raise VErr("stimulus rhs")
            stim.append((name, rhs.count("$random")))
    widths = {}
    for mm in re.finditer(r"^\s*logic\s+(?:\[(\d+):0\]\s+)?(\w+);", tb, re.M):
        widths[mm.group(2)] = int(mm.group(1)) + 1 if mm.group(1) else 1
    outs = []
    for mm in re.finditer(r"^\s*wire\s+(?:\[(\d+):0\]\s+)?(\w+);", tb, re.M):
        outs.append((mm.group(2), int(mm.group(1)) + 1 if mm.group(1) else 1))
    return n, stim, widths, outs


def stimulus(tb):
    n, stim, widths, outs = parse_tb(tb)
    r = Rnd()
    rows = []
    for _ in range(n):
        row = {}
        for name, k in stim:
            if name == "reset":
                row["reset"] = int((r.next() & 255) == 0)
            else:
                v = 0
                for _ in range(k):
                    v = (v << 32) | r.next()
                row[name] = v & ((1 << widths[name]) - 1)
        rows.append(row)
    return rows, widths, outs


class Bench(object):
    """Drives a vsim.Design the way the judge's testbench does. Phase p of the trace:
    0 after time 0; then for cycle c (posedge at 10c+5): 3c+1 after the posedge, 3c+2 after the negedge,
    3c+3 after the input change at 10c+11. Sample j (time 5(j+1)) reads trace[3c] for j=2c and trace[3c+1] for j=2c+1."""

    def __init__(self, design, tb):
        self.d = design
        self.rows, self.widths, self.outs = stimulus(tb)
        top = design.top
        self.top = top
        self.clk = top.ports["clk"][1]
        self.reset = top.ports["reset"][1]
        self.ins = [(n, top.ports[n][1]) for n in self.widths if n != "reset" and n in top.ports]
        self.out_sigs = [(n, top.ports[n][1]) for n, w in self.outs]
        self.n_cycles = len(self.rows) + 4

    def start(self, insts=None):
        d = self.d
        top = self.top
        clk = self.clk

        def presets():
            top.L[clk.slot] = (0, 0)
        insts = d.insts if insts is None else insts
        d.init_silent(insts, presets)
        self.pre0 = tuple(top.L)
        d.time0(insts)
        d.poke(self.reset, (1, 0))
        for n, s in self.ins:
            d.poke(s, (0, 0))
        d.K.settle()
        d.release(insts)

    def phase_p(self):
        self.d.poke(self.clk, (1, 0))
        self.d.K.settle()

    def phase_n(self):
        self.d.poke(self.clk, (0, 0))
        self.d.K.settle()

    def phase_a(self, c):
        """input change after the negedge of cycle c (time 10c+11)"""
        d = self.d
        k = c + 1
        if k == 3:
            d.poke(self.reset, (0, 0))
        elif k >= 4 and k - 4 < len(self.rows):
            row = self.rows[k - 4]
            for n, s in self.ins:
                d.poke(s, (row[n], 0))
            d.poke(self.reset, (row["reset"], 0))
        else:
            return
        d.K.settle()

    def run(self, cycles):
        """Simulate cycles 0 .. cycles-1 from time 0; returns the trace (tuples of the top instance's values)."""
        top = self.top
        self.start()
        trace = [tuple(top.L)]
        for c in range(cycles):
            self.phase_p()
            trace.append(tuple(top.L))
            self.phase_n()
            trace.append(tuple(top.L))
            self.phase_a(c)
            trace.append(tuple(top.L))
        return trace

    def samples(self, trace, cycles):
        """list over sample index j of the tuple of output (v, x) values"""
        slots = [s.slot for n, s in self.out_sigs]
        out = []
        for c in range(cycles):
            a, b = trace[3 * c], trace[3 * c + 1]
            out.append(tuple(a[s] for s in slots))
            out.append(tuple(b[s] for s in slots))
        return out


# ---- copy of the project's inject.py (how faults are made)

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


# ---------------------------------------------------------------- rule logic (log lens, replay)
import os as _os, time as _time


def _read(case_dir, name):
    with open(_os.path.join(case_dir, name), "r", errors="replace") as f:
        return f.read()


def parse_log(log):
    """Shown mismatches [(time, {out: got}, {out: expected})], per-output (count, first time), total mismatches."""
    shown = []
    for m in re.finditer(r"^Mismatch at time (\d+)\. Inputs (.*?)\. Got (.*?)\. Expected (.*?)\.\s*$", log, re.M):
        kv = lambda s: dict(p.strip().split("=") for p in s.split(",") if "=" in p)
        shown.append((int(m.group(1)), kv(m.group(3)), kv(m.group(4))))
    hints = {}
    for m in re.finditer(r"Hint: Output '(\w+)' has (\d+|no) mismatches\.(?: First mismatch occurred at time (\d+))?", log):
        n = 0 if m.group(2) == "no" else int(m.group(2))
        hints[m.group(1)] = (n, int(m.group(3)) if m.group(3) else None)
    m = re.search(r"Total mismatched samples is (\d+) out of (\d+)", log)
    total = int(m.group(1)) if m else None
    return shown, hints, total


def block_texts(top):
    """[(name, start, end)] of every module text in file order; a block's text runs from the first non-blank
    character after the previous endmodule to its own endmodule."""
    out, pos = [], 0
    for m in re.finditer(r"\bendmodule\b", top):
        seg = top[pos:m.end()]
        lead = len(seg) - len(seg.lstrip())
        nm = re.search(r"\bmodule\s+(\w+)", seg)
        if nm:
            out.append((nm.group(1), pos + lead, m.end()))
        pos = m.end()
    return out


def cones(top, blocks):
    """block name -> set of blocks it depends on (itself included), read from the top module's connections."""
    tm = [b for b in blocks if b[0] == "TopModule"]
    if not tm:
        return {}
    text = top[tm[0][1]:tm[0][2]]
    head = text[:text.index(");")]
    ins = set(re.findall(r"\binput\s+(?:\[[^\]]*\]\s*)?(\w+)", head))
    dep = {}
    for m in re.finditer(r"^\s*(block\d+)\s+\w+\s*\((.*?)^\s*\);", text, re.S | re.M):
        name, body = m.group(1), m.group(2)
        ds = set()
        for w in re.findall(r"\b(block\d+)_\w+", body):
            pass
        for w in re.findall(r"\bblock\d+_\w+", body):
            if w not in ins:
                ds.add(re.match(r"block\d+", w).group(0))
        ds.discard(name)
        dep[name] = ds
    full = {}

    def anc(n, seen):
        if n in seen:
            return
        seen.add(n)
        for k in dep.get(n, ()):
            anc(k, seen)
    for n in dep:
        s = set()
        anc(n, s)
        full[n] = s
    return full


def hexfmt(val, w):
    v, x = val
    s = []
    for i in range((w + 3) // 4 - 1, -1, -1):
        nb = min(4, w - 4 * i)
        xm = (x >> (4 * i)) & ((1 << nb) - 1)
        if xm == (1 << nb) - 1:
            s.append("x")
        elif xm:
            s.append("X")
        else:
            s.append("%x" % ((v >> (4 * i)) & 15))
    return "".join(s)


def hex_eq(a, b):
    a, b = a.strip().lower(), b.strip().lower()
    if len(a) != len(b):
        return False
    return all(p == q or p in "xz" or q in "xz" for p, q in zip(a, b))


class Replay(object):
    def __init__(self, case_dir, budget=240.0):
        self.t0 = _time.time()
        self.budget = budget
        self.top = _read(case_dir, "TopModule.sv")
        self.tb = _read(case_dir, "tb.sv")
        self.shown, self.hints, self.total = parse_log(_read(case_dir, "sim.log"))
        self.blocks = block_texts(self.top)
        d = build(self.top)
        b = Bench(d, self.tb)
        self.rows, self.widths, self.outs = b.rows, b.widths, b.outs
        self.ncyc = b.n_cycles
        self.masks = [(1 << w) - 1 for n, w in self.outs]
        self.got = b.samples(b.run(self.ncyc), self.ncyc)
        self.last_j = max(t for t, _, _ in self.shown) // 5 - 1 if self.shown else 0
        self.short = min(self.ncyc, self.last_j // 2 + 1)
        self.shown_t = sorted(t for t, _, _ in self.shown)

    def left(self):
        return self.budget - (_time.time() - self.t0)

    def sim(self, text, cycles):
        d = build(text)
        b = Bench.__new__(Bench)
        b.d = d
        b.rows, b.widths, b.outs = self.rows, self.widths, self.outs
        b.top = d.top
        b.clk = d.top.ports["clk"][1]
        b.reset = d.top.ports["reset"][1]
        b.ins = [(n, d.top.ports[n][1]) for n in self.widths if n != "reset" and n in d.top.ports]
        b.out_sigs = [(n, d.top.ports[n][1]) for n, w in self.outs]
        b.n_cycles = self.ncyc
        return b.samples(b.run(cycles), cycles)

    def mism(self, g, c):
        """per-output mismatch flags of one sample: the candidate value c is what the testbench expects"""
        r = []
        for k, m in enumerate(self.masks):
            care = ~c[k][1] & m
            r.append(bool((g[k][1] & care) or ((g[k][0] ^ c[k][0]) & care)))
        return r

    def check_short(self, cand):
        """cand: samples of the candidate over the short run. True if it gives exactly the shown mismatches."""
        times = []
        for j in range(min(len(cand), self.last_j + 1)):
            if any(self.mism(self.got[j], cand[j])):
                times.append(5 * (j + 1))
                if len(times) > len(self.shown_t) or times[-1] != self.shown_t[len(times) - 1]:
                    return False
        if times != self.shown_t:
            return False
        for t, got, exp in self.shown:
            j = t // 5 - 1
            for k, (n, w) in enumerate(self.outs):
                if n in exp and not hex_eq(hexfmt(cand[j][k], w), exp[n]):
                    return False
        return True

    def check_full(self, cand):
        cnt = [0] * len(self.outs)
        first = [None] * len(self.outs)
        tot = 0
        for j in range(len(cand)):
            g, c = self.got[j], cand[j]
            if g == c:
                continue
            r = self.mism(g, c)
            if any(r):
                tot += 1
                for k, f in enumerate(r):
                    if f:
                        cnt[k] += 1
                        if first[k] is None:
                            first[k] = 5 * (j + 1)
        if self.total is not None and tot != self.total:
            return False
        for k, (n, w) in enumerate(self.outs):
            if n in self.hints:
                hn, ht = self.hints[n]
                if hn != cnt[k] or (hn and ht is not None and ht != first[k]):
                    return False
        return True

    def reproduces(self, text):
        try:
            c = self.sim(text, self.short)
        except Exception:
            return False
        if not self.check_short(c):
            return False
        if self.short >= self.ncyc:
            return self.check_full(c)
        try:
            c = self.sim(text, self.ncyc)
        except Exception:
            return False
        return self.check_full(c)

    def candidate_blocks(self):
        bad = [n for n, (c, t) in self.hints.items() if c]
        if not bad:
            bad = [n for t, g, e in self.shown for n in e if not hex_eq(g.get(n, ""), e[n])]
        dep = cones(self.top, self.blocks)
        keep = None
        for n in bad:
            b = re.match(r"block\d+", n)
            if not b or b.group(0) not in dep:
                return [x for x in self.blocks if x[0] != "TopModule"]
            keep = dep[b.group(0)] if keep is None else keep & dep[b.group(0)]
        out = [x for x in self.blocks if x[0] != "TopModule" and (keep is None or x[0] in keep)]
        first = min([t for c, t in self.hints.values() if c and t] or [0])
        return out

    def forward(self, stop_at_first=False, wide_sig=False):
        """Every edit inject.py could make to a candidate block that turns this design into one that gives the
        Expected values of the log. Returns [(block, op, old line, new line, reversible)]."""
        hits = []
        self.tried = 0
        self.timeout = False
        cb = self.candidate_blocks()
        # blocks that drive a mismatching output directly come last in file order; start with the latest
        for name, s, e in sorted(cb, key=lambda x: -x[1]):
            text = self.top[s:e] + "\n"
            try:
                ss = sites(text, True, True)
            except Exception:
                continue
            seen = set()
            for site in ss:
                if self.left() < 0:
                    self.timeout = True
                    return hits
                try:
                    mut, ln, old, new = apply(text, site)
                except Exception:
                    continue
                if mut in seen or mut == text:
                    continue
                seen.add(mut)
                self.tried += 1
                if self.reproduces(self.top[:s] + mut.rstrip("\n") + self.top[e:]):
                    hits.append(dict(block=name, op=site["op"], old=old.strip(), new=new.strip(),
                                     back=reversible(text, mut)))
                    if stop_at_first:
                        return hits
        return hits


def _squash(t):
    return re.sub(r"\s+", "", t)


def reversible(text, mut):
    """True if inject.py applied to the edited block could give back the block as it stands."""
    want = _squash(text)
    try:
        for site in sites(mut, True, True):
            try:
                if _squash(apply(mut, site)[0]) == want:
                    return True
            except Exception:
                continue
    except Exception:
        pass
    return False


def analyze(case_dir, budget=240.0):
    r = Replay(case_dir, budget)
    hits = r.forward()
    return dict(hits=hits, tried=r.tried, timeout=r.timeout, secs=round(_time.time() - r.t0, 1), short=r.short)


def reverse_texts(text, deadline=None):
    """Block texts that inject.py could have turned into this block by a constant, index or signal edit."""
    toks = tokenize(text)
    try:
        declared = signals(toks)
    except Exception:
        declared = {}
    start = text.find(";")
    seen = set()
    for i, (kind, v, pos) in enumerate(toks):
        if pos < start:
            continue
        alts = []
        if kind == "num":
            m = re.fullmatch(r"(\d*)\s*'([sS]?)([bBoOdDhH])\s*([0-9a-fA-F_]+)", v)
            if m:
                width, sgn, base, digits = m.groups()
                b = {"b": 2, "o": 8, "d": 10, "h": 16}[base.lower()]
                val = int(digits.replace("_", ""), b)
                for nv in (val - 1, val + 1):
                    if nv >= 0 and (not width or nv < (1 << int(width))):
                        s = format(nv, {2: "b", 8: "o", 10: "d", 16: "x"}[b])
                        alts.append("%s'%s%s%s" % (width, sgn, base, s.zfill(len(digits.replace("_", ""))) if b != 10 else s))
            elif re.fullmatch(r"\d+", v):
                alts += [str(int(v) + 1)] + ([str(int(v) - 1)] if int(v) > 0 else [])
        elif kind == "id" and v in declared:
            alts += [s for s, w in declared.items() if w == declared[v] and s != v]
        if alts:
            pre, post = "".join(x[1] for x in toks[:i]), "".join(x[1] for x in toks[i + 1:])
        for a in alts:
            if deadline is not None and _time.time() > deadline:
                return
            t = pre + a + post
            if t in seen:
                continue
            seen.add(t)
            try:
                ok = any(s.get("tok") == i and s.get("new") == v for s in sites(t, True, True))
            except Exception:
                ok = False
            if ok:
                yield t


def log_side(shown):
    """Tie-break from the log alone: the side whose shown values are larger more often is taken to be the faulty one."""
    s = 0
    for t, g, e in shown:
        for n in g:
            a, b = g[n].lower(), e.get(n, g[n]).lower()
            if a != b and not re.search(r"[xz]", a + b):
                s += (int(a, 16) > int(b, 16)) - (int(a, 16) < int(b, 16))
    return "design" if s > 0 else "tb" if s < 0 else None


def max_side(hit):
    """A two-or-more-bit constant at its largest value against the value one below: inject.py adds one except at the
    top, so the larger is taken to be the fault."""
    if hit["op"] not in ("CON", "RST"):
        return None
    a = re.findall(r"(\d+)'[dDhH]([0-9a-fA-F]+)", hit["old"])
    b = re.findall(r"(\d+)'[dDhH]([0-9a-fA-F]+)", hit["new"])
    if len(a) != len(b):
        return None
    for (w, x), (w2, y) in zip(a, b):
        if x != y and int(w) > 1:
            x, y, top = int(x, 16 if re.search(r"[a-fA-F]", x + y) else 10), int(y, 16 if re.search(r"[a-fA-F]", x + y) else 10), (1 << int(w)) - 1
            if x == top and y == top - 1:
                return "design"
            if y == top and x == top - 1:
                return "tb"
    return None


def evidence(case_dir, budget=120.0):
    """The costly part, kept in memory per case content so that sibling rules in one process do not repeat it.
    Returns (status, hits, both) with status one of error, timeout, none, found."""
    import sys as _sys, hashlib as _hl
    memo = _sys.__dict__.setdefault("_hunt_log_replay_memo", {})
    try:
        key = _hl.md5("|".join(_read(case_dir, n) for n in ("TopModule.sv", "tb.sv", "sim.log")).encode("utf-8", "replace")).hexdigest()
    except Exception:
        return "error", [], False
    if key in memo:
        return memo[key]
    try:
        r = Replay(case_dir, budget)
        hits = r.forward()
    except Exception:
        memo[key] = ("error", [], False)
        return memo[key]
    if not hits:
        memo[key] = ("timeout" if r.timeout else "none", [], False)
        return memo[key]
    amb = any(h["back"] for h in hits)
    if not amb:
        for name in sorted({h["block"] for h in hits}):
            s, e = [(s, e) for n, s, e in r.blocks if n == name][0]
            text = r.top[s:e] + "\n"
            for t in reverse_texts(text, _time.time() + r.left() + 45):
                if r.left() < -45:
                    break
                if r.reproduces(r.top[:s] + t.rstrip("\n") + r.top[e:]):
                    amb = True
                    break
            if amb:
                break
    memo[key] = ("found", hits, amb)
    return memo[key]


def decide(case_dir, budget=120.0, use_max=True, tie="log", default="tb"):
    """Returns (answer, how)."""
    shown = []
    try:
        shown = parse_log(_read(case_dir, "sim.log"))[0]
    except Exception:
        pass
    fallback = log_side(shown) or default
    status, hits, amb = evidence(case_dir, budget)
    if status in ("error", "timeout"):
        return fallback, status
    if status == "none":
        return "design", "no edit gives the expected values"
    if not amb:
        return "tb", "only a forward edit gives the expected values"
    if tie == "none":
        return default, "both directions"
    if use_max and len(hits) == 1:
        m = max_side(hits[0])
        if m:
            return m, "both directions, constant at its top value"
    return fallback, "both directions, log tie-break"


def rule(case_dir):
    return decide(case_dir, use_max=True, tie="log")[0]
