module RefModule (
  input [2:0] a,
  input [2:0] b,
  output [2:0] out_or_bitwise,
  output out_or_logical,
  output [5:0] out_not
);

  wire [2:0] or_bits;
  wire [5:0] inv_combined;

  assign or_bits = a + b - (a & b);
  assign out_or_bitwise = or_bits;

  assign out_or_logical = (a[0] | a[1] | a[2]) | (b[0] | b[1] | b[2]);

  assign inv_combined = {~b[2], ~b[1], ~b[0], ~a[2], ~a[1], ~a[0]};
  assign out_not = inv_combined;

endmodule
