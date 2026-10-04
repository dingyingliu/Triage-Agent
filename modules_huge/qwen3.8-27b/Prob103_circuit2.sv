module RefModule (
  input a,
  input b,
  input c,
  input d,
  output q
);

  wire t1, t2, t3;

  assign t1 = a ^ b;
  assign t2 = c ^ d;
  assign t3 = t1 ^ t2;
  assign q  = ~t3;

endmodule
