"""Decoys for version 4 (Cowork R9.3, R10.3, R10.5). A decoy is a one-line edit in a common hand-written form that
Yosys proves leaves the module's behaviour unchanged, so clean designs are not spotless.

Forms. Swap two signal operands of a commutative operator or a comparison, and write a sized constant in another
base. Both are common in the canonical references and the two rewrite pools (work/decoy_form_counts.txt). A negated
ternary condition and a constant on the left of a comparison are rare there, so they are not used (R10.5). Nor are a
named constant moved to the left of a comparison (SL == cur) or a one-bit constant in another base (1'd0), which read
as unusual.
"""
import os, re, subprocess
from build_cases import wsl_path

ATOM = r"~?[A-Za-z_]\w*(?:\s*\[[^\]\[]+\])?"
SWAP = re.compile(rf"(?<![\w\]'])({ATOM})\s*(&&|\|\||==|!=|<=|>=|&|\||\^|<|>)\s*({ATOM})(?![\w\[])")
MIRROR = {"<": ">", ">": "<", "<=": ">=", ">=": "<="}
SIZED = re.compile(r"(?<![\w'])(\d+)'([bBdDhH])([0-9a-fA-F_]+)\b")
CHECK = r"""cd "$1" || exit 1
timeout 300 yosys -q -p 'read_verilog -sv gold.sv; read_verilog -sv gate.sv; proc; memory; opt_clean; async2sync; equiv_make gold gate equiv; hierarchy -top equiv; equiv_simple -seq 5; equiv_induct -seq 5; equiv_status -assert' > yosys.log 2>&1 && echo EQUIV > result || echo NO > result
"""


LOOP = r"""cd "$1" || exit 1
timeout 120 yosys -q -p 'read_verilog -sv m.sv; proc; opt_clean; check' > yosys.log 2>&1 || { echo ERROR > result; exit 0; }
grep -q "logic loop" yosys.log && echo LOOP > result || echo OK > result
"""


def has_loop(module_text, work):
    """True unless Yosys reads the module and finds no combinational loop (Cowork R16.1). A fault can read a signal
    that depends on the one being assigned, which a clean design never does. A tool error counts as a loop."""
    os.makedirs(work, exist_ok=True)
    open(f"{work}/loop.sh", "w", newline="\n").write(LOOP)
    open(f"{work}/m.sv", "w", newline="\n").write(module_text)
    subprocess.run(["wsl", "-e", "bash", "-c", f"cd '{wsl_path(work)}' && bash loop.sh ."], check=True)
    return open(f"{work}/result").read().strip() != "OK"


def logic_line(line):
    """A line of logic: an assignment, a condition or a ternary, not a declaration, port or case label alone."""
    s = line.strip()
    if not s or s.startswith(("//", "input", "output", "module", "parameter", "localparam")):
        return False
    return "=" in s.replace("==", "").replace("!=", "").replace("<=", "=").replace(">=", "") or s.startswith(("if", "else if"))


def rebase(width, base, digits):
    v = int(digits.replace("_", ""), {"b": 2, "d": 10, "h": 16}[base.lower()])
    out = []
    for b in ("b", "h", "d"):
        if int(width) > 1 and b != base.lower() and (b != "h" or int(width) % 4 == 0):
            s = format(v, {"b": "b", "h": "x", "d": "d"}[b])
            if b == "b":
                s = s.zfill(int(width))
            elif b == "h":
                s = s.zfill(int(width) // 4).upper() if any(c.isupper() for c in digits) else s.zfill(int(width) // 4)
            out.append(f"{width}'{b}{s}")
    return out


def variants(text):
    """(new text, form, line number) for every one-line decoy edit of a module text, before any proof."""
    lines, out = text.split("\n"), []
    named = {n for m in re.finditer(r"\b(?:localparam|parameter)\b(.*?);", text, re.S) for n in re.findall(r"(\w+)\s*=", m.group(1))}
    for i, line in enumerate(lines):
        if not logic_line(line):
            continue
        new = set()
        for m in SWAP.finditer(line):
            a, op, b = m.groups()
            if op in ("==", "!=", "<", ">", "<=", ">=") and (b.strip() in named or re.fullmatch(r"[A-Z][A-Z0-9_]*", b.strip())):
                continue
            if a.strip() != b.strip():
                new.add((line[:m.start()] + f"{b} {MIRROR.get(op, op)} {a}" + line[m.end():], "operand order"))
        for m in SIZED.finditer(line):
            for alt in rebase(*m.groups()):
                new.add((line[:m.start()] + alt + line[m.end():], "constant base"))
        for nl, form in sorted(new):
            if nl != line:
                out.append(("\n".join(lines[:i] + [nl] + lines[i + 1:]), form, i + 1))
    return out


def prove(pairs, work):
    """Indices of the (clean module text, edited module text) pairs that Yosys proves equivalent."""
    if not pairs:
        return set()
    os.makedirs(work, exist_ok=True)
    open(f"{work}/check.sh", "w", newline="\n").write(CHECK)
    dirs = []
    for k, (clean, edited) in enumerate(pairs):
        d = f"{work}/{k}"
        os.makedirs(d, exist_ok=True)
        name = re.search(r"\bmodule\s+(\w+)", clean).group(1)
        open(f"{d}/gold.sv", "w").write(re.sub(rf"\bmodule\s+{name}\b", "module gold", clean, count=1))
        open(f"{d}/gate.sv", "w").write(re.sub(rf"\bmodule\s+{name}\b", "module gate", edited, count=1))
        if os.path.exists(f"{d}/result"):
            os.remove(f"{d}/result")
        dirs.append(str(k))
    open(f"{work}/list.txt", "w", newline="\n").write("\n".join(dirs) + "\n")
    subprocess.run(["wsl", "-e", "bash", "-c", f"cd '{wsl_path(work)}' && xargs -d '\\n' -P 8 -n 1 bash check.sh < list.txt"], check=True)
    return {k for k in range(len(pairs)) if open(f"{work}/{k}/result").read().strip() == "EQUIV"}
