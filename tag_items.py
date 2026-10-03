"""What a tagger sees for each candidate fault (prereg_composed_v4.md, Literal and behavioural tags).

python tag_items.py <candidates folder> <first design number> <last design number> > items.md
For each design in that range that has a pair: its module's spec section, the code around the changed line, and the
original and changed lines. Nothing else, in particular no operator name and no rule result.
"""
import csv, re, sys


def items(cases, first, last):
    out = []
    rows = [r for r in csv.DictReader(open(f"{cases}/index.csv")) if r["side"] == "design"]
    for r in sorted(rows, key=lambda r: int(r["design"][1:])):
        if not first <= int(r["design"][1:]) <= last:
            continue
        spec = open(f"{cases}/{r['case_id']}/spec.txt", encoding="utf-8").read()
        sec = re.search(rf"^Submodule {r['block']}\n(.*?)(?=^Submodule block\d+\n|\Z)", spec, re.S | re.M).group(1).strip()
        code = open(f"{cases}/{r['case_id']}/TopModule.sv", encoding="utf-8").read().split("\n")
        ln = int(r["line_number"]) - 1
        shown = "\n".join((">> " if i == ln else "   ") + code[i] for i in range(max(0, ln - 8), min(len(code), ln + 9)))
        out.append(f"### Fault {r['design']}\n\nSpec section of the module that holds the fault:\n```\n{sec}\n```\n\n"
                   f"Code around the changed line (faulty version, changed line marked >>):\n```\n{shown}\n```\n\n"
                   f"Original line: `{r['original_line']}`\n\nChanged line: `{r['mutated_line'] or '(line deleted)'}`\n")
    return "\n".join(out)


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    print(items(sys.argv[1], int(sys.argv[2]), int(sys.argv[3])))
