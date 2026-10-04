module RefModule (
  input x3,
  input x2,
  input x1,
  output f
);

  wire sel_hi;
  wire sel_lo;

  assign sel_hi = x3 & x1;
  assign sel_lo = ~x3 & x2;
  assign f = sel_hi | sel_lo;

endmodule
