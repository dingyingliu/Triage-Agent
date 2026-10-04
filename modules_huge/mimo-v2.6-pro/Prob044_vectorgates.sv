module RefModule (
  input [2:0] a,
  input [2:0] b,
  output [2:0] out_or_bitwise,
  output out_or_logical,
  output [5:0] out_not
);

  wire [2:0] inv_a;
  wire [2:0] inv_b;

  assign inv_a = ~a;
  assign inv_b = ~b;

  assign out_or_bitwise = {a[2] | b[2], a[1] | b[1], a[0] | b[0]};
  assign out_or_logical = (a != 3'b000) | (b != 3'b000);
  assign out_not = {inv_b, inv_a};

endmodule
