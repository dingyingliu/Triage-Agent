module RefModule (
  input [1:0] A,
  input [1:0] B,
  output z
);

  wire match_high;
  wire match_low;

  assign match_high = (A[1] & B[1]) | (~A[1] & ~B[1]);
  assign match_low  = (A[0] & B[0]) | (~A[0] & ~B[0]);
  assign z = match_high & match_low;

endmodule
