module RefModule (
  input  logic a,
  input  logic b,
  input  logic c,
  input  logic d,
  input  logic e,
  output logic [24:0] out
);

  logic [4:0] in_vec;
  logic [24:0] lhs, rhs;

  assign in_vec = {a, b, c, d, e};
  assign lhs    = { {5{a}}, {5{b}}, {5{c}}, {5{d}}, {5{e}} };
  assign rhs    = {5{in_vec}};
  assign out    = ~(lhs ^ rhs);

endmodule
