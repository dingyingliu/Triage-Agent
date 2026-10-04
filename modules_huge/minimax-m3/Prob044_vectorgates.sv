module RefModule (
  input  [2:0] a,
  input  [2:0] b,
  output [2:0] out_or_bitwise,
  output       out_or_logical,
  output [5:0] out_not
);

  wire [2:0] inv_a;
  wire [2:0] inv_b;
  wire [2:0] bw_or;
  wire       lg_or;

  assign inv_a[0] = ~a[0];
  assign inv_a[1] = ~a[1];
  assign inv_a[2] = ~a[2];

  assign inv_b[0] = ~b[0];
  assign inv_b[1] = ~b[1];
  assign inv_b[2] = ~b[2];

  assign bw_or = a | b;

  assign lg_or = a[0] | b[0] | a[1] | b[1] | a[2] | b[2];

  assign out_or_bitwise = bw_or;
  assign out_or_logical = lg_or;
  assign out_not        = {inv_b, inv_a};

endmodule
