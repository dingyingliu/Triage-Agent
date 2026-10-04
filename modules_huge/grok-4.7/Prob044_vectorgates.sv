module RefModule (
  input [2:0] a,
  input [2:0] b,
  output [2:0] out_or_bitwise,
  output out_or_logical,
  output [5:0] out_not
);

  wire [2:0] bit_or_ab;
  wire any_a;
  wire any_b;
  wire [2:0] inv_a;
  wire [2:0] inv_b;

  assign bit_or_ab = a | b;
  assign any_a = |a;
  assign any_b = |b;
  assign inv_a = ~a;
  assign inv_b = ~b;

  assign out_or_bitwise = bit_or_ab;
  assign out_or_logical = any_a | any_b;
  assign out_not = {inv_b, inv_a};

endmodule
