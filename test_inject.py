"""Unit tests for inject.py. Run: python test_inject.py"""
from inject import sites, apply

HDR = "module M (\n  input [3:0] a, b,\n  input clk, reset,\n  output reg [3:0] q\n);\n"


def muts(body, seq=True):
    text = HDR + body + "endmodule\n"
    return text, [(s["op"], apply(text, s)[2].strip(), apply(text, s)[3].strip()) for s in sites(text, seq)]


# 1. non-blocking assignment must stay untouched; '<=' inside a condition is a comparison
_, m = muts("  always @(posedge clk) q <= d;\n  always @(posedge clk) if (a <= b) q <= a;\n")
assert not any(op == "REL" and "q <= d" in o for op, o, _ in m), m
assert ("REL", "always @(posedge clk) if (a <= b) q <= a;", "always @(posedge clk) if (a < b) q <= a;") in m, m
assert sum(op == "REL" for op, _, _ in m) == 1, m

# 2. multi-char operators are single tokens
_, m = muts("  assign y = (a && b) || (a ~^ b) || (a == b);\n")
news = {n for _, _, n in m}
assert "assign y = (a || b) || (a ~^ b) || (a == b);" in news
assert "assign y = (a && b) || (a ^ b) || (a == b);" in news
assert "assign y = (a && b) || (a ~^ b) || (a != b);" in news
assert not any("~|" in n or "=!" in n for n in news), news

# 3. header, declarations, parameters, comments and strings are never mutated
text, m = muts("  parameter W = 4;\n  wire [3:0] t; // a & b\n  assign q = a + 1;\n  initial $display(\"a|b\");\n")
assert [(op, n) for op, _, n in m] == [("ARI", "assign q = a - 1;"), ("CON", "assign q = a + 2;")], m

# 4. constants, bit indices, reset values
_, m = muts("  always @(posedge clk)\n    if (reset) q <= 4'd0;\n    else q <= {a[3], 3'b101};\n")
ops = {(op, n) for op, _, n in m}
assert ("RST", "if (reset) q <= 4'd1;") in ops, ops
assert ("IDX", "else q <= {a[2], 3'b101};") in ops, ops
assert ("CON", "else q <= {a[3], 3'b100};") in ops, ops
assert ("NEG", "if (!(reset)) q <= 4'd0;") in ops, ops

# 5. ternary branch swap and case-item deletion
text, m = muts("  always @(*) case (a)\n    4'd1: q = b;\n    4'd2: q = a;\n    default: q = 0;\n  endcase\n"
               "  assign y = a[0] ? b : a;\n")
ops = [(op, o, n) for op, o, n in m]
assert ("NEG", "assign y = a[0] ? b : a;", "assign y = a[0] ? a : b;") in ops, ops
cas = [x for x in ops if x[0] == "CAS"]
assert [o for _, o, _ in cas] == ["4'd1: q = b;", "4'd2: q = a;"], cas
assert all(o != "default: q = 0;" for _, o, _ in cas)

# 6. for-loop headers are not mutated (avoids infinite loops)
_, m = muts("  always @(*) for (int i = 0; i < 4; i = i + 1) q[i] = a[i];\n")
assert m == [], m

print("all inject tests passed")
