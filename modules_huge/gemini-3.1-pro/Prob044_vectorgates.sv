module RefModule (
  input  [2:0] a,
  input  [2:0] b,
  output [2:0] out_or_bitwise,
  output       out_or_logical,
  output [5:0] out_not
);

  wire [2:0] inv_a;
  wire [2:0] inv_b;

  assign inv_a = a ^ 3'b111;
  assign inv_b = b ^ 3'b111;

  assign out_not = {inv_b, inv_a};

  assign out_or_bitwise = ~(inv_a & inv_b);

  assign out_or_logical = (a != 3'b000) | (b != 3'b000);

endmodule
