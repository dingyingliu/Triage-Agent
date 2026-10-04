module RefModule (
  input x3,
  input x2,
  input x1,
  output f
);

  wire t0, t1, t2, t3;
  assign t0 = ~x3 & x2 & ~x1;
  assign t1 = ~x3 & x2 & x1;
  assign t2 = x3 & ~x2 & x1;
  assign t3 = x3 & x2 & x1;
  assign f  = t0 | t1 | t2 | t3;

endmodule
